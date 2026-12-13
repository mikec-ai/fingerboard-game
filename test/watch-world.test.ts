import assert from 'node:assert/strict';
import { test } from 'node:test';
import { hourvale as world } from '../src/watch/world/hourvale.ts';
import { engagement } from '../src/watch/world/movement.ts';
import { Reading } from '../src/watch/story/book.ts';
import { sunPosition } from '../src/watch/render/daylight.ts';

test('every choice path has a camera, restores the same facts and reaches an ending', () => {
  const book = world.book!,
    scenes = new Set([...world.shots, ...world.lookouts].map((view) => view.id));
  const seen = new Set<string>(),
    ends = new Set<string>();
  function walk(node: string, route: number[]) {
    assert.ok(route.length <= Object.keys(book.pages).length, 'cycle in first story');
    const reading = new Reading(book, route);
    assert.equal(reading.page, book.pages[node]);
    assert.ok(scenes.has(reading.page.shot), node);
    seen.add(node);
    if (!reading.page.choices.length) {
      assert.ok(reading.facts.has('platform'));
      assert.notEqual(reading.facts.has('home'), reading.facts.has('service'));
      ends.add(node);
    }
    reading.page.choices.forEach(([, next], i) => {
      const branch = new Reading(book, reading.history);
      assert.ok(branch.choose(i));
      assert.deepEqual(new Reading(book, branch.history).facts, branch.facts);
      walk(next, [...route, i]);
    });
  }
  walk(book.start, []);
  assert.equal(ends.size, 2);
  assert.deepEqual(seen, new Set(Object.keys(book.pages)));
  assert.deepEqual(new Reading(book, [0, 500, 1]).history, [0]);
});
test('each address, resident, furnished room and shot resolves in this edition', () => {
  const shots = [...world.shots, ...world.lookouts];
  assert.equal(new Set(shots.map((s) => s.id)).size, shots.length);
  const addresses = new Set(world.buildings.map((b) => b.id));
  assert.equal(addresses.size, world.buildings.length);
  for (const r of world.society.residents) {
    assert.ok(addresses.has(r.home));
    for (const errand of r.routine) assert.ok(world.society.graph.nodes[errand.place]);
  }
  for (const building of world.buildings) {
    if (!building.interior) continue;
    const room = shots.find((s) => s.id === building.interior)?.room;
    assert.ok(room, building.id);
    for (const [kind, x, z] of room.contents) {
      assert.ok(Math.abs(x) < room.width / 2 && Math.abs(z) < room.depth / 2, kind);
    }
  }
});
test('engaged gears oppose rotation, align tooth to gap and clear other wheel envelopes', () => {
  const plan = world.movement;
  const a = (plan.balanceAngle * Math.PI) / 180;
  const disks = [{ x: 13.91 * Math.sin(a), z: 13.91 * Math.cos(a), r: 3.44 }];
  for (const [angle, n] of plan.wheels) {
    const wheel = engagement(plan, angle, n);
    assert.ok(wheel.radius > 1);
    assert.ok(Math.abs((wheel.rotation(1) - wheel.rotation(0)) * wheel.radius + plan.pitchRadius) < 1e-12);
    for (let i = 0; i < plan.teeth; i++) {
      const driver = wheel.angle + (i * 2 * Math.PI) / plan.teeth;
      const toothPhase = (wheel.rotation(driver) - wheel.angle - Math.PI) * n;
      assert.ok(Math.abs(Math.cos(toothPhase) + 1) < 1e-10);
    }
    const { x, z } = wheel,
      r = wheel.radius + 0.46;
    assert.ok(Math.hypot(x, z) + r < 17.35);
    for (const other of disks) assert.ok(Math.hypot(x - other.x, z - other.z) > r + other.r, String(angle));
    disks.push({ x, z, r });
  }
});
test('indoor and outdoor sun positions repeat every day and cover twilight', () => {
  for (let m = 0; m < 1440; m++) assert.deepEqual(sunPosition(m), sunPosition(1440 + m));
  assert.equal(sunPosition(0).daylight, 0);
  assert.equal(sunPosition(720).daylight, 1);
  const dusk = sunPosition(1080).daylight;
  assert.ok(dusk > 0 && dusk < 1);
});
test('a second station adds a five second dwell without a jump on activation', () => {
  const train = world.buildRail();
  train.update(11);
  const before = train.engine.position.clone();
  train.update(11, true);
  assert.ok(train.engine.position.distanceTo(before) < 1e-8);
  let stopped = 0;
  const last = before.clone();
  for (let i = 1; i <= 700; i++) {
    train.update(11 + i / 10, true);
    if (last.distanceTo(train.engine.position) < 1e-8) {
      stopped++;
      assert.ok(Math.abs(train.centers[1].x) < 0.01 && train.centers[1].z < 0);
    }
    for (let j = 1; j < train.centers.length; j++) {
      const d = train.centers[j - 1].distanceTo(train.centers[j]);
      assert.ok(d > 1.75 && d < 1.81);
    }
    last.copy(train.engine.position);
  }
  assert.ok(stopped >= 49 && stopped <= 50);
  assert.ok(train.engine.position.distanceTo(before) < 1e-7);
});
