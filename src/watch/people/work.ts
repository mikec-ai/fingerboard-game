import type { Tool } from '../world/duties.ts';
import * as T from 'three';
import type { Tailor } from './cut.ts';
import type { Person } from './rig.ts';
import { surface, type Surface } from './surface.ts';

// All dimensions use the bind units from rig.ts. The prop stands on y=0,
// faces +Z and stays in the same skinned draw as its keeper.
const brass = 0xe8ac51,
  gilt = 0xffd884,
  bronze = 0x98501c,
  steel = 0xacc5d4,
  blue = 0x203544;
const ink = 0x182638,
  paper = 0xe9d6a5,
  wood = 0x87472a;
const tau = Math.PI * 2;

function workshop(c: Tailor, joint: number) {
  const fine = c.detailed;
  for (const color of [brass, gilt, bronze, steel, blue]) c.finishFor(color, surface.brass);
  // Preserve the hard normals on machined surfaces and assign the same
  // material regions as the clothing shader. No separate Mesh per tooth.
  function part(g: T.BufferGeometry, color: number, region: Surface = surface.brass) {
    const n = g.attributes.position.count,
      dye = new T.Color(color);
    const rgb = new Float32Array(n * 3);
    for (let i = 0; i < n; i++) dye.toArray(rgb, 3 * i);
    g.setAttribute('color', new T.BufferAttribute(rgb, 3));
    g.setAttribute('surface', new T.BufferAttribute(new Uint8Array(n).fill(region), 1));
    c.append(joint, g, 1, 0);
  }
  function bar(
    color: number,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
    angle = 0,
    finish?: Surface,
  ) {
    part(new T.BoxGeometry(w, h, d).rotateZ(angle).translate(x, y, z), color, finish);
  }
  function disc(
    color: number,
    x: number,
    y: number,
    z: number,
    r: number,
    depth: number,
    sides = fine ? 22 : 9,
    finish?: Surface,
  ) {
    part(new T.CylinderGeometry(r, r, depth, sides).rotateX(Math.PI / 2).translate(x, y, z), color, finish);
  }
  function rim(
    color: number,
    y: number,
    r: number,
    width: number,
    depth: number,
    z = 0,
    segments = fine ? 38 : 14,
  ) {
    const profile = [
      [r - width, depth],
      [r - width, -depth],
      [r, -depth],
      [r, depth],
      [r - width, depth],
    ];
    part(
      new T.LatheGeometry(
        profile.map(([u, v]) => new T.Vector2(u, v * 0.5)),
        segments,
      )
        .rotateX(Math.PI / 2)
        .translate(0, y, z),
      color,
    );
  }
  function bolt(x: number, y: number, z: number, r = 2) {
    disc(gilt, x, y, z, r, 1.5, 7);
    bar(ink, x, y, z + 0.83, r * 1.15, 0.55, 0.26, x * 0.18, surface.leather);
  }
  return { c, joint, fine, part, bar, disc, rim, bolt };
}
type Bench = ReturnType<typeof workshop>;

// Winding wheel with a hollow bearing, flared teeth and blued steel bush.
function wheel({ part, bar, rim, bolt, fine }: Bench) {
  const y = 48;
  const count = fine ? 28 : 16;
  rim(brass, y, 42, 7.6, 7);
  for (let i = 0; i < count; i++) {
    const a = (tau * i) / count;
    const tooth = new T.BoxGeometry(fine ? 5.65 : 8.5, 8, 6.5);
    const pos = tooth.attributes.position;
    for (let j = 0; j < pos.count; j++) if (pos.getY(j) > 0) pos.setX(j, pos.getX(j) * 0.69);
    part(tooth.translate(0, 44, 0).rotateZ(a).translate(0, y, 0), gilt);
  }
  for (let i = 0; i < 6; i++) {
    const a = (tau * i) / 6;
    const x = Math.cos(a),
      v = Math.sin(a);
    bar(brass, x * 22, y + v * 22, 0, 27, 5, 5, a);
    if (fine) {
      bar(gilt, x * 22, y + v * 22, 2.7, 27, 1, 0.5, a);
      bolt(38 * x, y + 38 * v, 3.8, 1.75);
    }
  }
  rim(gilt, y, 11.5, 7.2, 11, 0, fine ? 20 : 8);
  if (fine) {
    rim(blue, y, 9, 4.7, 3, 6.2, 22);
    rim(gilt, y, 5.7, 1.7, 3.5, 7.6, 18);
    rim(gilt, y, 41.3, 1.3, 0.65, 3.8, 44);
    rim(bronze, y, 36.4, 1.1, 0.65, 3.8, 44);
  }
}

