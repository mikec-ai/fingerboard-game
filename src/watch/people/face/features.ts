import * as T from 'three';
import { surface, type Surface } from '../surface.ts';
import type { anatomy } from './planes.ts';

type Vertex = [x: number, y: number, z: number, color: T.Color, blinkY?: number, blinkZ?: number];
type Stroke = (n: number, rows: number, point: (u: number, v: number) => Vertex, loop?: boolean) => void;
type Oval = (
  color: T.Color,
  x: number,
  y: number,
  z: number,
  w: number,
  h: number,
  d: number,
  tilt?: number,
  n?: number,
) => void;
type Pigment = { skin: T.Color; lip: T.Color; brow: T.Color; ink: T.Color };
export type Brush = {
  strip: Stroke;
  oval: Oval;
  use: (s: Surface) => void;
  eyeClosure: (dy: number, dz: number) => void;
};
const { sin, cos, sqrt, abs, PI } = Math;
const turn = PI * 2;
const arc = (x: number) => sqrt(Math.max(0, 1 - x * x));
const tint = (c: T.Color, l: number) => c.clone().multiplyScalar(l);
const rose = (c: T.Color, to: T.Color, t: number) => c.clone().lerp(to, t);

export function features(
  painter: Brush,
  skull: ReturnType<typeof anatomy>,
  colors: Pigment,
  id: number,
  feminine: boolean,
) {
  const { strip, oval, use } = painter;
  const { face, nasalWidth, age, eye, lid, expression, browRise } = skull;
  const { skin, lip, ink, brow } = colors;
  const ear = rose(skin, lip, 0.24),
    sclera = rose(new T.Color(0xada799), skin, 0.22);
  const iris = new T.Color([0x446053, 0x855033, 0x5d4635, 0x506983, 0x8e692f][id % 5]);
  const pupil = new T.Color(0x171317);
  const light = new T.Color(0xc6ced7).multiplyScalar(1.13);
  const eyeShadow = rose(ink, skin, 0.16),
    lash = rose(ink, brow, 0.34);
  const ageLine = rose(skin, lip, 0.19);
  const gaze = 0.004 * sin(id * 7);
  for (const s of [-1, 1]) {
    use(surface.skin);
    oval(ear, s * 0.301, 0.415, -0.017, 0.042, 0.088, 0.053, -s * 0.18);
    oval(tint(ear, 0.53), s * 0.333, 0.426, 0.009, 0.013, 0.052, 0.022, -s * 0.25, 6);
    oval(tint(ear, 0.94), s * 0.344, 0.45, -0.004, 0.008, 0.03, 0.022, -s * 0.2, 5);
    if (feminine && id % 3 !== 0) {
      use(surface.brass);
      oval(new T.Color(0xe7b563), s * 0.308, 0.338, 0.012, 0.012, 0.014, 0.014, 0, 6);
    }
    use(surface.skin);
    const noseX = s * 0.04 * nasalWidth;
    oval(tint(ear, 0.19), noseX, 0.293, face(noseX, 0.293) + 0.002, 0.013, 0.0046, 0.006, 0.19 * s, 6);

    // A continuous wet surface spans both corners. The lids curl over
    // its edges with the upper lashes slightly projecting over the iris.
    const xc = s * eye,
      yc = 0.474 + 0.002 * s * sin(id * 4.8);
    const rise = 0.003 + 0.004 * cos(id * 8.4);
    const socket = (a: number) => yc + s * a * rise;
    const cornea = (a: number, y: number) =>
      face(xc + 0.066 * a, y) + 0.006 + 0.023 * (1 - a * a) - 0.005 * ((y - socket(a)) / 0.028) ** 2;
    const upper = (a: number) => socket(a) + arc(a) * lid * (1.34 - 0.12 * s * a);
    const lower = (a: number) => socket(a) - arc(a) * lid * (0.94 + 0.1 * s * a);
    // At full blink the lower rim rises slightly and the upper lid sweeps
    // over the iris. Push the occluded surface below the closed lashes.
    const seam = (a: number) => socket(a) - 0.006 * arc(a);
    const seamZ = (a: number) => cornea(a, seam(a)) + 0.004;
    use(surface.eye);
    strip(
      12,
      3,
      (u, j) => {
        const a = 2 * u - 1,
          x = xc + 0.066 * a;
        const y = lower(a) + ((upper(a) - lower(a)) * j) / 3;
        const color = tint(rose(sclera, ear, abs(a) ** 4 * 0.78), [0.63, 0.96, 0.9, 0.48][j]);
        return [x, y, cornea(a, y), color, seam(a) - y, -0.005];
      },
      false,
    );
    // Clip a concentric corneal disc against the opening instead of
    // letting an eyeball protrude through the eyelids.
    strip(12, 4, (u, j) => {
      const angle = -turn * u,
        r = [0.0005, 0.01, 0.012, 0.022, 0.0245][j];
      const x = xc + gaze + r * cos(angle),
        a = (x - xc) / 0.066;
      const y = T.MathUtils.clamp(yc + 0.004 + r * sin(angle), lower(a) + 0.001, upper(a) - 0.001);
      const hue =
        j < 2
          ? pupil
          : j === 4
            ? tint(iris, 0.32)
            : tint(iris, 1.09 - 0.62 * sin(angle) + 0.13 * cos(4 * angle));
      return [x, y, cornea(a, y) + 0.002 + 0.005 * (1 - r / 0.025), hue, seam(a) - y, -0.011];
    });
    painter.eyeClosure(-0.018, -0.016);
    oval(
      light,
      xc + gaze - 0.008,
      yc + 0.011,
      cornea((gaze - 0.008) / 0.066, yc + 0.011) + 0.007,
      0.0045,
      0.0045,
      0.003,
      0,
      5,
    );

    painter.eyeClosure(0, 0);
    use(surface.skin);
    const line = tint(ageLine, 0.79 - 0.19 * age);
    strip(
      12,
      5,
      (u, j) => {
        const a = u * 2 - 1,
          x = xc + 0.066 * a,
          curve = arc(a),
          top = upper(a);
        const y = top + [-0.002, 0.005, 0.012, 0.025, 0.032, 0.043][j] * curve;
        const gap = cornea(a, top) - face(x, top);
        const z =
          face(x, y) + 0.001 + [gap, gap + 0.003, gap + 0.003, gap * 0.53, gap * 0.33, 0.0002][j] * curve;
        const weight = [1, 1, 0.83, 0.54, 0.34, 0][j];
        return [
          x,
          y,
          z,
          [lash, lash, ageLine, skin, line, skin][j],
          weight * (seam(a) - top),
          weight * (seamZ(a) - cornea(a, top)),
        ];
      },
      false,
    );
    strip(
      12,
      4,
      (u, j) => {
        const a = u * 2 - 1,
          x = xc + 0.066 * a,
          curve = arc(a),
          base = lower(a);
        const y = base + [-0.027, -0.016, -0.007, -0.003, 0.0012][j] * curve;
        const gap = cornea(a, base) - face(x, base);
        const z = face(x, y) + 0.001 + gap * [0.01, 0.28, 0.8, 1, 1.02][j] * curve;
        const weight = [0, 0.25, 0.8, 1, 1][j];
        return [
          x,
          y,
          z,
          [ageLine, line, tint(skin, 1.13), ageLine, eyeShadow][j],
          weight * (seam(a) - base),
          weight * (seamZ(a) - cornea(a, base)),
        ];
      },
      false,
    );
    // Arch height, fullness and the slight asymmetry of the two eyebrows
    // carry expression even once the eye is reduced to a few pixels.
    use(surface.hair);
    strip(
      12,
      3,
      (u, j) => {
        const a = u * 2 - 1,
          t = s * a;
        const x = xc + s * 0.007 + a * 0.091;
        const arch = cos((t - 0.16) * 1.52);
        const y =
          0.544 +
          browRise * arch -
          0.014 * t -
          0.011 * t * t +
          0.005 * s * sin(id * 2.7) +
          j * (feminine ? 0.007 : 0.01) * arc(a) * (1 - 0.41 * t);
        const shade = [0.81, 0.61, 0.97, 1.52][j] + 0.22 * sin(27 * a);
        return [x, y, face(x, y) + 0.004 + 0.004 * arc(a), tint(brow, shade)];
      },
      false,
    );
  }
  use(surface.skin);
  const mouth = rose(skin, lip, feminine ? 0.53 : 0.36);
  const width = 0.098 + 0.006 * sin(id * 8);
  strip(
    14,
    6,
    (u, j) => {
      const a = 2 * u - 1,
        x = a * width;
      const widthAt = 1 - a * a,
        curve = Math.pow(widthAt, 0.69);
      const cupid = Math.exp(-(((abs(a) - 0.27) / 0.22) ** 2));
      const seam = 0.195 + expression * a * a + 0.002 * sin(a * PI) + 0.003 * cupid;
      const py = seam + [-0.024, -0.012, -0.004, -0.001, 0.002, 0.011, 0.019 + 0.004 * cupid][j] * curve;
      const color = tint(mouth, [0.73, 1.14, 0.84, 0.4, 0.38, 0.85, 0.93][j] * (1 - 0.19 * a * a));
      const push = [0.001, 0.013, 0.012, 0.009, 0.012, 0.015, 0.001][j];
      return [x, py, face(x, py) + 0.002 + push * widthAt, color];
    },
    false,
  );
}
