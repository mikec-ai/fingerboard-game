import { groundMap, groundSurface } from './render/ground.ts';
import type { Wildflower } from './render/herbarium.ts';
import { meadow } from './render/meadow.ts';
import { forest } from './trees.ts';
import * as T from 'three';
import { edges, homes, nodes } from './map.ts';

export function seed(n: number) {
  return () => {
    n = (Math.imul(1664525, n) + 1013904223) >>> 0;
    return n / 4294967296;
  };
}
const segments = edges.map(([a, b]) => {
  const [x, z] = nodes[a],
    dx = nodes[b][0] - x,
    dz = nodes[b][1] - z;
  return { x, z, dx, dz, len: dx * dx + dz * dz };
});
function streetDistance(u: number, v: number) {
  let best = 1000;
  for (const { x, z, dx, dz, len } of segments) {
    const t = T.MathUtils.clamp(((u - x) * dx + (v - z) * dz) / len, 0, 1);
    best = Math.min(best, (u - x - t * dx) ** 2 + (v - z - t * dz) ** 2);
  }
  return Math.sqrt(best);
}

export function landscape(group: T.Group, grass: HTMLImageElement, stone: HTMLImageElement) {
  const random = seed(628);
  const cover = meadow(seed(651));
  // Preserve clearance for the station and for the folding stop opposite it.
  const platform = (x: number, z: number) => Math.abs(x) < 1.58 && Math.abs(z) > 6.99;
  const r = 8.55;
  const { canvas, shade } = groundMap(r, segments, seed(3378));
  // Scatter small tufts into the soft margins of the old roads.
  for (let i = 0; i < 9100; i++) {
    const x = random() * 15.7 - 7.85,
      z = random() * 15.7 - 7.85;
    const d = Math.min(streetDistance(x, z), Math.hypot(x - 0.22, z - 0.75) - 1.18);
    if (Math.abs(d - 0.37) > 0.074 || Math.hypot(x, z) > 8.36 || platform(x, z)) continue;
    shade(x, z, 0.05 + random() * 0.088, '#ffa768');
    cover.clump(x, z, 0.023 + random() ** 2 * 0.068, i % 11 === 0);
  }
  for (const [x, z] of [...homes, [0, -1.92], [-4.6, -2.55], [-2.9, 1.15], [0, 7.6], [3.22, 1.1]])
    shade(x, z, 1.53, '#ff19ff');
  const trees = [
    [-7.55, -1.33, 1.85],
    [-6.62, -2.17, 2.6],
    [-6.03, -3.54, 1.54, 1],
    [-6.78, -3.45, 2.38],
    [-5.35, -4.86, 2.7],
    [-4.94, -5.87, 2.05],
    [-3.34, -6.55, 2.11, 1],
    [-2.2, -7.32, 2.6],
    [-1.82, -6.88, 2.0],
    [0.06, -6.42, 2.18, 1],
    [1.71, -7.14, 1.68],
    [2.31, -6.97, 2.15],
    [3.17, -6.36, 3.46],
    [4.1, -5.46, 2.55],
    [4.88, -5.21, 1.93, 1],
    [5.89, -4.52, 2.44],
    [6.65, -3.3, 1.86],
    [7.57, -1.88, 1.8],
    [7.55, 0.51, 1.58, 1],
    [7.04, 2.88, 1.83],
    [6.58, 3.8, 1.33],
    [6.23, 4.71, 1.08],
    [-7.2, 2.02, 2.02, 1],
    [-7.25, 3.1, 1.86],
    [-6.31, 4.6, 1.34],
    [-5.39, 5.32, 1.73],
    [-4.79, 5.87, 1.93, 1],
    [-4.21, 6.59, 1.06],
    [-2.18, 7.08, 1.33],
    [-1.68, 7.8, 0.85],
    [1.75, 7.42, 1.36, 1],
    [3.55, 6.55, 0.89],
    [4.21, 6.32, 1.15],
    [5.13, 5.91, 0.92],
    [-3.59, -3.33, 1.39],
    [-0.35, -3.54, 1.76, 1],
    [1.31, -3.14, 2.17],
    [3.3, -4.86, 1.5],
    [-5.67, -1.07, 1.3],
    [-1.88, 2.32, 1.18, 1],
    [-1.74, 6.39, 1.26, 1],
    [0.27, 4.46, 1.05],
  ];
  const grove = new T.Group();
  forest(grove, trees);
  for (const [x, z, h] of trees) shade(x, z, h * 0.52, '#ff29bd');
  // Ground cover leaves the paths and market square clear.
  for (let i = 0; i < 1120; i++) {
    const x = random() * 16.9 - 8.45,
      z = random() * 16.9 - 8.45;
    if (
      Math.hypot(x, z) > 8.37 ||
      streetDistance(x, z) < 0.46 ||
      Math.hypot(x - 0.22, z - 0.75) < 1.58 ||
      (x > 3 && x < 6.25 && z > 3.1 && z < 5.92) ||
      (x < -3.04 && x > -6.29 && z > 1.8 && z < 4.85)
    )
      continue;
    const w = 0.045 + random() ** 3 * 0.185;
    shade(x, z, w * 1.65, '#ff51af');
    if (platform(x, z)) continue;
    cover.clump(x, z, w, i % 4 === 0);
  }
  // Lupins around the mill, marigolds along the bakery wall and small
  // kitchen gardens under windows. Leave a gap in each row for the door.
  const garden = seed(7031);
  function bed(x: number, z: number, size: number, kind: Wildflower) {
    if (streetDistance(x, z) < 0.25) return;
    shade(x, z, size * 1.22, '#ff93a8');
    cover.clump(x, z, size, true, kind);
    for (let i = 0; i < 3; i++) {
      const a = i * 2.4 + garden(),
        spread = size * (0.48 + garden() * 0.64);
      const dx = x + Math.cos(a) * spread,
        dz = z + Math.sin(a) * spread;
      if (streetDistance(dx, dz) < 0.27) continue;
      shade(dx, dz, size * 0.68, '#ffbc92');
      cover.clump(dx, dz, size * (0.32 + garden() * 0.34), i === 1, kind);
    }
  }
  const millFlowers: Wildflower[] = ['lupin', 'daisy', 'lupin', 'wild-carrot', 'wild-carrot'];
  for (let i = 0; i <= 22; i++) {
    const a = -1.26 + i * 0.116;
    if (Math.abs(a - 0.2) < 0.21) continue;
    const r = 1.09 + garden() * 0.15;
    bed(
      -4.64 + r * Math.sin(a),
      -2.66 + r * Math.cos(a),
      0.126 + garden() * 0.094,
      millFlowers[i % millFlowers.length],
    );
  }
  for (let i = 0; i < 10; i++) {
    const a = 1.15,
      w = i * 0.086 - 0.04,
      d = 0.81 + garden() * 0.14;
    bed(
      -2.97 + Math.cos(a) * w + Math.sin(a) * d,
      1.31 - Math.sin(a) * w + Math.cos(a) * d,
      0.06 + garden() * 0.07,
      i % 3 ? 'marigold' : 'wild-carrot',
    );
  }
  for (const [x, z, a] of homes) {
    const bank = garden() > 0.5 ? 1 : -1;
    for (const j of [-1, 0, 1]) {
      const w = bank * (0.54 + j * 0.13);
      bed(
        x + Math.cos(a) * w + Math.sin(a) * 0.65,
        z - Math.sin(a) * w + Math.cos(a) * 0.65,
        0.08 + garden() * 0.087,
        bank > 0 ? 'lupin' : 'wild-carrot',
      );
    }
  }
  // Scattered windfalls break up the repeat of the paving. Their small
  // contact spots are baked into the same channel as the cottage shadows.
  for (const { x, z, dx, dz } of segments) {
    for (let i = 0; i < 3; i++) {
      const t = garden(),
        cx = x + dx * t,
        cz = z + dz * t;
      const a = Math.atan2(dz, dx) + Math.PI * (garden() > 0.5 ? 0.5 : -0.5),
        r = 0.08 + garden() * 0.26;
      for (let j = 0; j < 6; j++) {
        const u = cx + Math.cos(a) * r + (garden() - 0.5) * 0.25,
          v = cz + Math.sin(a) * r + (garden() - 0.5) * 0.24;
        if (platform(u, v)) continue;
        shade(u, v, 0.028, '#ff8aff');
        cover.litter(u, v, garden() * Math.PI * 2);
      }
    }
  }
  grove.add(cover.build());
  const surface = groundSurface(r, canvas, stone, grass);
  const disk = new T.Mesh(new T.CircleGeometry(r, 192), surface);
  disk.rotation.x = -Math.PI / 2;
  disk.receiveShadow = true;
  grove.add(disk);
  return grove;
}
