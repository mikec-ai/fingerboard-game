import { sewLoad } from './work.ts';
import * as T from 'three';
import { head } from './head.ts';
import type { Tailor } from './cut.ts';
import type { Rig, Person } from './rig.ts';

// Muted wool and undyed linen. Colors carry through to headwear and trims.
const dyes = [
  [0x244951, 0x983f2a, 0x343e48],
  [0x664a31, 0xb06a36, 0x30363b],
  [0x713438, 0xa78747, 0x3f4842],
  [0x4e5d4a, 0xa85a39, 0x403232],
  [0x383943, 0xc88348, 0x665049],
  [0x34435a, 0x9c3e2d, 0x4f3131],
  [0x514838, 0x364659, 0x342d2b],
  [0x532f30, 0xd2b681, 0x2d3737],
  [0x475b4d, 0x873729, 0x343343],
  [0x604559, 0xa67c55, 0x364553],
];
const complexions = [0xf5c396, 0xc1885e, 0x965c43, 0xe6a880, 0xeeb28e, 0xb57555];
const hairDyes = [0x563421, 0x352825, 0x995423, 0x512815, 0x473732, 0xb48348, 0x978778];
const linen = 0xeadcc2,
  brass = 0xe0ad53,
  leather = 0x5b3323,
  sole = 0x241c18;
const dressStyles = new Set(
  'Alma Greta Leni Marta Rosa Clara Ida Berta Flora Elsa Ines Vera Anna Lina Ada Dora Nell Tove Isla Cora Sula Edda Mae Mira Pia Vega Astra Lyra Sena Oona Aria Luz Fern Iris Hazel Lin Olive Rue Dahlia Willow'.split(
    ' ',
  ),
);
const harvest = /farmer|gardener|herbalist|florist|beekeeper|orchardist|botanist/i;
const cook = /baker|miller|potter|innkeeper|glassblower/i;
const artisan = /joiner|carpenter|painter|maker|smith|miller|farmer/i;

