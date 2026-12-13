import { PerspectiveCamera } from 'three';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { controls } from '../src/watch/ramble/input.ts';

const still = { forward: 0, right: 0 };
const close = (a: number, b: number) => assert.ok(Math.abs(a - b) < 1e-6, `${a} ≠ ${b}`);

// Run the public controls against EventTargets so Node exercises the same
// signal lifetimes, cancellation and key listeners as the browser.
function pad(consumed = false) {
  const view = Object.assign(new EventTarget(), { innerWidth: 840, innerHeight: 390 });
  const doc = Object.assign(new EventTarget(), {
    defaultView: view,
    hidden: false,
    activeElement: null as { matches(): boolean } | null,
    createElement: () => ({
      style: {},
      setAttribute() {},
      removeAttribute() {},
      append() {},
      remove() {
        attached = false;
      },
      getBoundingClientRect: () => ({ left: 20, top: 280, width: 90 }),
    }),
  });
  const panel = { hidden: false, dataset: { mode: 'roam' } };
  const captured = new Set<number>();
  let attached = false;
  const pane = Object.assign(new EventTarget(), {
    ownerDocument: doc,
    hidden: false,
    closest: () => panel,
    append() {
      attached = true;
    },
    setPointerCapture: (id: number) => captured.add(id),
    hasPointerCapture: (id: number) => captured.has(id),
    releasePointerCapture: (id: number) => captured.delete(id),
  });
  const turns: number[][] = [],
    taps: number[][] = [];
  const controller = new AbortController();
  let presses = 0;
  const input = controls(
    pane as unknown as HTMLElement,
    controller.signal,
    (x, y) => turns.push([x, y]),
    (x, y) => taps.push([x, y]),
    (onStick) => {
      if (onStick) presses++;
      return consumed;
    },
  );
  function pointer(
    action: string,
    pointerId: number,
    clientX: number,
    clientY: number,
    time = 0,
    pointerType = 'touch',
  ) {
    const event = Object.assign(new Event(action), {
      pointerId,
      clientX,
      clientY,
      pointerType,
      button: 0,
      buttons: 1,
    });
    Object.defineProperty(event, 'timeStamp', { value: time });
    pane.dispatchEvent(event);
    if (/up|cancel|lost/.test(action)) captured.delete(pointerId);
  }
  function key(code: string, action = 'keydown', flags = {}) {
    const event = Object.assign(new Event(action, { cancelable: true }), { code }, flags);
    view.dispatchEvent(event);
    return event.defaultPrevented;
  }
  return {
    ...input,
    pointer,
    key,
    captured,
    view,
    doc,
    panel,
    pane,
    controller,
    turns,
    taps,
    attached: () => attached,
    presses: () => presses,
  };
}

test('Both thumbs keep their roles across the midline in either start order', () => {
  for (const walkFirst of [true, false]) {
    const { pointer, axes, taps, turns } = pad();
    const walk = () => pointer('pointerdown', 1, 65, 325);
    const look = () => pointer('pointerdown', 2, 600, 180);
    if (walkFirst) {
      walk();
      look();
    } else {
      look();
      walk();
    }
    pointer('pointermove', 1, 265, 125);
    close(axes().forward, Math.SQRT1_2);
    close(axes().right, Math.SQRT1_2);
    pointer('pointermove', 1, 465, 325);
    assert.deepEqual(axes(), { forward: 0, right: 1 });
    pointer('pointermove', 2, 150, 300);
    assert.ok(turns[0][0] < 0 && turns[0][1] < 0);
    pointer('pointerdown', 3, 730, 280);
    pointer('pointercancel', 2, 0, 0);
    pointer('pointermove', 3, 760, 250);
    assert.equal(turns.length, 1);
    pointer('pointermove', 1, 65, 80);
    assert.deepEqual(axes(), { forward: 1, right: 0 });
    pointer('pointerup', 1, 65, 80);
    pointer('pointerup', 3, 760, 250);
    assert.deepEqual(axes(), still);
    assert.deepEqual(taps, []);
  }
});

test('Neutral travel, soft walking and release never leave drift or trigger a tap', () => {
  const { pointer, axes, taps } = pad();
  pointer('pointerdown', 1, 65, 325);
  pointer('pointermove', 1, 69, 323);
  assert.deepEqual(axes(), still);
  pointer('pointermove', 1, 65, 305);
  assert.ok(axes().forward > 0 && axes().forward < 0.5);
  pointer('pointermove', 1, 65, 325);
  assert.deepEqual(axes(), still);
  pointer('pointerup', 1, 65, 325);
  assert.deepEqual(taps, []);
});

