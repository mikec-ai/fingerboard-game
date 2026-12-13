import type { PerspectiveCamera } from 'three';

type Contact = {
  x: number;
  y: number;
  began: number;
  slop: number;
  dragging: boolean;
};

const walkKeys = new Set(['KeyW', 'KeyS', 'KeyA', 'KeyD', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight']);

// A pointer owns one action until release. Crossing the screen, lifting
// the other thumb or adding another contact never reassigns that action.
export function controls(
  pane: HTMLElement,
  signal: AbortSignal,
  look: (yawDelta: number, pitchDelta: number) => void,
  tap: (x: number, y: number) => void,
  begin?: (onStick: boolean) => boolean,
) {
  const doc = pane.ownerDocument;
  const view = doc.defaultView!;
  const panel = pane.closest<HTMLElement>('#ramble');
  const live = () =>
    !signal.aborted &&
    !doc.hidden &&
    !pane.hidden &&
    (!panel || (!panel.hidden && (panel.dataset.mode === 'roam' || panel.dataset.mode === 'room')));
  const dial = doc.createElement('div');
  const knob = doc.createElement('div');
  dial.className = 'walkStick';
  dial.setAttribute('aria-hidden', 'true');
  dial.append(knob);
  if (!signal.aborted) pane.append(dial);

  const keys = new Set<string>();
  const contacts = new Map<number, Contact>();
  let stick: Contact | undefined, gaze: Contact | undefined;
  // A pair over the scenery borrows the watchmaker's loupe. Its optical
  // centre stays over the original subject, independent of finger order.
  let loupe: { a: Contact; b: Contact; span: number; x: number; y: number } | undefined;
  let scale = 1;
  let ox = 0;
  let oy = 0;
  let forward = 0,
    right = 0,
    radius = 0,
    gain = 0,
    single = false;
  let sampled = false;
  let impulse: { forward: number; right: number; seconds: number } | undefined;

  function center() {
    stick = undefined;
    forward = right = 0;
    knob.style.transform = '';
    dial.removeAttribute('data-held');
  }

  function clear() {
    keys.clear();
    loupe = undefined;
    scale = 1;
    ox = oy = 0;
    impulse = undefined;
    center();
    gaze = undefined;
    single = false;
    for (const id of contacts.keys()) {
      if (pane.hasPointerCapture(id)) pane.releasePointerCapture(id);
    }
    contacts.clear();
  }

  function steer(dx: number, dy: number) {
    // The ring is a fixed target. Pressing an arrow starts motion without
    // a drag, while the middle of the knob is a safe place to rest a thumb.
    const length = Math.hypot(dx, dy);
    const travel = Math.min(1, Math.max(0, (length / radius - 0.22) / 0.62));
    const speed = travel * (0.58 + 0.42 * travel);
    // Ease out sideways noise near the axes so a slightly off-centre
    // forward press holds a straight course along a narrow walkway.
    const trim = (v: number) => Math.sign(v) * Math.max(0, Math.abs(v) - length * 0.13);
    const x = trim(dx),
      y = trim(-dy);
    const amplitude = speed / (Math.hypot(x, y) || 1);
    right = x * amplitude || 0;
    forward = y * amplitude || 0;
    const throwRadius = radius * 0.61;
    knob.style.transform = `translate(${right * throwRadius}px, ${-forward * throwRadius}px)`;
  }

  function down(e: PointerEvent) {
    if (!live() || e.button !== 0 || contacts.has(e.pointerId)) return;
    pane.setPointerCapture(e.pointerId);
    const x = e.clientX,
      y = e.clientY;
    const mouse = e.pointerType === 'mouse';
    const finger = { x, y, began: e.timeStamp, slop: mouse ? 3 : 7, dragging: false };
    single = contacts.size === 0;
    contacts.set(e.pointerId, finger);
    const { left, top, width } = dial.getBoundingClientRect();
    const dx = x - left - width / 2,
      dy = y - top - width / 2;
    const onStick = Math.hypot(dx, dy) <= width / 2;
    // Consume a stop on contact. If the journey would have ended during
    // this touch, the release must not also trigger a second destination.
    if (begin?.(onStick)) single = false;
    if (onStick) {
      single = false;
      if (stick) return;
      stick = finger;
      impulse = undefined;
      sampled = false;
      radius = width / 2;
      stick.x = left + radius;
      stick.y = top + radius;
      dial.setAttribute('data-held', '');
      steer(dx, dy);
    } else if (!gaze) {
      gaze = finger;
      const span = Math.max(320, Math.min(520, view.innerWidth, view.innerHeight));
      gain = 1.85 / span;
    } else if (!stick && contacts.size === 2) {
      const a = gaze;
      const span = Math.max(36, Math.hypot(a.x - x, a.y - y));
      loupe = { a, b: finger, span, x: (a.x + x) / 2, y: (a.y + y) / 2 };
      single = false;
    }
  }

  function move(e: PointerEvent) {
    const finger = contacts.get(e.pointerId);
    if (!finger) return;
    if (!live()) return clear();
    if (e.type === 'pointermove' && e.pointerType === 'mouse' && !(e.buttons & 1)) return release(e);
    const dx = e.clientX - finger.x,
      dy = e.clientY - finger.y;
    if (loupe && (finger === loupe.a || finger === loupe.b)) {
      finger.x = e.clientX;
      finger.y = e.clientY;
      finger.dragging = true;
      return;
    }
    if (finger === stick) {
      steer(dx, dy);
    } else if (finger === gaze) {
      const distance = Math.hypot(dx, dy);
      if (!distance || (!finger.dragging && distance <= finger.slop)) return;
      // Subtract the tap tolerance once, even on a long first frame.
      const turn = gain * (finger.dragging ? 1 : 1 - finger.slop / distance);
      finger.x = e.clientX;
      finger.y = e.clientY;
      look(dx * turn, -dy * turn * 0.75);
    }
    finger.dragging = true;
  }

  function release(e: PointerEvent) {
    const finger = contacts.get(e.pointerId);
    if (!finger) return;
    // Quick swipes can deliver their last displacement only on release.
    if (finger === gaze && e.type === 'pointerup' && (single || finger.dragging) && live()) move(e);
    contacts.delete(e.pointerId);
    if (finger === stick) {
      // Both edges of a tap can arrive between two rendered frames. Account
      // for that press once. Never coast after a hold, blur or cancellation.
      if (!sampled && e.type === 'pointerup' && live() && (forward || right)) {
        const seconds = Math.min(0.09, Math.max(0.04, (e.timeStamp - finger.began) / 1000));
        impulse = { forward, right, seconds };
      }
      center();
    }
    if (finger === gaze) gaze = undefined;
    if (loupe && (finger === loupe.a || finger === loupe.b)) {
      // A staggered lift must not turn the camera on the last pointerup.
      // Re-arm the remaining finger only on fresh movement.
      const survivor = finger === loupe.a ? loupe.b : loupe.a;
      gaze = e.type === 'pointerup' ? survivor : undefined;
      survivor.dragging = false;
      loupe = undefined;
    }
    if (
      e.type === 'pointerup' &&
      single &&
      !finger.dragging &&
      e.timeStamp - finger.began < 480 &&
      Math.hypot(e.clientX - finger.x, e.clientY - finger.y) <= finger.slop &&
      live()
    ) {
      tap(e.clientX, e.clientY);
    }
  }

  const held = (key: string, arrow: string) => Number(keys.has(key) || keys.has(arrow));
  function axes(dt?: number) {
    if (!live()) return { forward: 0, right: 0 };
    if (stick) sampled = true;
    if (dt && impulse) {
      const press = impulse;
      impulse = undefined;
      if (!keys.size) {
        const fraction = Math.min(1, press.seconds / dt);
        return { forward: press.forward * fraction, right: press.right * fraction };
      }
    }
    const f = forward + held('KeyW', 'ArrowUp') - held('KeyS', 'ArrowDown');
    const r = right + held('KeyD', 'ArrowRight') - held('KeyA', 'ArrowLeft');
    const length = Math.max(1, Math.hypot(f, r));
    return { forward: f / length, right: r / length };
  }

  pane.addEventListener('pointerdown', down, { signal });
  pane.addEventListener('pointermove', move, { signal });
  pane.addEventListener('pointerup', release, { signal });
  pane.addEventListener('pointercancel', release, { signal });
  pane.addEventListener('lostpointercapture', release, { signal });
  pane.addEventListener('contextmenu', (e) => e.preventDefault(), { signal });
  view.addEventListener(
    'keydown',
    (e) => {
      if (!live() || !walkKeys.has(e.code) || e.defaultPrevented || e.altKey || e.metaKey || e.ctrlKey)
        return;
      const focus = doc.activeElement;
      if (focus?.matches('input, textarea, select, [contenteditable]')) return;
      e.preventDefault();
      if (!e.repeat) keys.add(e.code);
    },
    { signal },
  );
  view.addEventListener('keyup', (e) => keys.delete(e.code), { signal });
  for (const event of ['blur', 'pagehide']) view.addEventListener(event, clear, { signal });
  // The phone browser's toolbar changes the viewport height mid-gesture.
  // Preserve both contact origins until release. A rotation invalidates them.
  let width = view.innerWidth;
  view.addEventListener(
    'resize',
    () => {
      if (width !== view.innerWidth) clear();
      width = view.innerWidth;
    },
    { signal },
  );
  view.screen?.orientation?.addEventListener('change', clear, { signal });
  doc.addEventListener('visibilitychange', clear, { signal });
  signal.addEventListener(
    'abort',
    () => {
      clear();
      dial.remove();
    },
    { once: true },
  );
  // Called after the walker's usual projection, so releasing the glass
  // cannot change the walking direction, position or the next tap target.
  function magnify(camera: PerspectiveCamera, dt: number, reduced: boolean) {
    if (loupe) {
      const { a, b, x, y, span } = loupe;
      scale = Math.min(3, Math.max(1, Math.hypot(a.x - b.x, a.y - b.y) / span));
      ox = x - (a.x + b.x) / (2 * scale);
      oy = y - (a.y + b.y) / (2 * scale);
    } else {
      const decay = reduced ? 0 : Math.exp(-dt * 19);
      scale = 1 + (scale - 1) * decay;
      ox *= decay;
      oy *= decay;
    }
    if (scale < 1.002) return;
    const w = view.innerWidth,
      h = view.innerHeight;
    const limit = (n: number, size: number) => Math.max(0, Math.min(n, size - size / scale));
    camera.setViewOffset(w, h, limit(ox, w), limit(oy, h), w / scale, h / scale);
  }
  return { axes, clear, magnify };
}
