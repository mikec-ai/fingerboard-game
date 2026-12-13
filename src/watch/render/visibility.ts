import * as T from 'three';

// A village is merged by finish to keep the draw count down. Subdivide
// the *indices* of big batches so a street portrait still uses one draw
// per finish. Bounds enclose complete triangles, even across cell lines.
const cellWidth = 1.1;
const shadowMargin = 0.22;
const main = 0,
  shadow = 1,
  outside = 2;

function partition(geometry: T.BufferGeometry) {
  const cells = new Map<string, { box: T.Box3; indices: number[] }>();
  const position = geometry.getAttribute('position');
  const index = geometry.getIndex();
  const a = new T.Vector3(),
    b = new T.Vector3(),
    c = new T.Vector3();
  const cell = (sum: number) => Math.floor(sum / (3 * cellWidth));
  const count = index?.count ?? position.count;
  for (let t = 0; t < count; t += 3) {
    const i = index ? index.getX(t) : t;
    const j = index ? index.getX(t + 1) : t + 1;
    const k = index ? index.getX(t + 2) : t + 2;
    a.fromBufferAttribute(position, i);
    b.fromBufferAttribute(position, j);
    c.fromBufferAttribute(position, k);
    const key = cell(a.x + b.x + c.x) + ',' + cell(a.z + b.z + c.z);
    let bin = cells.get(key);
    if (!bin) cells.set(key, (bin = { box: new T.Box3(), indices: [] }));
    bin.box.expandByPoint(a).expandByPoint(b).expandByPoint(c);
    bin.indices.push(i, j, k);
  }
  const ArrayType = position.count >= 65535 ? Uint32Array : Uint16Array;
  const packed = new T.BufferAttribute(new ArrayType(count), 1).setUsage(T.DynamicDrawUsage);
  // Copy every triangle exactly once. Raycasts and the street height map
  // can inspect the entire town between renders, including offscreen roofs.
  geometry.setIndex(packed);
  let offset = 0;
  const bins = Array.from(cells.values(), ({ box, indices }) => {
    packed.array.set(indices, offset);
    offset += indices.length;
    return { box, indices: new ArrayType(indices), pass: main };
  });
  return { bins, packed };
}

// Sweep the box along the direction of the sunlight. Each frustum half-space
// constrains the range of travel that could reach the view. Only reject the
// caster if the intervals do not overlap. Keep extra room for shadow filtering.
export function reachesView(box: T.Box3, frustum: T.Frustum, ray: T.Vector3) {
  let near = 0,
    far = Infinity;
  for (const plane of frustum.planes) {
    const n = plane.normal;
    const distance =
      n.x * (n.x < 0 ? box.min.x : box.max.x) +
      n.y * (n.y < 0 ? box.min.y : box.max.y) +
      n.z * (n.z < 0 ? box.min.z : box.max.z) +
      plane.constant +
      shadowMargin;
    const slope = n.dot(ray);
    if (slope > 0) near = Math.max(near, -distance / slope);
    else if (slope < 0) far = Math.min(far, -distance / slope);
    else if (distance < 0) return false;
    if (near > far) return false;
  }
  return true;
}

function batchVisibility(mesh: T.Mesh) {
  const geometry = mesh.geometry;
  const { bins, packed } = partition(geometry);
  const box = new T.Box3();
  let mainCount = packed.count,
    shadowCount = packed.count;
  mesh.onBeforeRender = () => geometry.setDrawRange(0, mainCount);
  mesh.onBeforeShadow = () => geometry.setDrawRange(0, shadowCount);
  mesh.onAfterRender = mesh.onAfterShadow = () => geometry.setDrawRange(0, Infinity);
  return (view: T.Frustum, ray: T.Vector3 | undefined) => {
    mesh.updateWorldMatrix(true, false);
    let changed = false;
    for (const bin of bins) {
      box.copy(bin.box).applyMatrix4(mesh.matrixWorld);
      const pass = view.intersectsBox(box)
        ? main
        : mesh.castShadow && (!ray || reachesView(box, view, ray))
          ? shadow
          : outside;
      if (bin.pass !== pass) {
        bin.pass = pass;
        changed = true;
      }
    }
    if (!changed) return;
    let offset = 0;
    for (const pass of [main, shadow, outside]) {
      for (const bin of bins) {
        if (bin.pass !== pass) continue;
        packed.array.set(bin.indices, offset);
        offset += bin.indices.length;
      }
      if (pass === main) mainCount = offset;
      if (pass === shadow) shadowCount = offset;
    }
    // Only the first two sections reach the GPU. The rest remain available
    // for CPU raycasts. Replace pending ranges if Three skipped this mesh.
    packed.clearUpdateRanges();
    if (shadowCount > 0) {
      packed.addUpdateRange(0, shadowCount);
      packed.needsUpdate = true;
    }
  };
}

// Only large, opaque, rigid batches with exclusive buffers are eligible.
// Leave bespoke draw ranges, callbacks and deformation to their owners.
function canPartition(mesh: T.Mesh) {
  if (mesh instanceof T.SkinnedMesh || mesh instanceof T.InstancedMesh || mesh instanceof T.BatchedMesh)
    return false;
  const g = mesh.geometry;
  if (
    Array.isArray(mesh.material) ||
    mesh.material.transparent ||
    g.groups.length ||
    g.drawRange.start ||
    g.drawRange.count !== Infinity ||
    g.morphAttributes.position ||
    !g.hasAttribute('position')
  )
    return false;
  const hooks = T.Object3D.prototype;
  if (
    mesh.onBeforeRender !== hooks.onBeforeRender ||
    mesh.onBeforeShadow !== hooks.onBeforeShadow ||
    mesh.onAfterRender !== hooks.onAfterRender ||
    mesh.onAfterShadow !== hooks.onAfterShadow
  )
    return false;
  const count = g.index?.count ?? g.getAttribute('position').count;
  if (count < 9000 || count % 3 !== 0) return false;
  if (!g.boundingSphere) g.computeBoundingSphere();
  return g.boundingSphere!.radius >= 2;
}

// Build once per exterior after lighting and batching. Call with the final
// camera matrices before drawing the scene. No extra meshes or draw calls.
export function visibility(village: T.Group, scene: T.Scene) {
  const used = new Map<T.BufferGeometry, T.Mesh | null>();
  const lights: T.Light[] = [];
  scene.traverse((obj) => {
    if (obj instanceof T.Light && obj.castShadow) lights.push(obj);
    if (obj instanceof T.Mesh) used.set(obj.geometry, used.has(obj.geometry) ? null : obj);
  });
  // Other lighting rigs keep all offscreen shadows.
  const sun = lights.length === 1 && lights[0] instanceof T.DirectionalLight ? lights[0] : undefined;
  const targets: ReturnType<typeof batchVisibility>[] = [];
  village.traverse((mesh) => {
    if (mesh instanceof T.Mesh && used.get(mesh.geometry) === mesh && canPartition(mesh))
      targets.push(batchVisibility(mesh));
  });
  const view = new T.Frustum(),
    vp = new T.Matrix4();
  const ray = new T.Vector3(),
    from = new T.Vector3();
  return (camera: T.PerspectiveCamera) => {
    view.setFromProjectionMatrix(vp.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
    if (sun) sun.target.getWorldPosition(ray).sub(sun.getWorldPosition(from)).normalize();
    for (const update of targets) update(view, sun ? ray : undefined);
  };
}
