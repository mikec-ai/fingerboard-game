import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Village, type SocietyPlan } from '../src/watch/sim.ts';

test('The village opens at four with 30 people, twelve households and a supper in progress', () => {
  const v = new Village();
  assert.equal(v.minutes, 960);
  assert.equal(new Set(v.people.map((p) => p.name)).size, 30);
  assert.equal(new Set(v.people.map((p) => p.home)).size, 12);
  assert.ok(v.people.every((p) => p.story && p.next));
  assert.match(v.events[0], /^16:00 · Rosa/);
  assert.equal(v.bread + v.flour, 34);
  v.advance(25);
  assert.equal(v.bread, 34);
  assert.match(v.events[0], /Jakob shows Lina/);
  v.advance(300);
  assert.match(v.events[0], /Vera/);
  assert.equal(v.bread, 4);
});

test('A full day of quarter-minute samples and one large time step produce identical state', () => {
  const fine = new Village();
  const fast = new Village();
  const walking = fine.people.find((p) => p.walking)!;
  assert.ok(walking);
  const start = [walking.x, walking.z];
  for (let i = 0; i < 5761; i++) {
    const previous = fine.people.map((p) => [p.x, p.z]);
    fine.advance(0.25);
    if (!i) assert.notDeepEqual([walking.x, walking.z], start);
    for (const [j, p] of fine.people.entries()) {
      assert.ok(Math.hypot(p.x - previous[j][0], p.z - previous[j][1]) <= 0.81 * 0.25 + 1e-8);
    }
    assert.ok(fine.bread >= 0 && fine.grain >= 0 && fine.flour >= 0);
    assert.ok(fine.bread + fine.grain + fine.flour <= 34);
  }
  fast.advance(1440.25);
  assert.deepEqual(fine, fast);
});

test('Three months of harvests and suppers leave a steady reserve and no backlog', () => {
  const v = new Village();
  const daytime = v.people.map((p) => [p.x, p.z]);
  for (let day = 1; day <= 90; day++) {
    assert.ok(v.people.every((p) => p.destination !== p.home && p.activity !== 'Sleeping'));
    v.advance(420);
    assert.equal(v.day, day);
    assert.deepEqual([v.grain, v.flour, v.bread], [0, 0, 4]);
    assert.ok(v.people.every((p) => p.activity === 'Sleeping' && p.destination === p.home));
    assert.equal(v.events.length, 12);
    for (const job of ['Farmer', 'Miller', 'Baker']) {
      const total = v.people.filter((p) => p.job === job).reduce((sum, p) => sum + p.delivered, 0);
      assert.equal(total, day * 30);
    }
    for (const [i, p] of v.people.entries()) {
      assert.ok(Math.hypot(p.x - daytime[i][0], p.z - daytime[i][1]) > 0.5, p.name + ' did not travel');
    }
    v.advance(1020);
    assert.ok(v.people.every((p, i) => Math.hypot(p.x - daytime[i][0], p.z - daytime[i][1]) < 1e-8));
  }
});

test('People have standing room, clear the station aisle and spread out for the evening', () => {
  const v = new Village();
  for (let i = 0; i < 1440; i++) {
    const stopped = v.people.filter((p) => !p.walking);
    for (const [j, p] of stopped.entries()) {
      if (p.destination === 'station') assert.ok(Math.abs(p.x) >= 0.35);
      for (let k = 0; k < j; k++) {
        const q = stopped[k];
        const gap = Math.hypot(q.x - p.x, q.z - p.z);
        const clearance = p.destination === p.home || q.destination === q.home ? 0.33 : 0.42;
        assert.ok(gap >= clearance, p.name + ' overlaps ' + q.name);
      }
    }
    if (v.minutes === 1250) {
      assert.equal(stopped.length, 30);
      assert.ok(new Set(stopped.map((p) => p.destination)).size >= 8);
    }
    v.advance(1);
  }
});

test('A harbour can reuse its plan and change its streets without sharing state or routes', () => {
  const harbour: SocietyPlan = {
    graph: {
      nodes: { cottage: [0, 0], quay: [4, 0] },
      edges: [['cottage', 'quay']],
    },
    places: { quay: 'the quay' },
    startMinute: 0,
    stock: { nets: 2 },
    residents: [
      {
        name: 'Iris',
        job: 'Fisher',
        home: 'cottage',
        story: 'Reads the tide by moonlight.',
        pace: 1,
        activity: 'Preparing bait',
        routine: [
          {
            minute: 0,
            place: 'quay',
            activity: 'Casting nets',
            onArrival(village, person) {
              village.stock.nets--;
              person.delivered++;
              village.note(person.name + ' casts a net.');
            },
          },
          { minute: 15, place: 'cottage', activity: 'Resting' },
        ],
      },
    ],
  };
  const first = new Village(harbour);
  const second = new Village(harbour);
  const detour = new Village({
    ...harbour,
    graph: {
      nodes: { ...harbour.graph.nodes, bridge: [0, 3] },
      edges: [
        ['cottage', 'bridge'],
        ['bridge', 'quay'],
      ],
    },
  });
  first.advance(4);
  detour.advance(4);
  assert.equal(first.people[0].activity, 'Casting nets');
  assert.deepEqual(first.events, ['00:04 · Iris casts a net.']);
  assert.equal(first.stock.nets, 1);
  assert.equal(second.stock.nets, 2);
  assert.equal(second.people[0].delivered, 0);
  assert.equal(second.people[0].x, 0);
  assert.deepEqual(second.events, []);
  assert.ok(detour.people[0].walking && detour.people[0].z > 0);
  assert.deepEqual(detour.events, []);
  detour.advance(4);
  assert.deepEqual(detour.events, ['00:08 · Iris casts a net.']);
});