test('Pressing a direction walks immediately. A neutral press takes over without drifting', () => {
  const { pointer, axes, presses, taps } = pad();
  pointer('pointerdown', 1, 71, 331);
  assert.equal(presses(), 1);
  assert.deepEqual(axes(), still);
  pointer('pointermove', 1, 69, 285);
  assert.deepEqual(axes(), { forward: 1, right: 0 });
  pointer('pointermove', 1, 65, 325);
  assert.deepEqual(axes(), still);
  pointer('pointerup', 1, 65, 325);
  for (const [x, y, forward, right] of [
    [65, 285, 1, 0],
    [65, 366, -1, 0],
    [23, 324, 0, -1],
    [108, 328, 0, 1],
  ]) {
    pointer('pointerdown', 1, x, y);
    assert.deepEqual(axes(), { forward, right });
    pointer('pointerup', 1, x, y);
    assert.deepEqual(axes(), still);
  }
  assert.deepEqual(taps, []);
  assert.equal(presses(), 5);
});

test('A drag just outside the ring or in the lower-left third only turns the camera', () => {
  for (const x of [111, 185]) {
    const { pointer, turns, axes, presses, taps } = pad();
    pointer('pointerdown', 1, x, 325);
    pointer('pointermove', 1, x + 40, 280);
    assert.deepEqual(axes(), still);
    pointer('pointerup', 1, x + 40, 280);
    assert.equal(turns.length, 1);
    assert.equal(presses(), 0);
    assert.deepEqual(taps, []);
  }
});

test('A quick swipe turns even with no intermediate move event. A cancellation never turns', () => {
  const { pointer, turns, taps } = pad();
  pointer('pointerdown', 1, 250, 300);
  pointer('pointercancel', 1, 0, 0);
  pointer('pointerdown', 2, 250, 300);
  pointer('pointerup', 2, 350, 300, 85);
  assert.equal(turns.length, 1);
  close(turns[0][0], ((100 - 7) * 1.85) / 390);
  assert.deepEqual(taps, []);
});

test('Only short single taps outside the walking dial choose a destination', () => {
  const { pointer, taps } = pad();
  for (const x of [65, 180, 560]) {
    pointer('pointerdown', 1, x, 325);
    pointer('pointerup', 1, x + 3, 325, 110);
    pointer('pointerdown', 1, x, 325);
    pointer('pointerup', 1, x, 325, 750);
    pointer('pointerdown', 1, x, 325);
    pointer('pointerup', 1, x, 300, 25);
  }
  pointer('pointerdown', 1, 65, 325);
  pointer('pointerdown', 2, 560, 325);
  pointer('pointerup', 2, 560, 325);
  pointer('pointerup', 1, 65, 325);
  assert.deepEqual(taps, [
    [183, 325],
    [563, 325],
  ]);
});

test('A mouse looks right and up. The total angle is independent of event frequency', () => {
  function sweep(steps: number) {
    const { pointer, turns } = pad();
    pointer('pointerdown', 1, 140, 234, 0, 'mouse');
    for (let i = 1; i <= steps; i++)
      pointer('pointermove', 1, 140 + (i * 110) / steps, 234 - (i * 50) / steps, i, 'mouse');
    return turns.reduce(([x, y], [dx, dy]) => [x + dx, y + dy], [0, 0]);
  }
  const [yaw, pitch] = sweep(1);
  assert.ok(yaw > 0 && pitch > 0);
  const [slowYaw, slowPitch] = sweep(100);
  close(slowYaw, yaw);
  close(slowPitch, pitch);
});

test('Keyboard aliases, opposing directions and analog input share one speed cap', () => {
  const { key, pointer, axes, panel, pane, doc } = pad();
  assert.equal(key('KeyW'), true);
  key('ArrowUp');
  key('KeyD');
  close(axes().right, Math.SQRT1_2);
  key('KeyW', 'keyup');
  key('ArrowLeft');
  assert.deepEqual(axes(), { forward: 1, right: 0 });
  pointer('pointerdown', 1, 65, 325);
  pointer('pointermove', 1, 125, 325);
  close(axes().right, Math.SQRT1_2);
  pointer('lostpointercapture', 1, 0, 0);
  assert.deepEqual(axes(), { forward: 1, right: 0 });
  key('ArrowUp', 'keyup');
  assert.deepEqual(axes(), still);
  panel.dataset.mode = 'travel';
  assert.equal(key('KeyS'), false);
  panel.dataset.mode = 'room';
  assert.equal(key('KeyS', 'keydown', { ctrlKey: true }), false);
  pane.hidden = true;
  assert.equal(key('KeyS'), false);
  pane.hidden = false;
  doc.activeElement = { matches: () => true };
  assert.equal(key('KeyS'), false);
  doc.activeElement = null;
  assert.equal(key('KeyS'), true);
  assert.deepEqual(axes(), { forward: -1, right: 0 });
});

