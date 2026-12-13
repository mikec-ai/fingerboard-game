import type { Tailor } from '../cut.ts';
import type { Rig } from '../rig.ts';
import type { Uniform } from '../wardrobe.ts';
import {
  gold,
  brass,
  bronze,
  blued,
  boot,
  leather,
  tan,
  linen,
  navy,
  enamel,
} from '../../heart/keeper/palette.ts';

function coattails(c: Tailor, rig: Rig, { long, trim, coat, apron }: Uniform) {
  // Leave the front open above the knees. Curve the tails up at the
  // outside edges and cut a notch into the centre of the vent.
  const length = long ? 95 : 135;
  const waist = [rig.hem.id, rig.root.id, 164, 200] as const;
  const width = long ? 59 : 49;
  const sweep = {
    angle: Math.PI,
    arc: long ? 2.28 : 2.05,
    sections: c.detailed ? 26 : 10,
    warp(x: number, y: number, z: number, a: number): [number, number, number, number] {
      const t = (205 - y) / (205 - length),
        edge = Math.abs(a - Math.PI);
      const pleat = Math.sin(9 * a) * t;
      return [
        x * (1 + 0.034 * pleat),
        y + t * (edge * edge * 4 + Math.max(0, 1 - edge * 3) * 16),
        z + 2 * pleat,
        0.99 + 0.12 * pleat,
      ];
    },
  };
  c.loft(
    waist,
    coat,
    [
      [length, width, 45, 0, -13],
      [159, 45, 33, 0, -5],
      [187, 37, 29, 0, -1],
      [199, 34, 25],
    ],
    sweep,
  );
  c.loft(
    waist,
    trim,
    [
      [length, width + 1, 46, 0, -13],
      [length + 7, width + 0.5, 45, 0, -13],
    ],
    sweep,
  );
  // The setter's work apron below the belt, with a stitched tool pocket.
  if (apron) {
    c.loft(
      waist,
      leather,
      [
        [149, 31, 10, 0, 25],
        [179, 33, 10, 0, 27],
        [188, 31, 8, 0, 23],
      ],
      { sections: c.detailed ? 14 : 6 },
    );
    if (c.detailed) {
      c.line(rig.root.id, tan, 1.4, [-24, 179, 34], [0, 176, 38], [24, 179, 34]);
      for (const s of [-1, 1]) {
        c.bead(rig.root.id, gold, s * 24, 183, 32, 2);
        c.line(rig.root.id, tan, 0.67, [s * 24, 185, 30], [s * 26, 178, 33.5], [s * 24, 153, 31.7]);
      }
    }
  }
}

function watch(c: Tailor, joint: number) {
  // Match the jewel setter’s ivory fob, inked markers and double chain.
  c.bezel(
    joint,
    [-10, 261, 35],
    'front',
    c.detailed ? 20 : 7,
    c.detailed
      ? [
          [13, 0, bronze],
          [13, 4, bronze],
          [12, 5, gold],
          [10, 5, gold],
          [9, 4.6, enamel],
          [8.6, 4.6, linen],
        ]
      : [
          [13, 0, brass],
          [12, 5, gold],
          [8, 5, linen],
          [3, 5.2, enamel],
        ],
  );
  if (!c.detailed) return;
  for (let i = 0; i < 12; i++) {
    const a = (i * Math.PI) / 6;
    c.loft(
      joint,
      blued,
      [
        [0, 0.47, 0.29],
        [1.7, 0.47, 0.29],
      ],
      {
        sections: 4,
        warp(x, y, z) {
          return [
            -10 + x * Math.cos(a) - (y + 6.6) * Math.sin(a),
            261 + x * Math.sin(a) + (y + 6.6) * Math.cos(a),
            40 + z,
            1,
          ];
        },
      },
    );
  }
  c.line(joint, blued, 0.77, [-14, 265, 40.2], [-10, 261, 40.2], [-5, 267, 40.3]);
  c.bead(joint, brass, -10, 261, 40.5, 1.4);
  c.bead(joint, gold, -10, 275, 38, 2.6, 3, 2);
  for (const i of [0, 1])
    c.line(
      joint,
      i ? brass : gold,
      0.87,
      [-20, 256, 38],
      [-24, 246 - i * 5, 31],
      [-32, 241 - i * 5, 22],
      [-36, 251, 8],
    );
}

function windingKey(c: Tailor, joint: number, lacquer: number) {
  // A removable butterfly bow at the back of the movement. Preserve the
  // two open loops even on the street model so it reads in silhouette.
  c.bezel(
    joint,
    [0, 266, -19],
    'back',
    c.detailed ? 16 : 7,
    c.detailed
      ? [
          [21, 0, bronze],
          [21, 12, brass],
          [18, 14, gold],
          [11, 14, lacquer],
          [9, 15, blued],
          [6, 16, gold],
          [5, 34, brass],
          [8, 35, gold],
          [8, 41, gold],
          [4, 41, blued],
        ]
      : [
          [18, 0, brass],
          [14, 13, gold],
          [5, 14, lacquer],
          [5, 40, brass],
        ],
  );
  for (const s of [-1, 1]) {
    const R = c.detailed ? 14 : 6;
    const outer = 15,
      inner = 8.8;
    // Bend the cross-section around a circle, keeping the key hollow.
    c.loft(
      joint,
      gold,
      [
        [-3, inner, inner],
        [-3, outer, outer],
        [3, outer, outer],
        [3, inner, inner],
        [-3, inner, inner],
      ],
      {
        sections: R,
        caps: false,
        warp(x, y, z) {
          return [s * 15 + x, 266 - z, -56 + y, 1];
        },
      },
    );
  }
}

