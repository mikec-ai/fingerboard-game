import * as T from 'three';
import {
  parts,
  tau,
  bronze,
  blue,
  bone,
  steel,
  edge,
  shadow,
  ink,
  brass,
  rose,
  gold,
} from '../mechanism/barrel/lathe.ts';
import { ruby } from './bearing/ruby.ts';

const { sin, cos, PI } = Math;
const pivotHeight = 0.454;
type Work = ReturnType<typeof parts>;

// Index wheel, inclined limb and ruby collet each turn about a different
// bearing. Each rigid unit shares its cut and polished surfaces in one mesh.
function screw(p: Work, x: number, y: number, z: number, r: number, a: number) {
  p.plug(ink, r * 1.09, y, y + 0.006, x, z, 12);
  p.ring(
    gold,
    [
      [r, y + 0.005],
      [r * 0.91, y + 0.012],
      [r * 0.75, y + 0.012],
    ],
    12,
    x,
    z,
  );
  p.plug(blue, r * 0.77, y + 0.006, y + 0.013, x, z, 12);
  p.stroke(shadow, x, z, y + 0.014, r * 0.97, r * 0.19, 0.002, a);
  p.stroke(steel, x + sin(a) * r * 0.117, z + cos(a) * r * 0.117, y + 0.014, r * 0.96, r * 0.046, 0.002, a);
}
function pin(p: Work, a: number, radius: number, y: number, r: number, color: number) {
  p.add(color, new T.SphereGeometry(r, 10, 6).scale(1, 0.64, 1), radius * sin(a), y, radius * cos(a));
}
function arch(p: Work, tone: number, pts: number[][], thickness: number) {
  const curve = new T.CatmullRomCurve3(pts.map(([x, y, z]) => new T.Vector3(x, y, z)));
  p.add(tone, new T.TubeGeometry(curve, 18, thickness, 6));
}
function foot() {
  const p = parts();
  p.plug(ink, 0.389, 0.002, 0.042, 0, 0, 64);
  p.ring(brass, [
    [0.381, 0.004],
    [0.393, 0.011],
    [0.393, 0.024],
    [0.377, 0.036],
    [0.364, 0.047],
    [0.338, 0.047],
    [0.322, 0.066],
    [0.22, 0.076],
    [0.199, 0.079],
  ]);
  p.ring(gold, [
    [0.392, 0.024],
    [0.39, 0.029],
    [0.372, 0.041],
  ]);
  p.band(ink, 0.357, 0.23, 0.079);
  p.band(rose, 0.337, 0.331, 0.08);
  p.band(bone, 0.236, 0.231, 0.08);
  p.ring(blue, [
    [0.361, 0.042],
    [0.357, 0.053],
    [0.357, 0.073],
    [0.352, 0.08],
  ]);
  p.ring(gold, [
    [0.343, 0.077],
    [0.344, 0.082],
    [0.339, 0.086],
    [0.33, 0.086],
  ]);
  for (let i = 0; i < 96; i++) {
    const a = (i * tau) / 96;
    p.stroke(i % 2 ? brass : rose, 0.358 * sin(a), 0.358 * cos(a), 0.061, 0.008, 0.006, 0.027, a);
    if (i % 16 === 0) screw(p, 0.29 * sin(a), 0.082, 0.29 * cos(a), 0.028, a + 0.35);
    else p.stroke(i % 4 === 0 ? bone : gold, 0.287 * sin(a), 0.287 * cos(a), 0.082, 0.008, 0.004, 0.001, a);
  }
  // Three tiers of the central arbor.
  p.ring(bronze, [
    [0.263, 0.066],
    [0.259, 0.107],
    [0.241, 0.114],
    [0.213, 0.125],
    [0.18, 0.156],
    [0.131, 0.175],
    [0.117, 0.207],
    [0.095, 0.209],
    [0.095, 0.409],
    [0.117, 0.444],
    [0.112, 0.537],
    [0.089, 0.58],
  ]);
  p.ring(gold, [
    [0.265, 0.086],
    [0.266, 0.099],
    [0.258, 0.106],
    [0.236, 0.11],
  ]);
  p.ring(
    ink,
    [
      [0.206, 0.132],
      [0.143, 0.173],
      [0.128, 0.186],
      [0.12, 0.207],
      [0.098, 0.24],
      [0.099, 0.465],
    ],
    44,
  );
  for (const y of [0.203, 0.222, 0.34, 0.383, 0.426, 0.449]) {
    p.ring(
      y === 0.383 ? steel : brass,
      [
        [0.1, y - 0.018],
        [0.115, y - 0.007],
        [0.116, y],
        [0.113, y + 0.005],
        [0.099, y + 0.011],
      ],
      36,
    );
  }
  // Guilloché on the blued sleeve. Two opposing passes of a rose engine
  // make a continuous row of interlocking lozenges under the moving collet.
  p.ring(
    blue,
    [
      [0.117, 0.45],
      [0.118, 0.456],
      [0.118, 0.517],
      [0.114, 0.522],
    ],
    64,
  );
  for (const sign of [-1, 1]) {
    const points = Array.from({ length: 216 }, (_, i) => {
      const a = (i * tau) / 216;
      return new T.Vector3(0.118 * sin(a), 0.485 + sign * 0.021 * sin(18 * a), 0.118 * cos(a));
    });
    const trace = new T.CatmullRomCurve3(points, true);
    p.add(sign < 0 ? steel : gold, new T.TubeGeometry(trace, 216, 0.002, 4, true));
  }
  // Two swept scrolls carry the pivots clear of the moving escapement.
  for (const s of [-1, 1]) {
    for (const side of [-1, 1]) {
      const points = [
        [0.213, 0.084],
        [0.269, 0.164],
        [0.348, 0.222],
        [0.453, 0.258],
        [0.548, 0.35],
        [0.565, pivotHeight],
      ];
      const path = points.map(([x, y], i) => [s * x, y, side * (0.12 - i * 0.017)]);
      arch(p, brass, path, 0.025);
      arch(
        p,
        bone,
        path.map(([x, y, z]) => [x + s * 0.021, y - 0.004, z + side * 0.014]),
        0.0048,
      );
      arch(
        p,
        rose,
        [
          [s * 0.244, 0.099, side * 0.119],
          [s * 0.403, 0.176, side * 0.093],
          [s * 0.469, 0.251, side * 0.061],
          [s * 0.435, 0.284, side * 0.054],
          [s * 0.406, 0.255, side * 0.06],
        ],
        0.013,
      );
      pin(p, Math.atan2(s * 0.407, side * 0.06), 0.412, 0.255, 0.02, blue);
    }
    p.add(blue, new T.CylinderGeometry(0.048, 0.048, 0.088, 26).rotateZ(PI / 2), s * 0.56, pivotHeight, 0);
    p.add(gold, new T.CylinderGeometry(0.06, 0.06, 0.014, 26).rotateZ(PI / 2), s * 0.587, pivotHeight, 0);
    p.add(ink, new T.CylinderGeometry(0.043, 0.043, 0.012, 24).rotateZ(PI / 2), s * 0.599, pivotHeight, 0);
    p.add(rose, new T.SphereGeometry(0.032, 14, 8).scale(0.31, 1, 1), s * 0.6, pivotHeight, 0);
    p.add(
      blue,
      new T.CylinderGeometry(0.019, 0.019, 0.087, 12).rotateX(PI / 2),
      s * 0.564,
      pivotHeight - 0.055,
      0,
    );
  }
  return p.finish('Scrollwork bearing stand');
}

