import * as T from 'three';
import type { Brush } from './features.ts';
import { section, type anatomy } from './planes.ts';

const { cos, sin, PI } = Math;
const smooth = T.MathUtils.smoothstep;

// Sample the same surface for the scalp, the comb lines and the loose
// strands near the temples. Local height follows the different skulls.
export function locks(
  pen: Brush,
  skull: ReturnType<typeof anatomy>,
  hair: T.Color,
  id: number,
  feminine: boolean,
  detailed: boolean,
  covered: boolean,
) {
  const { face, age } = skull;
  const { strip } = pen;
  const root = feminine ? 0.16 + 0.19 * cos(id * 4) : -0.37 + 0.13 * cos(id * 4);
  const silver = new T.Color(0xafa598);
  const shade = (value: number, grey = 0) => hair.clone().lerp(silver, grey).multiplyScalar(value);
  const greying = smooth(age, 0.82, 0.998);
  function hairline(a: number) {
    const base = cos(a);
    return (
      0.211 +
      0.338 * smooth(base, -0.54, -0.046) +
      (0.203 + 0.054 * age) * smooth(base, 0.17, 0.86) -
      0.018 * sin(4 * a + 0.75 * id) +
      0.01 * cos(7 * a + 0.5 * id)
    );
  }
  function point(
    a: number,
    h: number,
    over: number,
    rise: number,
    hue: T.Color,
  ): [number, number, number, T.Color] {
    const [w, back, front] = section(h),
      base = cos(a);
    const z =
      base > 0 ? face(sin(a) * w, h, [w, back, front]) : (back + front) / 2 + (base * (front - back)) / 2;
    return [sin(a) * (w + over), h + rise, z + base * over, hue];
  }
  const waves = detailed ? 8 : 4;
  strip(detailed ? 34 : 10, waves, (u, j) => {
    const a = u * PI * 2,
      base = cos(a),
      v = Math.max(0, j - 1) / (waves - 1);
    const start = hairline(a);
    const h = start + (1 - start) * sin(0.5 * PI * v);
    const strand = cos(15 * a + v * 6 + id);
    const swept = Math.exp(-(((sin(a) - root + 0.34 * v) / 0.45) ** 2)) * Math.max(base, 0);
    const margin =
      (1 - v) * (j === 0 ? -0.029 : 0.025 + 0.008 * strand + 0.029 * swept) * (covered ? 0.83 : 1);
    return point(
      a,
      h,
      margin,
      (0.05 + 0.071 * swept * (1 - v)) * v,
      shade((j === 0 ? 0.41 : 0.887) + 0.24 * strand + 0.36 * v, greying * (1 - v) * 0.55),
    );
  });
  if (!detailed) return;

  for (const side of [-1, 1]) {
    // Sweep individual locks from the part over the forehead and tuck
    // them just above the ear. Narrow ends cover the return on the scalp.
    if (!covered)
      for (let k = 0; k < 5; k++) {
        const saltShift = sin(2.7 * k + id * 0.8);
        const salt = greying * (0.17 + 0.091 * k);
        strip(
          12,
          2,
          (u, j) => {
            const v = side === 1 ? u : 1 - u;
            const width = Math.pow(Math.max(0, sin(PI * v)), 0.49);
            const a = root * (1 - v) + side * (1.421 * v + 0.033 * k) + 0.11 * saltShift;
            const start = hairline(a);
            const drape =
              0.039 * sin(PI * 1.64 * v + 0.29 * k) + 0.009 * cos(PI * 3.1 * v + side) + 0.016 * saltShift;
            const h = Math.min(
              0.985,
              start - 0.047 + drape + 0.033 * k + (j - 1) * 0.025 * width + 0.075 * (1 - width),
            );
            const r =
              width *
                (0.041 + 0.014 * sin(PI * v) + 0.007 * cos(9 * v + k + side) + 0.012 * Number(j === 1)) -
              0.015 -
              0.034 * (1 - width);
            return point(
              a,
              h,
              r,
              0.018 * width,
              shade([0.64, 1.51, 1.01][j] * (0.84 + 0.13 * sin((4 + k) * v)), salt),
            );
          },
          false,
        );
      }
    // A wisp by the temple exposes skin and follows the curve of the ear.
    for (let k = 0; k < 2; k++) {
      strip(5, 6, (u, j) => {
        const v = j / 6,
          a = 2 * PI * u,
          r = (k ? 0.017 : 0.034) * sin(v * PI * 0.87 + 0.06);
        const x = 0.279 + 0.019 * sin(v * PI) - 0.023 * v + 0.006 * k;
        const y = 0.448 + 0.212 * v - 0.009 * side + 0.012 * k;
        const z = 0.089 + 0.022 * cos(2.5 * PI * v + k) + 0.106 * v + 0.028 * k;
        return [
          side * x + sin(a) * r,
          y,
          z + cos(a) * r * 1.38,
          shade(0.73 + 0.27 * sin(PI * v) + 0.29 * cos(3 * a), greying * 0.53),
        ];
      });
    }
  }
}
