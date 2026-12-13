import * as T from 'three';
import type { Rig } from './rig.ts';

// A directional shadow texel can cover a whole boot. Add short, soft
// contact shadows independent of the sun, including in the sheltered rooms.
export function contacts(count: number) {
  const size = 48,
    pixels = new Uint8Array(size * size * 4);
  for (let j = 0; j < size; j++)
    for (let i = 0; i < size; i++) {
      const x = ((i + 0.5) / size) * 2 - 1,
        y = ((j + 0.5) / size) * 2 - 1;
      pixels[(j * size + i) * 4 + 3] = 255 * Math.max(0, 1 - x * x - y * y) ** 2.8;
    }
  const mask = new T.DataTexture(pixels, size, size);
  mask.magFilter = mask.minFilter = T.LinearFilter;
  mask.needsUpdate = true;
  const material = new T.MeshBasicMaterial({
    map: mask,
    color: 0x000000,
    transparent: true,
    opacity: 0.7,
    depthWrite: false,
  });
  const group = new T.InstancedMesh(new T.PlaneGeometry().rotateX(-Math.PI / 2), material, count * 2);
  group.instanceMatrix.setUsage(T.DynamicDrawUsage);
  group.frustumCulled = false;
  group.name = 'Boot contacts';
  const matrix = new T.Matrix4(),
    scale = new T.Vector3(),
    point = new T.Vector3();
  function stamp(actor: Rig) {
    const root = actor.root.node;
    root.updateMatrix();
    for (const { knee, hip, ankle } of actor.limbs) {
      point.set(0, -20, 9);
      for (const pivot of [ankle.node, knee.node, hip.node]) {
        pivot.updateMatrix();
        point.applyMatrix4(pivot.matrix);
      }
      point.applyMatrix4(root.matrix);
      const strength = 1 - T.MathUtils.smoothstep(point.y, 0, 0.036);
      if (strength <= 0) continue;
      matrix.makeRotationY(actor.yaw);
      matrix.scale(scale.set(0.116 * strength, 1, 0.16 * strength));
      matrix.setPosition(point.x, 0.0015, point.z);
      group.setMatrixAt(group.count++, matrix);
    }
  }
  function begin() {
    group.count = 0;
  }
  function end() {
    group.visible = group.count > 0;
    group.instanceMatrix.needsUpdate = true;
  }
  return { group, stamp, begin, end };
}
