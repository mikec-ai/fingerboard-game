import type { Tailor } from '../cut.ts';
import type { Rig } from '../rig.ts';
import type { Uniform } from '../wardrobe.ts';
import {
  gold,
  brass,
  bronze,
  steel,
  blued,
  silver,
  boot,
  leather,
  linen,
  navy,
} from '../../heart/keeper/palette.ts';

type Limb = Rig['limbs'][number];

// A dark knuckle with two turned lips and a polished pin. Its centre
// belongs to the rotating joint, never to the seam between two bones.
function bearing(c: Tailor, joint: number, side: number, x: number, y: number, z: number, r: number) {
  if (!c.detailed) {
    c.loft(
      joint,
      brass,
      [
        [y - r, r * 0.65, r * 0.6, x, z],
        [y, r, r, x, z],
        [y + r, r * 0.65, r * 0.6, x, z],
      ],
      { sections: 5, caps: false },
    );
    return;
  }
  c.bead(joint, blued, x, y, z, r, r, r);
  c.bezel(joint, [x, y, z], side, 12, [
    [r * 0.85, r * 0.32, bronze],
    [r * 0.8, r * 0.93, bronze],
    [r * 0.68, r * 1.09, gold],
    [r * 0.47, r * 1.09, gold],
    [r * 0.43, r * 1.05, blued],
    [r * 0.24, r * 1.15, silver],
  ]);
}

function boots(c: Tailor, { ankle, knee, hip, side: s }: Limb) {
  const fine = c.detailed,
    x = 22 * s;
  const narrow = { sections: fine ? 10 : 5, caps: fine };
  c.loft(
    ankle.id,
    boot,
    [
      [0, 12, 28, x, 10],
      [8, 13, 30, x, 10],
      [16, 12, 22, x, 5],
      [29, 10, 12, x, 0],
    ],
    { ...narrow, caps: true },
  );
  if (fine) {
    c.loft(
      ankle.id,
      bronze,
      [
        [4, 12.8, 30, x, 10],
        [6, 13.1, 31, x, 10],
      ],
      narrow,
    );
    c.bead(ankle.id, brass, x, 11, 29, 11, 5, 10);
  }
  // Paired piston rails rise from a tapered leather gaiter.
  const k = knee.id;
  c.loft(
    k,
    leather,
    [
      [18, 10.5, 13, x],
      [29, 12, 14, x],
      [67, 14, 14, 21 * s, 2],
      [76, 12, 13, 21 * s, 2],
    ],
    narrow,
  );
  c.loft(
    k,
    steel,
    [
      [71, 9, 9, 21 * s, 2],
      [102, 8, 9, 20 * s, 3],
    ],
    narrow,
  );
  if (fine) {
    for (const h of [29, 67, 73]) {
      const r = h === 29 ? 12.8 : 14.6;
      c.loft(
        k,
        h === 67 ? boot : brass,
        [
          [h, r, 15, 21 * s, 1],
          [h + 3.5, r, 15, 21 * s, 1],
        ],
        narrow,
      );
    }
    for (const n of [-1, 1])
      c.loft(
        k,
        gold,
        [
          [74, 1.7, 1.7, s * 21 + 6 * n, 10],
          [97, 1.6, 1.6, s * 20 + 6 * n, 10],
        ],
        { sections: 5 },
      );
  }
  bearing(c, k, s, 20 * s, 101, 3, 14);
  if (fine) c.bead(k, brass, 20 * s, 102, 12, 11, 12, 7);
  c.loft(
    hip.id,
    navy,
    [
      [108, 12, 13, 20 * s, 3],
      [122, 15, 16, 19 * s, 1],
      [176, 19, 24, 17 * s, -1],
      [188, 17, 22, 17 * s, -2],
    ],
    narrow,
  );
}

