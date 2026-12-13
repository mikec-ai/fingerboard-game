import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as T from 'three';
import { barrel } from '../src/watch/mechanism/barrel.ts';
import { mainspring } from '../src/watch/mechanism/barrel/spring.ts';

test('A click advances the winding train independently of the going barrel', () => {
  const mechanism = barrel(48);
  const part = (name: string) => mechanism.group.getObjectByName(name)!;
  const ratchet = part('Sunburst ratchet');
  const crown = part('Crown wheel');
  const drum = part('Open barrel and retaining stud');
  const start = crown.rotation.y;
  mechanism.update(12, 1, 76);
  assert.equal(drum.rotation.y, -Math.PI / 2);
  assert.equal(part('Tempered mainspring').rotation.y, drum.rotation.y);
  assert.equal(ratchet.rotation.y, -Math.PI / 5);
  assert.ok(Math.abs(crown.rotation.y - start + ratchet.rotation.y * 2) < 1e-10);
  const stop = ratchet.rotation.y;
  mechanism.update(24, 1, 73);
  assert.equal(ratchet.rotation.y, stop);
  assert.equal(drum.rotation.y, -Math.PI);
  let triangles = 0;
  for (const child of mechanism.group.children) {
    assert.ok(child instanceof T.Mesh);
    const g = child.geometry;
    triangles += (g.index?.count ?? g.getAttribute('position').count) / 3;
  }
  assert.ok(triangles < 19500);
  assert.ok(mechanism.group.children.length <= 8);
});

test('The barrel bridle stays fixed and the steel tape retains length across the reserve range', () => {
  const spring = mainspring();
  const positions = spring.strip.geometry.getAttribute('position');
  const center = (i: number) =>
    new T.Vector3()
      .fromBufferAttribute(positions, 6 * i + 2)
      .lerp(new T.Vector3().fromBufferAttribute(positions, 6 * i + 3), 0.5);
  const last = positions.count / 6 - 1;
  const anchor = center(last);
  let baseline = 0;
  for (const extra of [0, -0.58, -0.3, 0.3, 0.58]) {
    spring.flex(extra);
    assert.equal(positions, spring.strip.geometry.getAttribute('position'));
    let previous = center(0),
      length = 0,
      radius = 0;
    for (let i = 1; i <= last; i++) {
      const next = center(i);
      length += next.distanceTo(previous);
      previous = next;
      const r = Math.hypot(next.x, next.z);
      assert.ok(r > radius && r <= 1.821);
      radius = r;
    }
    assert.ok(anchor.distanceTo(previous) < 1e-6);
    if (!extra) baseline = length;
    assert.ok(Math.abs(length / baseline - 1) < 0.001);
  }
});
