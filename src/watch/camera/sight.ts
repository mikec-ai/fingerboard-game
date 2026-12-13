import * as T from 'three';

// A conservative roofline for street-level tracking. Build once from the
// actual town, so a new kit needs no list of obstacle bounding boxes.
export function streetView(town: T.Group, residents: readonly { x: number; z: number; activity: string }[]) {
  const width = 256,
    scale = width / 18;
  const heights = new Float32Array(width * width);
  const vertex = new T.Vector3();
  town.updateWorldMatrix(true, true);
  town.traverse((obj) => {
    if (!(obj instanceof T.Mesh) || obj instanceof T.InstancedMesh || obj.material.transparent) return;
    const geometry = obj.geometry as T.BufferGeometry;
    const positions = geometry.getAttribute('position');
    for (let i = 0; i < positions.count; i++) {
      vertex.fromBufferAttribute(positions, i).applyMatrix4(obj.matrixWorld);
      if (vertex.y < 0.15) continue;
      const x = Math.floor((vertex.x + 9) * scale),
        z = Math.floor((vertex.z + 9) * scale);
      if (x < 0 || x >= width || z < 0 || z >= width) continue;
      const index = x + z * width;
      heights[index] = Math.max(heights[index], vertex.y);
    }
  });
  // Sight a little either side of the subject to clear eaves and columns.
  function clearance(origin: T.Vector3, yaw: number, distance: number) {
    const sx = Math.sin(yaw),
      sz = Math.cos(yaw);
    let required = 0;
    for (const p of residents) {
      if (p.activity === 'Sleeping') continue;
      const dx = p.x - origin.x,
        dz = p.z - origin.z;
      const d = dx * sx + dz * sz;
      if (d < 0.035 || d >= distance || Math.abs(dx * sz - dz * sx) > 0.2) continue;
      required = Math.max(required, Math.min(Math.atan2(0.34, d), Math.acos(d / distance)));
    }
    for (let d = 0.16; d < Math.min(distance, 4.2); d += 0.067) {
      const x = Math.floor((origin.x + 9 + d * sx) * scale),
        z = Math.floor((origin.z + 9 + d * sz) * scale);
      if (x < 2 || z < 2 || x >= width - 2 || z >= width - 2) continue;
      let h = 0;
      for (let j = -1; j <= 1; ++j)
        for (let k = -1; k <= 1; ++k) h = Math.max(h, heights[(z + j) * width + x + k]);
      if (h > 0.1)
        required = Math.max(required, Math.min(Math.atan2(h - origin.y + 0.13, d), Math.acos(d / distance)));
    }
    return required;
  }
  function angle(origin: T.Vector3, facing: number, distance: number) {
    let best = facing,
      score = Infinity;
    for (let i = -12; i <= 12; i++) {
      const delta = (i * Math.PI) / 12;
      const yaw = facing + delta;
      const cost = Math.max(0.29, clearance(origin, yaw, distance)) + Math.abs(delta - 0.32) * 0.113;
      if (cost < score) {
        score = cost;
        best = yaw;
      }
    }
    return best;
  }
  return { angle, clearance };
}
