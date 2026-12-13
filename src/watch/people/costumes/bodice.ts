import type { Tailor } from '../cut.ts';
import type { Rig } from '../rig.ts';

interface Outfit {
  feminine: boolean;
  harvest: boolean;
  cook: boolean;
  coat: number;
  linen: number;
  trim: number;
  skin: number;
  brass: number;
  leather: number;
  broad: number;
}
const square = (n: number) => n * n;

// A single dress form supports a linen underlayer, open vest and outerwear.
// Model the centre-front opening by turning back the last few degrees at
// the edge of each panel. Shape the lapels and bib on the same form.
export function bodice(c: Tailor, rig: Rig, outfit: Outfit) {
  const { feminine, harvest, cook, coat, linen, trim, skin, brass, leather, broad } = outfit;
  const rich = c.detailed;
  const trunk = rig.chest.id,
    waist = rig.root.id;
  const torso = [waist, trunk, 195, 236] as const;
  const w = (feminine ? 29 : 35) + broad;
  const chest = (feminine ? 31 : 28) + broad * 0.39;
  const formal = !harvest && !cook;
  const shape: [number, number, number, number, number][] = [
    [189, w + (feminine ? 3 : 10), feminine ? 23 : 30, 0, -2],
    [198, w + (feminine ? 4 : 8), feminine ? 23 : 29, 0, -1],
    [211, w + 2, 26, 0, 0],
    [220, w, 24, 0, 0],
    [232, w + 2, 25, 0, 0],
    [245, w + 5, 26, 0, 1],
    [258, w + 7, chest - 1, 0, 2],
    [269, w + 9, chest, 0, 2],
    [282, 44 + broad, 28, 0, 0.4],
    [293, 47 + broad * 0.6, 24, 0, -1],
    [301, 45, 21, 0, -2],
    [307, 36, 18, 0, -3],
    [315, 17, 14, 0, -3],
  ];
  const rows = rich ? shape : shape.filter((_, i) => i % 2 === 0);
  c.loft(
    trunk,
    skin,
    [
      [302, 17, 15, 0, -3],
      [314, 13, 13, 0, -3],
      [326, 11.5, 11.5, 0, -3],
      [343, 13, 13, 0, -1],
    ],
    {
      sections: rich ? 16 : 7,
      warp: (x, y, z, a) => [x, y, z, 0.78 - 0.13 * Math.cos(a * 3)],
    },
  );
  const blouse = feminine || cook;
  const opening = blouse && !formal;
  const under = opening ? linen : formal && feminine ? coat : linen;
  const neckline = opening ? 249 : formal && feminine ? 290 : 266;
  const spread = (y: number) => Math.max(0, Math.min(0.64, ((y - neckline) / (310 - neckline)) * 0.65));
  if (rich) {
    c.loft(
      trunk,
      under,
      shape.filter(([y]) => y > neckline - 16),
      {
        sections: 24,
        folds: blouse ? 10 : 0,
        pleat: 0.028,
        warp: (x, y, z, a) => [x * 0.79, y, z * 0.88, 0.94 + Math.sin(a * 8 + y * 0.14) * 0.04],
      },
    );
  }
  const depth = (y: number, a: number) =>
    Math.min(1, Math.max(0, (y - 212) / 45)) * (0.5 + 0.5 * Math.cos(a));
  c.loft(torso, coat, rows, {
    sections: rich ? 30 : 9,
    arc: rich ? Math.PI - 0.001 : Math.PI,
    angle: Math.PI,
    warp(x, y, z, a) {
      const edge = a < Math.PI ? a : 2 * Math.PI - a;
      const half = a < Math.PI ? 1 : -1;
      const gap = rich ? spread(y) * 0.85 : 0;
      const t = a + half * gap * (1 - edge / Math.PI);
      const [, width, d] = shape.find((row) => row[0] === y)!;
      const dc = (Math.cos(t) - Math.cos(a)) * d;
      const dx = (Math.sin(t) - Math.sin(a)) * width;
      const pinch = Math.exp(-square((y - 225) / 15)) * 0.85;
      const ripples = rich ? pinch * Math.cos(5 * a + y * 0.24) + 0.58 * Math.sin(6 * a - y * 0.09) : 0;
      // Pressed waist darts. A softer ridge under the rib cage.
      const front = Math.cos(t);
      return [
        x + dx + Math.sin(t) * ripples,
        y - Number(y === 189 && !feminine) * (4 * front + 3 * Math.cos(2 * t)),
        z + dc + front * ripples,
        0.97 - 0.19 * depth(y, t) * Math.pow(Math.sin(t), 2) + ripples * 0.08,
      ];
    },
  });
  const sash = cook ? linen : feminine ? coat : leather;
  c.loft(
    torso,
    sash,
    [
      [202, w + 7, 34, 0, 0],
      [210, w + 6, 32, 0, 0],
      [218, w + 4, 28, 0, 0],
    ],
    {
      sections: rich ? 22 : 8,
      warp: (x, y, z, a) => [x, y + 0.8 * Math.sin(a) + 0.7 * Math.cos(a * 2), z, 0.84],
    },
  );
  c.loft(
    trunk,
    opening ? linen : trim,
    [
      [306, 21, 19, 0, -3],
      [313, 17, 16, 0, -3],
      [321, 15, 14, 0, -3],
    ],
    {
      sections: rich ? 23 : 8,
      warp: (x, y, z, a) => [x, y - 3 * Math.cos(a) + 0.7 * Math.sin(4 * a), z, 0.88],
    },
  );
  if (!rich) return;
  const front = (y: number) => shape.find((row) => row[0] === y)!;
  // Lay the facings just above the pressed ridgeline of the waistcoat.
  for (const side of [-1, 1]) {
    const facing = opening ? coat : formal && feminine ? trim : coat;
    const edge = shape.filter(([y]) => y >= neckline - 9 && y <= 315);
    c.loft(trunk, facing, edge, {
      sections: 4,
      arc: 0.5,
      warp(x, y, z, a) {
        const [, radius, d, , forward] = front(y);
        const width = opening ? 0.24 : y === 293 ? 0.47 : 0.39;
        const t = side * spread(y) * 0.87 + width * a + side * 0.035;
        return [
          (radius + 3) * Math.sin(t),
          y + 0.6 * Math.sin(t * 3),
          forward + (d + 2.9) * Math.cos(t),
          0.76 + 0.21 * Math.cos(a * 5),
        ];
      },
    });
    const collar = opening ? linen : trim;
    c.loft(
      trunk,
      collar,
      [
        [294, 1, 1, side * 14, 22],
        [301, 6, 2, side * 12, 20],
        [309, 7, 3, side * 10, 16],
        [317, 5, 2, side * 9, 10],
      ],
      { sections: 10, warp: (x, y, z) => [x, y, z - Math.max(0, Math.abs(x) - 9) * 0.36, 0.89] },
    );
  }
  if (opening) {
    // A ribbon and oval pin close the turned-down shirt collar.
    c.loft(
      trunk,
      trim,
      [
        [293, 2, 1, 3, 22],
        [300, 3.5, 2, 1, 19],
        [305, 4.8, 2, 0, 18],
        [311, 3, 1, 0, 15],
      ],
      { sections: 7 },
    );
    c.bead(trunk, brass, 0, 304, 21, 3.8, 4.3, 1.5);
    c.bead(trunk, trim, 0, 304, 22.2, 2.9, 3.2, 0.85);
  }
  if (cook) {
    // An apron bib broadens below the chest, with tapes that actually
    // run up, over the shoulders and cross low on the back.
    const bib = shape.filter(([y]) => y >= 211 && y <= 269);
    c.loft(torso, linen, bib, {
      sections: 18,
      arc: 0.7,
      warp(x, y, z, a) {
        const ripple = Math.sin(a * 14 + y * 0.044);
        const t = a * (1.07 - (y - 211) * 0.005);
        const [, w, d, , offset] = front(y);
        return [
          (w + 4) * Math.sin(t),
          y - 2 * Math.cos(a * 5),
          (d + (y === 211 ? 2 : 5)) * Math.cos(t) + offset + ripple,
          0.91 + 0.1 * ripple,
        ];
      },
    });
    for (const s of [-1, 1]) {
      c.line(
        trunk,
        linen,
        2.35,
        [s * 18, 266, chest + 4],
        [s * 22, 289, 25],
        [s * 24, 308, 10],
        [s * 23, 310, -9],
        [s * 21, 299, -22],
        [s * 14, 272, -30],
        [-s * 20, 216, -25],
      );
      c.bead(trunk, brass, s * 18, 265, chest + 5, 1.7);
    }
  } else if (harvest && feminine) {
    for (const y of [219, 229, 239]) {
      const z = 27 + (y - 219) * 0.13;
      for (const s of [-1, 1]) {
        c.line(trunk, trim, 0.85, [s * 7, y, z], [0, y + 5, z + 1], [-s * 7, y + 10, z + 1]);
        c.bead(trunk, brass, s * 7, y, z + 0.5, 1.35);
      }
    }
  } else {
    for (const [y, , , , offset] of shape.filter(([y]) => y >= 220 && y < neckline)) {
      c.bead(trunk, brass, 1, y, front(y)[2] + offset + 1.5, 1.65, 1.65, 1.2);
    }
  }
  if (!opening) {
    c.loft(
      trunk,
      trim,
      [
        [274, 2, 1, 5, chest + 4],
        [282, 6, 2, 2, 31],
        [299, 4, 2, -1, 25],
        [307, 6, 4, -1, 21],
      ],
      { folds: 5 },
    );
    c.bead(trunk, brass, -1, 305, 24, 3.4, 4, 1.3);
    c.bead(trunk, coat, -1, 305, 25, 2.6, 2.9, 0.9);
    if (feminine) {
      // Bias-cut shoulder mantlet, shorter in front than at the back.
      c.loft(
        trunk,
        coat,
        [
          [273, 65, 40, 0, -1],
          [291, 62, 36, 0, -2],
          [302, 53, 27, 0, -3],
          [311, 34, 22, 0, -3],
          [316, 18, 16, 0, -3],
        ],
        {
          arc: 2.64,
          angle: Math.PI,
          sections: 34,
          folds: 12,
          pleat: 0.025,
          warp: (x, y, z, a) => [x, y + (316 - y) * Math.cos(a) * 0.44, z, 0.87 + 0.11 * Math.cos(6 * a)],
        },
      );
    }
  }
  // Keepsake watch, recessed at the belt, with a fine brass chain.
  if (!cook) {
    c.line(trunk, brass, 0.6, [0, 227, 27], [8, 220, 29], [16, 219, 27], [24, 226, 22]);
    c.bead(waist, leather, 15, 209, 29, 7, 7, 3);
    c.bead(waist, brass, 15, 209, 32, 6, 6, 1.4);
    c.bead(waist, 0xd9cbb2, 15, 209, 33, 5, 5, 1);
    c.line(waist, 0x201b1a, 0.47, [13, 212, 34.4], [15, 209, 34.6], [18, 208, 34.5]);
  }
}
