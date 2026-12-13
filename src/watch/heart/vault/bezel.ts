import * as T from 'three';
import { black, blued, steel, bronze, gold, mill, tau } from './mill.ts';

// A second movement behind the chapter, kept in shadow. The broad bands
// of turned steel are visible through the gaps in the brass wheel train.
export function surround() {
  const stock = mill();
  for (const s of [-1, 1]) {
    for (let i = 0; i < 3; i++) {
      const x = s * (4.52 + i * 0.55),
        z = -1.98 + i * 0.46,
        r = 0.284 - i * 0.043;
      stock.disc(blued, x, z, -4, r, 8);
      for (let j = -3; j <= 3; j++) {
        const y = j * 1.278 - 0.847;
        stock.disc(black, x, z, y, r + 0.054, 0.292);
        stock.disc(bronze, x, z, y + 0.074, r + 0.062, 0.091);
        stock.ring(gold, x, y + 0.172, z, r + 0.056, 0.013, 22);
        stock.ring(steel, x, y + 0.029, z, r + 0.054, 0.014, 22);
      }
    }
    for (let j = 0; j < 13; j++) {
      const y = -2.1 + j * 0.426;
      stock.add(
        bronze,
        new T.CylinderGeometry(0.088, 0.088, 0.16, 12).rotateX(Math.PI / 2),
        s * 4.52,
        y,
        -1.72,
      );
    }
  }
  for (let i = -12; i <= 12; i++) {
    const angle = i * 0.132,
      r = 7.63;
    const x = r * Math.sin(angle),
      z = -r * Math.cos(angle);
    stock.bar(black, x, 0, z, 1.048, 12, 0.4, -angle);
    stock.bar(blued, x * 0.951, 0, z * 0.951, 0.86, 12, 0.438, -angle);
    stock.bar(steel, x * 0.912, 0, z * 0.912, 0.093, 12, 0.154, -angle);
  }
  return stock.finish('Fluted outer case');
}

export function rosette() {
  const stock = mill();
  stock.rim(black, 2.24, 1.29, -0.371, 0.14);
  stock.rim(steel, 2.15, 2.075, -0.25, 0.18);
  stock.rim(bronze, 1.977, 1.959, -0.23, 0.098);
  stock.rim(black, 1.931, 1.886, -0.24, 0.133);
  stock.rim(blued, 1.802, 1.693, -0.354, 0.119);
  stock.rim(steel, 1.575, 1.523, -0.294, 0.113);
  stock.rim(black, 1.272, 1.204, -0.528, 0.28);
  stock.rim(bronze, 1.246, 1.231, -0.257, 0.027);
  for (let i = 0; i < 72; i++) {
    const a = (i * tau) / 72,
      x = Math.cos(a),
      z = -Math.sin(a);
    stock.bar(i % 6 ? blued : bronze, x * 1.754, -0.188, z * 1.754, 0.206, 0.091, 0.062, a + 0.28);
  }
  return stock.finish('Inlaid well');
}

// Bake occlusion into translucent concentric strips. Keep the two soles in
// the keeper's local stance and the pedestal footprint in stage coordinates.
export function contact() {
  const xyz: number[] = [],
    color: number[] = [],
    indices: number[] = [];
  function shade(x: number, z: number, w: number, h: number, alpha: number, a = 0) {
    let previous = -1;
    for (const [r, opacity] of [
      [0, 1],
      [0.47, 1],
      [0.6, 0.45],
      [0.76, 0.147],
      [1, 0],
    ]) {
      const offset = xyz.length / 3;
      for (let i = 0; i < 48; i++) {
        const u = r * w * Math.cos((i * tau) / 48),
          v = r * h * Math.sin((i * tau) / 48);
        xyz.push(x + u * Math.cos(a) + v * Math.sin(a), 0.002, z + v * Math.cos(a) - u * Math.sin(a));
        color.push(0, 0, 0.002, alpha * opacity);
        const next = (i + 1) % 48;
        if (previous >= 0)
          indices.push(previous + i, offset + next, offset + i, previous + i, previous + next, offset + next);
      }
      previous = offset;
    }
  }
  shade(0.38, 0, 0.676, 0.676, 0.89);
  shade(-0.794, -0.06, 0.56, 0.427, 0.34);
  for (const s of [-1, 1]) {
    const a = 1.13,
      x = 0.116 * s,
      z = 0.108 * s + 0.049;
    shade(
      -0.82 + x * Math.cos(a) + z * Math.sin(a),
      -0.06 + z * Math.cos(a) - x * Math.sin(a),
      0.157,
      0.315,
      0.91,
      a,
    );
  }
  const geo = new T.BufferGeometry();
  geo.setAttribute('position', new T.Float32BufferAttribute(xyz, 3));
  geo.setAttribute('color', new T.Float32BufferAttribute(color, 4));
  geo.setIndex(indices);
  const mesh = new T.Mesh(
    geo,
    new T.MeshBasicMaterial({ transparent: true, vertexColors: true, depthWrite: false }),
  );
  mesh.name = 'Occlusion at the work station';
  return mesh;
}
