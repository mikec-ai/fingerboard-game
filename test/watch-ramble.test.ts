import assert from 'node:assert/strict';
import test from 'node:test';
import * as T from 'three';
import { Floor, distance, observatory, outdoors } from '../src/watch/ramble/floor.ts';
import { deck } from '../src/watch/ramble/path.ts';
import { Walker, ready, jobs, progress, save, bellIds, type Stop } from '../src/watch/ramble/journey.ts';

test('A map walk follows the ramp, stays grounded and releases the camera on touch', () => {
  const floor = outdoors();
  const [x, , z] = deck.ruby;
  const walker = new Walker(floor, { x, z }, { x: 0, z: 0 });
  const end = { x: -3, z: -5 };
  walker.go(end);
  let height = floor.level(walker.pos),
    max = 0;
  for (let i = 0; i < 900 && walker.moving; i++) {
    walker.advance(i % 7 === 0 ? 0.25 : 1 / 30, 0, 0);
    const y = floor.level(walker.pos);
    assert.ok(y >= 0 && Math.abs(y - height) < 0.27);
    height = y;
    max = Math.max(max, y);
  }
  assert.ok(max >= 1.5);
  assert.ok(distance(walker.pos, end) < 0.06);
  walker.go({ x, z });
  walker.advance(0.12, 0, 0);
  walker.look(0.13, -0.06);
  const pos = { ...walker.pos },
    yaw = walker.yaw;
  for (let i = 0; i < 90; i++) walker.advance(0.02, 0, 0);
  assert.equal(walker.moving, false);
  assert.deepEqual(pos, walker.pos);
  assert.equal(yaw, walker.yaw);
});

test('A solid wall stops a stride, while guided movement uses a reachable gap', () => {
  const wall = new T.Mesh(new T.BoxGeometry(0.06, 2, 2), new T.MeshBasicMaterial());
  const start = { x: -1, z: 0 };
  const floor = new Floor(
    3,
    0.06,
    (x, z) => (Math.max(Math.abs(x), Math.abs(z)) < 2.5 ? 0 : -1),
    wall,
    start,
    1,
    0.12,
  );
  const goal = { x: 1, z: 0 },
    pos = { ...start };
  floor.move(pos, 4, 0);
  assert.ok(pos.x < -0.1);
  assert.ok(floor.route(start, goal).some((p) => Math.abs(p.z) > 1.1));
  const circle = observatory();
  const blocked = circle.snap({ x: 0, z: 0 });
  assert.ok(Math.hypot(blocked.x, blocked.z) >= 2.25);
  assert.equal(circle.level({ x: 0, z: 0 }), -1);
});

test('An isolated courtyard cannot capture a tap and the player can cross the same gap at any frame rate', () => {
  const start = { x: 0, z: -1.2 };
  const floor = new Floor(
    3,
    0.05,
    (x, z) => (Math.hypot(x, z) < 2.4 && Math.abs(Math.hypot(x, z) - 0.55) > 0.17 ? 0 : -1),
    undefined,
    start,
    1,
    0,
  );
  assert.equal(floor.level({ x: 0, z: 0 }), -1);
  for (const dt of [1 / 120, 1 / 60, 1 / 24, 0.12]) {
    const target = { x: 0, z: 1.2 };
    const walker = new Walker(floor, start, target);
    walker.go(target);
    for (let i = 0; i < 1000 && walker.moving; i++) {
      walker.advance(dt, 0, 0);
      assert.ok(floor.level(walker.pos) >= 0);
    }
    assert.ok(distance(walker.pos, target) < 0.001);
  }
});

test('Only three different repairs unlock the dial. Persist legitimate rooms and bells, ignoring corrupt and locked entries', () => {
  const stops = [...jobs, 'dial', 'h0'].map(
    (id) => ({ id, name: id, x: 0, z: 0, pitch: 0, aim: { x: 0, z: 1 } }) satisfies Stop,
  );
  let raw = '{}';
  const before = Object.getOwnPropertyDescriptor(globalThis, 'localStorage');
  Object.defineProperty(globalThis, 'localStorage', {
    configurable: true,
    value: {
      getItem: () => raw,
      setItem: (_: string, value: string) => {
        raw = value;
      },
    },
  });
  try {
    assert.equal(progress(stops).size, 0);
    raw = '[';
    assert.equal(progress(stops).size, 0);
    const set = new Set(['spring', 'ruby', 'h0', 'bell-1']);
    save(set);
    assert.equal(ready(progress(stops)), false);
    assert.equal(progress(stops).has('bell-1'), false);
    set.add('balance');
    set.add('dial');
    set.add('junk');
    for (const id of bellIds) set.add(id);
    save(set);
    assert.ok(ready(progress(stops)));
    assert.deepEqual([...progress(stops)].sort(), [...jobs, 'h0', 'dial', ...bellIds].sort());
  } finally {
    if (before) Object.defineProperty(globalThis, 'localStorage', before);
    else Reflect.deleteProperty(globalThis, 'localStorage');
  }
});
