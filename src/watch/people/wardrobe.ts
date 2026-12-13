import { bodice } from './costumes/bodice.ts';
import { sleeves } from './costumes/sleeves.ts';
import { surface } from './surface.ts';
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
  const rolled = cook.test(job) || harvest.test(job) || artisan.test(job);
  const broad = [-1, 1, 3, -1, 2, 0, 4][id % 7];
  const material = rolled ? linenColor : coat;
  c.resetFinishes();
  c.finishFor(skin, surface.skin);
  c.finishFor(linenColor, surface.linen);
  c.finishFor(brass, surface.brass);
  c.finishFor(0x998261, surface.brass);
  c.finishFor(leather, surface.leather);
  c.finishFor(0x41291f, surface.leather);
  c.finishFor(0xaf7c46, surface.linen);
  c.finishFor(0xdac9a8, surface.linen);
  sewLoad(c, rig.load.id, person.tool);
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
      { sections: rich ? 11 : 6 },
    );
    if (rich) {
      c.loft(ankle.id, sole, [
        [0, 11.9, 28, foot, 10],
        [3, 12.5, 30, foot, 11],
        [4, 11.9, 29, foot, 11],
      ]);
      if (!feminine)
        c.loft(ankle.id, leather, [
          [41, 11.8, 13, foot],
          [48, 12.7, 14, foot],
          [50, 12, 14, foot],
        ]);
      for (const y of [22, 29, 36]) {
        c.line(ankle.id, 0x89603d, 0.52, [foot - 5, y, 12], [foot, y - 2, 13], [foot + 5, y, 12]);
      }
    }
    if (feminine) {
      if (rich)
        c.loft(
          knee.id,
          trousers,
          [
            [38, 11, 12, foot],
            [61, 12, 12, foot],
            [88, 12, 13, foot],
          ],
          { sections: 6 },
        );
    } else
      c.loft(
        [knee.id, hip.id, 85, 116],
        trousers,
        [
          [38, 12, 13, foot],
          [43, 14, 15, foot],
          [48, 13, 14, foot],
          [55, 14, 15, foot],
          [67, 14, 16, angle(21), -0.6],
          [95, 13, 15, angle(20), 2.8],
          [106, 15, 16.5, angle(20), 2.6],
          [131, 16, 20, angle(19)],
          [161, 18.4, 23, angle(18), -1],
          [183, 19, 24.8, angle(17), -2],
          [190, 18, 23, angle(17), -2],
        ],
        {
          sections: rich ? 13 : 6,
          warp: (x, y, z, a) => [
            x + Math.sin(a) * Math.cos(a * 5 - y * 0.12),
            y + Math.sin(2 * a + y * 0.19) * 2,
            z + Math.cos(a) * Math.cos(a * 4 - y * 0.26) * 2,
            0.95 + 0.09 * Math.sin(a * 5 - y * 0.2),
          ],
        },
      );
    if (rich && !feminine)
      c.line(hip.id, 0x372a23, 0.66, [angle(34), 166, -2], [angle(34), 140, 1], [angle(33), 113, 2]);

    sleeves(c, { side, hip, knee, ankle, shoulder, elbow }, feminine, skin, material, rolled, shirt);
  }

  if (feminine) {
    // Heavy fluted wool with a contrasting petticoat and woven hem.
    const drape = (x: number, y: number, z: number, a: number): [number, number, number, number] => {
      const wave = Math.sin(a * 9 + id + 0.003 * y) + 0.47 * Math.cos(a * 13 + y * 0.018 + id);
      const height = Math.max(0, (210 - y) / 160);
      const offset = (1.1 + 4.8 * height) * wave;
      return [
        x + Math.sin(a) * offset,
        y + height * (2.5 * Math.sin(a * 3 + id) + wave),
        z + Math.cos(a) * (offset + Math.pow(height, 2.5) * 12) - height * (id % 3) * 2,
        0.94 + 0.14 * wave,
      ];
    };
    const folds = { sections: rich ? 36 : 14, warp: drape };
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
      const front = { sections: rich ? 20 : 8, arc: 0.8, warp: drape };
      c.loft(
        skirt,
        apron ? linenColor : coat,
        [
          [77, 75, 76, 0, -3],
          [104, 68, 68, 0, -2],
          [148, 56, 55, 0, -1],
          [180, 47, 43],
          [200, 39, 32],
          [209, 32, 26],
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
        [173, 35, 22, 0, -3],
        [181, 37, 26, 0, -3],
        [211, 32, 22],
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
  bodice(c, rig, {
    feminine,
    harvest: harvest.test(job),
    cook: cook.test(job),
    coat,
    linen: linenColor,
    trim,
    skin,
    brass,
    leather,
    broad,
  });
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
      for (let j = 0; j < 9; j++) {
        const y = 206 + j * 7.6;
        c.loft(
          trunk,
          j === 8 ? 0xc79558 : 0xb17d3e,
          [
            [y, 23 + j * 1, 17 + j * 0.7, 0, -42],
            [y + 2.4, 23 + j * 1, 17 + j * 0.7, 0, -42],
          ],
          { sections: 12 },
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
