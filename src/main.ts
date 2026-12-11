import './style.css';
import { createAudio } from './audio.ts';
import { TEAK_34 } from './board-catalog.ts';
import { AXLE_OFFSET } from './flatground-contact.ts';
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
const GUIDE_KEY = 'offcut-bench.guide';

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
  const guide = element<HTMLButtonElement>('guide-button');
  const power = element('power');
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
    for (const control of [restart, guide, sound, stanceMenu, switchButton, exportRun, ...speedButtons]) control.disabled = true;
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
  let guideEnabled = preference(GUIDE_KEY) !== 'off';
  let result = '';
  let noticeUntil = 0;
  let retryAt = 0;
  let pendingSnap = 0;
  let landed = false;
  let pulled = false;
  let flipped = false;
  let caught = false;
  const clock = new FixedStepClock();
  let lastFrame = performance.now();

  const keyboard = createInput({
    onInteract: audio.unlock,
    onReset: reset,
    isAirborne: () => session.current.phase === 'airborne',
  });
  const fingers = createDirectInput({
    surface: canvas,
    onHint: text => { if (guideEnabled) message(text, 1.7); },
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
    result = text;
    noticeUntil = performance.now() + seconds * 1000;
  }

  function reset() {
    session.setStance(stance, switchActive);
    scene.setDirection(session.direction);
    keyboard.clear();
    fingers.clear();
    clock.reset();
    startRequested = false;
    retryAt = 0;
    pendingSnap = 0;
    flipped = false;
    caught = false;
    message('');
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
  function showGuide() {
    document.body.dataset.guide = String(guideEnabled);
    guide.setAttribute('aria-pressed', String(guideEnabled));
  }
  showGuide();
  guide.addEventListener('click', () => {
    guideEnabled = !guideEnabled;
    remember(GUIDE_KEY, guideEnabled ? 'on' : 'off');
    showGuide();
    message('');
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
    if (event.type === 'pop') {
      pendingSnap = 0;
      flipped = false;
      caught = false;
      message('');
    }
    if (event.type === 'flick') flipped = true;
    if (event.type === 'catch') {
      caught = true;
      message('Caught', 0.5);
    }
    if (event.type === 'land') {
      landed = true;
      message(event.trick ?? 'Landed', 1.35);
    }
    if (event.type === 'bail') {
      retryAt = performance.now() + 900;
      message(flipped && !caught && guideEnabled ? 'Tap the grip as it comes around' : 'Missed the landing', 1.5);
    }
  }

  function tick() {
    const touch = fingers.sample();
    if (touch.pop && session.current.phase === 'rolling') {
      if (touch.pop > 0.67) pulled = true;
      pendingSnap = session.current.tick + 22;
      message('');
    }
    const { events } = session.step(keyboard.sample(), touch, startRequested);
    startRequested = false;
    for (const event of events) processEvent(event);
    if (pendingSnap && session.current.tick >= pendingSnap) {
      pendingSnap = 0;
      if (guideEnabled) message('Try closer to the tip for more leverage', 1.6);
    }
  }

  function updateGuide(now: number, held: ReturnType<typeof fingers.contact>) {
    const rolling = session.current.phase === 'rolling';
    const pulling = guideEnabled && rolling && held.tail;
    power.hidden = !pulling;
    if (pulling) power.style.setProperty('--load', String(held.load));
    let text = now < noticeUntil ? result : '';
    if (guideEnabled && !retryAt && !pendingSnap) {
      if (rolling && held.x !== undefined) {
        if (Math.abs(held.x) <= AXLE_OFFSET) text = 'Start closer to the tip';
        else if (held.tailLoaded) text = 'Lift to pop';
        else if (held.tail) text = held.tapReady ? 'Lift to pop' : 'Pull away from the center';
        else text = held.tapReady ? 'Lift for a nollie' : 'Tap the tail with your other finger';
      } else if (!text && rolling) {
        if (!landed) text = 'Tap the tail and lift to pop';
        else if (!pulled) text = 'Pull the tail outward, then lift for more pop';
        else if (!flipped) text = 'Flick the nose sideways as you pop';
      } else if (!rolling && flipped && !caught) {
        text = 'Tap the grip to catch';
      }
    }
    if (notice.textContent !== text) notice.textContent = text;
  }

  function frame(now: number) {
    const elapsed = Math.max(0, (now - lastFrame) / 1000);
    lastFrame = now;
    if (retryAt && now >= retryAt) {
      const feedback = result;
      reset();
      message(feedback, 0.65);
    }
    session.recordFrame(elapsed, speed);
    const interpolation = clock.advance(elapsed, speed, tick);
    scene.render(interpolate(session.previous, session.current, interpolation));
    const targets = scene.boardTargets();
    const held = fingers.contact();
    const direction = targets.tail.x < targets.nose.x ? 'right' : 'left';
    if (document.body.dataset.direction !== direction) document.body.dataset.direction = direction;
    const angled = Math.abs(targets.tail.y - targets.nose.y) > 45;
    document.body.classList.toggle('angled', angled);
    updateGuide(now, held);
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
