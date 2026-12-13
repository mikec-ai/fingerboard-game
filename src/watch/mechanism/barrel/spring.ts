import * as T from 'three';
import { tau } from './lathe.ts';

// A rectangular strip of tempered steel with blued sides, two bright ground
// arrises and a polished edge. Each segment reuses the next cross-section.
const span = 448,
  inner = 0.39,
  outer = 1.82,
  turns = 7.35;
const cuts = [
  [-0.043, 0.094, 0x142843],
  [-0.043, 0.505, 0x4072a1],
  [-0.036, 0.52, 0xbddfff],
  [0.035, 0.52, 0x77a0c0],
  [0.043, 0.505, 0x4a698c],
  [0.043, 0.094, 0x122339],
];
const normalX = [-1, -0.92, -0.26, 0.26, 0.92, 1];
export function mainspring() {
  const count = (span + 1) * cuts.length;
  const positions = new T.BufferAttribute(new Float32Array(count * 3), 3);
  const normals = new T.BufferAttribute(new Float32Array(count * 3), 3);
  const tints = new T.BufferAttribute(new Float32Array(count * 3), 3);
  positions.setUsage(T.DynamicDrawUsage);
  normals.setUsage(T.DynamicDrawUsage);
  const mesh = new T.BufferGeometry();
  const indices: number[] = [];
  for (let i = 0; i <= span; i++)
    for (let j = 0; j < cuts.length; j++) {
      const a = i * cuts.length + j,
        b = a + cuts.length;
      const tint = new T.Color(cuts[j][2]);
      tints.setXYZ(a, tint.r, tint.g, tint.b);
      if (i < span && j + 1 < cuts.length) indices.push(a, a + 1, b, b, a + 1, b + 1);
    }
  mesh.setIndex(indices);
  mesh.setAttribute('position', positions);
  mesh.setAttribute('normal', normals);
  mesh.setAttribute('color', tints);
  mesh.boundingSphere = new T.Sphere(new T.Vector3(0, 0.31, 0), 1.9);
  const material = new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.28, metalness: 0.78 });
  const strip = new T.Mesh(mesh, material);
  strip.name = 'Tempered mainspring';
  strip.castShadow = strip.receiveShadow = true;
  let last = NaN;
  function flex(extra: number) {
    if (extra === last) return;
    last = extra;
    const total = turns + extra;
    // Preserve mean radius times total angle when winding. The first-order
    // length constraint gathers coils toward the arbor as the turn count grows.
    const gather = (3 * (inner + outer) * extra) / ((outer - inner) * total);
    for (let i = 0; i <= span; i++) {
      const t = i / span;
      const angle = (t - 1) * total * tau;
      const s = Math.sin(angle),
        c = Math.cos(angle);
      const radius = inner + (outer - inner) * (t - gather * t * (1 - t));
      const slope = ((outer - inner) * (1 - gather * (1 - 2 * t))) / (total * tau * radius);
      for (let j = 0; j < cuts.length; j++) {
        const a = i * cuts.length + j;
        const [dr, h] = cuts[j];
        const dir = normalX[j];
        const horiz = dir / Math.sqrt(1 + slope * slope);
        normals.setXYZ(a, (s - c * slope) * horiz, Math.sqrt(1 - dir * dir), (c + s * slope) * horiz);
        positions.setXYZ(a, (radius + dr) * s, h, (radius + dr) * c);
      }
    }
    positions.needsUpdate = normals.needsUpdate = true;
  }
  flex(0);
  return { strip, flex };
}
