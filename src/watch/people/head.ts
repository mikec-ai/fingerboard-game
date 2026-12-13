import * as T from 'three';
import { locks } from './face/locks.ts';
import { features } from './face/features.ts';
import { surface, type Surface } from './surface.ts';
import { anatomy, section } from './face/planes.ts';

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
type Vertex = [x: number, y: number, z: number, color: T.Color, blinkY?: number, blinkZ?: number];

export function head(profile: Portrait, detailed = true) {
  const { id, job, feminine } = profile;
  const skin = new T.Color(profile.skin),
    hair = new T.Color(profile.hair);
  const trim = new T.Color(profile.trim);
  const ink = new T.Color(0x241c1a),
    lip = new T.Color(0x963a32);
  const brow = mix(hair, ink, 0.47);
  const skull = anatomy(id, feminine, detailed);
  const { age, width, jawScale, eye, face, smileFold, planes } = skull;
  const regions: number[] = [],
    blink: number[] = [];
  let dy = 0,
    dz = 0;
  let material: Surface = surface.skin;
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
        const [x, y, z, c, by = dy, bz = dz] = vertex(i / n, j);
        blink.push(by, bz);
        positions.push(x * width, y, z);
        colors.push(c.r, c.g, c.b);
        regions.push(material);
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

  // Denser toward the centre of the face. The hair hides much of the
  // cranium, so three broad panels suffice around the back.
  const angles = [
    0,
    0.057,
    0.114,
    0.17,
    0.225,
    0.298,
    0.377,
    0.462,
    0.55,
    0.649,
    0.762,
    0.913,
    1.127,
    1.382,
    1.73,
    2.45,
    PI,
  ];
  const n = detailed ? 32 : 10;
  strip(n, planes.length - 1, (u, j) => {
    const [y, w, rear, front] = planes[j];
    const a = detailed ? (u > 0.5 ? -1 : 1) * angles[Math.round(n * Math.min(u, 1 - u))] : turn * u,
      x = w * jawScale(y) * sin(a);
    const z = cos(a) >= 0 ? face(x, y, [w, rear, front]) : (rear + front) / 2 + ((front - rear) * cos(a)) / 2;
    const light = smooth(cos(a), 0.061, 0.61);
    const zone = (xx: number, yy: number, rx: number, ry: number) =>
      light * Math.exp(-(((abs(x) - xx) / rx) ** 2 + ((y - yy) / ry) ** 2));
    const blush = zone(0.182, 0.382, 0.096, 0.069);
    const orbital = zone(eye, 0.478, 0.102, 0.045);
    const wing = zone(0.047, 0.299, 0.016, 0.013);
    const nostril = zone(0.041, 0.291, 0.022, 0.009);
    const smile = smileFold(x, y) * light;
    const fold = zone(eye, 0.435, 0.082, 0.017);
    const crest = zone(0.028, 0.337, 0.044, 0.029);
    const sun = zone(0.211, 0.46, 0.047, 0.21);
    // Bake the lateral canthus into the cheek so a fine crease shares the
    // surrounding normals instead of catching a distracting specular line.
    const crease = zone(0.223, 0.471 - 0.32 * (abs(x) - 0.21), 0.033, 0.008);
    const shade =
      -0.16 * age * crease +
      1 -
      0.26 * orbital -
      0.1 * wing -
      0.45 * nostril -
      0.19 * smile * age -
      0.116 * fold * age +
      0.081 * crest -
      0.08 * sun -
      0.15 * (1 - smooth(y, 0.003, 0.083)) -
      0.161 * zone(0.001, 0.15, 0.063, 0.016) -
      0.06 * zone(0.11, 0.211, 0.021, 0.027) +
      0.06 * zone(0.158, 0.413, 0.071, 0.02);
    const pigment = 0.265 * blush + 0.08 * fold + 0.17 * crest + 0.19 * wing + 0.045 * orbital + 0.084 * sun;
    return [x, y, z, tint(mix(skin, lip, pigment), shade)];
  });

  const pen = {
    strip,
    oval,
    use: (s: Surface) => (material = s),
    eyeClosure: (y: number, z: number) => {
      dy = y;
      dz = z;
    },
  };
  if (detailed) features(pen, skull, { skin, lip, brow, ink }, id, feminine);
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
        y +
          wave * w * (0.72 * sin(2 * a) + 0.43 * cos(3 * a)) +
          (straw ? 0.068 * Math.max(0, cos(a)) ** 2 * Math.min(1, w / 0.6) : 0),
        cos(a) * d * (1 + fold) + z,
        tint(color, l * (1 + 2 * fold)),
      ];
    });
  };
  const straw = /farmer|gardener|herbalist|florist|beekeeper|orchardist|botanist/i.test(job);
  const railway = /postwoman|porter|stationmaster|lightkeeper|pilot|navigator/i.test(job);
  const spectacles = /clockmaker|optician|astronomer|bookseller|teacher/i.test(job);
  const linen = /baker|miller|innkeeper/i.test(job);
  const atelier =
    /weaver|tailor|joiner|carpenter|painter|potter|glassblower|engraver|shipwright|shepherd|ropemaker/i.test(
      job,
    );
  material = surface.hair;
  locks(pen, skull, hair, id, feminine, detailed, straw || railway || linen || atelier);
  if (feminine) {
    // Low coiled chignon wrapped with a length of ribbon.
    const knot = mix(hair, new T.Color(0xafa598), 0.39 * smooth(age, 0.82, 0.998));
    oval(knot, 0, 0.391, -0.452, 0.175, 0.152, 0.155, 0.02, 12);
    if (detailed) {
      for (const side of [-1, 1]) {
        oval(tint(knot, 1.16), 0.071 * side, 0.392, -0.531, 0.092, 0.133, 0.063, side * 0.32);
      }
      oval(trim, 0, 0.507, -0.498, 0.122, 0.025, 0.044, 0.09);
    }
  }
  const felt = new T.Color(profile.hat);
  const gilt = new T.Color(0xd4af64);
  material = surface.wool;
  if (straw) {
    material = surface.linen;
    const raffia = new T.Color(id % 3 ? 0xae8147 : 0xd0a568);
    // Lift the front of the brim so the eyes remain visible on approach.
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
      material = surface.wool;
      crown(
        trim,
        [
          [0.752, 0.389, 0.507, -0.04, 0.69],
          [0.809, 0.375, 0.483, -0.043],
          [0.821, 0.371, 0.48, -0.044, 1.16],
        ],
        0.045,
      );
      material = surface.linen;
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
      material = surface.brass;
      crown(gilt, [
        [0.721, 0.389, 0.495, -0.04],
        [0.74, 0.393, 0.495, -0.04],
      ]);
      oval(gilt, 0, 0.87, 0.49, 0.052, 0.056, 0.015);
      oval(tint(felt, 0.44), 0, 0.873, 0.505, 0.031, 0.035, 0.008);
    }
  } else if (linen || (feminine && atelier)) {
    material = surface.linen;
    const fabric = linen ? felt : trim;
    const folds = linen ? 0.087 : 0.038;
    // A gathered linen coif or a patterned kerchief. The cloth wraps
    // around the back of the skull and gathers just above the chignon.
    strip(detailed ? 36 : 10, 6, (u, j) => {
      const a = turn * u,
        base = cos(a);
      const drop = 0.423 * smooth(-base, -0.5, 0.79) + 0.064 * sin(a);
      const [y, w, d, c, l] = [
        [0.736, 0.302, 0.4, -0.037, 0.66],
        [0.705, 0.361, 0.495, -0.049, 0.8],
        [0.754, 0.379, 0.516, -0.052, 1.02],
        [0.914, 0.391, 0.518, -0.075, 0.83],
        [1.062, 0.355, 0.455, -0.093, 1.05],
        [1.134, 0.247, 0.276, -0.1, 1],
        [1.16, 0.003, 0.004, -0.113, 0.86],
      ][j];
      const corrugation = folds * cos(a * 12 + j * 0.17) * (j > 2 ? 1 : 0.07);
      const gather = 0.056 * smooth(-base, 0.24, 0.98) * (1 - j / 6);
      return [
        sin(a) * w * (1 + corrugation),
        y - drop * (1 - j / 6),
        c + base * d * (1 + corrugation) - gather,
        tint(fabric, l + 3 * corrugation),
      ];
    });
    if (detailed) {
      strip(32, 2, (u, j) => {
        const a = turn * u,
          c = cos(a),
          drop = 0.423 * smooth(-c, -0.5, 0.79) + 0.064 * sin(a);
        const f = 0.003 * cos(14 * a);
        return [
          sin(a) * (0.377 + 0.003 * j + f),
          0.731 + j * 0.012 - drop * (1 - (1.44 + j * 0.2) / 6),
          -0.052 + c * (0.508 + j * 0.005 + f),
          tint(fabric, [0.59, 1.21, 0.88][j]),
        ];
      });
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
  material = surface.hair;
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
    material = surface.brass;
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
  geometry.setAttribute('surface', new T.Uint8BufferAttribute(regions, 1));
  geometry.setAttribute('blink', new T.Float32BufferAttribute(blink, 2));
  geometry.setIndex(indices);
  geometry.computeVertexNormals();
  const group = new T.Group();
  group.add(new T.Mesh(geometry, new T.MeshStandardMaterial({ vertexColors: true, roughness: 0.78 })));
  return group;
}
