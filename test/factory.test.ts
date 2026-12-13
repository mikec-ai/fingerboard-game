import assert from 'node:assert/strict';
import { test } from 'node:test';
import { AmberCharge, descent, levels, shoot } from '../src/factory/physics.ts';

test('Amber stores a single rolling impact and releases its speed once', () => {
  const charge = new AmberCharge();
  assert.equal(charge.release(), 0);
  assert.equal(descent(0).speed, 0);
  assert.equal(descent(1).done, false);
  const impact = descent(1.2);
  assert.equal(impact.done, true);
  assert.deepEqual(descent(10), impact);
  assert.ok(Math.abs(impact.x + 2.3) < 1e-10 && Math.abs(impact.y - 0.3) < 1e-10);
  const physicalSpeed = impact.speed * 3 * 0.04;
  const potentialPerMass = 9.81 * 1.18 * 0.04;
  assert.ok(Math.abs(0.7 * physicalSpeed ** 2 - potentialPerMass) < 1e-10);
  charge.capture(impact.speed);
  charge.capture(impact.speed * 2);
  assert.equal(charge.speed, impact.speed);
  assert.equal(charge.release(), impact.speed);
  assert.equal(charge.release(), 0);
  assert.deepEqual(shoot(levels[0], 0, charge.speed, 1), { ...levels[0].ball, hit: false, done: true });
});

test('all bell layouts accept the geometric target cone and stop at first contact', () => {
  const speed = descent(2).speed;
  for (const level of levels) {
    const x = level.bell.x - level.ball.x;
    const z = level.bell.z - level.ball.z;
    const center = Math.atan2(z, x);
    const radius = 0.82 + 0.30;
    const halfAngle = Math.asin(radius / Math.hypot(x, z));
    for (let step = -720; step <= 720; step++) {
      const offset = step * Math.PI / 720;
      const shot = shoot(level, center + offset, speed, 10);
      assert.equal(shot.done, true);
      assert.equal(shot.hit, Math.abs(offset) <= halfAngle);
      if (shot.hit) {
        const distance = Math.hypot(shot.x - level.bell.x, shot.z - level.bell.z);
        assert.ok(Math.abs(distance - radius) < 1e-9);
      }
    }
    const impactTime = (Math.hypot(x, z) - radius) / speed;
    assert.equal(shoot(level, center, speed, impactTime - 0.001).hit, false);
    assert.deepEqual(shoot(level, center, speed, impactTime + 0.001), shoot(level, center, speed, 10));
  }
});