function limb() {
  const p = parts();
  p.ring(
    bronze,
    [
      [0.485, -0.027],
      [0.557, -0.027],
      [0.566, -0.019],
      [0.566, 0.018],
      [0.558, 0.026],
      [0.482, 0.026],
      [0.478, 0.02],
      [0.478, -0.023],
      [0.485, -0.027],
    ],
    96,
  );
  p.ring(
    gold,
    [
      [0.569, 0.011],
      [0.569, 0.024],
      [0.552, 0.033],
      [0.55, 0.033],
    ],
    96,
  );
  p.ring(
    steel,
    [
      [0.569, -0.026],
      [0.57, -0.015],
      [0.565, -0.008],
    ],
    96,
  );
  p.band(ink, 0.552, 0.49, 0.029, 96);
  p.ring(
    bone,
    [
      [0.492, 0.032],
      [0.481, 0.033],
      [0.477, 0.027],
      [0.477, 0.021],
    ],
    96,
  );
  p.band(rose, 0.55, 0.545, 0.03, 96);
  for (let i = 0; i < 120; i++) {
    const a = (i * tau) / 120;
    if (i % 10 === 0) {
      screw(p, 0.518 * sin(a), 0.03, 0.518 * cos(a), 0.021, a * 0.7);
      continue;
    }
    const major = i % 5 === 0;
    p.stroke(
      major ? edge : gold,
      0.51 * sin(a),
      0.51 * cos(a),
      0.03,
      major ? 0.011 : 0.005,
      major ? 0.04 : 0.022,
      0.002,
      a,
    );
    if (i % 2 === 0) p.stroke(rose, 0.566 * sin(a), 0.566 * cos(a), 0.001, 0.007, 0.004, 0.027, a);
  }
  // The four sapphire pivots sit on engraved fleurons.
  for (let i = 0; i < 4; i++) {
    const a = ((i + 0.5) * tau) / 4;
    // These small bearing shoes bridge the rim to the running surface on
    // the escape wheel. Each shoe clears the tips of the rotating teeth.
    p.stroke(bronze, 0.463 * sin(a), 0.463 * cos(a), 0.03, 0.023, 0.113, 0.011, a);
    p.stroke(bone, 0.464 * sin(a), 0.464 * cos(a), 0.036, 0.009, 0.115, 0.004, a);
    p.plug(blue, 0.012, 0.02, 0.036, 0.414 * sin(a), 0.414 * cos(a), 12);
    pin(p, a, 0.414, 0.033, 0.012, steel);
    p.plug(brass, 0.021, 0.032, 0.042, 0.52 * sin(a), 0.52 * cos(a), 16);
    pin(p, a, 0.52, 0.043, 0.016, blue);
  }
  return p.finish('Inclined graduated limb');
}
function escape() {
  const p = parts();
  const count = 32;
  const pts: [number, number][] = [];
  for (let i = 0; i < count; i++) {
    for (const [t, r] of [
      [0, 0.427],
      [0.13, 0.427],
      [0.6, 0.462],
      [0.83, 0.462],
      [0.92, 0.427],
    ]) {
      const a = ((i + t) * tau) / count;
      pts.push([sin(a) * r, cos(a) * r]);
    }
  }
  const outline = new T.Shape(pts.map(([x, z]) => new T.Vector2(x, -z)));
  const hole = new T.Path();
  hole.absarc(0, 0, 0.396, 0, tau, true);
  outline.holes.push(hole);
  p.add(
    brass,
    new T.ExtrudeGeometry(outline, {
      depth: 0.028,
      curveSegments: 39,
      bevelSegments: 1,
      bevelThickness: 0.003,
      bevelSize: 0.003,
    }).rotateX(-PI / 2),
    0,
    -0.013,
  );
  p.band(edge, 0.424, 0.414, 0.019);
  p.band(rose, 0.409, 0.4, 0.019);
  for (let i = 0; i < 8; i++) {
    const a = ((i + 0.125) * tau) / 8;
    for (const s of [-1, 1]) {
      const b = a + s * 0.075;
      p.stroke(gold, 0.335 * sin(b), 0.335 * cos(b), 0, 0.012, 0.147, 0.014, a + s * 0.39);
    }
    p.plug(ink, 0.009, 0.016, 0.0192, 0.415 * sin(a), 0.415 * cos(a), 10);
  }
  p.ring(
    blue,
    [
      [0.268, -0.012],
      [0.281, -0.007],
      [0.281, 0.009],
      [0.275, 0.016],
      [0.256, 0.016],
      [0.251, 0.008],
      [0.251, -0.012],
      [0.268, -0.012],
    ],
    56,
  );
  return p.finish('Escape wheel with paired spokes');
}
// The pierced tip is read against a graduated scale. The counterweight
// sits on a rotating sleeve just above the inside of the wheel.
function indexHand() {
  const p = parts();
  p.ring(
    steel,
    [
      [0.251, 0.018],
      [0.27, 0.018],
      [0.272, 0.023],
      [0.267, 0.027],
      [0.252, 0.027],
      [0.25, 0.024],
      [0.251, 0.018],
    ],
    72,
  );
  p.plug(brass, 0.035, 0.018, 0.057, 0, 0.263, 24);
  p.ring(
    blue,
    [
      [0.036, 0.051],
      [0.037, 0.064],
      [0.031, 0.069],
      [0.015, 0.069],
    ],
    28,
    0,
    0.263,
  );
  p.plug(rose, 0.019, 0.065, 0.072, 0, 0.263, 20);
  pin(p, 0, 0.263, 0.072, 0.016, bone);
  p.plate(
    gold,
    [
      [0, 0.258],
      [0.019, 0.288],
      [0.011, 0.341],
      [0.006, 0.406],
      [-0.006, 0.406],
      [-0.011, 0.341],
      [-0.019, 0.288],
    ],
    0.056,
    0.007,
    0.002,
  );
  p.plate(
    blue,
    [
      [0, 0.281],
      [0.01, 0.303],
      [0, 0.372],
      [-0.01, 0.303],
    ],
    0.065,
    0.003,
    0.001,
  );
  p.ring(
    gold,
    [
      [0.033, 0.055],
      [0.035, 0.064],
      [0.03, 0.068],
      [0.022, 0.068],
      [0.018, 0.064],
      [0.018, 0.055],
      [0.033, 0.055],
    ],
    24,
    0,
    0.427,
  );
  p.ring(
    blue,
    [
      [0.03, 0.068],
      [0.029, 0.069],
      [0.023, 0.069],
      [0.022, 0.068],
    ],
    24,
    0,
    0.427,
  );
  p.plate(
    bone,
    [
      [0, 0.45],
      [0.017, 0.465],
      [0, 0.545],
      [-0.017, 0.465],
    ],
    0.056,
    0.007,
    0.002,
  );
  p.plate(
    rose,
    [
      [0, 0.457],
      [0.009, 0.465],
      [0, 0.516],
      [-0.009, 0.465],
    ],
    0.066,
    0.002,
    0.001,
  );
  return p.finish('Pierced index hand');
}
function collet() {
  const p = parts();
  p.ring(
    bronze,
    [
      [0.086, 0.479],
      [0.145, 0.559],
      [0.204, 0.598],
      [0.272, 0.632],
      [0.305, 0.649],
      [0.311, 0.676],
      [0.328, 0.683],
      [0.328, 0.719],
      [0.313, 0.74],
      [0.272, 0.741],
      [0.261, 0.667],
      [0.14, 0.562],
    ],
    80,
  );
  p.ring(
    gold,
    [
      [0.313, 0.652],
      [0.318, 0.661],
      [0.317, 0.671],
      [0.309, 0.68],
    ],
    84,
  );
  p.ring(
    blue,
    [
      [0.328, 0.684],
      [0.332, 0.688],
      [0.332, 0.714],
      [0.328, 0.719],
    ],
    84,
  );
  p.ring(
    bone,
    [
      [0.327, 0.719],
      [0.328, 0.729],
      [0.312, 0.747],
      [0.306, 0.748],
      [0.295, 0.736],
    ],
    84,
  );
  p.ring(
    rose,
    [
      [0.32, 0.723],
      [0.312, 0.735],
      [0.296, 0.741],
      [0.281, 0.731],
    ],
    84,
  );
  for (let i = 0; i < 72; i++) {
    const a = (i * tau) / 72;
    p.add(
      i % 3 === 0 ? bone : brass,
      new T.BoxGeometry(0.007, 0.028, 0.006).rotateZ(0.46).rotateY(a),
      0.332 * sin(a),
      0.702,
      0.332 * cos(a),
    );
    if (i % 6 === 0) {
      p.add(
        gold,
        new T.SphereGeometry(0.018, 9, 6).scale(1, 2.3, 1.22).rotateX(-0.27).rotateY(a),
        0.296 * sin(a),
        0.753,
        0.296 * cos(a),
      );
    }
  }
  return p.finish('Fluted ruby collet');
}

export function bearing() {
  const group = new T.Group();
  group.name = 'Heart jewel';
  group.position.set(0.38, 0, 0);
  const dial = new T.Group();
  dial.position.y = pivotHeight;
  const gear = escape(),
    hand = indexHand(),
    mount = collet(),
    stone = ruby();
  dial.add(limb(), gear, hand);
  group.add(foot(), dial, mount, stone.gem);
  function update(seconds: number, turns: number, press: number, impulse: number) {
    const click = (turns * tau) / 32;
    gear.rotation.y = -click;
    // Sweep across the front of the scale, clear of the two side pivots.
    hand.rotation.y = 0.62 * sin(click) + 0.07 * press - 0.04 * impulse;
    dial.rotation.x = 0.402 + 0.025 * sin(seconds * 0.69) + 0.023 * press + 0.005 * impulse;
    mount.rotation.y = stone.gem.rotation.y = click * 0.5 + 0.13;
    stone.update(seconds, press, impulse);
  }
  update(0, 0, 0, 0);
  return { group, update };
}
