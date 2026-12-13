import * as T from 'three';

export interface Portrait {
  id: number;
  job: string;
  name?: string;
  skin: number;
  hair: number;
  feminine: boolean;
  hat: number;
  trim: number;
}

const { sin, cos, PI, sqrt, abs } = Math;
const turn = 2 * PI;
const smooth = T.MathUtils.smoothstep;
const tint = (color: T.Color, amount: number) => color.clone().multiplyScalar(amount);
const mix = (color: T.Color, toward: T.Color, amount: number) => color.clone().lerp(toward, amount);
type Vertex = [x: number, y: number, z: number, color: T.Color];

// Sculpt in chin-to-crown units, facing +Z. Each profile gives height,
// half-width, rear and front depth. The lower rings shrink toward the
// chin rather than the neck axis.
const sections = [
  [0, 0.025, 0.24, 0.301],
  [0.033, 0.115, 0.123, 0.355],
  [0.086, 0.178, 0.006, 0.365],
  [0.135, 0.218, -0.092, 0.366],
  [0.19, 0.24, -0.155, 0.378],
  [0.242, 0.251, -0.202, 0.374],
  [0.275, 0.264, -0.249, 0.365],
  [0.298, 0.27, -0.274, 0.362],
  [0.326, 0.279, -0.314, 0.363],
  [0.381, 0.29, -0.382, 0.356],
  [0.432, 0.298, -0.421, 0.35],
  [0.473, 0.296, -0.452, 0.348],
  [0.502, 0.295, -0.466, 0.355],
  [0.546, 0.298, -0.484, 0.369],
  [0.595, 0.302, -0.49, 0.369],
  [0.708, 0.304, -0.471, 0.363],
  [0.781, 0.294, -0.434, 0.341],
  [0.873, 0.258, -0.376, 0.278],
  [0.944, 0.19, -0.292, 0.186],
  [0.989, 0.083, -0.168, 0.044],
  [1, 0.002, -0.066, -0.06],
];

function section(y: number) {
  let index = 1;
  while (index < sections.length - 1 && y > sections[index][0]) index++;
  const a = sections[index - 1],
    b = sections[index];
  const t = (y - a[0]) / (b[0] - a[0]);
  return [1, 2, 3].map((i) => a[i] + t * (b[i] - a[i]));
}

