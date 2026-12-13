import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Village, type SocietyPlan } from '../src/watch/sim.ts';

test('Two opposing walkers pass on consistent sides without changing their route or arrival time', () => {
  const plan: SocietyPlan = {
    startMinute: 0,
    graph: { nodes: { left: [-2, 0], right: [2, 0] }, edges: [['left', 'right']] },
    stops: { left: [[-2, 0]], right: [[2, 0]] },
    places: { left: 'the mill', right: 'the field' },
    residents: ['left', 'right'].map((home, i) => ({
      name: home,
      home,
      job: 'Farmer',
      activity: 'Resting',
      story: '',
      pace: 1,
      routine: [
        {
          minute: 0,
          place: i ? 'left' : 'right',
          activity: 'Arrived',
          onArrival: (v, p) => v.note(p.name + ' arrived.'),
        },
      ],
    })),
  };
  const sim = new Village(plan);
  const actors = sim.pedestrians;
  sim.advance(2);
  assert.equal(sim.people[0].x, sim.people[1].x);
  assert.equal(sim.people[0].z, sim.people[1].z);
  assert.ok(actors[0].z < -0.07 && actors[1].z > 0.07);
  sim.advance(2);
  assert.equal(sim.pedestrians, actors);
  assert.deepEqual(sim.events, ['00:04 · right arrived.', '00:04 · left arrived.']);
  assert.deepEqual(
    actors.map((p) => [p.x, p.z]),
    [
      [2, 0],
      [-2, 0],
    ],
  );
});

test('A full day of street crossings keeps walkers apart without shifting stationary feet', () => {
  const village = new Village();
  let smallest = Infinity,
    largest = 0;
  for (let step = 0; step < 1440 * 16; step++) {
    village.advance(1 / 16);
    for (const [i, a] of village.pedestrians.entries()) {
      if (!a.walking) {
        assert.equal(a.x, village.people[i].x);
        assert.equal(a.z, village.people[i].z);
        continue;
      }
      largest = Math.max(largest, Math.hypot(a.x - village.people[i].x, a.z - village.people[i].z));
      for (const b of village.pedestrians)
        if (b !== a && b.activity !== 'Sleeping') {
          smallest = Math.min(smallest, (a.x - b.x) ** 2 + (a.z - b.z) ** 2);
        }
    }
  }
  assert.ok(smallest >= 0.14 ** 2, 'Closest pass ' + Math.sqrt(smallest));
  assert.ok(largest < 0.28, 'Left the paved path by ' + largest);
});

test('Seeking to the afternoon crossing gives the same positions as a continuous walk', () => {
  const a = new Village(),
    b = new Village();
  a.advance(3.25);
  for (let i = 0; i < 208; i++) b.advance(1 / 64);
  const pair = a.pedestrians.filter((p) => p.name === 'Ida' || p.name === 'Ines');
  assert.ok(Math.hypot(pair[0].x - pair[1].x, pair[0].z - pair[1].z) > 0.14);
  assert.deepEqual(a.pedestrians, b.pedestrians);
});
