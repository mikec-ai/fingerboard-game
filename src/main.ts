import './style.css';
import { createAudio } from './audio.ts';
import { TEAK_34 } from './board-catalog.ts';
import { NEUTRAL_INPUT, STEP, TICK_RATE } from './contracts.ts';
import type { BoardEvent, BoardInput, BoardPose, Trick } from './contracts.ts';
import { createDirectInput } from './direct-input.ts';
import { createInput } from './input.ts';
import { createLinePicker } from './line-picker.ts';
import { LINE_PRESETS, lineComplete, linePush, lineSpawn, lineSteer } from './line-route.ts';
import type { LineRoute, ViewDirection } from './line-route.ts';
import { createScene } from './scene.ts';
import { BoardSimulation, DEFAULT_BOARD_TUNE, SPAWN, TUNE_ID } from './simulation.ts';
import type { ResetPosition } from './simulation.ts';
import { createWorkbench } from './workbench.ts';

declare const __BUILD_ID__: string;

const CHALLENGE_TICKS = 30 * TICK_RATE;
const TRACE_LIMIT = 60 * TICK_RATE;
const DIRECTION_KEY = 'offcut-bench.screen-direction';
const MODES = ['line', 'practice', 'challenge'] as const;
type Mode = (typeof MODES)[number];
const MODE_LABELS: Record<Mode, string> = { line: 'Auto Line', practice: 'Free Skate', challenge: '30s Run' };
const TRICK_POINTS: Record<Trick, number> = {
  Ollie: 100,
  Kickflip: 220,
  Heelflip: 220,
  '50–50': 290,
};
const BAIL_TEXT = {
  edge: 'OFF THE BENCH',
  curb: 'WHEEL CLIP',
  angle: 'MISSED THE CATCH',
};

function element<T extends HTMLElement>(id: string): T {
  const node = document.getElementById(id);
  if (!node) throw new Error(`Missing game element: ${id}`);
  return node as T;
}

function interpolateAngle(from: number, to: number, fraction: number) {
  const delta = to - from;
  return from + Math.atan2(Math.sin(delta), Math.cos(delta)) * fraction;
}

function interpolate(a: BoardPose, b: BoardPose, fraction: number): BoardPose {
  return {
    x: a.x + (b.x - a.x) * fraction,
    y: a.y + (b.y - a.y) * fraction,
    z: a.z + (b.z - a.z) * fraction,
    yaw: interpolateAngle(a.yaw, b.yaw, fraction),
    pitch: interpolateAngle(a.pitch, b.pitch, fraction),
    roll: interpolateAngle(a.roll, b.roll, fraction),
    wheelSpin: a.wheelSpin + (b.wheelSpin - a.wheelSpin) * fraction,
  };
}

function preferredDirection(): ViewDirection {
  try {
    if (localStorage.getItem(DIRECTION_KEY) === 'left') return 'left';
  } catch {
    // Play still works when a browser blocks local preferences.
  }
  return 'right';
}

function newTrace(mode: Mode, spawn: Readonly<ResetPosition>, route?: LineRoute, direction?: ViewDirection) {
  return {
    schema: 1,
    build: __BUILD_ID__,
    tune: TUNE_ID,
    boardTune: DEFAULT_BOARD_TUNE,
    scene: 'offcut-bench',
    setup: TEAK_34.id,
    tickRate: TICK_RATE,
    mode,
    spawn,
    route,
    direction,
    inputs: [] as BoardInput[],
    events: [] as BoardEvent[],
    frameTiming: { frames: 0, longestMs: 0, over25Ms: 0 },
    truncated: false,
  };
}

