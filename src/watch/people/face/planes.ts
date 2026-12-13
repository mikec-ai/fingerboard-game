import { MathUtils } from 'three';

// Lengths are fractions of chin-to-crown height. Left/right share a
// profile, then the facial muscles supply an individual expression.
const { sin, cos, abs, exp } = Math;
const smooth = MathUtils.smoothstep;
const bell = (x: number) => exp(-x * x);
const field = (x: number, y: number) => exp(-x * x - y * y);

// Skull envelope in horizontal slices. The jaw tapers toward the chin,
// leaving enough room behind it to seat the neck and the ears.
export const sections = [
  [0, 0.023, 0.237, 0.305],
  [0.024, 0.093, 0.13, 0.352],
  [0.061, 0.149, 0.036, 0.369],
  [0.105, 0.19, -0.017, 0.364],
  [0.151, 0.223, -0.075, 0.371],
  [0.195, 0.243, -0.133, 0.374],
  [0.244, 0.258, -0.19, 0.369],
  [0.296, 0.27, -0.257, 0.36],
  [0.35, 0.282, -0.327, 0.355],
  [0.41, 0.296, -0.4, 0.352],
  [0.47, 0.299, -0.448, 0.35],
  [0.543, 0.298, -0.48, 0.367],
  [0.635, 0.304, -0.499, 0.37],
  [0.721, 0.3, -0.475, 0.356],
  [0.793, 0.28, -0.433, 0.331],
  [0.867, 0.239, -0.378, 0.276],
  [0.93, 0.181, -0.284, 0.187],
  [0.979, 0.106, -0.183, 0.073],
  [1, 0.002, -0.066, -0.06],
];
const low = [0, 0.062, 0.195, 0.296, 0.41, 0.543, 0.721, 0.867, 1];
const high = [
  0, 0.025, 0.067, 0.098, 0.123, 0.15, 0.181, 0.213, 0.241, 0.263, 0.278, 0.29, 0.301, 0.312, 0.326, 0.343,
  0.366, 0.385, 0.407, 0.427, 0.443, 0.459, 0.475, 0.493, 0.512, 0.533, 0.551, 0.573, 0.637, 0.705, 0.79,
  0.875, 0.943, 0.983, 1,
];

export function section(y: number) {
  let i = 1;
  while (i < sections.length - 1 && sections[i][0] < y) i++;
  const a = sections[i - 1],
    b = sections[i],
    p = sections[Math.max(0, i - 2)],
    q = sections[Math.min(sections.length - 1, i + 1)];
  const span = b[0] - a[0],
    t = (y - a[0]) / span;
  // The cubic slopes are with respect to height. Closely spaced lip and
  // eyelid rows must not introduce a new crease in the side of the jaw.
  return [1, 2, 3].map((k) => {
    const m0 = (b[k] - p[k]) / (b[0] - p[0]),
      m1 = (q[k] - a[k]) / (q[0] - a[0]);
    return a[k] + (b[k] - a[k]) * t * t * (3 - 2 * t) + span * t * (1 - t) * (m0 * (1 - t) - m1 * t);
  });
}

export function anatomy(id: number, feminine: boolean, detailed: boolean) {
  const age = 0.5 + 0.5 * sin(2.37 * id - 0.56);
  const width = (feminine ? 1.058 : 1.094) + 0.059 * sin(id * 4);
  const jaw = (feminine ? -0.017 : 0.083) + 0.081 * sin(id * 8 + 0.2);
  const jawScale = (y: number) => 1 + jaw * (1 - smooth(y, 0.125, 0.41));
  const expression = 0.008 + 0.012 * cos(id * 3.7);
  const eye = 0.129 + 0.006 * sin(3 * id);
  const lid = 0.0175 + 0.002 * cos(id * 4.7) - 0.004 * age;
  const browRise = 0.016 + 0.009 * sin(id * 5);
  const nose = (feminine ? 0.836 : 1.01) + 0.124 * cos(id * 2 + 0.9);
  const nasalWidth = 1 + 0.12 * cos(id * 5.03);
  const cheekbone = 0.013 + 0.004 * sin(id * 1.45);
  const smileFold = (x: number, y: number) =>
    field((abs(x) - 0.071 - (0.304 - y) * 0.34) / 0.016, (y - 0.244) / 0.075);

  function face(x: number, y: number, r = section(y)) {
    const [w, back, front] = r;
    const span = abs(x) / (w * jawScale(y)),
      dx = abs(x) - eye;
    const plane = front + (front - back) * 0.5 * (Math.pow(Math.max(0, 1 - span * span), 0.355) - 1);
    const weight = smooth(y, 0.005, 0.073) * (1 - smooth(y, 0.71, 0.84));
    if (!weight) return plane;
    const cheek = cheekbone * field((dx - 0.018) / 0.09, (y - 0.397) / 0.067);
    const orbit = field(dx / 0.091, (y - 0.474 - 0.033 * dx) / 0.043);
    const temple = field((abs(x) - 0.26) / 0.042, (y - 0.519) / 0.078);
    const arch = field(dx / 0.119, (y - 0.549) / 0.039);
    const chin = field(x / 0.086, (y - 0.073) / 0.05);
    const muzzle = field(x / 0.103, (y - 0.19) / 0.078);
    const bridge = field(x / (0.037 * nasalWidth), (y - 0.427) / 0.11);
    const ridge = field(x / (0.044 * nasalWidth), (y - 0.364) / 0.069);
    const tip = field(x / (0.046 * nasalWidth), (y - 0.319) / 0.033);
    const wing = field((abs(x) - 0.052 * nasalWidth) / 0.023, (y - 0.306) / 0.021);
    const septum = field(x / 0.016, (y - 0.29) / 0.02);
    const philtrum = field((abs(x) - 0.016) / 0.012, (y - 0.248) / 0.032);
    const mouthFold = field(x / 0.066, (y - 0.147) / 0.015);
    const buccal = field((abs(x) - 0.189) / 0.055, (y - 0.253) / 0.073);
    const fold = smileFold(x, y);
    return (
      plane +
      weight *
        (cheek -
          0.027 * orbit +
          (0.009 + 0.004 * age) * arch -
          0.008 * temple +
          0.007 * chin +
          0.023 * muzzle -
          0.004 * mouthFold +
          0.004 * philtrum -
          (0.002 + 0.006 * age) * buccal -
          (0.002 + 0.006 * age) * fold +
          nose * (0.037 * bridge + 0.041 * ridge + 0.06 * tip + 0.034 * wing + 0.02 * septum))
    );
  }
  return {
    age,
    width,
    jawScale,
    eye,
    expression,
    face,
    lid,
    browRise,
    nasalWidth,
    smileFold,
    planes: (detailed ? high : low).map((y) => [y, ...section(y)]),
  };
}
