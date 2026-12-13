import * as T from 'three';
import type { Tailor } from './cut.ts';
import type { Person } from './rig.ts';

// Each load uses a common origin on the underside, with both grip points
// measured from that origin. The forearms follow those points during a lift.
interface Load {
  task: string;
  destination: string;
  grip: readonly [width: number, height: number, depth: number];
  cut: (tailor: Tailor, joint: number) => void;
}

function sack(c: Tailor, joint: number, flour: boolean) {
  const burlap = flour ? 0xdac9a8 : 0xaf7c46;
  const stamp = flour ? 0x374661 : 0x8b3725;
  const folds = { sections: c.detailed ? 22 : 9, folds: c.detailed ? 9 : 4, pleat: 0.047 };
  // The corners spread under the grain. A drawstring gathers the neck.
  c.loft(
    joint,
    burlap,
    [
      [0, 29, 21],
      [4, 35, 26],
      [15, 39, 30],
      [28, 40, 32],
      [49, 37, 28, 1, -1],
      [63, 31, 24, 1, -1],
      [71, 20, 15, 3, -1],
      [79, 10, 8, 5, -1],
      [84, 9, 8, 5, -1],
      [91, 16, 10, 7, 0],
      [96, 18, 12, 8, 0],
    ],
    folds,
  );
  c.loft(
    joint,
    0x61381e,
    [
      [78, 12, 10, 5, -1],
      [82, 12, 10, 5, -1],
      [85, 11, 9, 5, -1],
    ],
    { sections: 10 },
  );
  c.loft(
    joint,
    stamp,
    [
      [11, 40, 31],
      [16, 41, 32],
    ],
    folds,
  );
  if (!c.detailed) return;
  c.loft(
    joint,
    stamp,
    [
      [19, 41, 32.7],
      [21, 41.5, 33],
    ],
    folds,
  );
  c.loft(
    joint,
    0x765337,
    [
      [95, 15, 9, 8],
      [96.3, 15, 10, 8],
    ],
    folds,
  );
  c.bead(joint, 0x593823, 9, 82, 8, 4, 3, 4);
  c.line(joint, 0x56301c, 1.15, [9, 83, 9], [16, 75, 11], [24, 63, 17], [23, 45, 24]);
  c.line(joint, 0x724126, 1.2, [9, 82, 9], [3, 73, 15], [6, 65, 24]);
  // A dyed wheatsheaf below the twine.
  c.line(joint, stamp, 1.1, [0, 26, 34], [2, 42, 31], [4, 56, 27]);
  for (let i = 0; i < 4; i++)
    for (const side of [-1, 1]) {
      const y = 32 + i * 5;
      c.line(
        joint,
        stamp,
        1.6,
        [i * 0.7 + 1, y, 34 - i * 1.2],
        [i * 0.7 + side * 4, y + 3, 33 - i * 1.2],
        [i * 0.7 + side * 6, y + 6, 32 - i * 1.2],
      );
    }
}

function firewood(c: Tailor, joint: number) {
  const n = c.detailed ? 9 : 5;
  for (const [x, z, h] of [
    [-18, 0, 72],
    [0, -8, 84],
    [18, 0, 76],
    [1, 11, 69],
  ]) {
    c.loft(
      joint,
      0x643925,
      [
        [0, 10, 10, x, z],
        [h * 0.56, 11, 11, x, z],
        [h, 9, 9, x + 4, z - 6],
      ],
      { sections: n, folds: 3 },
    );
    c.loft(
      joint,
      0xd8a26b,
      [
        [h, 8, 8, x + 4, z - 6],
        [h + 1, 8, 8, x + 4, z - 6],
      ],
      { sections: n },
    );
  }
  for (const y of [17, 50]) {
    c.loft(
      joint,
      0x966238,
      [
        [y, 29, 21, 1, -2],
        [y + 3, 30, 22, 1, -2],
        [y + 6, 29, 21, 1, -2],
      ],
      { sections: n + 3 },
    );
  }
}

const goods: Record<string, Load> = {
  Farmer: {
    task: 'Unloading rye',
    destination: 'mill',
    grip: [34, 21, 16],
    cut: (c, b) => sack(c, b, false),
  },
  Miller: {
    task: 'Delivering flour',
    destination: 'bakery',
    grip: [34, 21, 16],
    cut: (c, b) => sack(c, b, true),
  },
  Baker: { task: 'Collecting firewood', destination: 'bakery', grip: [29, 24, 4], cut: firewood },
};
export function sewLoad(c: Tailor, joint: number, job: string) {
  goods[job]?.cut(c, joint);
}
export function heldLoad(person: Person) {
  const goodsForJob = goods[person.job];
  if (!goodsForJob) return;
  if (person.walking ? person.destination === goodsForJob.destination : person.activity === goodsForJob.task)
    return goodsForJob;
}

const upper = new T.Vector3(),
  lower = new T.Vector3(),
  toHand = new T.Vector3();
const pole = new T.Vector3(),
  toElbow = new T.Vector3(),
  inverse = new T.Quaternion();

// Two-bone reach in the local space of the upper body. The pole leaves
// elbow room on either side of a sack. No reliance on world or camera scale.
export function hold(
  shoulder: T.Bone,
  elbow: T.Bone,
  side: number,
  skirted: boolean,
  load: T.Bone,
  goods: Load,
) {
  const [grip, height, depth] = goods.grip;
  upper.copy(elbow.position);
  lower.set(skirted ? 9 * side : 0, -74, 9);
  const a = upper.length(),
    b = lower.length();
  toHand
    .set(side * grip, height, depth)
    .applyQuaternion(load.quaternion)
    .add(load.position)
    .sub(shoulder.position);
  const d = Math.min(toHand.length(), a + b - 0.01);
  toHand.setLength(d);
  const along = (a * a - b * b + d * d) / (2 * d);
  pole.set(side * 0.43, -1, -0.82);
  pole.addScaledVector(toHand, -toHand.dot(pole) / (d * d)).normalize();
  toElbow
    .copy(toHand)
    .multiplyScalar(along / d)
    .addScaledVector(pole, Math.sqrt(Math.max(0, a * a - along * along)));
  shoulder.quaternion.setFromUnitVectors(upper.normalize(), pole.copy(toElbow).normalize());
  inverse.copy(shoulder.quaternion).invert();
  toHand.sub(toElbow).applyQuaternion(inverse);
  elbow.quaternion.setFromUnitVectors(lower.normalize(), toHand.normalize());
}
