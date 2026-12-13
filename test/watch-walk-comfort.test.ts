import assert from 'node:assert/strict';
import test from 'node:test';
import * as T from 'three';
import { Floor, distance, outdoors } from '../src/watch/ramble/floor.ts';
import { Walker } from '../src/watch/ramble/journey.ts';
import { deck } from '../src/watch/ramble/path.ts';

const street = outdoors();
const square = {
  id: 'square',
  name: 'Town square',
  x: 0,
  z: 1.14,
  aim: { x: 0.23, z: -0.93 },
  pitch: 0.26,
};
function descend() {
  const start = { x: deck.spring[0], z: deck.spring[2] };
  const walker = new Walker(street, start, { x: 6, z: 11 }, -0.47);
  walker.go(square, square);
  return walker;
}

test('A walk down the bridge limits acceleration at the fork, slope seams and arrival', () => {
  const walker = descend(),
    camera = new T.PerspectiveCamera();
  walker.camera(camera, 0.69);
  const velocity = new T.Vector3(),
    last = new T.Vector3();
  let rate = 0;
  for (let i = 0; walker.moving && i < 900; i++) {
    const yaw = walker.yaw;
    const from = camera.position.clone();
    walker.advance(1 / 60, 0, 0);
    walker.camera(camera, 0.69);
    velocity.subVectors(camera.position, from).multiplyScalar(60);
    const turn = (walker.yaw - yaw) * 60;
    assert.ok(Math.abs(turn - rate) * 60 < 12);
    assert.ok(Math.hypot(velocity.x - last.x, velocity.z - last.z) * 60 < 25);
    assert.ok(Math.abs(velocity.y - last.y) * 60 < 18);
    assert.ok(street.level(walker.pos) >= 0);
    last.copy(velocity);
    rate = turn;
  }
  assert.ok(!walker.moving);
  assert.ok(distance(walker.pos, square) < 0.001);
});

test('Missed frames leave the camera on the same course as a high refresh display', () => {
  const steady = descend(),
    irregular = descend();
  for (let i = 0; i < 180; i++) {
    const frames = [1, 12, 3, 6, 2, 9][i % 6];
    irregular.advance(frames / 120, 0, 0);
    for (let j = 0; j < frames; j++) steady.advance(1 / 120, 0, 0);
    assert.ok(distance(steady.pos, irregular.pos) < 1e-5);
    assert.ok(Math.abs(steady.yaw - irregular.yaw) < 1e-5);
  }
  assert.ok(!steady.moving && !irregular.moving);
});

test('Sliding along diagonal masonry keeps a held thumb moving across cell boundaries', () => {
  const start = { x: 0.15, z: 1.2 };
  const floor = new Floor(
    4,
    0.06,
    (x, z) => (Math.max(Math.abs(x), Math.abs(z)) < 3 && x < z ? 0 : -1),
    undefined,
    start,
    0.69,
    0.1,
  );
  const walker = new Walker(floor, start, { x: 3, z: 1.1 });
  for (let i = 0; i < 100; i++) {
    const last = { ...walker.pos };
    walker.advance(1 / 60, 1, 0);
    assert.ok(floor.level(walker.pos) >= 0);
    assert.ok(distance(walker.pos, last) * 60 > 1);
  }
  assert.ok(walker.pos.x > 2 && walker.pos.z > 2);
});

test('Aiming past a railing never drives the player backwards', () => {
  const start = { x: 1.255, z: 7.33 };
  const w = new Walker(street, start, { x: 2, z: 6.5 });
  for (let i = 0; i < 60; i++) {
    const { x, z } = w.pos;
    w.advance(1 / 60, 1, 0);
    assert.ok((w.pos.x - x) * Math.sin(w.yaw) - (w.pos.z - z) * Math.cos(w.yaw) >= -1e-8);
    assert.ok(street.level(w.pos) >= 0);
  }
});

test('Looking while walking never restarts the stride, and lifting the thumb stops immediately', () => {
  const w = new Walker(street, { x: 0, z: 2 }, { x: 0, z: 0 });
  for (let i = 0; i < 60; i++) {
    w.look(0.006, -0.001);
    const prev = { ...w.pos };
    w.advance(1 / 60, 1, 0);
    if (i > 6) assert.ok(distance(w.pos, prev) * 60 > 1.81);
  }
  const pos = { ...w.pos };
  w.advance(0.1, 0, 0);
  assert.deepEqual(w.pos, pos);
});
