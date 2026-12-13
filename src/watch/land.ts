import { forest } from './trees.ts';
import * as T from 'three';
import { edges, homes, nodes } from './map.ts';

const tau = 2 * Math.PI;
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
  const size = 2048,
    r = 8.55,
    px = size / (2 * r);
  const c = document.createElement('canvas');
  c.width = c.height = size;
  const ctx = c.getContext('2d')!;
  ctx.scale(px, px);
  ctx.translate(r, r);
  const spot = (x: number, z: number, w: number, color: string) => {
    const gr = ctx.createRadialGradient(x, z, 0, x, z, w);
    gr.addColorStop(0, color);
    gr.addColorStop(1, color.slice(0, 7) + '00');
    ctx.fillStyle = gr;
    ctx.fillRect(x - w, z - w, w * 2, w * 2);
  };
  function pattern(image: HTMLImageElement, tile: number) {
    const fill = ctx.createPattern(image, 'repeat')!;
    fill.setTransform(new DOMMatrix().scale(tile / image.width));
    return fill;
  }
  ctx.fillStyle = pattern(grass, 5.1);
  ctx.fillRect(-r, -r, r * 2, r * 2);
  ctx.fillStyle = '#35471066';
  ctx.fillRect(-r, -r, r * 2, r * 2);
  for (let i = 0; i < 480; i++)
    spot(
      random() * 17 - 8.5,
      random() * 17 - 8.5,
      0.24 + random() * 0.87,
      random() < 0.45 ? '#b2993377' : '#143c2277',
    );
  const paving = pattern(stone, 1.77);
  ctx.lineCap = 'round';
  for (const [width, color] of [
    [0.76, '#503f1b55'],
    [0.65, '#917346ba'],
    [0.56, paving],
  ] as const) {
    ctx.strokeStyle = color;
    ctx.lineWidth = width;
    ctx.beginPath();
    for (const { x, z, dx, dz } of segments) {
      ctx.moveTo(x, z);
      ctx.lineTo(x + dx, z + dz);
    }
    ctx.stroke();
  }
  ctx.fillStyle = paving;
  ctx.beginPath();
  ctx.arc(0.22, 0.75, 1.48, 0, tau);
  ctx.fill();
  for (let i = 0; i < 3700; i++) {
    const x = random() * 15.7 - 7.85,
      z = random() * 15.7 - 7.85;
    if (Math.abs(streetDistance(x, z) - 0.31) > 0.086 || Math.hypot(x - 0.22, z - 0.75) < 1.49) continue;
    spot(x, z, 0.04 + random() * 0.09, random() > 0.4 ? '#82672991' : '#3b5028bd');
  }
  for (const [x, z] of [...homes, [0, -1.92], [-4.6, -2.55], [-2.9, 1.15], [0, 7.6], [3.22, 1.1]])
    spot(x, z, 1.53, '#211e13fe');
  const materials = new Map<number, T.MeshStandardMaterial>();
  const material = (color: number) => {
    if (!materials.has(color)) materials.set(color, new T.MeshStandardMaterial({ color, roughness: 0.81 }));
    return materials.get(color)!;
  };

  const leaf = new T.IcosahedronGeometry(1, 0);
  function put(
    geometry: T.BufferGeometry,
    color: number,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d = w,
  ) {
    const m = new T.Mesh(geometry, material(color));
    m.position.set(x, y, z);
    m.scale.set(w, h, d);
    group.add(m);
    return m;
  }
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
  for (const [x, z, h] of trees) spot(x, z, h * 0.52, '#17210dea');
  // Ground cover leaves the paths and market square clear.
  for (let i = 0; i < 670; i++) {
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
    spot(x, z, w * 1.65, '#08250abf');
    put(leaf, [0x829f39, 0x556b27, 0x538134, 0x295834, 0xb5b834][i % 5], x, w * 0.36, z, w, w * 0.85);
    if (i % 3 === 0) {
      for (let j = 0; j < 4; j++)
        put(
          leaf,
          [0xffc027, 0xff7042, 0xffe9b2][(i % 7) % 3],
          x + Math.sin(j * 2) * w * 0.58,
          w * (0.96 + random() * 0.33),
          z + Math.cos(j * 2) * w * 0.56,
          0.034,
          0.038,
        );
    }
  }
  const texture = new T.CanvasTexture(c);
  texture.colorSpace = T.SRGBColorSpace;
  texture.anisotropy = 4;
  const disk = new T.Mesh(
    new T.CircleGeometry(r, 192),
    new T.MeshStandardMaterial({ map: texture, bumpMap: texture, bumpScale: 0.022, roughness: 0.86 }),
  );
  disk.rotation.x = -Math.PI / 2;
  disk.receiveShadow = true;
  grove.add(disk);
  return grove;
}