export function head(profile: Portrait, detailed = true) {
  const { id, job, feminine } = profile;
  const skin = new T.Color(profile.skin),
    hair = new T.Color(profile.hair);
  const trim = new T.Color(profile.trim);
  const ink = new T.Color(0x241c1a),
    lip = new T.Color(0x963a32);
  const brow = mix(hair, ink, 0.47);
  const width = (feminine ? 1.025 : 1.061) + 0.039 * sin(id * 4);
  const jaw = (feminine ? -0.04 : 0.039) + 0.061 * sin(id * 8 + 0.2);
  const expression = 0.011 + 0.009 * cos(id * 3.7);
  const eye = 0.131 + 0.005 * sin(3 * id);
  const nose = (feminine ? 0.88 : 1.02) + 0.084 * cos(id * 2);
  const positions: number[] = [],
    colors: number[] = [],
    indices: number[] = [];

  // Closed strips share vertices around the seam, so smooth normals
  // continue over the temples and around the crown of the hat.
  function strip(n: number, steps: number, vertex: (u: number, j: number) => Vertex, loop = true) {
    const start = positions.length / 3,
      stride = loop ? n : n + 1;
    for (let j = 0; j <= steps; j++)
      for (let i = 0; i < stride; i++) {
        const [x, y, z, c] = vertex(i / n, j);
        positions.push(x * width, y, z);
        colors.push(c.r, c.g, c.b);
        if (j === steps || i === n) continue;
        const a = start + j * stride + i,
          b = start + j * stride + ((i + 1) % stride);
        indices.push(a, b, a + stride, b, b + stride, a + stride);
      }
  }

  function oval(
    color: T.Color,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
    tilt = 0,
    segments = 8,
  ) {
    const n = detailed ? segments : 6,
      rows = detailed ? (segments > 6 ? 5 : 3) : 3;
    strip(n, rows, (u, j) => {
      const v = (j / rows - 0.5) * 3.125;
      const dx = sin(turn * u) * w * cos(v),
        dy = sin(v) * h;
      return [
        x + dx * cos(tilt) - dy * sin(tilt),
        y + dy * cos(tilt) + dx * sin(tilt),
        z + d * cos(turn * u) * cos(v),
        tint(color, 0.82 + (0.23 * j) / rows),
      ];
    });
  }

  // Sculpt the eye sockets, zygomatic arch, muzzle, bridge and tip
  // directly into the skin. The same function seats brows and lashes.
  function face(x: number, y: number, r = section(y)) {
    const [w, back, front] = r;
    const t = abs(x) / (w * jawScale(y));
    const plane = (front - back) * 0.5;
    const eyeSpan = (abs(x) - eye) / 0.088;
    const orbit = Math.exp(-(eyeSpan ** 2));
    const central = Math.exp(-((x / 0.088) ** 2));
    const root = 0.23 + 0.77 * smooth(y, 0.25, 0.33);
    const bridge = Math.exp(-((x / (0.044 + 0.016 * (1 - smooth(y, 0.32, 0.5)))) ** 2));
    const noseDepth =
      nose *
      bridge *
      root *
      (1 - smooth(y, 0.4, 0.578)) *
      (0.066 + 0.036 * Math.exp(-(((y - 0.334) / 0.041) ** 2)));
    const weight = smooth(y, 0.01, 0.12) * (1 - smooth(y, 0.73, 0.9));
    return (
      front +
      plane * (Math.pow(Math.max(0, 1 - t * t), 0.32) - 1) +
      weight *
        (orbit *
          (0.019 * Math.exp(-(((y - 0.398) / 0.075) ** 2)) -
            0.022 * Math.exp(-(((y - 0.478) / 0.042) ** 2))) +
          central * 0.021 * Math.exp(-(((y - 0.205) / 0.11) ** 2)) +
          noseDepth * smooth(y, 0.267, 0.305) +
          0.045 * Math.exp(-(((abs(x) - 0.051) / 0.023) ** 2 + ((y - 0.307) / 0.023) ** 2)))
    );
  }
  function jawScale(y: number) {
    return 1 + jaw * (1 - smooth(y, 0.125, 0.385));
  }

  const planes = detailed
    ? sections
    : sections.filter((_, i) => [0, 2, 5, 8, 11, 14, 16, 18, 20].includes(i));
  const angles = [
    0,
    0.087,
    0.168,
    0.247,
    0.345,
    0.456,
    0.573,
    0.716,
    0.918,
    1.159,
    1.428,
    1.669,
    1.943,
    2.231,
    2.51,
    2.854,
    PI,
  ];
  const n = detailed ? 32 : 10;
  strip(n, planes.length - 1, (u, j) => {
    const [y, w, rear, front] = planes[j];
    const a = detailed ? (u > 0.5 ? -1 : 1) * angles[Math.round(n * Math.min(u, 1 - u))] : turn * u,
      x = w * jawScale(y) * sin(a);
    const z = cos(a) >= 0 ? face(x, y, [w, rear, front]) : (rear + front) / 2 + ((front - rear) * cos(a)) / 2;
    const blush =
      smooth(cos(a), 0.2, 0.7) * Math.exp(-(((abs(x) - 0.171) / 0.114) ** 2 + ((y - 0.36) / 0.078) ** 2));
    const shade =
      1 -
      0.25 * Math.exp(-(((y - 0.48) / 0.042) ** 2 + ((abs(x) - eye) / 0.087) ** 2)) -
      0.25 * (1 - smooth(y, 0, 0.132));
    return [x, y, z, tint(mix(skin, lip, 0.21 * blush), shade)];
  });

  if (detailed) {
    for (const s of [-1, 1]) {
      const ear = mix(skin, lip, 0.14);
      oval(ear, s * 0.303, 0.418, -0.011, 0.046, 0.091, 0.051, -s * 0.18);
      oval(tint(ear, 0.61), s * 0.334, 0.421, 0.018, 0.012, 0.054, 0.023, -s * 0.18);
      oval(tint(ear, 0.795), s * 0.344, 0.45, 0.005, 0.008, 0.031, 0.018, -s * 0.2, 5);
      if (feminine && id % 3 !== 0) oval(new T.Color(0xd9ae60), s * 0.303, 0.335, 0.016, 0.015, 0.019, 0.015);
      oval(tint(skin, 0.23), 0.035 * s, 0.295, 0.403, 0.014, 0.005, 0.011);
      const eyeWhite = mix(skin, new T.Color(0x9b9080), 0.45);
      const iris = mix(ink, new T.Color(id % 2 === 0 ? 0x345058 : 0x503224), 0.81);
      // Open almond, folded upper lid and a thin lash line.
      const arc = (x: number) => sqrt(Math.max(0, 1 - x * x));
      strip(
        10,
        5,
        (u, j) => {
          const a = u * 2 - 1,
            x = s * eye + 0.063 * a,
            y = 0.477 + s * a * 0.003;
          const curve = arc(a);
          const py = y + curve * [-0.032, -0.012, 0.013, 0.02, 0.039, 0.059][j];
          const offset = [0.003, 0.012, 0.016, 0.018, 0.009, 0.002][j] * curve;
          const color = [tint(skin, 0.8), eyeWhite, eyeWhite, brow, tint(skin, 0.9), skin][j];
          return [x, py, face(x, py) + offset + 0.002, color];
        },
        false,
      );
      const z = face(eye, 0.475);
      oval(iris, s * eye, 0.478, z + 0.021, 0.025, 0.017, 0.009);
      oval(ink, s * eye, 0.477, z + 0.028, 0.014, 0.012, 0.005);
      oval(new T.Color(0xd6b79c), s * eye - 0.006, 0.483, z + 0.033, 0.004, 0.004, 0.002, 0, 5);
      strip(
        9,
        2,
        (u, j) => {
          const a = u * 2 - 1,
            b = s * a;
          const x = s * (eye + 0.005) + a * 0.088;
          const y =
            0.538 +
            (0.024 + 0.006 * sin(id)) * sin((b + 1) * 1.47) -
            0.009 * b +
            j * (feminine ? 0.01 : 0.014) * arc(a) * (1 - 0.41 * b);
          return [x, y, face(x, y) + 0.006 + arc(a) * 0.004, tint(brow, 0.74 + j * 0.19)];
        },
        false,
      );
    }
    const mouth = mix(skin, lip, feminine ? 0.46 : 0.27);
    strip(
      12,
      4,
      (u, j) => {
        const a = u * 2 - 1,
          x = a * 0.1,
          curve = 1 - a * a;
        const upper = 0.198 + expression * a * a;
        const py = upper + [-0.026, -0.007, -0.003, 0.004, 0.018 + 0.008 * sin(abs(a) * 5)][j] * curve;
        const c = [mouth, tint(mouth, 1.06), tint(mouth, 0.31), tint(mouth, 0.51), mouth][j];
        return [x, py, face(x, py) + 0.002 + curve * [0.002, 0.012, 0.012, 0.014, 0.003][j], c];
      },
      false,
    );
  }

  if (!detailed) {
    // At street scale the orbit and lips are subpixel. Keep a slight
    // suggestion of the brow line to preserve expression on LOD changes.
    for (const side of [-1, 1])
      strip(
        4,
        1,
        (u, j) => {
          const a = u * 2 - 1,
            x = side * eye + a * 0.072;
          const y = 0.464 + 0.038 * j * (1 - a * a);
          return [x, y, face(x, y) + 0.012, tint(skin, 0.31)];
        },
        false,
      );
  }

  const crown = (color: T.Color, rings: number[][], wave = 0, pleats = 0) => {
    strip(detailed ? 26 : 10, rings.length - 1, (u, j) => {
      const a = u * turn,
        [y, w, d, z = 0, l = 1] = rings[j];
      const fold = pleats * cos(11 * a);
      return [
        sin(a) * w * (1 + fold),
        y + wave * w * (0.72 * sin(2 * a) + 0.43 * cos(3 * a)),
        cos(a) * d * (1 + fold) + z,
        tint(color, l * (1 + 2 * fold)),
      ];
    });
  };
  const waves = detailed ? 9 : 4;
  // The hidden return on the hairline closes the edge against the skin.
  strip(detailed ? 36 : 10, waves, (u, j) => {
    const a = u * turn,
      v = Math.max(0, j - 1) / (waves - 1),
      base = cos(a);
    const start =
      0.215 +
      0.362 * smooth(base, -0.54, -0.046) +
      0.199 * smooth(base, 0.27, 0.85) -
      0.027 * sin(4 * a + 0.75 * id) +
      0.011 * cos(7 * a + 0.5 * id);
    const h = start + (1 - start) * sin(0.5 * PI * v);
    const [w, back, front] = section(h);
    const part = feminine ? 0.38 : -0.4;
    const strand = cos(15 * a + v * 4 + id);
    const swept = Math.exp(-(((sin(a) - part + 0.34 * v) / 0.45) ** 2)) * Math.max(base, 0);
    const margin = (1 - v) * (j === 0 ? -0.015 : 0.031 + 0.011 * strand + 0.039 * swept);
    const z =
      base > 0 ? face(sin(a) * w, h, [w, back, front]) : (back + front) / 2 + (base * (front - back)) / 2;
    return [
      sin(a) * (w + margin),
      h + (0.055 + 0.062 * swept * (1 - v)) * v,
      z + base * margin,
      tint(hair, (j === 0 ? 0.47 : 0.89) + 0.24 * strand + 0.36 * v),
    ];
  });
  if (detailed) {
    // Strands sweep from the temples into a close-cropped sideburn or
    // back over the ear. The exposed margin casts a little relief.
    for (const side of [-1, 1]) {
      strip(7, 6, (u, j) => {
        const v = j / 6,
          a = turn * u,
          r = 0.042 * Math.sin(v * PI * 0.93 + 0.09);
        const x = 0.275 + 0.026 * sin(v * PI) - 0.049 * v;
        const y = 0.475 + 0.233 * v - 0.02 * side;
        const z = 0.089 + 0.022 * cos(2.5 * PI * v) + 0.122 * v;
        return [
          side * x + sin(a) * r,
          y,
          z + cos(a) * r * 1.46,
          tint(hair, 0.77 + 0.27 * sin(PI * v) + 0.19 * cos(3 * a)),
        ];
      });
    }
  }
  if (feminine) {
    // Low coiled chignon wrapped with a length of ribbon.
    oval(hair, 0, 0.391, -0.452, 0.175, 0.152, 0.155, 0.02, 12);
    if (detailed) {
      for (const side of [-1, 1]) {
        oval(tint(hair, 1.16), 0.071 * side, 0.392, -0.531, 0.092, 0.133, 0.063, side * 0.32);
      }
      oval(trim, 0, 0.507, -0.498, 0.122, 0.025, 0.044, 0.09);
    }
  }
  const straw = /farmer|gardener|herbalist|florist|beekeeper|orchardist|botanist/i.test(job);
  const railway = /postwoman|porter|stationmaster|lightkeeper|pilot|navigator/i.test(job);
  const spectacles = /clockmaker|optician|astronomer|bookseller|teacher/i.test(job);
  const linen = /baker|miller|innkeeper/i.test(job);
  const atelier =
    /weaver|tailor|joiner|carpenter|painter|potter|glassblower|engraver|shipwright|shepherd|ropemaker/i.test(
      job,
    );
  const felt = new T.Color(profile.hat);
  const gilt = new T.Color(0xd4af64);
  if (straw) {
    const raffia = new T.Color(id % 3 ? 0xae8147 : 0xd0a568);
    // A gently bent brim, lower at the brow than at the crown.
    crown(
      raffia,
      [
        [0.703, 0.375, 0.49, -0.039, 0.6],
        [0.663, 0.641, 0.688, -0.04, 0.87],
        [0.686, 0.648, 0.691, -0.04, 1.12],
        [0.732, 0.382, 0.503, -0.04],
        [0.745, 0.381, 0.501, -0.04],
        [0.999, 0.315, 0.398, -0.057],
        [1.078, 0.264, 0.304, -0.054],
        [1.099, 0.005, 0.005, -0.048],
      ],
      0.045,
    );
    if (detailed) {
      crown(
        trim,
        [
          [0.752, 0.389, 0.507, -0.04, 0.69],
          [0.809, 0.375, 0.483, -0.043],
          [0.821, 0.371, 0.48, -0.044, 1.16],
        ],
        0.045,
      );
      crown(
        tint(raffia, 0.8),
        [
          [0.665, 0.647, 0.696, -0.04],
          [0.678, 0.648, 0.696, -0.04],
        ],
        0.045,
      );
    }
  } else if (railway) {
    // Enamel button, piping, stitched band and a leather peak.
    crown(
      felt,
      [
        [0.621, 0.325, 0.43, -0.036, 0.56],
        [0.654, 0.376, 0.471, -0.038, 0.65],
        [0.839, 0.379, 0.49, -0.04],
        [0.937, 0.454, 0.552, -0.017],
        [1.004, 0.444, 0.541, -0.018],
        [1.053, 0.33, 0.389, -0.032],
        [1.09, 0.003, 0.003, -0.045],
      ],
      0.022,
    );
    crown(
      ink,
      [
        [0.672, 0.311, 0.361, 0.013, 0.64],
        [0.631, 0.338, 0.386, 0.185, 0.8],
        [0.65, 0.338, 0.386, 0.185],
        [0.68, 0.312, 0.361, 0.013],
      ],
      0.054,
    );
    if (detailed) {
      crown(tint(felt, 0.47), [
        [0.684, 0.381, 0.483, -0.04],
        [0.79, 0.388, 0.496, -0.04],
      ]);
      crown(gilt, [
        [0.721, 0.389, 0.495, -0.04],
        [0.74, 0.393, 0.495, -0.04],
      ]);
      oval(gilt, 0, 0.87, 0.49, 0.052, 0.056, 0.015);
      oval(tint(felt, 0.44), 0, 0.873, 0.505, 0.031, 0.035, 0.008);
    }
  } else if (linen || (feminine && atelier)) {
    const fabric = linen ? felt : trim;
    const folds = linen ? 0.058 : 0.018;
    // A gathered linen coif or a patterned kerchief. The cloth wraps
    // around the back of the skull and gathers just above the chignon.
    strip(detailed ? 36 : 10, 6, (u, j) => {
      const a = turn * u,
        base = cos(a);
      const drop = 0.423 * smooth(-base, -0.5, 0.79) + 0.064 * sin(a);
      const [y, w, d, c, l] = [
        [0.765, 0.302, 0.4, -0.037, 0.66],
        [0.744, 0.368, 0.495, -0.049, 0.8],
        [0.785, 0.386, 0.516, -0.052, 1.02],
        [0.914, 0.391, 0.518, -0.075, 0.83],
        [1.062, 0.355, 0.455, -0.093, 1.05],
        [1.134, 0.247, 0.276, -0.1, 1],
        [1.16, 0.003, 0.004, -0.113, 0.86],
      ][j];
      const corrugation = folds * cos(a * 12) * (j > 2 ? 1 : 0.06);
      const gather = 0.056 * smooth(-base, 0.24, 0.98) * (1 - j / 6);
      return [
        sin(a) * w * (1 + corrugation),
        y - drop * (1 - j / 6),
        c + base * d * (1 + corrugation) - gather,
        tint(fabric, l + 3 * corrugation),
      ];
    });
    if (detailed) {
      for (const s of [-1, 1]) oval(fabric, 0.076 * s, 0.311, -0.575, 0.068, 0.167, 0.042, s * 0.43);
      oval(tint(fabric, 0.78), 0, 0.449, -0.595, 0.07, 0.062, 0.074);
    }
  } else if (atelier) {
    crown(
      tint(felt, 0.89),
      [
        [0.626, 0.319, 0.436, -0.033, 0.6],
        [0.665, 0.362, 0.481, -0.031],
        [0.752, 0.377, 0.488, -0.041],
        [0.812, 0.424, 0.534, -0.031],
        [0.968, 0.379, 0.466, -0.067],
        [1.073, 0.241, 0.312, -0.06],
        [1.106, 0.003, 0.003, -0.07],
      ],
      0.07,
      0.021,
    );
    crown(
      tint(felt, 0.61),
      [
        [0.689, 0.313, 0.43, -0.04],
        [0.672, 0.341, 0.431, 0.116],
        [0.693, 0.341, 0.431, 0.116],
        [0.709, 0.318, 0.43, -0.04],
      ],
      0.038,
    );
    if (detailed) oval(trim, 0, 1.097, -0.069, 0.044, 0.026, 0.041);
  }
  if (
    !feminine &&
    (/miller|carpenter|clockmaker|merchant|shepherd|stationmaster|pilot/i.test(job) || id % 6 === 5)
  ) {
    if (!railway) {
      const length = 0.058 + 0.053 * (0.5 + 0.5 * cos(id * 5));
      const height = detailed ? 7 : 3;
      strip(
        detailed ? 26 : 9,
        height + 2,
        (u, j) => {
          const t = u * 2 - 1,
            a = t * 1.54;
          if (j === 0)
            return [0.183 * sin(a), 0.122 + 0.051 * t * t, 0.032 - 0.135 * t * t, tint(hair, 0.47)];
          if (j === 1)
            return [
              (0.209 - 0.034 * t * t) * sin(a),
              0.127 * t * t - length * (1 - t * t),
              0.208 - 0.219 * t * t,
              tint(hair, 0.67),
            ];
          const v = (j - 2) / height;
          const y0 = 0.045 + 0.115 * t * t;
          const y1 = 0.167 + 0.141 * abs(t) + 0.155 * t ** 6 - 0.01 * cos(2 * PI * t);
          const y = y0 + (y1 - y0) * v;
          const [w] = section(y);
          const x = sin(a) * w * jawScale(y);
          const tuft = 0.88 + 0.19 * cos(u * 79 + v * 3);
          const r = v === 1 ? -0.011 : (0.027 + 0.044 * sin(PI * v) + 0.021 * (1 - v)) * tuft;
          const shade = 0.87 + 0.27 * sin(PI * v) + 0.23 * sin(u * 61 + v * 3);
          const px = x + sin(a) * r,
            py = y - 0.053 * (1 - v) * (1 - t * t),
            pz = face(x, y) + cos(a) * r - 0.066 * t * t * (1 - v);
          const inset = smooth(abs(t), 0.89, 1);
          return [px * (1 - 0.11 * inset), py, pz - 0.052 * inset, tint(hair, shade)];
        },
        false,
      );
    }
    if (detailed) {
      for (const s of [-1, 1]) {
        strip(
          9,
          3,
          (u, j) => {
            const t = s === 1 ? u : 1 - u,
              x = s * (0.005 + t * 0.126);
            const y = 0.246 - 0.027 * t - 0.035 * t * t + (j / 3 - 0.5) * 0.051 * sqrt(1 - t * t);
            const z = face(x, y) + 0.009 + 0.019 * Math.sin((j * PI) / 3);
            return [x, y, z, tint(hair, 0.58 + (0.41 * j) / 3 + 0.22 * sin(t * 21))];
          },
          false,
        );
      }
    }
  }
  if (spectacles && detailed) {
    const rim = mix(gilt, ink, 0.63);
    for (const s of [-1, 1]) {
      strip(16, 4, (u, j) => {
        const a = turn * u,
          r = 0.091 + 0.007 * cos((j * PI) / 2);
        return [s * eye + r * cos(a), 0.46 + r * sin(a) * 0.93, 0.399 + 0.007 * sin((j * PI) / 2), rim];
      });
      oval(rim, s * 0.258, 0.468, 0.394, 0.04, 0.009, 0.012, s * 0.024);
      oval(rim, s * 0.285, 0.474, 0.199, 0.009, 0.009, 0.206);
    }
    oval(rim, 0, 0.484, 0.399, 0.053, 0.008, 0.009);
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute('position', new T.Float32BufferAttribute(positions, 3));
  geometry.setAttribute('color', new T.Float32BufferAttribute(colors, 3));
  geometry.setIndex(indices);
  geometry.computeVertexNormals();
  const group = new T.Group();
  group.add(new T.Mesh(geometry, new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.78 })));
  return group;
}