test('Interruption releases both captures and keys. Late events cannot restart movement', () => {
  for (const event of ['blur', 'resize', 'pagehide', 'visibilitychange', 'clear', 'abort']) {
    const { view, doc, key, pointer, axes, clear, controller, attached, captured, turns, taps } = pad();
    key('ArrowUp');
    pointer('pointerdown', 1, 64, 330);
    pointer('pointerdown', 2, 702, 300);
    pointer('pointermove', 1, 130, 275);
    assert.equal(captured.size, 2);
    if (event === 'resize') view.innerWidth = 390;
    if (event === 'clear') clear();
    else if (event === 'abort') controller.abort();
    else (event === 'visibilitychange' ? doc : view).dispatchEvent(new Event(event));
    assert.equal(captured.size, 0);
    key('ArrowUp', 'keydown', { repeat: true });
    pointer('pointermove', 2, 500, 150);
    pointer('pointerup', 1, 64, 330);
    pointer('pointerup', 2, 702, 300);
    assert.deepEqual(axes(), still);
    assert.deepEqual(turns, []);
    assert.deepEqual(taps, []);
    assert.equal(attached(), event !== 'abort');
    assert.equal(key('KeyW'), event !== 'abort');
  }
});

test('A contact used to stop travel can still look around, but never selects a new destination', () => {
  const { pointer, taps, turns } = pad(true);
  pointer('pointerdown', 1, 560, 325);
  pointer('pointerup', 1, 560, 325, 75);
  pointer('pointerdown', 2, 560, 325);
  pointer('pointermove', 2, 510, 300);
  pointer('pointerup', 2, 510, 300, 150);
  assert.deepEqual(taps, []);
  assert.equal(turns.length, 1);
});

test('Browser chrome changing height preserves steering and a simultaneous look', () => {
  const { pointer, captured, view, axes, turns } = pad();
  pointer('pointerdown', 1, 65, 285);
  pointer('pointerdown', 2, 600, 180);
  view.innerHeight -= 44;
  view.dispatchEvent(new Event('resize'));
  pointer('pointermove', 2, 630, 180);
  assert.equal(captured.size, 2);
  assert.equal(axes().forward, 1);
  assert.equal(turns.length, 1);
});

test('An arrow tap between frames contributes one step, never a sticky direction', () => {
  const { pointer, axes } = pad();
  const press = (type: string) => {
    pointer('pointerdown', 1, 65, 285, 0);
    pointer(type, 1, 65, 285, 65);
  };
  press('pointerup');
  close(axes(0.1).forward, 0.65);
  assert.deepEqual(axes(0.1), still);
  press('pointercancel');
  assert.deepEqual(axes(0.1), still);
  pointer('pointerdown', 1, 65, 285);
  assert.equal(axes(0.1).forward, 1);
  pointer('pointerup', 1, 65, 285, 90);
  assert.deepEqual(axes(0.1), still);
});

test('Spreading two fingers magnifies a detail without turning, walking or tapping', () => {
  for (const first of [1, 2]) {
    const { pointer, magnify, turns, taps, axes } = pad();
    const camera = new PerspectiveCamera();
    pointer('pointerdown', 1, 320, 150);
    pointer('pointerdown', 2, 520, 150);
    pointer('pointermove', 1, 220, 150);
    pointer('pointermove', 2, 620, 150);
    magnify(camera, 0.05, false);
    assert.equal(camera.view?.width, 420);
    assert.equal(camera.view?.offsetX, 210);
    assert.equal(camera.view?.offsetY, 75);
    pointer('pointerup', first, first === 1 ? 220 : 620, 150);
    pointer('pointerup', 3 - first, first === 1 ? 640 : 200, 150);
    camera.clearViewOffset();
    magnify(camera, 0.05, true);
    assert.equal(camera.view?.enabled, false);
    assert.deepEqual(turns, []);
    assert.deepEqual(taps, []);
    assert.deepEqual(axes(), still);
  }
});