export function jacket(c: Tailor, rig: Rig, uniform: Uniform) {
  const { id, coat, trim, apron, lacquer } = uniform;
  const fine = c.detailed;
  const joint = rig.chest.id;
  const waist = rig.root.id;
  const torso = [waist, joint, 195, 236] as const;
  const width = 31 + (id % 4);
  coattails(c, rig, uniform);
  c.loft(
    torso,
    coat,
    [
      [181, 36, 28, 0, -2],
      [211, width, 25],
      [233, width, 24],
      [268, 43, 31],
      [293, 46, 26, 0, -2],
      [308, 33, 20, 0, -3],
      [314, 16, 14, 0, -3],
    ],
    { sections: fine ? 22 : 8, caps: false, folds: 6, pleat: 0.022 },
  );
  c.loft(
    waist,
    boot,
    [
      [187, 41, 38],
      [206, 39, 36],
    ],
    { sections: fine ? 18 : 8 },
  );
  if (fine) {
    c.loft(
      waist,
      tan,
      [
        [194, 41, 38],
        [198, 41, 38],
      ],
      { sections: 18 },
    );
    c.bezel(waist, [0, 197, 38], 'front', 12, [
      [9, -2, bronze],
      [9, 3, gold],
      [6, 3, gold],
      [5, 3, lacquer],
    ]);
  }
  // High velvet collar and a stack of machined rings under the mask.
  c.loft(
    joint,
    blued,
    [
      [305, 16, 15, 0, -3],
      [341, 13, 13, 0, -3],
    ],
    { sections: fine ? 14 : 6, caps: fine },
  );
  c.loft(
    joint,
    trim,
    [
      [308, 25, 22, 0, -2],
      [320, 23, 20, 0, -2],
    ],
    { sections: fine ? 16 : 7, caps: fine },
  );
  if (fine) {
    for (const h of [317, 322, 328]) {
      const r = h === 317 ? 24 : 16;
      c.loft(
        joint,
        gold,
        [
          [h, r, r - 2, 0, -3],
          [h + 2, r, r - 2, 0, -3],
        ],
        { sections: 14 },
      );
    }
  }
  const bib = apron ? leather : navy;
  c.loft(
    torso,
    bib,
    [
      [199, 29, 10, 0, 21],
      [234, 25, 11, 0, 20],
      [267, 29, 11, 0, 26],
      [285, 25, 10, 0, 24],
    ],
    { sections: fine ? 16 : 7, caps: fine },
  );
  if (fine) {
    for (const s of [-1, 1]) {
      c.line(
        joint,
        apron ? leather : navy,
        4.3,
        [s * 17, 277, 30],
        [s * 27, 299, 18],
        [s * 26, 308, -5],
        [s * 21, 291, -25],
        [s * 10, 262, -32],
      );
      c.line(joint, gold, 0.92, [s * 19, 280, 34], [s * 26, 296, 25], [s * 28, 305, 13]);
      c.line(joint, tan, 1, [s * 25, 306, -15], [s * 20, 291, -29], [s * 12, 272, -35]);
      c.bead(joint, gold, s * 21, 292, -29, 2.6);
      c.loft(
        joint,
        trim,
        [
          [283, 3, 3, s * 2, 28],
          [297, 6, 4, s * 12, 22],
          [311, 7, 5, s * 15, 14],
        ],
        { sections: 8 },
      );
      c.line(joint, gold, 0.84, [s * 2, 287, 30], [s * 9, 297, 26], [s * 13, 309, 20]);
      c.bead(joint, gold, s * 19, 279, 34, 2.7);
    }
    c.bezel(joint, [0, 294, 25], 'front', 12, [
      [5, -2, bronze],
      [5, 4, gold],
      [4, 5, gold],
      [3, 6, lacquer],
    ]);
    c.line(joint, tan, 1.5, [-20, 284, 31], [0, 282, 35], [20, 284, 31]);
    for (let i = 0; i < 3; i++) {
      const x = 5 + 5 * i,
        top = 273 - i * 3,
        z = 37 - i * 0.46;
      c.loft(
        joint,
        i ? brass : blued,
        [
          [246, 1.8, 2, x, z - 3],
          [top, 1.6, 1.6, x, z],
        ],
        { sections: 6 },
      );
    }
    c.line(joint, tan, 2, [2, 251, 35], [11, 250, 38], [20, 251, 32]);
  }
  watch(c, joint);
  windingKey(c, joint, lacquer);
}
