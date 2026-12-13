import * as T from 'three';
import {
  Parts,
  PI,
  cos,
  sin,
  tau,
  gold,
  brass,
  bronze,
  steel,
  blued,
  silver,
  leather,
  tan,
  navy,
  teal,
  thread,
  linen,
  type materials,
  type V,
} from './joinery.ts';
type Kit = ReturnType<typeof materials>;

function joint(p: Parts, h: number, r: number) {
  p.oval(blued, [0, h, 0], [r * 0.92, r, r], 12);
  for (const s of [-1, 1]) {
    p.rod(bronze, [s * r * 0.54, h, 0], [s * r * 0.9, h, 0], r * 0.82, r * 0.77, 14);
    p.rod(brass, [s * r * 0.885, h, 0], [s * r, h, 0], r * 0.63, r * 0.59, 14);
    p.rod(steel, [s * r, h, 0], [s * r * 1.088, h, 0], r * 0.38, r * 0.33, 10);
    p.rod(gold, [s * r * 1.09, h - r * 0.21, -r * 0.09], [s * r * 1.09, h + r * 0.21, r * 0.09], 0.002);
  }
}
const armLength = 0.357,
  foreLength = 0.363;
function sleeve(mat: Kit, side: number) {
  const p = new Parts(mat);
  p.loft(
    teal,
    [
      [-0.073, 0.013, 0.013],
      [-0.052, 0.068, 0.069],
      [-0.01, 0.092, 0.095],
      [0.043, 0.098, 0.097],
      [0.086, 0.087, 0.09],
      [0.133, 0.078, 0.071],
      [0.159, 0.08, 0.075],
      [0.167, 0.072, 0.073],
      [0.197, 0.078, 0.074],
      [0.22, 0.066, 0.064],
      [0.232, 0.059, 0.061],
    ],
    24,
    0.049,
  );
  p.rod(leather, [0, 0.204, 0], [0, 0.25, 0], 0.082, 0.079, 20);
  for (const y of [0.206, 0.246]) p.hoop(gold, [0, y, 0], 0.081, 0.003, [PI / 2, 0, 0]);
  p.rod(linen, [0, 0.25, 0], [0, 0.273, 0], 0.073, 0.071, 16);
  p.rod(steel, [0, 0.267, 0], [0, armLength, 0], 0.051, 0.046, 12);
  p.hoop(brass, [0, 0.282, 0], 0.053, 0.006, [PI / 2, 0, 0]);
  for (const s of [-1, 1]) {
    p.trace(
      tan,
      [
        [0.082 * s, 0.22, 0],
        [0.086 * s, 0.138, 0],
        [0.101 * s, 0.053, 0],
        [0.088 * s, -0.025, 0],
        [0.053 * s, -0.055, 0],
      ],
      0.007,
    );
    p.oval(brass, [0.085 * s, 0.225, 0], [0.005, 0.012, 0.012], 8);
  }
  // Sunburst seal at the shoulder and a scalloped gold thread on
  // the rolled cuff. The two seals face out on opposite sleeves.
  const h = 0.05;
  p.oval(navy, [0, h, side * 0.082], [0.061, 0.061, 0.024], 20);
  p.hoop(brass, [0, h, side * 0.094], 0.053, 0.003, [0, 0, 0], 24);
  p.hoop(gold, [0, h, side * 0.105], 0.019, 0.002, [0, 0, 0], 20);
  p.oval(bronze, [0, h, side * 0.105], [0.015, 0.015, 0.007], 12);
  for (let i = 0; i < 12; i++) {
    const a = (i * tau) / 12;
    const r = i % 3 ? 0.038 : 0.048;
    p.trace(
      i % 3 ? brass : gold,
      [
        [sin(a - 0.117) * 0.021, h + cos(a - 0.117) * 0.021, side * 0.105],
        [sin(a) * r, h + cos(a) * r, side * (i % 3 ? 0.102 : 0.098)],
        [sin(a + 0.117) * 0.021, h + cos(a + 0.117) * 0.021, side * 0.105],
      ],
      0.00195,
      4,
    );
  }
  for (let i = 0; i < 28; i++) {
    const a = (i * tau) / 28;
    p.rod(
      thread,
      [0.082 * sin(a), 0.218, 0.082 * cos(a)],
      [0.082 * sin(a + 0.11), 0.233, 0.082 * cos(a + 0.11)],
      0.0015,
      0.0015,
      5,
    );
  }
  joint(p, armLength, 0.063);
  return p.build('Keeper · fitted sleeve');
}

