import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as T from 'three';
import { register } from '../src/watch/mechanism/register.ts';

test('Three physical pointers agree with village time, including fractional seconds and midnight', () => {
  const { group, update } = register();
  const hour = group.getObjectByName('Hour')!,
    minute = group.getObjectByName('Minute')!,
    second = group.getObjectByName('Second')!;
  const tip = (hand: T.Object3D) => new T.Vector3(0, 0, -1).applyQuaternion(hand.quaternion);
  const points = (hand: T.Object3D, x: number, z: number) =>
    assert.ok(tip(hand).distanceTo(new T.Vector3(x, 0, z)) < 1e-8, hand.name);
  update(1440 * 17 + 180);
  points(hour, 1, 0);
  points(minute, 0, -1);
  points(second, 0, -1);
  update(390.75);
  points(second, -1, 0);
  const angle = (30.75 / 60) * Math.PI * 2;
  points(minute, Math.sin(angle), -Math.cos(angle));
  const h = angle / 12 + Math.PI;
  points(hour, Math.sin(h), -Math.cos(h));
  update(1440 * 91);
  for (const hand of [hour, minute, second]) points(hand, 0, -1);
});

test('Register fits the clearance above the works with independent layers for all three hands', () => {
  const { group } = register();
  const bbox = new T.Box3().setFromObject(group);
  assert.ok(bbox.min.y > 0.14 && bbox.max.y < 0.95);
  group.traverse((node) => {
    if (!(node instanceof T.Mesh)) return;
    const p = node.geometry.getAttribute('position');
    for (let n = 0; n < p.count; n++) {
      assert.ok(Math.hypot(p.getX(n), p.getZ(n)) <= 2.38);
    }
  });
  const [h, m, s] = ['Hour', 'Minute', 'Second'].map((name) =>
    new T.Box3().setFromObject(group.getObjectByName(name)!),
  );
  assert.ok(h.max.y < m.min.y && m.max.y < s.min.y);
});
