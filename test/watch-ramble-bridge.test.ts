import assert from 'node:assert/strict';
import test from 'node:test';
import { Floor, distance, outdoors } from '../src/watch/ramble/floor.ts';
import { deck } from '../src/watch/ramble/path.ts';
import { Walker } from '../src/watch/ramble/journey.ts';

const street = outdoors();
function position(id: string) {
  const [x, , z] = deck[id];
  return { x, z };
}

test('One held forward contact reaches town without camera correction, including a wobbling thumb', () => {
  const start = position('junction');
  for (const hz of [10, 24, 60, 120])
    for (const offset of [-0.16, 0, 0.16])
      for (const angle of [-0.3, 0, 0.3]) {
        const player = new Walker(street, { ...start, x: start.x + offset }, { x: 0, z: 0 }, -0.135);
        const yaw = player.yaw;
        for (let i = 0; i < hz * 4 && street.level(player.pos) > 0; i++) {
          const a = angle && angle + 0.04 * Math.sin((i / hz) * 4);
          const previous = { ...player.pos };
          player.advance(1 / hz, Math.cos(a), Math.sin(a));
          assert.ok(street.level(player.pos) >= 0);
          assert.ok(distance(previous, player.pos) <= 1.82 / hz + 0.00001);
        }
        assert.equal(street.level(player.pos), 0);
        assert.ok(distance(player.pos, position('entry')) < 0.5);
        assert.equal(player.yaw, yaw);
      }
});

test('Early turns no longer wedge the player on the low railing', () => {
  const p = { x: 1.253435, z: 6.931773 };
  for (let i = 0; i < 14; i++) street.move(p, 0.001, -0.15);
  assert.equal(street.level(p), 0);
  assert.ok(p.z < 5.2);
});

test('A visitor can turn around at the foot of the ramp and climb back to the fork', () => {
  const p = position('entry');
  const fork = position('junction');
  for (let n = 0; n < 72 && distance(p, fork) > 0.18; n++) {
    street.move(p, 0.02, 0.09);
    assert.ok(street.level(p) > 0);
  }
  assert.ok(distance(p, fork) < 0.18);
});

test('Both directions on the service bridge and an immediate reversal remain available', () => {
  for (const direction of [-1, 1]) {
    const p = position('junction');
    const station = position(direction === 1 ? 'spring' : 'balance');
    const end = position(direction === 1 ? 'ruby' : 'dial');
    let nearest = Infinity;
    for (let i = 0; i < 100; i++) {
      street.move(p, 0.15 * direction, -0.02 * direction);
      assert.ok(street.level(p) > 0);
      nearest = Math.min(nearest, distance(p, station));
    }
    assert.ok(nearest < 0.24);
    assert.ok(distance(p, end) < 0.4);
    const previous = { ...p };
    street.move(p, -0.1 * direction, 0);
    assert.ok(direction * (previous.x - p.x) > 0.03);
  }
});

test('A wall removes inward travel but preserves a shallow sideways component', () => {
  const p = { x: -0.06, z: 0 };
  const floor = new Floor(
    3,
    0.06,
    (x, z) => (Math.abs(z) < 2 && x < 0 && x > -2 ? 0 : -1),
    undefined,
    p,
    0.7,
    0.1,
  );
  for (let i = 0; i < 40; i++) floor.move(p, 0.1, 0.013);
  assert.ok(p.x < 0);
  assert.ok(Math.abs(p.z - 0.52) < 1e-6);
  const previous = { ...p };
  floor.move(p, 1, 0);
  assert.deepEqual(p, previous);
});
