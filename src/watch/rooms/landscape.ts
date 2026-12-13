import * as T from 'three';
import { seed } from '../land.ts';
import { block, brass, walnut, bark, ring, ball, mesh } from './joinery.ts';
import { paint } from '../render/finishes.ts';

// An original alpine study in a gilt frame. Three rolling ridges and a
// reflected valley are painted with short dabs laid over a coarse canvas.
function paintValley(n: number) {
  const rand = seed(n);
  const w = 384,
    h = 256,
    pixels = new Uint8ClampedArray(w * h * 4);
  const warm = rand() > 0.45;
  const peaks = Array.from({ length: 40 }, () => rand() - 0.5);
  const sun = 0.18 + rand() * 0.47;
  const colours = warm
    ? [
        [92, 113, 144],
        [222, 171, 132],
        [250, 198, 111],
        [78, 67, 81],
        [43, 61, 59],
        [44, 47, 36],
      ]
    : [
        [82, 119, 143],
        [202, 200, 175],
        [248, 224, 141],
        [70, 94, 104],
        [46, 77, 75],
        [33, 47, 46],
      ];
  const firs = Array.from({ length: 30 }, () => ({ x: rand() ** 2 * 0.33, h: 0.08 + rand() * 0.49 }));
  const mountain = (x: number, k: number) =>
    0.41 +
    0.057 * k +
    0.087 * Math.cos(x * 7 + k * 4 + n) +
    0.058 * Math.cos(16 * x + 3 * k) +
    0.023 * Math.cos(43 * x + 3 * k + n) +
    peaks[(Math.floor(x * 75) + k + 40) % 40] * 0.017;
  for (let i = 0; i < w; i++) {
    const tx = i / w;
    const pine = firs.reduce((t, f) => Math.max(t, f.h - Math.abs(f.x - tx) * 7), 0);
    for (let j = 0; j < h; j++) {
      const y = j / h,
        x = tx + rand() * 0.006;
      const water = y < 0.34;
      const v = water ? 0.68 - y + rand() * 0.027 : y;
      const sky = T.MathUtils.smoothstep(
        0.54 + 0.09 * Math.cos(x * 8) + 0.033 * Math.cos(x * 23),
        0.43,
        0.87,
      );
      let c = colours[1],
        tone = 0.88 + rand() * 0.1;
      const radius = Math.hypot((x - sun) * 1.5, v - 0.62);
      if (radius < 0.063) {
        c = colours[2];
        tone = 1.2;
      } else if (v > sky * 0.51 + 0.39 + rand() * 0.034) c = colours[0];
      for (let k = 2; k >= 0; k--) {
        const ridge = mountain(x, k);
        if (v > ridge) continue;
        c = colours[5 - k];
        const slope = mountain(x + 0.006, k) - ridge;
        tone = (slope > 0 ? 0.86 : 1.22) + rand() * 0.22;
        if (k === 2 && v > ridge - 0.057 + rand() * 0.053) {
          c = colours[1];
          tone *= 1.12;
        }
      }
      if (water) {
        tone *= 0.8;
        if (rand() < 0.27 && Math.abs(sun - x) < rand() * 0.13) {
          c = colours[2];
          tone = 0.75 + rand() * 0.4;
        }
      }
      if (y < pine - 0.08 - rand() * 0.057 || y < 0.046 + 0.127 * Math.cos(x * 6) + rand() * 0.021) {
        c = colours[5];
        tone = 0.64 + rand() * 0.53;
      }
      const tooth = rand() * 17 + ((i % 2) + (j % 2)) * 3;
      pixels.set([c[0] * tone + tooth, c[1] * tone + tooth, c[2] * tone + tooth, 255], 4 * (i + w * j));
    }
  }
  const map = new T.DataTexture(new Uint8Array(pixels.buffer), w, h);
  map.colorSpace = T.SRGBColorSpace;
  map.generateMipmaps = true;
  map.minFilter = T.LinearMipmapLinearFilter;
  map.magFilter = T.LinearFilter;
  map.needsUpdate = true;
  return map;
}

export function landscape(p: T.Group, identifier: number) {
  const canvas = paint(0xffefdd, 0.92);
  canvas.map = paintValley(identifier);
  const w = 1.13,
    h = 0.738;
  block(p, bark, 0, 0, 0.033, w + 0.172, h + 0.172, 0.069, 0.011);
  block(p, walnut, 0, 0, 0.057, w + 0.134, h + 0.134, 0.084, 0.014);
  block(p, brass, 0, 0, 0.092, w + 0.034, h + 0.034, 0.024, 0.005);
  mesh(p, canvas, new T.PlaneGeometry(w, h), 0, 0, 0.105);
  for (const s of [-1, 1]) {
    block(p, brass, 0, s * (h * 0.5 + 0.059), 0.092, w + 0.14, 0.022, 0.027, 0.005);
    block(p, brass, s * (w * 0.5 + 0.059), 0, 0.092, 0.022, h + 0.13, 0.027, 0.005);
    for (const t of [-1, 1]) {
      const x = t * (w * 0.5 + 0.055),
        y = s * (h * 0.5 + 0.052);
      ring(p, brass, x, y, 0.113, 0.031, 0.008, 10);
      ball(p, brass, x, y, 0.113, 0.018, 0.018, 0.012, 7);
    }
  }
}
