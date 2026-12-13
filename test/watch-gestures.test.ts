import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as T from 'three';
import { Contacts } from '../src/watch/camera/gestures.ts';
import { grip, orbitPosition, type Pose } from '../src/watch/camera/orbit.ts';
import { streetView } from '../src/watch/camera/sight.ts';

function recorder() {
  const calls: string[] = [];
  const hand = new Contacts({
    tap: () => calls.push('tap'),
    orbit: (dx, dy) => calls.push('orbit ' + dx + ' ' + dy),
    startPinch: () => calls.push('start'),
    pinch: () => calls.push('pinch'),
  });
  return { hand, calls };
}
const at = (x: number, y = 30) => ({ x, y });

test('An interrupted pinch cannot turn into a roof tap on any lift order', () => {
  for (const order of [
    [1, 2, 3],
    [3, 2, 1],
    [2, 1, 3],
    [2, 3, 1],
  ]) {
    const { hand, calls } = recorder();
    hand.down(1, at(52), 0);
    hand.down(2, at(75), 20);
    hand.move(1, at(43));
    hand.down(3, at(132), 30);
    hand.move(3, at(133));
    for (const id of order) hand.up(id, at([0, 43, 75, 133][id]), 45);
    assert.deepEqual(calls, ['start', 'pinch', 'start']);
    hand.down(1, at(60), 50);
    hand.up(1, at(62), 133);
    assert.equal(calls.at(-1), 'tap');
  }
});

test('Cancel, lost capture, blur, long press and a returning drag never trigger a tap', () => {
  const { hand, calls } = recorder();
  hand.down(7, at(300), 0);
  hand.up(7, at(300), 30, true);
  hand.up(7, at(300), 40);
  hand.down(1, at(40), 50);
  hand.clear();
  hand.up(1, at(40), 60);
  hand.down(1, at(42), 70);
  hand.up(1, at(42), 1200);
  hand.down(8, at(50), 1210);
  hand.move(8, at(55));
  hand.move(8, at(70));
  hand.move(8, at(50));
  hand.up(8, at(50), 1320);
  assert.deepEqual(calls, ['orbit 15 0', 'orbit -20 0']);
});

test('A surviving finger can orbit without inheriting a pinch delta', () => {
  const { hand, calls } = recorder();
  hand.down(12, at(35), 0);
  hand.down(9, at(280), 50);
  hand.move(9, at(317));
  hand.up(12, at(35), 74);
  hand.move(9, at(315));
  hand.move(9, at(306));
  hand.up(9, at(306), 123);
  assert.deepEqual(calls, ['start', 'pinch', 'orbit -9 0']);
});

test('300 irregular two-finger journeys hold the picked point under the gesture midpoint', () => {
  let state = 3913;
  const random = () => (state = (Math.imul(1664525, state) + 1013904223) >>> 0) / 4294967296;
  for (let i = 0; i < 300; i++) {
    const w = 320 + random() * 920,
      h = 320 + random() * 700;
    const camera = new T.PerspectiveCamera(32, w / h, 0.01, 500);
    const view: Pose = {
      center: new T.Vector3(random() * 6 - 3, random() * 4, random() * 6 - 3),
      yaw: random() * 9,
      tilt: 0.15 + random() * 1.3,
      distance: 3 + random() * 80,
    };
    function frame() {
      orbitPosition(view, camera.position);
      camera.lookAt(view.center);
      camera.updateMatrixWorld();
    }
    frame();
    const start = { x: w * random(), y: h * random(), span: 30 + random() * 200 };
    const ray = new T.Raycaster();
    ray.setFromCamera(new T.Vector2((start.x / w) * 2 - 1, 1 - (start.y / h) * 2), camera);
    const pivot = ray.ray.at(view.distance * (0.5 + random()), new T.Vector3());
    const move = grip(view, start, pivot, camera, h);
    for (let k = 0; k < 7; k++) {
      const step = { x: w * random(), y: h * random(), span: 15 + random() * 230 };
      move(view, step, 1.9, 120);
      frame();
      const p = pivot.clone().project(camera);
      assert.ok(
        Math.abs(((p.x + 1) * w) / 2 - step.x) < 1e-6 && Math.abs(((1 - p.y) * h) / 2 - step.y) < 1e-6,
      );
    }
  }
});

test('The street portrait avoids a bystander in front of its subject', () => {
  const people = [
    { x: 0, z: 0, activity: 'Walking' },
    { x: 0, z: 0.26, activity: 'Walking' },
  ];
  const scene = streetView(new T.Group(), people);
  const subject = new T.Vector3(0, 0.23, 0);
  const yaw = scene.angle(subject, 0, 3);
  assert.ok(scene.clearance(subject, 0, 3) > 0.8);
  assert.equal(scene.clearance(subject, yaw, 3), 0);
  people[1].activity = 'Sleeping';
  assert.equal(scene.clearance(subject, 0, 3), 0);
});

test('An address bar resize during a drag cannot turn the lift into a tap', () => {
  const { hand, calls } = recorder();
  hand.down(1, at(0, 150), 0);
  hand.move(1, at(85, 250));
  hand.rebase();
  hand.up(1, at(85, 250), 240);
  assert.deepEqual(calls, ['orbit 85 100']);
});

test('A swipe delivered entirely on release orbits from the latest pose, cancellation has no effect', () => {
  const { hand, calls } = recorder();
  hand.down(1, at(66), 0);
  hand.up(1, at(42), 60);
  hand.down(2, at(66), 120);
  hand.up(2, at(100), 180, true);
  assert.deepEqual(calls, ['orbit -24 0']);
});
