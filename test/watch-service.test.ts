import { bellBeat } from '../src/watch/mechanism/beat.ts';
import { chimePose } from '../src/watch/mechanism/chime.ts';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mainspring, service } from '../src/watch/mechanism/service.ts';
import { Village } from '../src/watch/sim.ts';
import { traffic, briskPace, minutesPerSecond } from '../src/watch/people/traffic.ts';
import { mechanicalViews, shaft } from '../src/watch/world/instrument.ts';
import { movement } from '../src/watch/world/movement.ts';

test('The opening shift and a turn of the crown both change the real spring controls', () => {
  const v = new Village();
  const power = mainspring();
  const crew = service(v.people, false, power);
  assert.equal(crew.roster[crew.keeper('spring')].section, 'spring');
  crew.advance(1);
  assert.ok(power.wind > 0);
  const earlier = { ...power };
  crew.wind();
  crew.advance(0);
  assert.equal(power.wind, earlier.wind);
  crew.advance(1);
  assert.ok(power.wind >= 4 + earlier.wind);
  assert.ok(power.reserve > earlier.reserve + 3);
  for (let i = 0; i < 200; i++) {
    crew.wind();
    crew.advance(0.1);
  }
  assert.equal(power.reserve, 100);
  crew.advance(3); // Let the last manual ratchet clicks settle.
  v.advance(420);
  const turns = power.wind;
  crew.advance(12);
  assert.equal(power.wind, turns);
  assert.ok(power.reserve < 100);
});

test('Taking any keeper off duty changes the winding effort or the loss rate', () => {
  const v = new Village();
  for (const p of v.people) {
    p.destination = 'square';
    p.walking = false;
    p.activity = 'At work';
  }
  function contribution() {
    const power = mainspring();
    service(v.people, false, power).advance(8);
    return power.reserve;
  }
  const full = contribution();
  for (const p of v.people) {
    p.walking = true;
    assert.ok(full > contribution(), p.name);
    p.walking = false;
  }
});
test('The three shaft close-ups point to the hardware, with the balance between train and dial', () => {
  const shots = mechanicalViews(movement);
  assert.deepEqual(
    shots.map((s) => s.id),
    ['spring', 'gears', 'balance', 'dial', 'chime'],
  );
  for (const part of ['spring', 'gears', 'dial'] as const) {
    const { x, z } = shaft(movement, part);
    const v = shots.find((p) => p.id === part)!;
    assert.equal(v.target[0], x);
    assert.equal(v.target[2], z);
    assert.ok(v.distance < 13);
  }
});

test('Normal street life at 20 Hz has a walking cadence, no sprints, crowd overlaps or frozen minutes', () => {
  const v = new Village();
  const { actors, advance } = traffic(v.pedestrians);
  const sample = 1 / 20;
  const speeds: number[] = [];
  const last = actors.map((p) => [p.x, p.z]);
  let gap = 1,
    idle = 0;
  for (let i = 0; i < 30 / minutesPerSecond / sample; ++i) {
    v.advance(minutesPerSecond * sample);
    advance(sample);
    let moving = 0;
    actors.forEach((p, j) => {
      const d = Math.hypot(last[j][0] - p.x, last[j][1] - p.z) / sample;
      assert.ok(d <= briskPace + 1e-8, p.name + ' sprinted at ' + d);
      if (d > 0.05) {
        speeds.push(d);
        ++moving;
      }
      last[j][0] = p.x;
      last[j][1] = p.z;
      for (let k = 0; k < j; k++) gap = Math.min(gap, (actors[k].x - p.x) ** 2 + (actors[k].z - p.z) ** 2);
    });
    idle = moving ? 0 : idle + sample;
    assert.ok(idle < 1);
  }
  speeds.sort((x, y) => x - y);
  assert.ok(speeds.length > 6000);
  const typical = speeds[speeds.length >> 1];
  assert.ok(typical >= 0.23 && typical <= 0.34, 'Median walking speed ' + typical);
  assert.ok(Math.sqrt(gap) > 0.13, 'Closest pair ' + Math.sqrt(gap));
  advance(0);
  assert.deepEqual(
    actors.map((p) => [p.x, p.z]),
    last,
  );
});

test('The village can keep the watch wound overnight without manual help for a week', () => {
  const v = new Village(),
    power = mainspring(),
    crew = service(v.people, false, power);
  for (let i = 0; i < 1440 * 7; i++) {
    v.advance(1);
    crew.advance(1 / minutesPerSecond);
    assert.ok(power.reserve > 0 && power.reserve <= 100);
  }
  assert.ok(power.reserve > 50);
});

test('The hammer and audible strike share a quarter-hour cycle in both worlds', () => {
  const tower = mechanicalViews(movement),
    island = mechanicalViews(movement, 'island');
  assert.deepEqual(
    island.map((v) => v.id),
    tower.map((v) => v.id),
  );
  const bell = island.find((v) => v.id === 'chime')!;
  assert.equal(bell.target[0], shaft(movement, 'chime').x);
  assert.ok(bell.pickRadius! > 1);
  for (const minute of [960, 961, 975, 1439, 1440]) {
    const count = minute % 15 === 0 ? 3 : 1;
    for (let i = 0; i < count; i++) {
      const t = minute + i / count + 1e-8;
      const stroke = bellBeat(t);
      assert.equal(stroke.index, i);
      assert.ok(stroke.phase < 1e-6);
      assert.ok(chimePose(t).hammer < -0.28);
      assert.ok(chimePose(t + 0.21 / count).hammer > -0.1);
    }
  }
});

test('The log and the visible tools agree when keepers go on a break and return', () => {
  const v = new Village(),
    crew = service(v.people, false, mainspring());
  const { actors } = traffic(v.pedestrians, crew.roster);
  const tools = new Set<string>();
  for (let minute = 0; minute < 1440; minute++) {
    for (const [i, actor] of actors.entries()) {
      if (crew.working(i)) {
        assert.ok(actor.carrying);
        assert.equal(actor.tool, crew.roster[i].tool);
        tools.add(actor.tool);
      }
      if (actor.activity === 'Taking a morning break' || actor.destination === actor.home) {
        assert.equal(actor.carrying, false);
        assert.equal(crew.working(i), false);
      }
    }
    v.advance(1);
  }
  assert.equal(tools.size, 10);
});