function gauntlet(mat: Kit) {
  const p = new Parts(mat);
  p.rod(blued, [0, 0.018, 0], [0, 0.302, 0], 0.043, 0.024, 12);
  for (const s of [-1, 1]) {
    p.rod(brass, [0, 0.022, s * 0.046], [0, 0.172, s * 0.037], 0.016, 0.014);
    p.rod(silver, [0, 0.166, s * 0.037], [0, 0.32, s * 0.022], 0.009, 0.008);
    p.rod(brass, [s * 0.047, 0.038, 0], [s * 0.031, 0.32, 0], 0.013, 0.008, 8);
    p.trace(
      bronze,
      [
        [s * 0.033, 0.048, 0.029],
        [s * 0.064, 0.126, 0.027],
        [s * 0.047, 0.238, 0.015],
        [s * 0.023, 0.302, 0.014],
      ],
      0.006,
    );
    p.oval(gold, [s * 0.047, 0.108, 0.016], [0.008, 0.014, 0.01], 8);
  }
  for (const [y, r, h, c] of [
    [0.051, 0.065, 0.028, bronze],
    [0.063, 0.066, 0.008, gold],
    [0.094, 0.06, 0.012, brass],
    [0.142, 0.056, 0.009, brass],
    [0.271, 0.043, 0.065, bronze],
    [0.266, 0.045, 0.011, gold],
    [0.304, 0.048, 0.021, leather],
    [0.324, 0.043, 0.009, brass],
  ]) {
    p.rod(c, [0, y, 0], [0, y + h, 0], r, r * 0.97, 16);
  }
  for (let k = 0; k < 5; k++)
    p.rod(k % 2 ? steel : brass, [0, 0.16 + k * 0.017, 0], [0, 0.17 + k * 0.017, 0], 0.037, 0.036, 12);
  joint(p, foreLength, 0.036);
  return p.build('Keeper · articulated forearm');
}

// A fixed-length two-bone solve. Bend the elbow downward and out from
// the waist. Neither the tool nor its grip depends on the inverse solve.
export function arm(mat: Kit, side: number) {
  const upper = sleeve(mat, side),
    lower = gauntlet(mat);
  const across = new T.Vector3(),
    bend = new T.Vector3(),
    elbow = new T.Vector3(),
    dir = new T.Vector3();
  const y = new T.Vector3(0, 1, 0),
    pole = new T.Vector3(-0.29, -1, -side * 0.59);
  function aim(mesh: T.Group, from: T.Vector3, to: T.Vector3) {
    mesh.position.copy(from);
    mesh.quaternion.setFromUnitVectors(y, dir.subVectors(to, from).normalize());
  }
  return {
    upper,
    lower,
    reach(shoulder: T.Vector3, wrist: T.Vector3) {
      const distance = across.subVectors(wrist, shoulder).length();
      across.normalize();
      const along = (distance * distance + armLength ** 2 - foreLength ** 2) / (2 * distance);
      const drop = Math.sqrt(Math.max(0, armLength ** 2 - along ** 2));
      bend.copy(pole).addScaledVector(across, -pole.dot(across)).normalize();
      elbow.copy(shoulder).addScaledVector(across, along).addScaledVector(bend, drop);
      aim(upper, shoulder, elbow);
      aim(lower, elbow, wrist);
    },
  };
}

function digit(p: Parts, a: V, b: V, c: V, d: V, w = 0.011) {
  p.rod(brass, a, b, w, w * 0.84, 7);
  p.rod(brass, b, c, w * 0.86, w * 0.76, 7);
  p.rod(gold, c, d, w * 0.75, w * 0.63, 7);
  for (const v of [a, b, c]) p.oval(blued, v, [w * 1.06, w * 1.06, w * 1.06], 7);
  p.oval(bronze, d, [w * 0.7, w * 0.78, w * 0.72], 6);
}

