import './heart.css';
import * as T from 'three';
import { type Pixel, bindContacts } from '../camera/gestures.ts';
import { copyPose, grip, pixelRay, type Pose } from '../camera/orbit.ts';
import { click, el, entry } from '../ui.ts';
import type { Stage } from '../scene.ts';
import type { MovementPlan } from '../world/movement.ts';
import { ease, Performance, score } from './score.ts';
import { setCamera, shot, stone, workshop } from './camera.ts';

const clamp = T.MathUtils.clamp;
type Workshop = Awaited<ReturnType<Stage['openHeart']>>;

export function player(
  stage: Stage,
  plan: MovementPlan,
  release: () => void,
  sound: () => void,
  signal: AbortSignal,
) {
  const { camera } = stage;
  const glass = el('glass');
  const panel = el('heart');
  const title = el('heartTitle');
  const reserve = el('heartReserve');
  const operate = el('operate');
  const play = el('playHeart');
  const ruby = el('toRuby');
  const shade = el('glint');
  const bar = el('duration');
  const echo = el('toTown');
  let performance: Performance | undefined;
  let room: Workshop;
  let manual: Pose | undefined, view: Pose;
  let still = false;
  let aspect = camera.aspect;
  let previousFocus: HTMLElement | null = null;
  let anchor: ReturnType<typeof grip> | undefined;
  function close() {
    performance = undefined;
    manual = undefined;
    contacts.clear();
    panel.hidden = true;
    delete document.body.dataset.heart;
    if (!signal.aborted) previousFocus?.focus({ preventScroll: true });
    if (location.hash === '#heart' || location.hash === '#ruby') {
      const url = new URL(location.href);
      url.hash = '';
      url.searchParams.delete('at');
      history.replaceState(history.state, '', url);
    }
  }
  signal.addEventListener('abort', () => {
    panel.hidden = true;
    delete document.body.dataset.heart;
  });
  function start(at = 0, work = false, frozen = false) {
    contacts.clear();
    manual = undefined;
    still = frozen;
    performance = new Performance(at, work);
    panel.hidden = false;
    document.body.dataset.heart = 'enter';
    glass.focus({ preventScroll: true });
    render(0);
  }
  async function open(work = false, at?: number) {
    previousFocus = document.activeElement as HTMLElement;
    el('enterHeart').setAttribute('aria-busy', 'true');
    try {
      room = await stage.openHeart();
    } finally {
      el('enterHeart').removeAttribute('aria-busy');
    }
    if (signal.aborted) return;
    const reduced = at === undefined && matchMedia('(prefers-reduced-motion: reduce)').matches;
    start(at ?? 0, work || reduced, at !== undefined);
  }
  function takeControl() {
    if (!performance?.chamber) return;
    performance.work();
    still = false;
    return (manual ??= copyPose(view));
  }
  function strike() {
    if (!takeControl()) return;
    performance?.touch();
    render(0);
  }
  function tap(pixel: Pixel) {
    if (!performance?.chamber) return;
    const aim = stone.clone().project(camera);
    const x = ((1 + aim.x) * innerWidth) / 2,
      y = ((1 - aim.y) * innerHeight) / 2;
    const radius = (0.42 * innerHeight) / (0.574 * camera.position.distanceTo(stone));
    if (Math.hypot(x - pixel.x, y - pixel.y) <= Math.max(30, radius)) strike();
  }
  function rotate(dx: number, dy: number) {
    const p = takeControl();
    if (!p) return;
    p.tilt = clamp(p.tilt + dy * 0.004, 0.055, 0.62);
    p.yaw = clamp(p.yaw - dx * 0.005, -0.53, 0.77);
  }
  function confine(p: Pose) {
    p.center.clamp(new T.Vector3(-0.78, 0.43, -0.18), new T.Vector3(0.58, 1.47, 0.18));
    p.distance = clamp(p.distance, 1.6, workshop(camera.aspect).distance * 1.23);
  }
  function zoom(scale: number) {
    const p = takeControl();
    if (!p) return;
    p.distance *= scale;
    confine(p);
  }
  const contacts = bindContacts(
    glass,
    {
      tap,
      orbit: rotate,
      startPinch(at) {
        const p = takeControl();
        if (!p) return;
        const ray = pixelRay(new T.Raycaster(), at, camera);
        const pivot = ray.at(
          p.distance / Math.max(0.1, ray.direction.dot(camera.getWorldDirection(new T.Vector3()))),
          new T.Vector3(),
        );
        anchor = grip(p, at, pivot, camera, innerHeight);
      },
      pinch(at) {
        if (!manual || !anchor) return;
        anchor(manual, at, 1.6, workshop(camera.aspect).distance * 1.23);
        confine(manual);
      },
    },
    signal,
  );
  glass.addEventListener(
    'wheel',
    (e) => {
      e.preventDefault();
      zoom(Math.exp(clamp(e.deltaY, -200, 200) * 0.002));
    },
    { passive: false, signal },
  );
  window.addEventListener(
    'resize',
    () => {
      if (manual) {
        const before = workshop(aspect),
          after = workshop(camera.aspect);
        manual.distance *= after.distance / before.distance;
        manual.center.add(after.center.sub(before.center));
        confine(manual);
        setCamera(camera, manual, true);
      }
      aspect = camera.aspect;
      contacts.rebase();
    },
    { signal },
  );
  function toggle() {
    if (performance?.finished) start();
    else if (performance?.playing) still = !still;
  }
  click('leaveHeart', close);
  click('toRuby', () => start(0, true));
  click('operate', strike);
  click('playHeart', toggle);
  click('replayHeart', () => start());
  click('toTown', () => {
    if (performance?.canFollow) start(score.town);
  });
  click('hearHeart', sound);

  function key(command: string) {
    if (command === 'Escape') close();
    else if (command === ' ') toggle();
    else if (command === 'ArrowLeft') rotate(-24, 0);
    else if (command === 'ArrowRight') rotate(24, 0);
    else if (command === 'ArrowUp') rotate(0, 22);
    else if (command === 'ArrowDown') rotate(0, -22);
    else if (command === '+' || command === '=') zoom(0.78);
    else if (command === '-') zoom(1.28);
    else if (command === 'r') start();
  }

  const label = (node: HTMLElement, text: string) => {
    if (node.textContent !== text) node.textContent = text;
  };
  function render(dt: number) {
    if (!performance) return;
    if (performance.advance(still ? 0 : dt)) release();
    const { time: t, chamber, playing, state, finished } = performance;
    const chapter = chamber ? 'ruby' : t < score.dive ? 'bench' : 'town';
    if (document.body.dataset.heart !== chapter) document.body.dataset.heart = chapter;
    view = manual ?? (playing ? shot(plan, camera.aspect, t) : workshop(camera.aspect));
    setCamera(camera, view, chamber);
    if (chamber) room.update(state);
    const cut = Math.min(Math.abs(t - score.dive), Math.abs(t - score.town));
    shade.style.opacity = String(playing ? 1 - ease(cut, 0, 0.23) : 0);
    bar.style.transform = 'scaleX(' + t / score.end + ')';
    bar.hidden = !playing;
    label(title, chamber ? 'The ruby keeper' : chapter === 'town' ? 'Hourvale' : 'The heart of the watch');
    label(
      reserve,
      chapter === 'town' || performance.canFollow
        ? Math.round(stage.crew.power.reserve) + '% power reserve'
        : '',
    );
    label(play, finished ? 'Replay' : still ? 'Play' : 'Pause');
    label(operate, state.busy ? 'Setting…' : performance.canFollow ? 'Set again' : 'Tap the ruby');
    play.hidden = !playing;
    operate.hidden = !chamber;
    // Keep the release button still under the player's thumb when
    // the option to follow the light becomes available.
    echo.hidden = playing;
    echo.style.visibility = performance.canFollow ? 'visible' : 'hidden';
    ruby.hidden = chamber;
    el('replayHeart').hidden = playing;
    operate.setAttribute('aria-disabled', String(state.busy));
    return { interior: chamber ? room.scene : undefined, time: playing ? t : undefined };
  }
  const control = entry('The heart of the watch', 'Enter the ruby chamber', () => el('enterHeart').click());
  return {
    open,
    key,
    render,
    control,
    get frozen() {
      return still;
    },
    get active() {
      return !!performance;
    },
  };
}
