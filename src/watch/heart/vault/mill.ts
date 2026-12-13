import * as T from 'three';
import { alloy, lathe, plate } from '../../mechanism/machining.ts';
import { metal } from '../../render/finishes.ts';

export const tau = 2 * Math.PI;
export const gold = 0xd69e5b,
  bright = 0xfbd593,
  bronze = 0x875431,
  steel = 0x647381,
  blued = 0x25384d,
  black = 0x0a141e,
  wine = 0x610e25;

// Work on the horizontal face of each part. For the standing works a single
// quarter-turn of the parent places the stamped outlines in the XY plane.
export function mill() {
  const surface = metal('brass', 0xffffff, true);
  const { add, bar, ring, finish } = alloy(surface);
  function disc(c: number, x: number, z: number, y: number, r: number, h: number, n = 32) {
    add(c, new T.CylinderGeometry(r, r, h, n), x, y + h / 2, z);
  }
  function rim(c: number, outer: number, inner: number, y: number, h: number, n = 96) {
    const top = y + h,
      bevel = Math.min(h / 3, (outer - inner) / 3, 0.022);
    add(
      c,
      lathe(
        [
          [outer, y],
          [outer, top - bevel],
          [outer - bevel, top],
          [inner + bevel, top],
          [inner, top - bevel],
          [inner, y],
        ],
        n,
      ),
    );
  }
  function cap(x: number, z: number, y: number, r: number, angle: number) {
    disc(black, x, z, y, r * 1.18, 0.014, 16);
    disc(steel, x, z, y + 0.012, r, 0.017, 16);
    disc(blued, x, z, y + 0.028, r * 0.88, 0.009, 16);
    bar(black, x, y + 0.038, z, r * 1.61, 0.004, r * 0.21, angle);
  }
  function pivot(r: number, y: number) {
    disc(black, 0, 0, y, r, 0.062);
    disc(bronze, 0, 0, y + 0.05, r * 0.91, 0.044);
    ring(bright, 0, y + 0.098, 0, r * 0.78, r * 0.063);
    disc(blued, 0, 0, y + 0.084, r * 0.7, 0.042);
    ring(gold, 0, y + 0.13, 0, r * 0.49, r * 0.068);
    add(wine, new T.IcosahedronGeometry(r * 0.437, 1).scale(1, 0.63, 1), 0, y + 0.123);
    disc(bright, 0, 0, y + 0.15, r * 0.099, 0.046, 12);
  }
  return { add, bar, ring, finish, cap, pivot, rim, disc };
}

type Stock = ReturnType<typeof mill>;

// A pierced wheel. The loaded flank of an escape tooth is almost radial.
// Conventional wheels share a module and are phased tooth-to-gap at assembly.
export function wheel(n: number, pitch: number, tint: number, type: 'escape' | 'bridged' | 'open' = 'open') {
  const escape = type === 'escape';
  const stock = mill(),
    shape = new T.Shape();
  const step = tau / n,
    module = (2 * pitch) / n;
  const root = pitch - module * (escape ? 1.38 : 1.1),
    web = root - pitch * 0.132;
  const hub = pitch * 0.195;
  const teeth = escape
    ? [
        [-0.46, root],
        [-0.32, root],
        [0.35, pitch + 0.043],
        [0.46, pitch + 0.039],
      ]
    : [
        [-0.36, root],
        [-0.22, pitch + 0.006],
        [-0.12, pitch + 0.76 * module],
        [0.12, pitch + 0.76 * module],
        [0.22, pitch + 0.006],
        [0.36, root],
      ];
  for (let i = 0; i < n; i++) {
    for (const [fraction, r] of teeth) {
      const a = (i + fraction) * step;
      if (i === 0 && fraction === teeth[0][0]) shape.moveTo(r * Math.cos(a), r * Math.sin(a));
      else shape.lineTo(r * Math.cos(a), r * Math.sin(a));
    }
  }
  shape.closePath();
  const spokes = escape ? 5 : 6;
  for (let i = 0; i < spokes; i++) {
    const a = (tau * i) / spokes,
      b = (tau * (i + 1)) / spokes,
      cut = new T.Path();
    cut.absarc(0, 0, web, a + 0.069, b - 0.069, false);
    cut.lineTo(hub * Math.cos(b - 0.286), hub * Math.sin(b - 0.286));
    cut.absarc(0, 0, hub, b - 0.286, a + 0.286, true);
    cut.closePath();
    shape.holes.push(cut);
    const mid = (web + hub) / 2;
    stock.bar(bronze, mid * Math.cos(a), 0.012, -mid * Math.sin(a), web - hub - 0.035, 0.005, 0.021, a);
    stock.bar(gold, mid * Math.cos(a), 0.015, -mid * Math.sin(a), web - hub - 0.065, 0.004, 0.008, a);
  }
  stock.add(tint, plate(shape, -0.117, 0.117, 0.009, 10));
  stock.ring(bronze, 0, 0.01, 0, web + 0.038, 0.012, 72);
  stock.ring(tint, 0, 0.012, 0, web + 0.042, 0.007, 72);
  stock.ring(bronze, 0, 0.01, 0, root - 0.022, 0.009, 96);
  for (let i = 0; i < n; i++) {
    const a = step * i,
      r = (web + root) / 2;
    stock.bar(
      i % 3 ? bronze : bright,
      r * Math.cos(a),
      0.011,
      -r * Math.sin(a),
      i % 3 ? 0.04 : 0.082,
      0.008,
      0.014,
      a,
    );
  }
  stock.disc(steel, 0, 0, 0, hub * 0.98, 0.05);
  if (type === 'open') stock.pivot(hub * 0.96, 0.04);
  return stock.finish(escape ? 'Escape wheel' : n + ' tooth wheel');
}

export function bridge(stock: Stock, x: number, y: number, reach: number, r: number, angle: number) {
  const d = reach * 0.5;
  for (const [width, height, color] of [
    [r, 0.1, black],
    [r * 0.92, 0.13, bronze],
    [r * 0.8, 0.14, blued],
    [0.014, 0.15, gold],
  ]) {
    stock.bar(
      color,
      x + d * Math.cos(angle),
      0.14,
      -y - d * Math.sin(angle),
      reach,
      height,
      width * 2,
      angle,
    );
  }
  stock.disc(black, x, -y, 0.042, r * 1.46, 0.128);
  stock.disc(gold, x, -y, 0.17, r * 1.31, 0.061);
  stock.ring(bright, x, 0.238, -y, r * 1.19, 0.015);
  stock.disc(blued, x, -y, 0.23, r * 1.097, 0.052);
  stock.ring(gold, x, 0.285, -y, r * 0.65, 0.034);
  stock.add(wine, new T.IcosahedronGeometry(r * 0.543, 1).scale(1, 0.54, 1), x, 0.27, -y);
  stock.disc(steel, x, -y, 0.31, r * 0.133, 0.044, 12);
  for (let i = 0; i < 3; i++) {
    const a = ((i + 0.5) * tau) / 3;
    stock.cap(x + r * 0.917 * Math.cos(a), -y - r * 0.917 * Math.sin(a), 0.28, 0.044, a + 0.7);
  }
}