export function dress(c: Tailor, rig: Rig, person: Person, index: number) {
  const { name, job } = person;
  const feminine =
    person.costume?.feminine ?? (name ? dressStyles.has(name) : /baker|bell keeper/i.test(job));
  rig.skirted = feminine;
  const id = person.costume?.palette ?? (name === 'Rosa' ? 8 : name === 'Nell' ? 5 : index);
  const [coat, trim, trousers] = dyes[id % dyes.length];
  const hair = person.costume?.hair ?? hairDyes[(id * 5 + Math.floor(id / 7)) % hairDyes.length];
  const skin = person.costume?.skin ?? complexions[(id * 7 + Math.floor(id / 6)) % complexions.length];
  const apron = cook.test(job) || (feminine && harvest.test(job));
  const shirt = apron || feminine || artisan.test(job);
  const rich = c.detailed;
  const trunk = rig.chest.id;
  const waist = rig.root.id;
  const torso = [waist, trunk, 195, 236] as const;
  const linenColor = id % 2 ? linen : 0xdbccb5;
  const material = shirt ? linenColor : coat;
  sewLoad(c, rig.load.id, job);
  const hat = cook.test(job) ? linenColor : coat;

  for (const { side, hip, knee, ankle, shoulder, elbow } of rig.limbs) {
    const angle = (n: number) => n * side;
    // Boot, sole and instep. The toe rolls over the planted foot.
    const foot = angle(22),
      boot = 0x41291f;
    c.loft(
      ankle.id,
      boot,
      [
        [1, 11, 27, foot, 10],
        [6, 12, 29, foot, 11],
        [13, 11.5, 26, foot, 10],
        [20, 10.5, 16, foot, 3],
        [27, 10.5, 12, foot, 0],
        [52, 12, 13, foot, 0],
      ],
      { sections: rich ? 14 : 6 },
    );
    if (rich) {
      c.loft(ankle.id, sole, [
        [0, 11.9, 28, foot, 10],
        [3, 12.5, 30, foot, 11],
        [4, 11.9, 29, foot, 11],
      ]);
      c.loft(ankle.id, leather, [
        [41, 11.8, 13, foot],
        [48, 12.7, 14, foot],
        [50, 12, 14, foot],
      ]);
      for (const y of [22, 27, 32, 37]) {
        c.line(ankle.id, 0x89603d, 0.52, [foot - 5, y, 12], [foot, y - 2, 13], [foot + 5, y, 12]);
      }
    }
    c.loft(
      [knee.id, hip.id, 85, 116],
      trousers,
      [
        [38, 12, 13, foot],
        [43, 14, 15, foot],
        [67, 14, 16, angle(21), -0.6],
        [95, 13, 15, angle(20), 2.8],
        [106, 15, 16.5, angle(20), 2.6],
        [131, 16, 20, angle(19)],
        [161, 18.4, 23, angle(18), -1],
        [183, 19, 24.8, angle(17), -2],
        [190, 18, 23, angle(17), -2],
      ],
      { sections: rich ? 13 : 6, folds: rich ? 5 : 0 },
    );
    if (rich && !feminine)
      c.line(hip.id, 0x372a23, 0.66, [angle(34), 166, -2], [angle(34), 140, 1], [angle(33), 113, 2]);

    // Sleeves taper twice, gathering into a wrist band below the elbow.
    const arm = [elbow.id, shoulder.id, 218, 247] as const;
    const hand = angle(feminine ? 61 : 52);
    const elbowX = angle(feminine ? 54 : 50);
    c.loft(
      arm,
      material,
      [
        [176, 9, 10, hand, 2],
        [185, 9.8, 10.6, hand, 0.8],
        [197, 12, 12, (hand + elbowX) * 0.5, -2],
        [213, 13.5, 14, elbowX + side, -3],
        [229, 12, 13, elbowX, -5],
        [242, 13, 14, elbowX, -4],
        [263, 14, 15, angle(49), -2],
        [283, feminine ? 16 : 14, feminine ? 18 : 16, angle(45), 0],
        [299, 14.5, 16, angle(43), -1],
        [308, 9, 11, angle(40), -1],
        [310, 4, 6, angle(38), -1],
      ],
      { sections: rich ? 14 : 6, folds: rich && shirt ? 5 : 0, pleat: 0.04 },
    );
    c.loft(
      elbow.id,
      skin,
      [
        [140, 3.5, 6, hand, 9],
        [146, 5, 9, hand, 6],
        [158, 7.5, 11, hand, 4],
        [169, 6.5, 9, hand, 3],
        [180, 7, 8, hand, 1],
      ],
      { sections: rich ? 10 : 5 },
    );
    if (rich) {
      c.loft(elbow.id, linenColor, [
        [172, 9, 10, hand, 3],
        [175, 10, 11, hand, 3],
        [184, 10.6, 11.5, hand, 2],
      ]);
      c.bead(elbow.id, brass, hand + angle(10), 179, 2, 1.45);
      c.bead(elbow.id, skin, hand - angle(4), 157, 14, 3.4, 8, 3);
      for (let f = 0; f < 4; f++)
        c.bead(elbow.id, skin, hand, 146 + Math.abs(f - 1), f * 4 + 1, 3.9, 7.5 - Math.abs(f - 1), 2.15);
      if (shirt)
        c.loft(shoulder.id, coat, [
          [261, 15, 16, angle(49), -2],
          [265, 15.5, 17, angle(49), -1],
          [268, 16, 17, angle(48), -1],
        ]);
    }
  }

  if (feminine) {
    // Heavy fluted wool with a contrasting petticoat and woven hem.
    const folds = { sections: rich ? 48 : 14, folds: rich ? 13 : 5, pleat: 0.046 };
    const skirt = [rig.hem.id, waist, 161, 212] as const;
    c.loft(
      skirt,
      trousers,
      [
        [51, 73, 74, 0, -4],
        [61, 73, 74, 0, -4],
        [83, 67, 68, 0, -4],
        [131, 57, 56, 0, -4],
        [158, 49, 45, 0, -4],
        [184, 41, 36, 0, -3],
        [196, 36, 29, 0, -2],
        [214, 29, 23],
      ],
      folds,
    );
    if (rich) {
      c.loft(
        skirt,
        trim,
        [
          [60, 74.5, 75.5, 0, -4],
          [64, 74.3, 75.3, 0, -4],
        ],
        folds,
      );
      c.loft(
        skirt,
        linen,
        [
          [48, 70, 71, 0, -4],
          [49, 72, 73, 0, -4],
          [52, 72, 73, 0, -4],
        ],
        folds,
      );
      c.loft(
        skirt,
        trim,
        [
          [68, 73.5, 74.5, 0, -4],
          [70, 73, 74, 0, -4],
        ],
        folds,
      );
    }
    if (apron || id % 3 !== 1) {
      const front = { sections: rich ? 20 : 8, arc: 0.8, folds: 10, pleat: 0.031 };
      c.loft(
        skirt,
        apron ? linenColor : coat,
        [
          [77, 75, 76, 0, -3],
          [104, 68, 68, 0, -2],
          [148, 56, 55, 0, -1],
          [180, 46, 41],
          [202, 38, 31],
          [212, 32, 25],
        ],
        front,
      );
      if (rich)
        c.loft(
          skirt,
          apron ? 0xb69069 : trim,
          [
            [80, 76, 77, 0, -3],
            [84, 75, 76, 0, -3],
          ],
          front,
        );
    }
  } else {
    c.loft(
      torso,
      trousers,
      [
        [166, 35, 22, 0, -3],
        [181, 37, 26, 0, -3],
        [211, 33, 22],
      ],
      { sections: rich ? 16 : 8 },
    );
    if (!shirt)
      c.loft(
        torso,
        coat,
        [
          [135, 51, 38, 0, -6],
          [176, 45, 34, 0, -5],
          [209, 37, 27],
        ],
        { arc: 2.67, angle: Math.PI, sections: rich ? 24 : 9 },
      );
  }
  const cut = rich ? { sections: 24 } : { sections: 9 };
  // Narrow at the natural waist, forward through the ribcage and back at
  // the clavicle. Insets, buttons and a separate collar follow these seams.
  const w = feminine ? 29 : 35;
  c.loft(
    torso,
    coat,
    [
      [192, w + 9, 30, 0, -1],
      [201, w + 5, 28],
      [215, w, 24],
      [225, w, 24],
      [247, w + 4, 26, 0, 1],
      [269, w + 8, feminine ? 32 : 28, 0, 1.3],
      [284, 43, 27],
      [297, 46, 23, 0, -2],
      [305, 43, 19, 0, -3],
      [311, 28, 16, 0, -4],
      [316, 17, 13, 0, -4],
    ],
    cut,
  );
  c.loft(trunk, skin, [
    [306, 16, 14, 0, -3],
    [317, 12, 12, 0, -3],
    [330, 10.75, 10.75, 0, -3],
    [344, 12, 12, 0, -3],
  ]);
  c.loft(
    trunk,
    linenColor,
    [
      [296, 18, 23, 0, -1],
      [307, 20, 21, 0, -2],
      [316, 19, 17, 0, -4],
      [320, 15, 15, 0, -4],
    ],
    cut,
  );
  c.loft(
    trunk,
    trim,
    [
      [304, 23, 23, 0, -1],
      [311, 20, 20, 0, -3],
      [318, 17, 17, 0, -4],
    ],
    cut,
  );
  c.loft(
    torso,
    feminine ? trim : leather,
    [
      [205, w + 7, 31],
      [213, w + 6, 29],
      [218, w + 4, 27],
    ],
    cut,
  );

  if (rich) {
    const piping = feminine ? 0xcaa064 : 0x9b7042;
    c.bead(trunk, trim, 0, 303, 23, 6, 5.5, 5);
    c.line(trunk, trim, 3.5, [0, 302, 23], [-2, 294, 24], [1, 282, 29], [2, 267, feminine ? 34 : 31]);
    for (const s of [-1, 1]) {
      c.line(
        trunk,
        shirt ? linenColor : piping,
        1.8,
        [s * 20, 310, 12],
        [s * 20, 295, 19],
        [s * 11, 277, feminine ? 31 : 29],
        [s * 2, 263, feminine ? 34 : 29],
      );
      c.line(
        trunk,
        piping,
        0.75,
        [s * 21, 308, 13],
        [s * 22, 295, 20],
        [s * 13, 276, feminine ? 31 : 29],
        [s * 4, 263, feminine ? 34 : 29],
      );
    }
    for (const [y, z] of [
      [224, 25],
      [235, 26],
      [246, 28],
      [257, feminine ? 31 : 29],
      [268, feminine ? 34 : 30],
    ]) {
      c.bead(trunk, brass, 0, y, z, 1.9, 1.9, 1.3);
    }
    if (!feminine) {
      c.line(trunk, brass, 0.72, [1, 248, 28], [11, 234, 26], [21, 232, 23], [30, 247, 18]);
      c.bead(trunk, brass, 29, 245, 19, 3.1, 3.1, 1.6);
    }
    // A working watch sits at the waist, on its own leather backing.
    c.bead(waist, leather, 15, 208, 24, 9, 10, 4.5);
    c.bead(waist, brass, 15, 208, 28, 7.8, 8.2, 2.8);
    c.bead(waist, 0xe8dbc7, 15, 208, 30, 6.5, 6.5, 1.4);
    c.line(waist, 0x201b1a, 0.53, [13, 211, 31.5], [15, 208, 31.6], [19, 206, 31.5]);
    c.bead(waist, brass, 15, 217, 28, 1.9, 1.9, 1.6);
  }
  if (harvest.test(job)) {
    // Wicker pannier of herbs and sheaves of rye.
    c.loft(
      trunk,
      0x956134,
      [
        [198, 19, 14, 0, -42],
        [203, 21, 16, 0, -42],
        [269, 30, 21, 0, -42],
      ],
      { sections: rich ? 24 : 8, folds: 10 },
    );
    if (rich) {
      for (let j = 0; j < 13; j++) {
        const y = 206 + j * 5;
        c.loft(
          trunk,
          j === 12 ? 0xc79558 : 0xb17d3e,
          [
            [y, 23 + j * 0.69, 17 + j * 0.45, 0, -42],
            [y + 2.4, 23 + j * 0.69, 17 + j * 0.45, 0, -42],
          ],
          { sections: 20 },
        );
      }
      for (const s of [-1, 1])
        c.line(
          trunk,
          leather,
          2.3,
          [s * 19, 251, -42],
          [s * 32, 291, -18],
          [s * 29, 307, -1],
          [s * 27, 301, 14],
          [s * 28, 274, 23],
          [s * 34, 245, 10],
        );
    }
    for (let j = 0; j < (rich ? 13 : 4); j++) {
      const x = Math.cos(j * 2.4) * 18,
        z = -42 + Math.sin(j * 2.4) * 11;
      const y = 284 + ((j * 31) % 21);
      c.loft(
        trunk,
        j % 2 ? 0x64704a : 0x7d8641,
        [
          [259, 3, 2, x * 0.6, z],
          [y - 8, 4, 5, x, z - 7],
          [y, 0.6, 0.8, x * 1.25, z - 10],
        ],
        { sections: 5 },
      );
      if (rich && j % 3 === 0) c.bead(trunk, 0xd4a347, x, y - 4, z - 7, 4, 8, 3);
    }
  }
  const portrait = head({ id, name, job, skin, hair, feminine, hat, trim }, rich);
  const mesh = portrait.children[0] as T.Mesh<T.BufferGeometry>;
  c.append(rig.head.id, mesh.geometry, 56, 328);
}