function palm(p: Parts, at: V) {
  p.oval(steel, at, [0.059, 0.042, 0.041], 14);
  const [x, y, z] = at;
  p.oval(brass, [x, y + 0.006, z + 0.016], [0.055, 0.039, 0.031], 12);
  p.rod(bronze, [x, y, z + 0.04], [x, y, z + 0.051], 0.028, 0.027, 16);
  p.hoop(gold, [x, y, z + 0.051], 0.022, 0.003, [0, 0, 0], 14);
  p.oval(blued, [x, y, z + 0.05], [0.012, 0.012, 0.007], 8);
}
export const serviceWrist: V = [-0.26, 0.241, -0.036];
export function stylus(mat: Kit) {
  const p = new Parts(mat);
  // The tip is the exact local origin. All metalwork lies on the grip
  // axis so the tool can turn at contact without sliding off the ruby.
  function shaft(height: number): V {
    return [-0.52 * height, height, -0.05 * height];
  }
  for (const [a, b, r1, r2, c] of [
    [0, 0.058, 0, 0.005, silver],
    [0.058, 0.145, 0.005, 0.011, silver],
    [0.145, 0.165, 0.013, 0.018, gold],
    [0.165, 0.198, 0.016, 0.014, bronze],
    [0.198, 0.279, 0.017, 0.02, brass],
    [0.279, 0.412, 0.021, 0.022, blued],
    [0.412, 0.428, 0.025, 0.026, gold],
    [0.428, 0.446, 0.019, 0.018, steel],
    [0.446, 0.454, 0.028, 0.028, brass],
    [0.454, 0.46, 0.028, 0.022, gold],
  ])
    p.rod(c, shaft(a), shaft(b), r1, r2, 16);
  for (let i = 0; i < 11; i++) {
    const y = 0.286 + i * 0.011;
    p.rod(i % 4 ? bronze : gold, shaft(y), shaft(y + 0.003), 0.0225, 0.0225, 14);
  }
  p.rod(steel, serviceWrist, [-0.196, 0.235, -0.024], 0.032, 0.037, 10);
  palm(p, [-0.197, 0.245, -0.038]);
  for (let i = 0; i < 4; i++) {
    const y = 0.274 - i * 0.025;
    const x = -0.52 * y;
    digit(
      p,
      [-0.178, y, -0.042],
      [x + 0.013, y + 0.004, -0.041],
      [x + 0.024, y + 0.003, -0.017],
      [x + 0.011, y, 0.005],
      0.0106 - i * 0.0005,
    );
  }
  digit(
    p,
    [-0.209, 0.236, -0.008],
    [-0.174, 0.215, 0.013],
    [-0.143, 0.221, 0.009],
    [-0.128, 0.236, 0.005],
    0.013,
  );
  const group = p.build('Keeper · setting tool');
  const tip = new T.Object3D();
  tip.name = 'Ruby contact';
  group.add(tip);
  return group;
}

export function steadyHand(mat: Kit) {
  const p = new Parts(mat);
  p.rod(steel, [0, 0, 0], [0.061, 0.002, -0.009], 0.031, 0.033);
  palm(p, [0.062, -0.002, -0.003]);
  for (let i = 0; i < 4; i++) {
    const z = 0.026 - i * 0.023,
      x = 0.11 - Math.abs(i - 1) * 0.009;
    digit(
      p,
      [0.088, 0.004, z],
      [x + 0.022, 0.012, z],
      [x + 0.049, -0.011, z - 0.005],
      [x + 0.053, -0.039, z - 0.011],
      0.0097,
    );
  }
  digit(
    p,
    [0.04, -0.009, -0.03],
    [0.069, -0.021, -0.059],
    [0.095, -0.031, -0.062],
    [0.117, -0.04, -0.05],
    0.012,
  );
  // A removable winding key held ready beneath the near hand.
  p.rod(brass, [0.119, -0.023, -0.048], [0.119, -0.023, 0.048], 0.011, 0.011, 10);
  p.hoop(gold, [0.119, -0.073, 0.004], 0.053, 0.007, [0, 0, 0], 28);
  p.hoop(bronze, [0.119, -0.073, 0.004], 0.042, 0.003, [0, 0, 0], 24);
  p.rod(brass, [0.119, -0.124, 0.004], [0.119, -0.219, 0.004], 0.012, 0.009, 10);
  p.rod(gold, [0.119, -0.19, 0.004], [0.119, -0.221, 0.004], 0.016, 0.016, 6);
  return p.build('Keeper · winding key');
}
