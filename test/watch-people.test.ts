import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as T from 'three';
import { villagers } from '../src/watch/people.ts';
import { Village } from '../src/watch/sim.ts';

function visible(group: T.Group) {
  return group.children.filter((c): c is T.SkinnedMesh => c instanceof T.SkinnedMesh && c.visible);
}
function triangles(mesh: T.SkinnedMesh) {
  return Math.min(mesh.geometry.drawRange.count, mesh.geometry.index!.count) / 3;
}

test('Street clothing and detailed portraits share poses across zoom, sleep and pause', () => {
  const village = new Village();
  const crowd = villagers(village.people.length);
  const camera = new T.PerspectiveCamera(40, 1, 0.1, 100);
  camera.position.set(0, 35, 40);
  camera.lookAt(0, 0, 0);
  camera.updateMatrixWorld();
  crowd.update(village.people, 0, camera);
  const distant = visible(crowd.group);
  assert.equal(distant.length, 1);
  const count = triangles(distant[0]);
  assert.ok(count < 60000, 'crowd renders ' + count + ' triangles');
  const person = village.people[0];
  camera.position.set(person.x, 0.3, person.z + 1);
  camera.lookAt(person.x, 0.2, person.z);
  camera.updateMatrixWorld();
  crowd.update(village.people, 0, camera);
  const close = visible(crowd.group);
  assert.ok(close.length > 1 && close.length <= 5);
  const figure = close.find((m) => m.name === person.name)!;
  assert.ok(figure);
  assert.equal(figure.skeleton, distant[0].skeleton);
  assert.ok(triangles(figure) < 17000);
  const { skinIndex, skinWeight } = figure.geometry.attributes;
  for (let i = 0; i < skinIndex.count; i++) {
    assert.ok(skinIndex.getX(i) < figure.skeleton.bones.length);
    assert.ok(skinIndex.getY(i) < figure.skeleton.bones.length);
    assert.ok(Math.abs(skinWeight.getX(i) + skinWeight.getY(i) - 1) < 1e-6);
  }
  crowd.update(village.people, 0);
  assert.equal(visible(crowd.group).length, 1);
  assert.equal(triangles(distant[0]), count);
  crowd.update(village.people, 0, camera);
  assert.equal(
    visible(crowd.group).find((m) => m.name === person.name),
    figure,
  );
  village.advance(420);
  crowd.update(village.people, 210, camera);
  assert.equal(visible(crowd.group).length, 0);
});

test('Scaled room figures stand on the floor and turn toward their companion', () => {
  const players = [
    { name: 'Nell', job: 'Baker', walking: false, x: 0, z: 0, yaw: 0.8 },
    { name: 'Rosa', job: 'Bell keeper', walking: false, x: 1, z: 0, yaw: -0.6 },
  ];
  const cast = villagers(players.length);
  cast.group.scale.setScalar(3.5);
  cast.update(players, 0);
  cast.group.updateMatrixWorld(true);
  for (const [i, person] of visible(cast.group).entries()) {
    assert.equal(cast.facing(i), players[i].yaw);
    person.computeBoundingBox();
    const b = person.boundingBox!;
    assert.ok(Math.abs(b.min.y) < 0.005);
    assert.ok(b.max.y > 0.35 && b.max.y < 0.47);
    assert.ok(b.min.x > players[i].x - 0.13 && b.max.x < players[i].x + 0.13);
  }
});

test('A stride bends the knee without drifting on a paused frame', () => {
  const cast = villagers(1);
  const person = { name: 'Otto', job: 'Miller', walking: true, x: 0, z: 0 };
  cast.update([person], 0);
  const knee = cast.group.getObjectByName('Knee')!;
  const rest = knee.rotation.x;
  person.z += 0.117;
  cast.update([person], 0.13);
  const swing = knee.rotation.x;
  assert.ok(swing > rest);
  cast.update([person], 0.13);
  assert.equal(knee.rotation.x, swing);
});

test('The framed villager keeps a portrait when a crowd passes closer to the camera', () => {
  const cast = villagers(6);
  const people = [-0.72, -0.61, -0.5, 0.51, 0.63, 0].map((x, i) => ({
    name: 'Walker ' + i,
    job: 'Gardener',
    walking: false,
    x,
    z: i === 5 ? 0 : 0.35,
  }));
  const camera = new T.PerspectiveCamera(40, 1.4, 0.1, 100);
  camera.position.set(0, 0.214, 2);
  camera.lookAt(0, 0.214, 0);
  camera.updateMatrixWorld();
  cast.update(people, 0, camera);
  const actors = visible(cast.group);
  assert.equal(actors.length, 5);
  assert.ok(actors.some((m) => m.name === 'Walker 5'));
});
