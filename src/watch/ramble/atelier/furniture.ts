import { Carving, PI, sin, cos, floor, oak, wood, brass, gilt, dusk, iron } from './carving.ts';
import { centre } from './movement.ts';
import type { Finishes } from './finishes.ts';

export function casework(p: Carving, f: Finishes, x: number, w: number, rows: number) {
  p.box(dusk, x, 13, 3, w, 34, 4.6);
  for (const side of [-1, 1]) {
    const cx = x + side * w * 0.489;
    p.box(wood, cx, 13, 5, 1, 34, 3.1);
    p.box(brass, cx, 13, 6.76, 0.19, 34, 0.4);
  }
  for (const y of [floor + 0.82, 28.6, 29.6]) {
    p.box(wood, x, y, 4, w + 1, 1.55, 6.8);
    p.box(brass, x, y + 0.34, 7.51, w + 1, 0.23, 0.3);
  }
  for (let j = 0; j < rows; j++) {
    const y = 3.5 + j * 8.13;
    p.plane(f.books, x, y, 5.68, w - 0.6, 7.86, 0, [
      (Math.abs(x) * 0.17 + j * 0.353 + p.bay * 0.15) % 1,
      w * 0.039,
    ]);
    p.box(oak, x, y - 4.14, 4, w, 0.94, 6.1);
    p.box(brass, x, y - 4.39, 7.11, w, 0.16, 0.3);
  }
  const cols = Math.round(w / 8);
  for (let j = 0; j < 7 - 2 * rows; j++)
    for (let i = 0; i < cols; i++) {
      const slot = w / cols;
      const cx = x - w / 2 + slot * (i + 0.5),
        y = 26.66 - 4.01 * j;
      const z = 5.38 + Math.max(0, sin(i * 4.1 + j * 6.8 + p.bay) * 3.5 - 2.1);
      p.box((i + j) % 3 ? wood : oak, cx, y, z, slot - 0.54, 3.75, 1.72);
      p.box(0x4c2720, cx, y, z + 0.93, slot - 1.37, 2.99, 0.17);
      p.plane(brass, cx, y + 0.5, z + 1.04, 2.87, 1.08);
      p.plane((i + j) % 4 ? 0xaa7348 : 0x6c4633, cx, y + 0.5, z + 1.09, 2.38, 0.66);
      p.box(gilt, cx, y - 0.63, z + 1.21, 1.25, 0.28, 0.64);
      p.plane(0x32191d, cx, y + 0.52, z + 1.14, 1.53 + 0.36 * sin(j * 4 + i), 0.17);
      p.plane(0x72311e, cx, y - 1.32, z + 1.09, slot - 1.88, 0.13);
    }
}
export function windowBay(p: Carving, f: Finishes, x: number, r: number) {
  const top = 2 * r + 0.8;
  p.plane(p.bay ? f.twilight : f.sunset, x, 0.8 + 1.5 * r, 1, 2 * r, 3 * r, 0, x < 0 ? [1, -1] : undefined);
  for (const side of [-1, 1]) {
    p.box(oak, x + side * r, r + 0.8, 1.9, 1.05, 2 * r, 1.9);
    p.box(gilt, x + side * (r - 0.58), r + 0.8, 2.8, 0.18, 2 * r, 0.35);
  }
  p.ring(oak, x, top, 1.88, r, 0.86, PI);
  p.ring(gilt, x, top, 2.48, r - 0.53, 0.17, PI);
  p.ring(iron, x, top, 2.01, r * 0.52, 0.25, PI);
  for (let i = 1; i < 8; i++) {
    const a = (i * PI) / 8;
    p.box(iron, x + cos(a) * r * 0.5, top + sin(a) * r * 0.5, 2.22, r, 0.24, 0.5, a);
  }
  p.disc(brass, x, top, 2.56, 0.99);
  p.disc(gilt, x, top, 2.6, 0.61);
  for (let i = 1; i <= 4; i++) p.box(iron, x, 0.8 + r * i * 0.5, 2.45, r * 2, 0.32, 0.54);
  const panes = r > 10 ? 6 : 4;
  for (let i = 1; i < panes; i++) {
    const px = x + ((i * 2) / panes - 1) * r;
    p.box(iron, px, r + 0.8, 2.56, i === panes / 2 ? 0.51 : 0.24, 2 * r, 0.63);
  }
  p.box(wood, x, -1.73, 3, r * 2 + 2, 5, 4.4);
  p.box(brass, x, 0.81, 3, r * 2 + 3, 0.33, 6.9);
  p.box(oak, x, 0.31, 3, r * 2 + 3.6, 0.76, 7);
  if (!p.bay) p.plane(f.halo, x + r * 0.34, 1.06 * r, 4, 2.74 * r, 2.64 * r);
}
export function regulator(p: Carving, f: Finishes, x: number, r: number) {
  const y = centre;
  p.box(wood, x, 13.8, 3, r * 2 + 3.6, 36, 5.7);
  p.box(iron, x, 6, 5.9, r * 1.38, 18, 0.68);
  for (const side of [-1, 1]) {
    const dx = x + side * (r + 1.24);
    p.column(oak, dx, 7, [
      [-4, 1.8],
      [-1.3, 1.8],
      [0.6, 1.1],
      [y - 2, 1.08],
      [y - 0.56, 1.32],
      [y + 2, 1.34],
      [y + 5, 0.98],
      [y + 7, 1.26],
    ]);
    p.box(brass, dx - 0.46, 11, 8, 0.18, 23, 0.36);
    p.box(brass, x + side * 5.27, 5, 6.43, 0.19, 15, 0.29);
    p.box(gilt, x + side * 5.27, 4.41 + side, 6.49, 1.13, 5.23, 0.59);
  }
  for (const side of [-1, 1]) {
    const xw = x + side * 5.27;
    for (const h of [2.03, 2.36, 6.67, 6.99]) p.box(wood, xw, h + side, 6.84, 1.19, 0.19, 0.12);
    p.box(iron, xw, 4.41 + side, 6.84, 0.4, 3.33, 0.17);
  }
  p.ring(oak, x, y, 5.61, r + 1.3, 1.23, PI);
  for (let j = 0; j < 48; j++) {
    const a = (PI * j) / 24;
    p.box(gilt, x + sin(a) * (r + 0.57), y + cos(a) * (r + 0.57), 7.94, 0.19, 0.31, 0.12, -a);
  }
  p.disc(dusk, x, y, 7, r + 1.2);
  p.ring(brass, x, y, 7, r + 0.6, 0.8);
  p.ring(gilt, x, y, 7.88, r + 0.84, 0.19);
  p.disc(f.dial, x, y, 7.96, r);
  p.ring(brass, x, y, 8, r, 0.18);
  p.disc(brass, x, y, 8.81, 0.84);
  p.disc(gilt, x, y, 8.88, 0.53);
}
export function lamp(p: Carving, f: Finishes, x: number, y: number, z: number) {
  p.box(brass, x, (y + 42) * 0.5, z, 0.18, 42 - y, 0.18);
  p.column(
    iron,
    x,
    z,
    [
      [y - 1.24, 0.01],
      [y - 1.06, 1.95],
      [y - 0.84, 2],
      [y - 0.31, 1.8],
      [y + 0.45, 0.84],
      [y + 0.85, 0.63],
      [y + 0.95, 0.01],
    ],
    16,
  );
  p.column(
    gilt,
    x,
    z,
    [
      [y - 1.17, 2.18],
      [y - 0.88, 2.15],
      [y - 0.83, 1.9],
    ],
    16,
  );
  p.column(
    0xffe4a5,
    x,
    z,
    [
      [y - 3.47, 0.08],
      [y - 3.2, 0.89],
      [y - 2.5, 1.29],
      [y - 1.85, 1.38],
      [y - 0.92, 1.17],
    ],
    16,
    false,
  );
  p.plane(f.halo, x, y - 2.3, z + 2, 18, 18);
}