function oiler({ c, joint, fine, disc, bar }: Bench) {
  const cut = { sections: fine ? 24 : 9 };
  c.loft(
    joint,
    steel,
    [
      [0, 24, 23],
      [5, 28, 26],
      [20, 30, 27],
      [35, 28, 26],
      [45, 21, 20],
      [51, 12, 12],
    ],
    cut,
  );
  for (const [y, r] of [
    [2, 28],
    [32, 29],
    [48, 18],
  ]) {
    c.loft(
      joint,
      brass,
      [
        [y - 2, r, r * 0.93],
        [y, r + 1, r * 0.93 + 1],
        [y + 2, r, r * 0.93],
      ],
      cut,
    );
  }
  c.loft(
    joint,
    brass,
    [
      [47, 12, 12],
      [53, 12, 12],
      [56, 7, 7],
      [61, 7, 7],
    ],
    { sections: fine ? 15 : 7 },
  );
  c.loft(
    joint,
    blue,
    [
      [60, 4, 4],
      [67, 4, 4],
      [68, 10, 8],
      [72, 10, 8],
    ],
    { sections: fine ? 12 : 6 },
  );
  // Draw the copper spout and rolled handle as a continuous profile.
  c.loft(
    joint,
    brass,
    [
      [32, 8, 7, -21],
      [41, 7, 5, -30],
      [63, 4, 3, -41],
      [77, 3, 2, -52],
      [82, 3.2, 1.7, -64],
    ],
    { sections: fine ? 12 : 5 },
  );
  c.line(joint, brass, 3.8, [13, 48, 0], [36, 48, 0], [44, 34, 0], [40, 13, 0], [26, 11, 0]);
  if (!fine) return;
  disc(brass, 0, 23, 26, 9, 3);
  disc(blue, 0, 23, 28, 7.3, 1);
  c.loft(
    joint,
    gilt,
    [
      [18, 1, 0.8, 0, 29],
      [19, 3, 1, 0, 29],
      [22, 3.6, 1, 0, 29],
      [28, 0.1, 0.1, 0, 29],
    ],
    { sections: 10 },
  );
  bar(blue, -63, 82, 0, 6, 3, 4, -0.28);
  c.line(joint, gilt, 1.2, [12, 50, 1], [35, 50, 1], [46, 34, 1], [42, 12, 1], [27, 9, 1]);
}

function casket({ bar, bolt, fine, c, joint }: Bench, porter = false) {
  const timber = porter ? 0x422920 : wood;
  const strap = porter ? 0x693c26 : blue;
  bar(timber, 0, 24, 0, 78, 46, 47, 0, surface.leather);
  bar(0x301b11, 0, 35, 0, 79, 3, 48, 0, surface.leather);
  bar(timber, 0, 42, 0, 80, 10, 49, 0, surface.leather);
  for (const y of [2, 46]) bar(brass, 0, y, 0, 81, 3, 50);
  for (const s of [-1, 1]) {
    bar(strap, s * 27, 24, 0, 9, 48, 51, 0, porter ? surface.leather : surface.brass);
    if (!fine) continue;
    for (const y of [7, 31, 41]) bolt(s * 27, y, 26, 1.75);
    for (const y of [5, 42]) bar(brass, s * 38, y, 0, 6, 6, 50);
    bar(brass, s * 14, 49, 0, 7, 3, 9);
  }
  if (!fine) return;
  if (porter) {
    // A pair of matched hammers strapped to a leather case.
    for (const side of [-1, 1]) {
      bar(wood, 0, 53, side * 10, 64, 4, 4, 0, surface.leather);
      bar(blue, 28 * side, 53, side * 10, 9, 9, 16);
      bar(brass, 28 * side, 53, side * 17, 10, 10, 4);
      bar(bronze, 0, 53, side * 10, 7, 5, 6);
    }
  } else c.line(joint, 0x402219, 2.8, [-14, 48, 0], [-11, 55, 0], [11, 55, 0], [14, 48, 0]);
  for (let i = 0; i < 7; i++)
    bar(i % 2 ? 0x693322 : 0xa86139, 0, 5 + i * 4, 23.66, 76, 0.58, 0.24, 0, surface.leather);
  bar(brass, 0, 30, 25, 13, 18, 3);
  bar(blue, 0, 28, 27, 3, 6, 1);
  bolt(0, 36, 27);
}

