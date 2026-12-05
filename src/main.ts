import './style.css';
import { createAudio } from './audio.ts';
import { TEAK_34 } from './board-catalog.ts';
import { TICK_RATE } from './contracts.ts';
import type { BoardEvent, BoardPose, Stance } from './contracts.ts';
import { createDirectInput } from './direct-input.ts';
import { FixedStepClock } from './fixed-step-clock.ts';
import { createInput } from './input.ts';
import { createScene } from './scene.ts';
import { TUNE_VERSIONS } from './simulation.ts';
import { SkateSession } from './skate-session.ts';

declare const __BUILD_ID__: string;

const SPEED_KEY = 'offcut-bench.practice-speed';
const STANCE_KEY = 'offcut-bench.stance';
const BAIL_TEXT = { edge: 'Off the surface', curb: 'Wheel clip', angle: 'Missed the landing' };

function element<T extends HTMLElement>(id: string): T {
  const node = document.getElementById(id);
  if (!node) throw new Error(`Missing game element: ${id}`);
  return node as T;
}

function preference(key: string) {
  try { return localStorage.getItem(key); }
  catch { return null; }
}

function remember(key: string, value: string) {
  try { localStorage.setItem(key, value); }
  catch { /* Keep the in-session choice if storage is unavailable. */ }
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

function startGame() {
  const canvas = element<HTMLCanvasElement>('game-canvas');
  const notice = element('notice');
  const restart = element<HTMLButtonElement>('restart-button');
  const sound = element<HTMLButtonElement>('sound-button');
  const stanceMenu = element<HTMLSelectElement>('stance-select');
  const switchButton = element<HTMLButtonElement>('switch-button');
  const exportRun = element<HTMLButtonElement>('replay-button');
  const speedButtons = Array.from(document.querySelectorAll<HTMLButtonElement>('[data-speed]'));
  const tailTarget = element('tail-target');
  const noseTarget = element('nose-target');
  const buildId = element('build-id');
  buildId.textContent = __BUILD_ID__;

  let scene: ReturnType<typeof createScene>;
  try {
    scene = createScene(canvas);
  } catch (error) {
    console.error(error);
    notice.textContent = 'WebGL is unavailable in this browser.';
    for (const control of [restart, sound, stanceMenu, switchButton, exportRun, ...speedButtons]) control.disabled = true;
    return;
  }

  const audio = createAudio();
  const requestedTune = new URLSearchParams(location.search).get('tune');
  const tune = TUNE_VERSIONS.find(version => version === requestedTune);
  const session = new SkateSession({ build: __BUILD_ID__, setup: TEAK_34.id }, 'right', { tune });
  document.body.dataset.physicsTune = session.tune;
  buildId.title = `Physics ${session.tune}`;
  buildId.setAttribute('aria-label', `Build ${__BUILD_ID__}, physics ${session.tune}`);
  let stance: Stance = preference(STANCE_KEY) === 'goofy' ? 'goofy' : 'regular';
  let switchActive = false;
  const savedSpeed = preference(SPEED_KEY);
  let speed = Number(speedButtons.find(button => button.dataset.speed === savedSpeed)?.dataset.speed ?? '0.5');
  let startRequested = false;
  let noticeUntil = 0;
  const clock = new FixedStepClock();
  let lastFrame = performance.now();

  const keyboard = createInput({
    onInteract: audio.unlock,
    onReset: reset,
    isAirborne: () => session.current.phase === 'airborne',
  });
  const fingers = createDirectInput({
    surface: canvas,
    targets: scene.boardTargets,
    locate: scene.deckContact,
    onInteract() {
      audio.unlock();
      startRequested = true;
    },
    isAirborne: () => session.current.phase === 'airborne',
    isEnabled: () => !session.awaitingRetry,
  });

  function message(text: string, seconds = 0) {
    notice.textContent = text;
    noticeUntil = seconds > 0 ? session.current.tick + Math.ceil(seconds * TICK_RATE) : 0;
  }

  function reset() {
    session.setStance(stance, switchActive);
    scene.setDirection(session.direction);
    keyboard.clear();
    fingers.clear();
    clock.reset();
    startRequested = false;
    message('Quick-tap a marked tip to pop');
  }

  function speedLabels() {
    for (const button of speedButtons) button.setAttribute('aria-pressed', String(Number(button.dataset.speed) === speed));
  }
  speedLabels();
  for (const button of speedButtons) {
    button.addEventListener('click', () => {
      speed = Number(button.dataset.speed);
      remember(SPEED_KEY, String(speed));
      speedLabels();
    });
  }

  stanceMenu.value = stance;
  stanceMenu.addEventListener('change', () => {
    stance = stanceMenu.value === 'goofy' ? 'goofy' : 'regular';
    remember(STANCE_KEY, stance);
    reset();
  });
  switchButton.addEventListener('click', () => {
    switchActive = !switchActive;
    switchButton.setAttribute('aria-pressed', String(switchActive));
    reset();
  });
  restart.addEventListener('click', reset);
  sound.addEventListener('click', () => {
    const enabled = audio.toggle();
    sound.setAttribute('aria-pressed', String(enabled));
    sound.textContent = enabled ? 'Sound on' : 'Sound off';
  });
  exportRun.addEventListener('click', () => {
    const trace = session.exportableTrace;
    if (!trace) return;
    const url = URL.createObjectURL(new Blob([JSON.stringify(trace)], { type: 'application/json' }));
    const download = document.createElement('a');
    download.href = url;
    download.download = `offcut-${trace.tune}-${trace.build}.json`;
    download.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  });

  function processEvent(event: BoardEvent) {
    audio.play(event);
    if (event.type === 'pop') message('');
    if (event.type === 'catch') message('Caught', 0.55);
    if (event.type === 'land') message(event.trick ?? 'Landed', 1.25);
    if (event.type === 'bail') message(`${BAIL_TEXT[event.reason]} · Reset or touch the board`);
  }

  function tick() {
    const { events } = session.step(keyboard.sample(), fingers.sample(), startRequested);
    startRequested = false;
    for (const event of events) processEvent(event);
    if (noticeUntil && session.current.tick >= noticeUntil) message('');
  }

  function frame(now: number) {
    const elapsed = Math.max(0, (now - lastFrame) / 1000);
    lastFrame = now;
    session.recordFrame(elapsed, speed);
    const interpolation = clock.advance(elapsed, speed, tick);
    scene.render(interpolate(session.previous, session.current, interpolation));
    const targets = scene.boardTargets();
    const held = fingers.contact();
    tailTarget.dataset.loaded = String(held.tailLoaded);
    for (const [element, point, active] of [
      [tailTarget, targets.tail, held.tail], [noseTarget, targets.nose, held.nose],
    ] as const) {
      element.style.left = `${point.x}px`;
      element.style.top = `${point.y}px`;
      element.dataset.held = String(active);
    }
    const { phase } = session.current;
    if (document.body.dataset.boardPhase !== phase) document.body.dataset.boardPhase = phase;
    const canExport = Boolean(session.exportableTrace);
    if (exportRun.disabled === canExport) exportRun.disabled = !canExport;
    requestAnimationFrame(frame);
  }

  canvas.addEventListener('pointerdown', (event) => {
    if (session.awaitingRetry && scene.deckContact(event.clientX, event.clientY)) reset();
  });
  window.addEventListener('resize', scene.resize);
  document.addEventListener('visibilitychange', () => {
    keyboard.clear();
    fingers.clear();
    clock.reset();
    lastFrame = performance.now();
  });
  void scene.setBoardModel(TEAK_34.modelUrl, TEAK_34.wheelRadius).catch(error => {
    console.warn('The detailed board could not be loaded.', error);
  });
  scene.resize();
  reset();
  requestAnimationFrame(frame);
}

startGame();
