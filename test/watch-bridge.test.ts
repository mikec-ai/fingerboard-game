import { railway } from '../src/watch/rail.ts';
import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as T from 'three';
import { bridge, driven } from '../src/watch/mechanism/bridge.ts';
import { movement } from '../src/watch/world/movement.ts';
import { shaft } from '../src/watch/world/instrument.ts';

test('Both compound arbors mesh tooth-to-gap throughout the input turn', () => {
  for (const s of [-1, 1]) {
    const first = (s * Math.PI) / 2,
      second = s > 0 ? 0 : Math.PI;
    const output = (angle: number) => driven(driven(angle, first, 32, 10), second, 20, 9);
    const turns = (output(2 * Math.PI) - output(0)) / (2 * Math.PI);
    assert.ok(Math.abs(turns - 64 / 9) < 1e-12);
    for (let i = 0; i < 32; ++i) {
      const input = first - (i * 2 * Math.PI) / 32;
      const arbor = driven(input, first, 32, 10);
      assert.ok(Math.abs(Math.cos(10 * (first + Math.PI - arbor)) + 1) < 1e-10);
    }
    for (let i = 0; i < 20; ++i) {
      const input = second - (i * 2 * Math.PI) / 20;
      const arbor = driven(input, second, 20, 9);
      assert.ok(Math.abs(Math.cos(9 * (second + Math.PI - arbor)) + 1) < 1e-10);
    }
  }
});

test('The wheel train fits its mounting and follows the underlying shaft at any time', () => {
  const part = bridge();
  const axle = shaft(movement, 'gears');
  const v = new T.Vector3();
  let draws = 0;
  part.group.updateMatrixWorld(true);
  part.group.traverse((o) => {
    if (!(o instanceof T.Mesh)) return;
    draws++;
    const pos = o.geometry.getAttribute('position');
    for (let i = 0; i < pos.count; i++) {
      v.fromBufferAttribute(pos, i).applyMatrix4(o.matrixWorld);
      assert.ok(Math.hypot(v.x, v.z) < 1.88 && v.y > 0.13 && v.y < 0.88, o.name);
    }
  });
  assert.ok(draws <= 7);
  const centre = part.group.getObjectByName('Centre wheel · 32')!;
  for (const seconds of [0, 5, 112, 390, 1723]) {
    const angle = axle.rotation((seconds * Math.PI * 2) / movement.secondsPerTurn);
    part.update(angle);
    assert.ok(Math.abs(angle - (centre.rotation.y + part.group.rotation.y)) < 1e-9);
  }
});

// Include the sideways reach of rail, ties and bodywork, not just the gauge.
// Sample the actual carriage poses over a complete circuit in normal service.
test('All three carriages clear the elevated machinery around the rim', () => {
  const train = railway();
  const heads = [
    ['spring', 2.4],
    ['gears', 1.88],
    ['dial', 2.38],
  ] as const;
  const obstacles = heads.map(([part, r]) => ({ ...shaft(movement, part), r, part, min: Infinity }));
  for (let i = 0; i <= 2048; i++) {
    train.update((i * 65) / 2048);
    for (const car of train.centers) {
      for (const head of obstacles) {
        head.min = Math.min(head.min, Math.hypot(car.x - head.x, car.z - head.z) - head.r);
      }
    }
  }
  for (const head of obstacles)
    assert.ok(head.min > 0.6, head.part + ' has insufficient track clearance: ' + head.min);
});
