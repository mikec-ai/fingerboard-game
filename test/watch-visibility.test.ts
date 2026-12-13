import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as T from 'three';
import { visibility, reachesView } from '../src/watch/render/visibility.ts';

// Each patch spans one compact cluster of triangles. The center is visible.
// The left patch casts into frame. The right one cannot.
function streetCase(indexed: boolean) {
  const panel = new T.PlaneGeometry(0.36, 0.4, 24, 24);
  const base = panel.toNonIndexed();
  const g = new T.BufferGeometry();
  const xyz: number[] = [];
  for (const x of [4, -4, 0]) {
    const patch = base.clone().translate(x, 0, 0);
    xyz.push(...patch.getAttribute('position').array);
  }
  g.setAttribute('position', new T.Float32BufferAttribute(xyz, 3));
  if (indexed) g.setIndex(Array.from({ length: xyz.length / 3 }, (_, i) => i));
  const blocks = new T.Mesh(g, new T.MeshBasicMaterial({ side: T.DoubleSide }));
  blocks.castShadow = true;
  const street = new T.Group().add(blocks);
  const sun = new T.DirectionalLight();
  sun.position.set(-10, 1, 0);
  sun.castShadow = true;
  const camera = new T.PerspectiveCamera(30, 1, 0.1, 15);
  camera.position.set(0, 0, 4);
  camera.updateMatrixWorld();
  const scene = new T.Scene().add(street, sun);
  const count = (shadow: boolean) => {
    const before = shadow ? blocks.onBeforeShadow : blocks.onBeforeRender;
    const after = shadow ? blocks.onAfterShadow : blocks.onAfterRender;
    // Exercise the same range changes as the renderer's callbacks.
    Reflect.apply(before, blocks, []);
    const size = blocks.geometry.drawRange.count;
    Reflect.apply(after, blocks, []);
    return size;
  };
  return { blocks, street, sun, camera, scene, count, patchSize: xyz.length / 9 };
}

for (const indexed of [false, true])
  test('Spatial batches keep complete topology during picks and trim both passes, indexed=' + indexed, () => {
    const { blocks, street, sun, camera, scene, count, patchSize } = streetCase(indexed);
    const cull = visibility(scene);
    cull(camera);
    assert.equal(count(false), patchSize);
    assert.equal(count(true), 2 * patchSize);
    assert.equal(blocks.geometry.drawRange.count, Infinity);
    const indices = blocks.geometry.index!;
    assert.equal(new Set(indices.array).size, patchSize * 3);
    const picker = new T.Raycaster(new T.Vector3(4, 0, 4), new T.Vector3(0, 0, -1));
    assert.ok(picker.intersectObject(street, true).length > 0);
    assert.deepEqual(indices.updateRanges, [{ start: 0, count: patchSize * 2 }]);
    const stamp = indices.version;
    cull(camera);
    assert.equal(indices.version, stamp);
    sun.position.x = 10;
    cull(camera);
    assert.equal(count(true), 2 * patchSize);
    assert.ok(indices.version > stamp);
    camera.position.z = 22;
    camera.far = 50;
    camera.updateMatrixWorld();
    camera.updateProjectionMatrix();
    cull(camera);
    assert.equal(count(false), 3 * patchSize);
    assert.deepEqual(indices.updateRanges, [{ start: 0, count: patchSize * 3 }]);
  });

test('Shared and custom geometry retain original buffers and callbacks', () => {
  for (const kind of ['clone', 'hook', 'customPick', 'dynamic', 'transparent', 'groups']) {
    const { blocks, scene, camera } = streetCase(false);
    if (kind === 'clone') scene.add(blocks.clone());
    if (kind === 'hook') blocks.onBeforeRender = () => {};
    if (kind === 'customPick') blocks.raycast = () => {};
    if (kind === 'dynamic') blocks.geometry.getAttribute('position').setUsage(T.DynamicDrawUsage);
    if (kind === 'transparent') blocks.material.transparent = true;
    if (kind === 'groups') blocks.geometry.addGroup(0, 300, 0);
    const original = blocks.onBeforeRender;
    visibility(scene)(camera);
    assert.equal(blocks.onBeforeRender, original);
    assert.equal(blocks.geometry.index, null);
  }
});

test('Offscreen shadow casters stay present when their shadows reach a shifted viewport', () => {
  const { camera } = streetCase(false);
  camera.setViewOffset(390, 844, 0, 120, 390, 844);
  const view = new T.Frustum().setFromProjectionMatrix(
    new T.Matrix4().multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse),
  );
  const box = new T.Box3();
  for (let i = 0; i < 130; i++) {
    const ray = new T.Vector3(Math.sin(i), -0.05 - Math.cos(i) ** 2, Math.cos(i)).normalize();
    const receiver = new T.Vector3(0.95 * Math.sin(i * 1.15), 0.94 * Math.sin(i * 2.43), 0.96).unproject(
      camera,
    );
    const center = receiver.clone().addScaledVector(ray, -7);
    box.setFromCenterAndSize(center, new T.Vector3(0.3, 0.2, 0.3));
    assert.ok(reachesView(box, view, ray));
  }
});