function hand(c: Tailor, joint: number, side: number, x: number) {
  // Grip centre follows the two-bone reach in work.ts. Curl the articulated
  // fingers around it so the tool can tip with the wrist.
  if (!c.detailed) {
    c.loft(
      joint,
      brass,
      [
        [140, 4, 7, x - side * 5, 5],
        [158, 8, 10, x, 4],
        [178, 6, 8, x, 2],
      ],
      { sections: 5 },
    );
    return;
  }
  c.loft(
    joint,
    steel,
    [
      [151, 6, 10, x, 4],
      [158, 7, 11, x, 4],
      [166, 6, 9, x, 3],
      [179, 6, 7, x, 1],
    ],
    { sections: 8 },
  );
  c.bezel(joint, [x, 159, 4], side, 10, [
    [9, 2, brass],
    [8, 7, brass],
    [6, 8, gold],
    [4, 8, blued],
  ]);
  for (let i = 0; i < 4; i++) {
    const z = i * 4.6 - 3,
      y = [141, 137, 136, 139][i],
      curl = side * (9 - i * 1.6);
    const bend = x - curl * 0.35;
    c.loft(
      joint,
      gold,
      [
        [y, 1.55, 1.6, x - curl, z + 1],
        [y + 7, 2, 2, bend, z],
      ],
      { sections: 5 },
    );
    c.loft(
      joint,
      blued,
      [
        [y + 6, 2.2, 2.2, bend, z],
        [y + 8, 2.2, 2.2, bend, z],
      ],
      { sections: 5 },
    );
    c.loft(
      joint,
      brass,
      [
        [y + 8, 2, 2, bend, z],
        [155, 2.6, 2.2, x + side, z],
      ],
      { sections: 5 },
    );
  }
  c.loft(
    joint,
    gold,
    [
      [148, 1.7, 2, x - 8 * side, 16],
      [156, 3, 3, x - 5 * side, 14],
      [166, 4, 5, x, 8],
    ],
    { sections: 6 },
  );
}

function sleeve(c: Tailor, { side: s, shoulder, elbow }: Limb, { coat, long, lacquer }: Uniform) {
  const fine = c.detailed,
    top = shoulder.id,
    base = elbow.id;
  const palm = s * (long ? 61 : 52);
  const cut = { sections: fine ? 12 : 6, caps: fine };
  // A standing shoulder cap, daylit linen turnback and exposed steel elbow.
  c.loft(
    top,
    coat,
    [
      [254, 15, 16, 50 * s, -3],
      [291, 18, 19, 45 * s],
      [303, 15, 14, 42 * s, -1],
      [309, 8, 8, 38 * s, -2],
    ],
    { ...cut, folds: 5 },
  );
  c.loft(
    top,
    linen,
    [
      [244, 12, 13, 51 * s, -4],
      [257, 14.4, 15.3, 50 * s, -3],
    ],
    cut,
  );
  if (fine) {
    c.loft(
      top,
      leather,
      [
        [254, 15.5, 17, 50 * s, -3],
        [266, 16.8, 17.6, 49 * s, -2],
      ],
      cut,
    );
    c.loft(
      top,
      gold,
      [
        [262, 17, 18, 49 * s, -2],
        [264, 17, 18, 49 * s, -2],
      ],
      cut,
    );
    c.bezel(top, [45 * s, 292, 0], s, 15, [
      [12, 6, bronze],
      [15, 16, bronze],
      [14, 18, gold],
      [12, 18, gold],
      [10, 19, lacquer],
      [5, 20, lacquer],
      [3, 20, gold],
    ]);
  }
  c.loft(
    top,
    steel,
    [
      [230, 9, 9, 52 * s, -5],
      [249, 10, 10, 51 * s, -3],
    ],
    cut,
  );
  if (!fine)
    c.bezel(top, [45 * s, 292, 0], s, 6, [
      [11, 6, brass],
      [13, 17, gold],
      [9, 19, lacquer],
    ]);
  bearing(c, base, s, 52 * s, 232, -5, 14);
  c.loft(
    base,
    blued,
    [
      [169, 7, 8, palm, 2],
      [227, 9, 9, 52 * s, -5],
    ],
    cut,
  );
  c.loft(
    base,
    brass,
    [
      [174, 10, 11, palm, 1],
      [208, 13, 13, 53 * s, -3],
    ],
    cut,
  );
  if (fine) {
    c.loft(
      base,
      lacquer,
      [
        [181, 11.6, 12, palm, 1],
        [198, 13, 13.5, 54 * s, -2],
      ],
      cut,
    );
    for (const h of [175, 201]) {
      const r = h === 175 ? 11.6 : 14,
        x = h === 175 ? palm : 53 * s;
      c.loft(
        base,
        gold,
        [
          [h, r, r, x, h === 175 ? 1 : -3],
          [h + 3.5, r, r, x, h === 175 ? 1 : -3],
        ],
        cut,
      );
    }
    for (const n of [-1, 1])
      c.loft(
        base,
        silver,
        [
          [207, 2, 2, s * 53 + 6 * n, 5],
          [226, 2, 2, s * 52 + 6 * n, 3],
        ],
        { sections: 5 },
      );
  }
  hand(c, base, s, palm);
}

export function limbs(c: Tailor, rig: Rig, uniform: Uniform) {
  for (const limb of rig.limbs) {
    boots(c, limb);
    sleeve(c, limb, uniform);
  }
}
