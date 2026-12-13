import { Carving, PI, cos, sin, wood, brass, gilt, iron, floor } from './carving.ts';

// The brass study models sit a few metres nearer than the catalogue,
// giving the side windows and books a second layer of parallax.
export function sphere(p: Carving, x: number, z: number) {
  const y = 7.65;
  p.column(
    wood,
    x,
    z,
    [
      [floor, 4.25],
      [-3.6, 4.25],
      [-3.35, 3.61],
      [-2.82, 3.2],
      [-2.39, 1.48],
      [-1.72, 0.76],
      [-0.04, 0.73],
      [0.59, 1.68],
      [1.23, 1.48],
      [1.94, 0.97],
    ],
    20,
  );
  p.column(
    brass,
    x,
    z,
    [
      [-3.49, 3.8],
      [-3.12, 3.91],
      [-2.99, 3.35],
    ],
    20,
  );
  p.column(
    brass,
    x,
    z,
    [
      [-1.62, 0.91],
      [-1.37, 0.97],
      [-1.19, 0.84],
    ],
    16,
  );
  p.band(gilt, x, y, z, 6.02, 0, 0);
  p.band(brass, x, y, z, 5.61, 0.43, 0.52);
  p.band(gilt, x, y, z, 5.19, 1.12, -0.53);
  p.band(brass, x, y, z, 5.6, 1.15, PI / 2 - 0.53);
  p.band(gilt, x, y, z, 5.6, 1.14, PI / 2 - 0.47);
  p.box(brass, x, y, z, 0.25, 14.27, 0.25, -0.53);
  p.disc(gilt, x, y, z, 1.31, 24);
  p.ring(brass, x, y, z + 0.12, 1.02, 0.31);
  for (let j = 0; j < 36; j++) {
    const a = (j * PI) / 18;
    p.box(brass, x + sin(a) * 6.16, y + cos(a) * 6.16, z, 0.14, j % 3 ? 0.51 : 0.78, 0.26, -a);
  }
}
function wheel(p: Carving, x: number, z: number, r: number, n: number) {
  const y = floor + r + 0.55;
  p.ring(brass, x, y, z, r, 0.52);
  p.ring(gilt, x, y, z + 0.41, r + 0.12, 0.12);
  for (let j = 0; j < n; j++) {
    const a = (j * PI * 2) / n;
    p.box(brass, x + sin(a) * (r + 0.61), y + cos(a) * (r + 0.61), z, 0.51, 0.79, 0.63, -a);
  }
  for (let j = 0; j < 4; j++) {
    const a = ((j + 0.5) * PI) / 4;
    p.box(0x925126, x, y, z, 0.39, 2 * r, 0.48, a);
  }
  p.disc(gilt, x, y, z + 0.38, 1.23, 20);
  p.disc(iron, x, y, z + 0.4, 0.74, 20);
}
export function spares(p: Carving, x: number) {
  wheel(p, x, 10.29, 6.53, 32);
  wheel(p, x + 5.74, 12.24, 4.33, 24);
}
