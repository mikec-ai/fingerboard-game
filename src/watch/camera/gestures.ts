// Coordinates are CSS pixels. A contact sequence owns one tap candidate.
// Once a second finger joins, no part of that sequence can become a tap.
export type Pixel = { x: number; y: number };
export type Pinch = Pixel & { span: number };
interface Handlers {
  tap: (pixel: Pixel) => void;
  orbit: (dx: number, dy: number) => void;
  startPinch: (touch: Pinch) => void;
  pinch: (touch: Pinch) => void;
}
const gap = (a: Pixel, b: Pixel) => Math.hypot(a.x - b.x, a.y - b.y);

export class Contacts {
  private points = new Map<number, Pixel>();
  private origin: Pixel = { x: 0, y: 0 };
  private drag = false;
  private single = false;
  private start = 0;
  private callbacks: Handlers;
  constructor(callbacks: Handlers) {
    this.callbacks = callbacks;
  }
  private pair(): Pinch {
    const [a, b] = this.points.values();
    return { x: (a.x + b.x) / 2, y: (a.y + b.y) / 2, span: Math.max(12, gap(a, b)) };
  }
  down(id: number, p: Pixel, t: number) {
    this.points.set(id, p);
    this.start = t;
    this.single = this.points.size === 1;
    this.rebase();
  }
  rebase() {
    this.drag = false;
    if (this.points.size === 1) this.origin = this.points.values().next().value!;
    if (this.points.size === 2) this.callbacks.startPinch(this.pair());
  }
  move(id: number, p: Pixel) {
    const last = this.points.get(id);
    if (!last) return;
    this.points.set(id, p);
    if (this.points.size === 2) this.callbacks.pinch(this.pair());
    else if (this.points.size === 1) {
      if (!this.drag && gap(this.origin, p) < 7) return;
      this.single = false;
      this.drag = true;
      this.callbacks.orbit(p.x - last.x, p.y - last.y);
    }
  }
  up(id: number, p: Pixel, t: number, cancelled = false) {
    // Some short swipes arrive entirely on the up event. Only consume
    // displacement for a lone contact, never a cancelled touch or pinch.
    if (!cancelled && this.points.size === 1 && this.points.has(id)) {
      const last = this.points.get(id)!;
      if (gap(last, p)) this.move(id, p);
    }
    if (!this.points.delete(id)) return;
    const tap = !cancelled && this.single && !this.drag && t - this.start < 480 && gap(p, this.origin) < 7;
    this.single = false;
    this.rebase();
    if (tap) this.callbacks.tap(p);
  }
  clear() {
    this.points.clear();
    this.drag = this.single = false;
  }
}

export function bindContacts(canvas: HTMLElement, handlers: Handlers, signal: AbortSignal) {
  const touch = new Contacts(handlers);
  const xy = (e: PointerEvent) => ({ x: e.clientX, y: e.clientY });
  canvas.addEventListener(
    'pointerdown',
    (e) => {
      if (e.button !== 0) return;
      canvas.setPointerCapture(e.pointerId);
      touch.down(e.pointerId, xy(e), e.timeStamp);
    },
    { signal },
  );
  canvas.addEventListener('pointermove', (e) => touch.move(e.pointerId, xy(e)), { signal });
  const cancel = (e: PointerEvent) => touch.up(e.pointerId, xy(e), e.timeStamp, true);
  canvas.addEventListener('pointerup', (e) => touch.up(e.pointerId, xy(e), e.timeStamp), { signal });
  canvas.addEventListener('pointercancel', cancel, { signal });
  canvas.addEventListener('lostpointercapture', cancel, { signal });
  window.addEventListener('blur', () => touch.clear(), { signal });
  document.addEventListener('visibilitychange', () => touch.clear(), { signal });
  canvas.addEventListener('contextmenu', (e) => e.preventDefault(), { signal });
  return touch;
}
