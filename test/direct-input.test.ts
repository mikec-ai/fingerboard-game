import assert from 'node:assert/strict';
import { test } from 'node:test';
import type { TestContext } from 'node:test';
import { createDirectInput } from '../src/direct-input.ts';

function mockPointerSurface(context: TestContext) {
  const surface = Object.assign(new EventTarget(), {
    setPointerCapture() {},
    hasPointerCapture() { return false; },
  });
  const originalWindow = Object.getOwnPropertyDescriptor(globalThis, 'window');
  const originalDocument = Object.getOwnPropertyDescriptor(globalThis, 'document');
  Object.defineProperty(globalThis, 'window', { configurable: true, value: new EventTarget() });
  Object.defineProperty(globalThis, 'document', { configurable: true, value: new EventTarget() });
  context.after(() => {
    if (originalWindow) Object.defineProperty(globalThis, 'window', originalWindow);
    else Reflect.deleteProperty(globalThis, 'window');
    if (originalDocument) Object.defineProperty(globalThis, 'document', originalDocument);
    else Reflect.deleteProperty(globalThis, 'document');
  });

  return surface;
}

test('following the nose guides the board and a sideways exit uses the last deck contact', (context) => {
  const surface = mockPointerSurface(context);
  let airborne = false;
  const input = createDirectInput({
    surface: surface as unknown as HTMLElement,
    targets: () => ({ tail: { x: 100, y: 100 }, nose: { x: 300, y: 100 } }),
    locate: (x) => {
      if (x >= 86 && x <= 100) return { x: x === 100 ? -0.040 : -0.043, z: 0 };
      if (x >= 250 && x < 310) return { x: x === 262 ? 0.025 : 0.032, z: 0.001 };
    },
    isAirborne: () => airborne,
    isEnabled: () => true,
    onInteract() {},
  });
  function pointer(type: string, x: number, y: number) {
    surface.dispatchEvent(Object.assign(new Event(type, { cancelable: true }), { pointerId: 1, button: 0, clientX: x, clientY: y }));
  }

  pointer('pointerdown', 262, 100);
  airborne = true;
  pointer('pointermove', 282, 66);
  const followed = input.sample();
  assert.equal(followed.flick, 0);
  assert.equal(followed.guide?.x, 0.032);
  assert.ok(followed.guide && followed.guide.strength > 0);

  pointer('pointerup', 282, 66);
  assert.equal(input.sample().guide, undefined);

  airborne = false;
  pointer('pointerdown', 262, 100);
  airborne = true;
  pointer('pointermove', 282, 66);
  pointer('pointermove', 312, 132);
  const released = input.sample();
  assert.ok(released.flick > 0);
  assert.deepEqual(released.flickContact, { x: 0.032, z: 0.001 });
  assert.equal(released.guide, undefined);
  assert.equal(input.sample().flickContact, undefined);

  pointer('pointerup', 312, 132);
  pointer('pointerdown', 312, 100);
  assert.equal(input.sample().catch, false);

  pointer('pointerdown', 282, 66);
  pointer('pointercancel', 282, 66);
  assert.equal(input.sample().catch, false);

  pointer('pointerdown', 282, 66);
  pointer('pointerup', 282, 66);
  const catchTap = input.sample();
  assert.equal(catchTap.catch, true);
  assert.deepEqual(catchTap.catchContact, { x: 0.032, z: 0.001 });
  assert.equal(input.sample().catch, false);

  airborne = false;
  pointer('pointerdown', 100, 100);
  pointer('pointermove', 90, 102);
  pointer('pointermove', 70, 102);
  pointer('pointermove', 70, 132);
  pointer('pointerup', 70, 132);
  const scooped = input.sample();
  assert.ok(scooped.scoop && scooped.scoop > 0);
  assert.equal(scooped.contact?.x, -0.040);
  assert.equal(scooped.scoopContact?.x, -0.043);
  assert.equal(input.sample().scoopContact, undefined);
});

test('pop uses tap or outward pull and release regardless of screen scale and pressure', (context) => {
  const surface = mockPointerSurface(context);
  let span = 200;
  let direction = 1;
  const input = createDirectInput({
    surface: surface as unknown as HTMLElement,
    targets: () => ({ tail: { x: 300, y: 100 }, nose: { x: 300 + span * direction, y: 100 } }),
    locate: x => ({ x: x === 300 ? -0.04 : 0.04, z: 0 }),
    isAirborne: () => false,
    isEnabled: () => true,
    onInteract() {},
  });
  function pointer(type: string, time: number, x = 300, y = 100, pressure = 0.5, pointerId = 1) {
    const event = Object.assign(new Event(type, { cancelable: true }), {
      pointerId, button: 0, clientX: x, clientY: y, pressure,
    });
    Object.defineProperty(event, 'timeStamp', { value: time });
    surface.dispatchEvent(event);
  }

  pointer('pointerdown', 0);
  assert.equal(input.sample().pop, 0);
  pointer('pointerup', 90);
  const tap = input.sample().pop;
  assert.ok(tap > 0);
  pointer('pointerdown', 100, 500);
  pointer('pointerup', 190, 500);
  assert.equal(input.sample().popEnd, 'nose');

  pointer('pointerdown', 200);
  pointer('pointerup', 700);
  assert.equal(input.sample().pop, 0);
  pointer('pointerdown', 800);
  pointer('pointermove', 850, 300, 140);
  pointer('pointerup', 900, 300, 140);
  assert.equal(input.sample().pop, 0);

  // Returning a pull to rest should make it safe to lift either finger.
  pointer('pointerdown', 910);
  pointer('pointerdown', 915, 500, 100, 0.5, 2);
  pointer('pointermove', 920, 275);
  assert.equal(input.contact().tailLoaded, true);
  pointer('pointermove', 930, 300);
  assert.equal(input.contact().tailLoaded, false);
  pointer('pointerup', 940);
  pointer('pointerup', 950, 500, 100, 0.5, 2);
  assert.equal(input.sample().pop, 0);

  const pulls = [];
  for (const [scale, mirror, pressure] of [[200, 1, 0.5], [400, -1, 0.95]]) {
    span = scale;
    direction = mirror;
    const end = 300 - span * direction / 8;
    pointer('pointerdown', 1000, 300, 100, pressure);
    pointer('pointermove', 1060, end, 100, pressure);
    assert.equal(input.contact().tailLoaded, true);
    assert.equal(input.sample().pop, 0);
    pointer('pointerup', 1320, end, 100, pressure);
    pulls.push(input.sample().pop);
  }
  assert.ok(pulls[0] > tap);
  assert.equal(pulls[0], pulls[1]);
  assert.equal(input.sample().pop, 0);
});
