import './style.css';
import { createAudio } from './audio.ts';
import { NEUTRAL_INPUT, STEP, TICK_RATE } from './contracts.ts';
import type { BoardEvent, BoardInput, BoardPose, Trick } from './contracts.ts';
import { createInput } from './input.ts';
import { createScene } from './scene.ts';
import { BoardSimulation, SPAWN, TUNE_ID } from './simulation.ts';

declare const __BUILD_ID__: string;

const CHALLENGE_TICKS = 30 * TICK_RATE;
const TRACE_LIMIT = 60 * TICK_RATE;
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

function newTrace(mode: 'practice' | 'challenge') {
  return {
    schema: 1,
    build: __BUILD_ID__,
    tune: TUNE_ID,
    scene: 'offcut-bench',
    tickRate: TICK_RATE,
    mode,
    spawn: SPAWN,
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
  const changeMode = element<HTMLButtonElement>('mode-button');
  const exportRun = element<HTMLButtonElement>('replay-button');
  const travel = element('travel-pad');
  const trick = element('trick-pad');
  element('build-id').textContent = __BUILD_ID__;

  let scene: ReturnType<typeof createScene>;
  try {
    scene = createScene(canvas);
  } catch (error) {
    console.error(error);
    notice.textContent = 'WebGL is unavailable in this browser.';
    for (const button of [restart, sound, changeMode, exportRun]) button.disabled = true;
    return;
  }

  const board = new BoardSimulation();
  const audio = createAudio();
  let mode: 'practice' | 'challenge' = 'practice';
  let previous = board.snapshot();
  let current = previous;
  let score = 0;
  let pendingScore = 0;
  let bankAt = 0;
  let runStarted = false;
  let awaitingRetry = false;
  let finished = false;
  let challengeElapsed = 0;
  let noticeUntil = 0;
  let trace = newTrace(mode);
  let lastTrace: typeof trace | undefined;
  let accumulator = 0;
  let lastFrame = performance.now();

  const input = createInput({
    travel,
    trick,
    onInteract: audio.unlock,
    onReset: retry,
    isAirborne: () => current.phase === 'airborne',
  });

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
  }

  function reset() {
    if (trace.inputs.length) lastTrace = trace;
    trace = newTrace(mode);
    board.reset();
    previous = board.snapshot();
    current = previous;
    accumulator = 0;
    score = 0;
    pendingScore = 0;
    bankAt = 0;
    runStarted = false;
    awaitingRetry = false;
    finished = false;
    challengeElapsed = 0;
    input.clear();
    show('');
    updateHud();
  }

  function restageAfterBail() {
    if (mode === 'practice' || finished) {
      reset();
      return;
    }
    // Each trace has one spawn. A restage starts a new trace while preserving
    // the remaining challenge time and points already banked.
    if (trace.inputs.length) lastTrace = trace;
    trace = newTrace(mode);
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
    return mode === 'practice' ? '∞'
      : String(Math.max(0, Math.ceil((CHALLENGE_TICKS - timeInChallenge()) / TICK_RATE))).padStart(2, '0');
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
    mode = mode === 'practice' ? 'challenge' : 'practice';
    changeMode.textContent = mode === 'practice' ? 'Practice' : '30s Run';
    changeMode.setAttribute('aria-pressed', String(mode === 'challenge'));
    reset();
    show(mode === 'challenge' ? '30 SECONDS · MOVE TO START' : 'FREE PRACTICE', 2);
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
    const controls = input.sample();
    if (!runStarted && (controls.push > 0 || controls.pop > 0 || controls.load > 0)) {
      runStarted = true;
    }
    if (!runStarted || finished) return;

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
  }

  function frame(now: number) {
    const elapsed = Math.max(0, (now - lastFrame) / 1000);
    const delta = Math.min(0.08, elapsed);
    lastFrame = now;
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
    accumulator = 0;
    lastFrame = performance.now();
  });
  scene.resize();
  updateHud();
  requestAnimationFrame(frame);
}

startGame();
