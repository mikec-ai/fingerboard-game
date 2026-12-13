import assert from 'node:assert/strict';
import { test } from 'node:test';
import { head, type Portrait } from '../src/watch/people/head.ts';
import { surface } from '../src/watch/people/surface.ts';

function inspect(profile: Portrait, detailed: boolean) {
  const g = head(profile, detailed);
  const { position, normal, surface: finish } = g.attributes;
  const tips = [0, 0];
  assert.ok(g.getIndex()!.count / 3 <= (detailed ? 5000 : 500));
  for (let i = 0; i < position.count; i++) {
    const length = Math.hypot(normal.getX(i), normal.getY(i), normal.getZ(i));
    assert.ok(Math.abs(1 - length) < 1e-5, 'invalid normal on ' + profile.tool);
    if (finish.getX(i) !== surface.reticle) continue;
    const side = Number(position.getX(i) > 0);
    tips[side] = Math.max(tips[side], position.getZ(i));
  }
  g.computeBoundingBox();
  return { tips, bounds: g.boundingBox! };
}

test('The same trade silhouette and longer loupe survive the change to portrait scale', () => {
  const tools = ['wheel', 'oil', 'watch', 'blank', 'bell'] as const;
  for (const [id, tool] of tools.entries()) {
    const profile = { id, job: 'Keeper', hat: 0x0c3942, trim: 0xb9662f, tool };
    const street = inspect(profile, false);
    const close = inspect(profile, true);
    assert.ok(street.bounds.min.distanceTo(close.bounds.min) < 0.035);
    assert.ok(street.bounds.max.distanceTo(close.bounds.max) < 0.035);
    assert.ok(Math.abs(street.tips[0] - street.tips[1]) > 0.09);
    for (const side of [0, 1]) {
      assert.ok(Math.abs(street.tips[side] - close.tips[side]) < 0.015);
    }
  }
});
