import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Village } from '../src/watch/sim.ts';
import { hourvaleSociety } from '../src/watch/world/society.ts';

test('Workday commissions leave time to walk to every appointment and keep the streets active', () => {
  const village = new Village({ ...hourvaleSociety, startMinute: 0 });
  const afternoon: number[] = [];
  const counts = hourvaleSociety.residents.map(() => 0);
  for (let minute = 1; minute < 1440; minute++) {
    village.advance(1);
    let walking = 0;
    village.people.forEach((person, i) => {
      const appointment = hourvaleSociety.residents[i].routine[counts[i]];
      if (appointment?.minute === minute) {
        assert.equal(person.destination, appointment.place, person.name + ' missed a stop at ' + minute);
        counts[i]++;
      }
      if (person.walking) walking++;
    });
    if (minute >= 420 && minute < 1080) assert.ok(walking >= 2, 'Quiet street at ' + minute);
    if (minute >= 930 && minute <= 1060) afternoon.push(walking);
    if (minute === 960) {
      assert.equal(village.people[0].activity, 'Unloading rye');
      assert.equal(village.people[5].activity, 'Walking to the bakery');
    }
  }
  assert.deepEqual(
    counts,
    hourvaleSociety.residents.map((r) => r.routine.length),
  );
  assert.ok(Math.min(...afternoon) >= 4);
  assert.ok(afternoon.reduce((a, b) => a + b, 0) / afternoon.length > 7);
});
