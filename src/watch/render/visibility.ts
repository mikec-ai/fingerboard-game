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
    box.expandByScalar(1e-6);
    const start = offset;
    offset += indices.length;
    return { box, indices: new ArrayType(indices), pass: main, start };
  });
  return { bins, packed };
}

// Sweep the box along the direction of the sunlight. Each frustum half-space
// constrains the range of travel that could reach the view. Only reject the
// caster if the intervals do not overlap. Keep extra room for shadow filtering.
export function reachesView(box: T.Box3, frustum: T.Frustum, ray: T.Vector3, floor = -Infinity) {
  // Discard a shadow that reaches the frustum only below the workbench.
  // No part of the watch can receive it there.
  let near = 0,
    far = ray.y < 0 ? Math.max(0, (box.max.y + shadowMargin - floor) / -ray.y) : Infinity;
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
  // A tap previously tested every triangle on the island. Use the same
  // boxes to visit just those spans that the local ray can actually hit.
  // Include offscreen bins, since the camera may have moved since drawing.
  const inverse = new T.Matrix4();
  const local = new T.Ray();
  mesh.raycast = (caster, hits) => {
    local.copy(caster.ray).applyMatrix4(inverse.copy(mesh.matrixWorld).invert());
    try {
      for (const bin of bins) {
        if (!local.intersectsBox(bin.box)) continue;
        geometry.setDrawRange(bin.start, bin.indices.length);
        T.Mesh.prototype.raycast.call(mesh, caster, hits);
      }
    } finally {
      geometry.setDrawRange(0, Infinity);
    }
  };
  mesh.intersectsFrustum = (frustum) => shadowCount > 0 && frustum.intersectsObject(mesh);
  mesh.onBeforeRender = () => geometry.setDrawRange(0, mainCount);
  mesh.onBeforeShadow = () => geometry.setDrawRange(0, shadowCount);
  mesh.onAfterRender = mesh.onAfterShadow = () => geometry.setDrawRange(0, Infinity);
  return (view: T.Frustum, ray: T.Vector3 | undefined, floor: number) => {
    mesh.updateWorldMatrix(true, false);
    let changed = false;
    for (const bin of bins) {
      box.copy(bin.box).applyMatrix4(mesh.matrixWorld);
      const pass = view.intersectsBox(box)
        ? main
        : mesh.castShadow && (!ray || reachesView(box, view, ray, floor))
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
        if (bin.start !== offset) packed.array.set(bin.indices, offset);
        bin.start = offset;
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

// Only opaque, rigid batches with exclusive buffers are eligible.
// Leave bespoke draw ranges, callbacks and deformation to their owners.
function rigid(mesh: T.Mesh) {
  if (mesh instanceof T.SkinnedMesh || mesh instanceof T.InstancedMesh || mesh instanceof T.BatchedMesh)
    return false;
  const g = mesh.geometry;
  const positions = g.getAttribute('position');
  if (
    Array.isArray(mesh.material) ||
    mesh.material.transparent ||
    g.groups.length ||
    g.drawRange.start ||
    g.drawRange.count !== Infinity ||
    g.morphAttributes.position ||
    !mesh.frustumCulled ||
    !positions ||
    (positions instanceof T.InterleavedBufferAttribute ? positions.data : positions).usage !==
      T.StaticDrawUsage
  )
    return false;
  const hooks = T.Object3D.prototype;
  return (
    mesh.raycast === T.Mesh.prototype.raycast &&
    mesh.intersectsFrustum === T.Mesh.prototype.intersectsFrustum &&
    mesh.onBeforeRender === hooks.onBeforeRender &&
    mesh.onBeforeShadow === hooks.onBeforeShadow &&
    mesh.onAfterRender === hooks.onAfterRender &&
    mesh.onAfterShadow === hooks.onAfterShadow
  );
}

// A mechanism may contain dozens of small, independently moving parts.
// Reject complete parts from the shadow pass when even their projected
// shadows miss the view. Their true world bounds move with their pivots.
function partVisibility(mesh: T.Mesh) {
  const geometry = mesh.geometry;
  if (!geometry.boundingBox) geometry.computeBoundingBox();
  const box = new T.Box3();
  let needed = true;
  mesh.intersectsFrustum = (frustum) =>
    needed && frustum.intersectsObject(mesh) && frustum.intersectsBox(box);
  return (view: T.Frustum, ray: T.Vector3 | undefined, floor: number) => {
    mesh.updateWorldMatrix(true, false);
    box.copy(geometry.boundingBox!).applyMatrix4(mesh.matrixWorld);
    needed = !ray || view.intersectsBox(box) || reachesView(box, view, ray, floor);
  };
}

type Update = ReturnType<typeof batchVisibility>;
// The movement is reused when entering another watch. Share its partition
// without keeping a reference to the old town, lights or camera.
const prepared = new WeakMap<T.Mesh, Update>();

function prepare(mesh: T.Mesh) {
  const known = prepared.get(mesh);
  if (known) return known;
  if (!rigid(mesh)) return;
  const g = mesh.geometry;
  const count = g.index?.count ?? g.getAttribute('position').count;
  if (!g.boundingSphere) g.computeBoundingSphere();
  const large = count >= 9000 && count % 3 === 0 && g.boundingSphere!.radius >= 2;
  if (!large && !mesh.castShadow) return;
  const update = large ? batchVisibility(mesh) : partVisibility(mesh);
  prepared.set(mesh, update);
  return update;
}

// The walking gallery and workshop are mounted lazily. Recheck ownership
// when groups join or leave the exterior, never while just panning.
export function visibility(scene: T.Scene, floor = -Infinity) {
  const targets: Update[] = [];
  let sun: T.DirectionalLight | undefined;
  let roots: T.Object3D[] = [];
  function collect() {
    const used = new Map<T.BufferGeometry, T.Mesh | null>();
    const lights: T.Light[] = [];
    roots = scene.children.slice();
    scene.traverse((obj) => {
      if (obj instanceof T.Light && obj.castShadow) lights.push(obj);
      if (obj instanceof T.Mesh) used.set(obj.geometry, used.has(obj.geometry) ? null : obj);
    });
    sun = lights.length === 1 && lights[0] instanceof T.DirectionalLight ? lights[0] : undefined;
    targets.length = 0;
    for (const mesh of used.values()) {
      const update = mesh && prepare(mesh);
      if (update) targets.push(update);
    }
  }
  const view = new T.Frustum(),
    vp = new T.Matrix4();
  const ray = new T.Vector3(),
    from = new T.Vector3();
  return (camera: T.PerspectiveCamera) => {
    if (roots.length !== scene.children.length || roots.some((o, i) => o !== scene.children[i])) collect();
    view.setFromProjectionMatrix(vp.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
    if (sun) sun.target.getWorldPosition(ray).sub(sun.getWorldPosition(from)).normalize();
    for (const update of targets) update(view, sun ? ray : undefined, floor);
  };
}