function startGame() {
  const canvas = element<HTMLCanvasElement>('game-canvas');
  const notice = element('notice');
  const scoreView = element('score');
  const timerView = element('timer');
  const restart = element<HTMLButtonElement>('restart-button');
  const sound = element<HTMLButtonElement>('sound-button');
  const setup = element<HTMLButtonElement>('setup-button');
  const chooseLine = element<HTMLButtonElement>('line-button');
  const changeMode = element<HTMLButtonElement>('mode-button');
  const exportRun = element<HTMLButtonElement>('replay-button');
  const travel = element('travel-pad');
  const trick = element('trick-pad');
  const tailTarget = element('tail-target');
  const noseTarget = element('nose-target');
  element('build-id').textContent = __BUILD_ID__;

  let scene: ReturnType<typeof createScene>;
  try {
    scene = createScene(canvas);
  } catch (error) {
    console.error(error);
    notice.textContent = 'WebGL is unavailable in this browser.';
    for (const button of [restart, sound, changeMode, setup, chooseLine, exportRun]) button.disabled = true;
    return;
  }

  let mode: Mode = 'line';
  let activeLine = LINE_PRESETS[0];
  let viewDirection = preferredDirection();
  const board = new BoardSimulation(lineSpawn(activeLine));
  const audio = createAudio();
  let previous = board.snapshot();
  let current = previous;
  let score = 0;
  let pendingScore = 0;
  let bankAt = 0;
  let runStarted = false;
  let awaitingRetry = false;
  let finished = false;
  let challengeElapsed = 0;
  let paused = false;
  let directStartRequested = false;
  let equipped = false;
  let equipping: Promise<boolean> | undefined;
  let noticeUntil = 0;
  let trace = newTrace(mode, lineSpawn(activeLine), activeLine, viewDirection);
  let lastTrace: typeof trace | undefined;
  let accumulator = 0;
  let lastFrame = performance.now();
  let recentTargets: Array<ReturnType<typeof scene.boardTargets> & { at: number }> = [];

  const input = createInput({
    travel,
    trick,
    onInteract: audio.unlock,
    onReset: retry,
    isAirborne: () => current.phase === 'airborne',
    isEnabled: () => !paused,
  });

  const direct = createDirectInput({
    surface: canvas,
    targets: () => ({ ...scene.boardTargets(), recent: recentTargets }),
    onInteract() {
      audio.unlock();
      directStartRequested = true;
    },
    isAirborne: () => current.phase === 'airborne',
    isEnabled: () => mode === 'line' && !paused && !finished && !awaitingRetry,
  });

  function equipBoard() {
    if (equipped) return Promise.resolve(true);
    equipping ??= scene.setBoardModel(TEAK_34.modelUrl, TEAK_34.wheelRadius)
      .then(() => { equipped = true; return true; })
      .catch(error => {
        console.warn('The detailed board could not be loaded.', error);
        return false;
      })
      .finally(() => { equipping = undefined; });
    return equipping;
  }

  const workbench = createWorkbench({
    onEquip(setupId) {
      if (setupId === TEAK_34.id) {
        void equipBoard().then(ok => show(ok ? 'SETUP EQUIPPED' : 'SETUP COULD NOT LOAD', 1.5));
      }
    },
    onClose: resume,
  });
  const linePicker = createLinePicker({
    onSelect(route, direction) {
      activeLine = route;
      viewDirection = direction;
      try {
        localStorage.setItem(DIRECTION_KEY, direction);
      } catch {
        // The in-session preference is still kept.
      }
      mode = 'line';
      reset();
    },
    onClose: resume,
  });

  function pause() {
    paused = true;
    input.clear();
    direct.clear();
    accumulator = 0;
  }

  function resume() {
    paused = false;
    lastFrame = performance.now();
  }

  setup.addEventListener('click', () => {
    pause();
    workbench.open(equipped ? TEAK_34.id : undefined);
  });
  chooseLine.addEventListener('click', () => {
    pause();
    linePicker.open(activeLine, viewDirection);
  });
  void equipBoard();

  function show(message: string, seconds = 0) {
    notice.textContent = message;
    noticeUntil = seconds > 0 ? current.tick + Math.ceil(seconds * TICK_RATE) : 0;
  }

  function updateHud() {
    scoreView.textContent = String(score).padStart(3, '0');
    timerView.textContent = displayTime();
    exportRun.disabled = !trace.inputs.length && !lastTrace;
    document.body.dataset.boardPhase = current.phase;
    document.body.dataset.mode = mode;
    document.body.dataset.lineFinished = String(finished);
    changeMode.textContent = MODE_LABELS[mode];
  }

  function reset() {
    if (trace.inputs.length) lastTrace = trace;
    const route = mode === 'line' ? activeLine : undefined;
    const position = route ? lineSpawn(route) : SPAWN;
    trace = newTrace(mode, position, route, route ? viewDirection : undefined);
    board.reset(position);
    scene.setLine(route, viewDirection);
    previous = board.snapshot();
    current = previous;
    accumulator = 0;
    score = 0;
    pendingScore = 0;
    bankAt = 0;
    runStarted = false;
    directStartRequested = false;
    recentTargets = [];
    awaitingRetry = false;
    finished = false;
    challengeElapsed = 0;
    input.clear();
    direct.clear();
    show(route ? `${route.name} · Touch the tail to roll in` : '');
    updateHud();
  }

  function restageAfterBail() {
    if (mode !== 'challenge' || finished) {
      reset();
      return;
    }
    // Each trace has one spawn. A restage starts a new trace while preserving
    // the remaining challenge time and points already banked.
    if (trace.inputs.length) lastTrace = trace;
    trace = newTrace(mode, SPAWN);
    const elapsed = current.tick;
    board.reset();
    previous = board.snapshot();
    current = previous;
    input.clear();
    awaitingRetry = false;
    pendingScore = 0;
    bankAt = 0;
    show('');
    challengeElapsed += elapsed;
    updateHud();
  }

  function timeInChallenge() {
    return challengeElapsed + current.tick;
  }

  function displayTime() {
    if (mode === 'practice') return '∞';
    if (mode === 'line') return (current.tick / TICK_RATE).toFixed(1);
    return String(Math.max(0, Math.ceil((CHALLENGE_TICKS - timeInChallenge()) / TICK_RATE))).padStart(2, '0');
  }

  function retry() {
    audio.unlock();
    if (awaitingRetry && !finished) restageAfterBail();
    else reset();
  }

  restart.addEventListener('click', retry);
  sound.setAttribute('aria-pressed', 'true');
  sound.textContent = 'Sound on';
  sound.addEventListener('click', () => {
    const enabled = audio.toggle();
    sound.setAttribute('aria-pressed', String(enabled));
    sound.textContent = enabled ? 'Sound on' : 'Sound off';
  });
  changeMode.addEventListener('click', () => {
    audio.unlock();
    mode = MODES[(MODES.indexOf(mode) + 1) % MODES.length];
    reset();
    if (mode !== 'line') show(mode === 'challenge' ? '30 SECONDS · MOVE TO START' : 'FREE PRACTICE', 2);
  });
  exportRun.addEventListener('click', () => {
    const data = trace.inputs.length ? trace : lastTrace;
    if (!data) return;
    const file = new Blob([JSON.stringify(data)], { type: 'application/json' });
    const url = URL.createObjectURL(file);
    const download = document.createElement('a');
    download.href = url;
    download.download = `offcut-bench-${__BUILD_ID__}.json`;
    download.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  });

  function processEvents(events: readonly BoardEvent[]) {
    for (const event of events) {
      audio.play(event);
      switch (event.type) {
        case 'pop':
          show('');
          break;
        case 'catch':
          show('CAUGHT', 0.65);
          break;
        case 'grind':
          show('50–50', 1);
          break;
        case 'land':
          if (event.trick) {
            pendingScore += TRICK_POINTS[event.trick];
            bankAt = current.tick + Math.round(TICK_RATE * 0.24);
            show(event.trick.toUpperCase(), 1.25);
          }
          break;
        case 'bail':
          pendingScore = 0;
          bankAt = 0;
          awaitingRetry = true;
          show(`${BAIL_TEXT[event.reason]} · RESET TO RETRY`);
          break;
      }
    }
  }

  function tick() {
    const keyboardOrPads = input.sample();
    const fingers = direct.sample();
    if (!runStarted && (directStartRequested || keyboardOrPads.push > 0
        || keyboardOrPads.pop > 0 || keyboardOrPads.load > 0)) {
      runStarted = true;
      show('');
    }
    if (!runStarted || finished) return;

    const controls = mode === 'line' ? {
      push: linePush(activeLine, current.speed),
      steer: lineSteer(activeLine, current, fingers.steer || keyboardOrPads.steer),
      load: fingers.load,
      pop: fingers.pop || keyboardOrPads.pop,
      flick: fingers.flick || keyboardOrPads.flick,
      catch: fingers.catch || keyboardOrPads.catch,
    } : keyboardOrPads;
    previous = current;
    const applied = awaitingRetry ? NEUTRAL_INPUT : controls;
    const events = board.step(applied);
    current = board.snapshot();
    if (trace.inputs.length < TRACE_LIMIT) {
      trace.inputs.push(applied);
      trace.events.push(...events);
    } else {
      trace.truncated = true;
    }
    processEvents(events);

    if (bankAt && current.tick >= bankAt && current.phase === 'rolling') {
      score += pendingScore;
      pendingScore = 0;
      bankAt = 0;
      updateHud();
    }
    if (noticeUntil && current.tick >= noticeUntil) show('');
    if (mode === 'challenge' && timeInChallenge() >= CHALLENGE_TICKS) {
      finished = true;
      show(`TIME · ${score} PTS · RESET TO RETRY`);
    }
    if (mode === 'line' && lineComplete(activeLine, current)) {
      finished = true;
      score += pendingScore;
      pendingScore = 0;
      updateHud();
      show(`LINE COMPLETE · ${score} PTS`);
      direct.clear();
    }
  }

  function frame(now: number) {
    const elapsed = Math.max(0, (now - lastFrame) / 1000);
    const delta = Math.min(0.08, elapsed);
    lastFrame = now;
    if (paused) {
      requestAnimationFrame(frame);
      return;
    }
    if (runStarted && !finished) {
      const timing = trace.frameTiming;
      timing.frames++;
      timing.longestMs = Math.max(timing.longestMs, Math.round(elapsed * 1000));
      if (elapsed > 0.025) timing.over25Ms++;
    }
    accumulator += delta;
    while (accumulator >= STEP) {
      tick();
      accumulator -= STEP;
    }

    scene.render(interpolate(previous, current, accumulator / STEP), delta);
    if (mode === 'line' && !finished) {
      const targets = scene.boardTargets();
      recentTargets = recentTargets.filter(target => now - target.at < 180).slice(-7);
      recentTargets.push({ ...targets, at: now });
      const { tail, nose } = targets;
      const held = direct.contact();
      tailTarget.style.left = `${tail.x}px`;
      tailTarget.style.top = `${tail.y}px`;
      tailTarget.dataset.held = String(held.tail);
      noseTarget.style.left = `${nose.x}px`;
      noseTarget.style.top = `${nose.y}px`;
      noseTarget.dataset.held = String(held.nose);
    }
    const seconds = displayTime();
    if (timerView.textContent !== seconds) timerView.textContent = seconds;
    const canExport = Boolean(trace.inputs.length || lastTrace);
    if (exportRun.disabled === canExport) exportRun.disabled = !canExport;
    if (document.body.dataset.boardPhase !== current.phase) document.body.dataset.boardPhase = current.phase;
    requestAnimationFrame(frame);
  }

  window.addEventListener('resize', () => scene.resize());
  document.addEventListener('visibilitychange', () => {
    input.clear();
    direct.clear();
    accumulator = 0;
    lastFrame = performance.now();
  });
  scene.resize();
  reset();
  requestAnimationFrame(frame);
}

startGame();
