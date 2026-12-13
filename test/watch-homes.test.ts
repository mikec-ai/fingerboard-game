import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Box3, Matrix4, Vector3 } from 'three';
import { hourvale } from '../src/watch/world/hourvale.ts';
import { islandRoom } from '../src/watch/world/homes.ts';
import { furniture, type FurnitureKind } from '../src/watch/rooms/furniture.ts';
import type { Placement, RoomPlan } from '../src/watch/world/blueprint.ts';

test('Every Hourvale household has its own room and names its real occupants', () => {
  const rooms = hourvale.lookouts.filter((v) => v.room);
  assert.equal(rooms.length, 13);
  assert.equal(new Set(rooms.map((v) => JSON.stringify(v.room?.contents))).size, rooms.length);
  assert.equal(new Set(hourvale.buildings.map((b) => b.interior)).size, rooms.length);
  for (const building of hourvale.buildings) {
    const room = rooms.find((v) => v.id === building.interior);
    assert.ok(room, building.id);
    if (building.id === 'bakery') {
      assert.equal(room.room?.feature, 'reunion');
      continue;
    }
    const people = hourvale.society.residents.filter((p) => p.home === building.id);
    assert.ok(people.length > 0);
    for (const p of people) assert.ok(room.description.includes(p.name), p.name);
    assert.ok(
      people.some((p) => room.label.includes(p.name)),
      room.label,
    );
  }
});

// Measure the rendered meshes, including overhanging handles and domes.
// A conservative axis-aligned footprint also leaves room around angled chairs.
const bounds = new Map<FurnitureKind, Box3>();
function measure([kind, x, z, angle = 0, height = 0]: Placement) {
  if (!bounds.has(kind)) bounds.set(kind, new Box3().setFromObject(furniture(kind), true));
  const box = bounds
    .get(kind)!
    .clone()
    .applyMatrix4(new Matrix4().makeRotationY(angle).setPosition(x, height, z));
  return { kind, box, height };
}

function verify(room: RoomPlan, address: string) {
  const pieces = room.contents.map(measure);
  const left = -room.width / 2,
    door = room.depth / 2 - 1.347;
  const opening = new Box3(new Vector3(left, 0, door - 0.66), new Vector3(left + 1.2, 2.1, door + 0.66));
  const floor = new Box3(
    new Vector3(left + 0.21, -0.01, -room.depth / 2 + 0.21),
    new Vector3(-left, 2.8, room.depth / 2),
  );
  for (const [i, { box, kind, height }] of pieces.entries()) {
    const label = address + ' ' + kind;
    assert.ok(floor.containsBox(box), label + ' outside the walls');
    if (kind === 'rug') continue;
    assert.ok(!opening.intersectsBox(box), label + ' in the doorway');
    for (const prior of pieces.slice(0, i)) {
      if (prior.kind === 'rug' || prior.height !== height) continue;
      assert.ok(!prior.box.intersectsBox(box), label + ' overlaps ' + prior.kind);
    }
    if (!height) continue;
    const supported = pieces.some((p) => {
      if (Math.abs(p.box.max.y - height) > 0.002) return false;
      return (
        p.box.min.x <= box.min.x &&
        p.box.max.x >= box.max.x &&
        p.box.min.z <= box.min.z &&
        p.box.max.z >= box.max.z
      );
    });
    assert.ok(supported, label + ' needs a surface');
  }
}

test('The bakery and every cottage have clear thresholds, space to move and supported props', () => {
  for (const view of hourvale.lookouts) if (view.room) verify(view.room, view.id);
});

test('All three island families have nine distinct usable rooms', () => {
  const plans = new Set<string>();
  for (const theme of ['stars', 'bloom', 'tide'] as const) {
    for (let i = 0; i < 9; i++) {
      const plan = islandRoom(theme, i);
      verify(plan, theme + ' ' + i);
      plans.add(JSON.stringify(plan.contents));
    }
  }
  assert.equal(plans.size, 27);
});