function dial({ rim, bar, disc, bolt, fine, c, joint }: Bench, watch = false) {
  const y = 39;
  disc(blue, 0, y, 0, 37, 9, fine ? 36 : 14);
  disc(paper, 0, y, 5, 34, 2, fine ? 36 : 14, surface.enamel);
  rim(brass, y, 38, 5, 5, 5);
  if (!fine) return;
  rim(gilt, y, 34.6, 1, 1, 7.6);
  for (let i = 0; i < 24; i++) {
    const a = (tau * i) / 24;
    bar(
      ink,
      29 * Math.sin(a),
      y + 29 * Math.cos(a),
      6.4,
      i % 2 ? 0.73 : 1.85,
      i % 2 ? 2 : 5,
      0.6,
      -a,
      surface.leather,
    );
  }
  if (watch) {
    c.loft(
      joint,
      brass,
      [
        [74, 4, 4],
        [80, 6, 6],
        [84, 6, 6],
      ],
      { sections: 10, folds: 5 },
    );
    rim(brass, 91, 9, 2.5, 3, 0, 15);
    bar(blue, -7, y + 5, 7.65, 23, 3.6, 1.5, -0.64);
    bar(blue, 9.8, y + 6, 8.6, 30, 2.4, 1.2, 0.55);
  } else {
    rim(bronze, y, 22, 1, 1, 6);
    for (let i = 0; i < 4; i++) {
      const a = (i * tau) / 4;
      bar(blue, 10 * Math.sin(a), y + 10 * Math.cos(a), 7, 1.25, 19, 1, -a);
    }
  }
  bolt(0, y, 9.2, 3.6);
}

function schematic({ disc, bar, rim, fine }: Bench) {
  bar(blue, 0, 28, 0, 78, 55, 6, 0, surface.leather);
  bar(paper, 0, 29, 3, 72, 50, 1.2, 0, surface.linen);
  if (!fine) return;
  rim(blue, 28, 17, 1.5, 1, 4.4, 20);
  disc(brass, 0, 28, 5, 4, 0.9, 8);
  for (let i = 0; i < 6; i++) bar(blue, 0, 28, 4.4, 38, 0.72, 0.9, (tau * i) / 12);
  for (const s of [-1, 1]) {
    bar(bronze, 0, 28 + s * 21, 4.2, 62, 0.7, 0.5);
    for (let j = 0; j < 5; j++) bar(ink, s * 25, 15 + j * 6, 4, 7 + (j % 3), 0.9, 0.7, 0, surface.leather);
  }
  bar(brass, 0, 52, 4, 22, 6, 4);
}

function chime({ c, joint, bar, fine }: Bench) {
  c.loft(
    joint,
    brass,
    [
      [0, 35, 34],
      [5, 32, 31],
      [9, 28, 27],
      [26, 21, 21],
      [44, 19, 19],
      [50, 16, 16],
      [56, 5, 5],
    ],
    { sections: fine ? 24 : 10 },
  );
  c.loft(
    joint,
    gilt,
    [
      [0, 35, 35],
      [2, 36, 36],
      [4, 34, 34],
    ],
    { sections: fine ? 24 : 10 },
  );
  c.loft(
    joint,
    blue,
    [
      [54, 8, 8],
      [60, 7, 7],
      [64, 4, 4],
      [81, 6, 6],
      [85, 3, 3],
    ],
    { sections: fine ? 14 : 7 },
  );
  if (!fine) return;
  for (const [y, r] of [
    [7, 31],
    [11, 28],
    [43, 20],
  ])
    c.loft(
      joint,
      bronze,
      [
        [y, r, r],
        [y + 1.7, r - 0.3, r - 0.3],
      ],
      { sections: 24 },
    );
  for (let i = 0; i < 6; i++) bar(gilt, 0, 29, 21, 14, 1, 1.5, (tau * i) / 12);
}

function tuningFork({ c, joint, bar, fine }: Bench) {
  // A small bell and its pitch reference share a mounting rail.
  bar(wood, 0, 12, 0, 72, 16, 19, 0, surface.leather);
  bar(gilt, 0, 20, 0, 73, 3, 20);
  bar(blue, -17, 41, 0, 4, 38, 4);
  c.loft(
    joint,
    brass,
    [
      [28, 15, 15, -17],
      [34, 11, 11, -17],
      [50, 9, 9, -17],
      [57, 3, 3, -17],
    ],
    { sections: fine ? 20 : 8 },
  );
  c.loft(
    joint,
    gilt,
    [
      [27, 16, 16, -17],
      [30, 16, 16, -17],
    ],
    { sections: fine ? 20 : 8 },
  );
  bar(steel, 16, 35, 0, 5, 26, 5);
  bar(steel, 16, 48, 0, 22, 5, 5);
  for (const dx of [-9, 9]) bar(steel, 16 + dx, 67, 0, 4, 38, 5);
  if (fine) {
    c.bead(joint, blue, -17, 26, 0, 3);
    c.bead(joint, brass, 16, 28, 0, 5);
  }
}

