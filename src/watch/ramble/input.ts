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
  let forward = 0,
    right = 0,
    radius = 0,
    gain = 0,
    single = false;

  function center() {
    stick = undefined;
    forward = right = 0;
    dial.style.transform = knob.style.transform = '';
    dial.removeAttribute('data-held');
  }

  function clear() {
    keys.clear();
    center();
    gaze = undefined;
    single = false;
    for (const id of contacts.keys()) {
      if (pane.hasPointerCapture(id)) pane.releasePointerCapture(id);
    }
    contacts.clear();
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
    const nearDial = Math.hypot(dx, dy) < width * 0.85;
    if (Math.hypot(dx, dy) <= width / 2) single = false;
    const inZone = x < view.innerWidth / 3 && y > view.innerHeight / 2;
    if (nearDial || (!mouse && inZone)) {
      if (stick) return;
      stick = finger;
      radius = width * 0.44;
      dial.style.transform = `translate(${dx}px, ${dy}px)`;
      dial.setAttribute('data-held', '');
    } else if (!gaze) {
      gaze = finger;
      const span = Math.max(320, Math.min(520, view.innerWidth, view.innerHeight));
      gain = 2.25 / span;
    }
  }

  function move(e: PointerEvent) {
    const finger = contacts.get(e.pointerId);
    if (!finger) return;
    if (!live()) return clear();
    if (e.pointerType === 'mouse' && !(e.buttons & 1)) return release(e);
    const dx = e.clientX - finger.x,
      dy = e.clientY - finger.y;
    const distance = Math.hypot(dx, dy);
    if (!finger.dragging && distance <= finger.slop) return;
    if (finger === stick) {
      // Remove drift near neutral. Ease into a walk and cap diagonal speed.
      const travel = Math.min(1, Math.max(0, (distance - finger.slop) / (radius - finger.slop)));
      const scale = (travel * (0.5 + 0.5 * travel)) / (distance || 1);
      right = dx * scale;
      forward = -dy * scale;
      knob.style.transform = `translate(${right * radius}px, ${-forward * radius}px)`;
    } else if (finger === gaze) {
      // Subtract the tap tolerance once, even on a long first frame.
      const turn = gain * (finger.dragging ? 1 : 1 - finger.slop / distance);
      finger.x = e.clientX;
      finger.y = e.clientY;
      look(dx * turn, -dy * turn * 0.84);
    }
    finger.dragging = true;
  }

  function release(e: PointerEvent) {
    const finger = contacts.get(e.pointerId);
    if (!finger) return;
    contacts.delete(e.pointerId);
    if (finger === stick) center();
    if (finger === gaze) gaze = undefined;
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
  function axes() {
    if (!live()) return { forward: 0, right: 0 };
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
  for (const event of ['blur', 'resize', 'pagehide']) view.addEventListener(event, clear, { signal });
  view.visualViewport?.addEventListener('resize', clear, { signal });
  doc.addEventListener('visibilitychange', clear, { signal });
  signal.addEventListener(
    'abort',
    () => {
      clear();
      dial.remove();
    },
    { once: true },
  );
  return { axes, clear };
}