test('A second shadow source keeps all offscreen casters and transformed scenes update in world space', () => {
  const { blocks, street, camera, scene, count, patchSize } = streetCase(true);
  const fill = new T.PointLight();
  fill.castShadow = true;
  scene.add(fill);
  const cull = visibility(scene);
  cull(camera);
  assert.equal(count(false), patchSize);
  assert.equal(count(true), 3 * patchSize);
  street.position.x = 12;
  cull(camera);
  assert.equal(count(false), 0);
  assert.equal(count(true), 3 * patchSize);
  camera.position.x = 12;
  camera.updateMatrixWorld();
  cull(camera);
  assert.equal(count(false), patchSize);
  assert.equal(blocks.geometry.drawRange.count, Infinity);
});

test('Raycasts skip unrelated triangles while reaching offscreen batches through a moving parent', () => {
  const { blocks, street, camera, scene } = streetCase(true);
  const cull = visibility(scene);
  cull(camera);
  const get = blocks.getVertexPosition.bind(blocks);
  let visits = 0;
  blocks.getVertexPosition = (i, p) => {
    visits++;
    return get(i, p);
  };
  for (const move of [-4, 4, 0]) {
    street.position.set(move, 0, 1);
    street.rotation.y = move / 8;
    cull(camera);
    for (const x of [4, 0, -4]) {
      const target = new T.Vector3(x + 0.123, 0.073, 0).applyMatrix4(street.matrixWorld);
      const origin = new T.Vector3().copy(target).add(new T.Vector3(0, 0, 3));
      const ray = new T.Raycaster(origin, new T.Vector3(0, 0, -1));
      const expected: T.Intersection[] = [];
      T.Mesh.prototype.raycast.call(blocks, ray, expected);
      const full = visits;
      visits = 0;
      const hits = ray.intersectObject(blocks);
      assert.equal(hits.length, 1);
      assert.deepEqual(hits[0].point, expected[0].point);
      assert.equal(hits[0].faceIndex, expected[0].faceIndex);
      assert.ok(visits <= full / 3);
      assert.deepEqual(blocks.geometry.drawRange, { start: 0, count: Infinity });
      visits = 0;
    }
  }
});

test('A shadow must reach the view before it passes below the bench', () => {
  const { camera } = streetCase(false);
  const view = new T.Frustum().setFromProjectionMatrix(
    new T.Matrix4().multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse),
  );
  const box = new T.Box3().setFromCenterAndSize(new T.Vector3(-8, 0, 0), new T.Vector3(0.3, 0.3, 0.3));
  const ray = new T.Vector3(1, -0.14, 0).normalize();
  assert.equal(reachesView(box, view, ray), true);
  assert.equal(reachesView(box, view, ray, -2), true);
  assert.equal(reachesView(box, view, ray, -0.1), false);
});

test('Late gallery parts track their pivot and the shell can travel to a nested watch', () => {
  const { blocks, scene, street, camera, sun, count, patchSize } = streetCase(true);
  const cull = visibility(scene);
  cull(camera);
  const partition = blocks.geometry.index;
  const gear = new T.Mesh(new T.PlaneGeometry(0.2, 0.2));
  gear.castShadow = true;
  const pivot = new T.Group().add(gear);
  const shadowLens = new T.OrthographicCamera(-10, 10, 10, -10, 0.1, 20);
  shadowLens.position.z = 4;
  shadowLens.updateMatrixWorld();
  const shadow = new T.Frustum().setFromProjectionMatrix(
    new T.Matrix4().multiplyMatrices(shadowLens.projectionMatrix, shadowLens.matrixWorldInverse),
  );
  scene.add(pivot);
  pivot.position.x = 4;
  cull(camera);
  assert.equal(gear.intersectsFrustum(shadow), false);
  pivot.position.x = -4;
  cull(camera);
  assert.equal(gear.intersectsFrustum(shadow), true);
  const next = new T.Scene().add(street, sun);
  camera.position.x = 12;
  camera.updateMatrixWorld();
  visibility(next)(camera);
  assert.equal(count(false), 0);
  assert.equal(blocks.geometry.index, partition);
  camera.position.x = 0;
  camera.updateMatrixWorld();
  visibility(next)(camera);
  assert.equal(count(false), patchSize);
});