function spring({ bar, fine, c, joint }: Bench) {
  const path: [number, number, number][] = [];
  const turns = fine ? 4 : 2;
  const points = fine ? 55 : 18;
  for (let i = 0; i <= points; i++) {
    const t = i / points,
      a = t * tau * turns,
      r = 4 + 31 * t;
    path.push([Math.cos(a) * r, 36 + Math.sin(a) * r, 0]);
  }
  c.line(joint, steel, 2, ...path);
  for (const a of [0, Math.PI / 2]) bar(bronze, 0, 36, -3, 70, 3, 4, a);
  for (const s of [-1, 1]) bar(brass, s * 33, 31, 0, 6, 16, 10);
  c.bead(joint, gilt, 0, 36, 0, 6, 6, 5);
}

type Work = 'wind' | 'pour' | 'carry' | 'ring' | 'read';
interface Load {
  grip: readonly [width: number, height: number, depth: number];
  cut: (bench: Bench) => void;
  gesture: Work;
}
const goods: Record<Tool, Load> = {
  drawing: { grip: [38, 21, 4], cut: schematic, gesture: 'read' },
  blank: { grip: [34, 21, 6], cut: (b) => dial(b), gesture: 'read' },
  coil: { grip: [32, 30, 4], cut: spring, gesture: 'wind' },
  wheel: { grip: [42, 27, 4], cut: wheel, gesture: 'wind' },
  oil: { grip: [26, 21, 14], cut: oiler, gesture: 'pour' },
  watch: { grip: [34, 21, 6], cut: (b) => dial(b, true), gesture: 'read' },
  case: { grip: [39, 20, 19], cut: (b) => casket(b), gesture: 'carry' },
  hammers: { grip: [39, 20, 19], cut: (b) => casket(b, true), gesture: 'carry' },
  bell: { grip: [21, 21, 12], cut: chime, gesture: 'ring' },
  fork: { grip: [35, 14, 7], cut: tuningFork, gesture: 'read' },
};
export function sewLoad(c: Tailor, joint: number, tool?: Tool) {
  if (tool) goods[tool].cut(workshop(c, joint));
}

// A staged figure in a room keeps both hands free.
export function heldLoad(person: Person) {
  return person.carrying && person.tool ? goods[person.tool] : undefined;
}

const pivot = new T.Vector3();
export function present(
  load: T.Bone,
  goods: Load | undefined,
  time: number,
  index: number,
  idle: number,
  breath: number,
) {
  load.scale.setScalar(goods ? 1 : 0);
  if (!goods) return 0;
  const beat = time * (0.95 + (index % 5) * 0.067) + index * 1.97;
  const inspect = idle * Math.pow(0.5 - 0.5 * Math.cos(beat), 3);
  const sway = Math.sin(beat * 1.34) * idle;
  let lift = 0,
    tilt = -0.13,
    turn = 0.06 * sway,
    roll = 0.024 * breath,
    lower = 0;
  // Rotate around the line between the palms. Both hand targets follow
  // the moving reference frame even as a large wheel turns for inspection.
  switch (goods.gesture) {
    case 'wind':
      lift = 15 * inspect;
      tilt = -0.2 - 0.17 * inspect;
      roll += 0.31 * sway;
      turn += 0.22 * inspect;
      break;
    case 'pour':
      lift = 12 * inspect;
      roll += 0.62 * inspect;
      tilt = -0.07;
      turn += 0.24 * sway;
      break;
    case 'ring':
      lift = 21 * inspect;
      roll += Math.sin(beat * 8) * inspect * 0.24;
      tilt = -0.12 + 0.18 * inspect;
      break;
    case 'read':
      lift = 23 * inspect;
      tilt = -0.31 - 0.18 * inspect;
      turn += 0.31 * sway;
      roll += 0.07 * sway;
      break;
    case 'carry':
      lower = inspect;
      lift = -13 * lower;
      tilt = -0.04;
      break;
  }
  load.rotation.set(tilt, turn, roll);
  const height = goods.grip[1];
  load.position.set(0, -17 + height + lift + breath * 1.5, 72 + 2 * lower);
  load.position.sub(pivot.set(0, height, 0).applyQuaternion(load.quaternion));
  return lower;
}
const upper = new T.Vector3(),
  lower = new T.Vector3(),
  toHand = new T.Vector3();
const pole = new T.Vector3(),
  toElbow = new T.Vector3(),
  inverse = new T.Quaternion();

// Two-bone reach in the local space of the upper body. The pole leaves
// elbow room on either side of the component. No reliance on world or camera scale.
export function hold(
  shoulder: T.Bone,
  elbow: T.Bone,
  side: number,
  longCoat: boolean,
  load: T.Bone,
  goods: Load,
) {
  const [grip, height, depth] = goods.grip;
  upper.copy(elbow.position);
  lower.set(longCoat ? 9 * side : 0, -74, 9);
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
