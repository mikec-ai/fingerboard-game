import * as pigment from '../heart/keeper/palette.ts';
import type { Tool } from '../world/duties.ts';
import { Lathe, type Finish } from './face/lathe.ts';
import { surface } from './surface.ts';

export interface Portrait {
  id: number;
  job: string;
  hat: number;
  trim: number;
  tool?: Tool;
}

const gold: Finish = [surface.brass, pigment.gold],
  brass: Finish = [surface.brass, pigment.brass],
  bronze: Finish = [surface.brass, pigment.bronze],
  blue: Finish = [surface.brass, pigment.blued],
  ivory: Finish = [surface.enamel, 0xd6c399],
  petrol: Finish = [surface.enamel, pigment.navy],
  black: Finish = [surface.enamel, 0x09151b],
  lens: Finish = [surface.glass, 0x075354],
  light: Finish = [surface.reticle, 0x8bffda];
const origin = [0, 0, 0] as const;

// Echo the jewel setter's unequal loupes. Every scale has a metal
// barrel, dark glass and a bright centre, even in the one-draw crowd.
function loupe(lathe: Lathe, side: -1 | 1, large: boolean, reach: number, r: number, detailed: boolean) {
  const x = side * 210,
    y = 468,
    z = large ? reach : 463;
  const eye = [x, y, 0] as const;

  if (!detailed) {
    lathe.turn(petrol, 'front', eye, 8, [
      [144, 0],
      [251, r],
      [z - 37, r],
    ]);
    lathe.turn(gold, 'front', eye, 8, [
      [z - 37, r],
      [z, r],
      [z + 16, r * 0.74],
    ]);
    lathe.turn(lens, 'front', eye, 8, [
      [z + 16, r * 0.74],
      [z + 42, r * 0.39],
    ]);
    if (large) {
      lathe.turn(light, 'front', eye, 8, [
        [z + 42, r * 0.39],
        [z + 47, r * 0.25],
      ]);
      lathe.turn(lens, 'front', eye, 8, [
        [z + 47, r * 0.25],
        [z + 51, 0],
      ]);
    } else
      lathe.turn(light, 'front', eye, 8, [
        [z + 42, r * 0.39],
        [z + 48, 0],
      ]);
    return;
  }
  lathe.turn(blue, 'front', eye, 18, [
    [127, 0],
    [196, r * 0.72],
    [252, r * 0.91],
    [333, r + 2],
    [367, r + 4],
    [380, r - 8],
  ]);
  lathe.turn(brass, 'front', eye, 20, [
    [353, r - 7],
    [374, r + 7],
    [405, r + 7],
    [417, r - 4],
  ]);
  lathe.turn(
    petrol,
    'front',
    eye,
    32,
    [
      [404, r - 4],
      [412, r + 2],
      [z - 32, r + 2],
      [z - 26, r - 6],
    ],
    large ? 0.06 : 0,
  );
  if (large) {
    lathe.inlay(gold, 'front', eye, 16, [
      [423, r + 4, r + 4, 0, 0.017],
      [z - 101, r + 4, r + 4, 0, 0.017],
    ]);
    lathe.inlay(gold, 'front', eye, 24, [
      [z - 63, r + 4, r + 4, 0, 0.025],
      [z - 35, r + 4, r + 4, 0, 0.025],
    ]);
  }
  if (large)
    lathe.turn(brass, 'front', eye, 20, [
      [z - 90, r - 3],
      [z - 85, r + 8],
      [z - 69, r + 8],
      [z - 64, r - 3],
    ]);
  lathe.turn(gold, 'front', eye, 24, [
    [z - 39, r - 7],
    [z - 31, r + 5],
    [z - 6, r + 5],
    [z + 8, r - 10],
    [z + 8, r * 0.81],
  ]);
  lathe.turn(blue, 'front', eye, 24, [
    [z + 6, r * 0.87],
    [z + 16, r * 0.82],
    [z + 16, r * 0.7],
  ]);
  lathe.turn(lens, 'front', eye, 24, [
    [z + 13, r * 0.75],
    [z + 29, r * 0.61],
    [z + 43, r * 0.36],
    [z + 49, 0],
  ]);
  // A luminous hairline sits just above the curved surface. The offset
  // glint and central pin recall the reticle inside the workshop.
  if (large) {
    lathe.turn(light, 'front', eye, 20, [
      [z + 42, r * 0.45],
      [z + 47, r * 0.39],
    ]);
    lathe.inlay(gold, 'front', eye, 12, [
      [z + 21, r * 0.8, r * 0.8, 0, 0.023],
      [z + 29, r * 0.68, r * 0.68, 0, 0.021],
    ]);
  } else {
    lathe.turn(brass, 'front', eye, 12, [
      [z + 34, r * 0.56],
      [z + 44, r * 0.42],
    ]);
    lathe.turn(light, 'front', eye, 12, [
      [z + 44, r * 0.42],
      [z + 51, r * 0.31],
    ]);
    lathe.turn(lens, 'front', eye, 12, [
      [z + 51, r * 0.31],
      [z + 52, r * 0.11],
    ]);
  }
  lathe.turn(light, 'front', eye, 10, [
    [z + (large ? 48 : 52), r * 0.11],
    [z + 54, 0],
  ]);
  if (large)
    lathe.turn(light, 'front', [x - r * 0.32, y + r * 0.38, z], 8, [
      [30, 21, 14],
      [44, 16, 11],
      [47, 0],
    ]);
}

function pivot(lathe: Lathe, side: -1 | 1, detailed: boolean, accent: Finish) {
  const temple = [0, 442, -39] as const;
  if (!detailed) {
    lathe.turn(brass, side, temple, 6, [
      [327, 174],
      [453, 172],
      [484, 98],
    ]);
    lathe.turn(blue, side, temple, 6, [
      [484, 98],
      [510, 0],
    ]);
    return;
  }
  lathe.turn(blue, side, temple, 16, [
    [323, 187],
    [400, 191],
    [424, 173],
  ]);
  lathe.turn(gold, side, temple, 20, [
    [396, 186],
    [409, 195],
    [444, 193],
    [457, 177],
    [457, 140],
  ]);
  lathe.turn(accent, side, temple, 20, [
    [446, 149],
    [457, 150],
    [461, 0],
  ]);
  lathe.turn(
    brass,
    side,
    temple,
    20,
    [
      [455, 113],
      [482, 114],
      [495, 78],
      [495, 34],
    ],
    0.17,
  );
  lathe.turn(blue, side, temple, 12, [
    [486, 54],
    [505, 47],
    [516, 0],
  ]);
}

// Shape identifies a trade from behind. A winder wears a fluted barrel,
// a bell keeper a flared bell, and a dial maker a pale porcelain dome.
function crown(lathe: Lathe, profile: Portrait, detailed: boolean) {
  const { tool, id, job } = profile;
  const bell = tool === 'bell' || tool === 'hammers' || tool === 'fork' || /bell/i.test(job);
  const barrel = tool === 'wheel' || tool === 'coil';
  const porcelain = tool === 'blank' || tool === 'drawing' || /baker/i.test(job);
  const paint: Finish = porcelain ? ivory : [surface.wool, profile.hat];
  const peak = (bell ? 1145 : barrel ? 974 : 1045) + (id % 4) * 19;
  const width = bell ? 490 : barrel ? 425 : 397;
  const base = [0, 0, -42] as const;
  const n = detailed ? 24 : 8;
  lathe.turn(
    gold,
    'up',
    base,
    n,
    detailed
      ? [
          [603, 333, 380],
          [657, width + 8, width + 48],
          [683, width + 8, width + 48],
          [697, width, width + 40],
        ]
      : [
          [608, 358, 407],
          [686, width, width + 40],
        ],
  );
  lathe.turn(
    paint,
    'up',
    base,
    detailed && barrel ? 32 : n,
    [
      [686, width, width + 40],
      [752, bell ? 381 : width, bell ? 423 : width + 39],
      [peak - 84, bell ? 282 : barrel ? 410 : 310, bell ? 315 : barrel ? 446 : 353],
      [peak - 17, barrel ? 371 : 189, barrel ? 413 : 216],
      [peak, 69],
    ],
    detailed && barrel ? 0.065 : 0,
  );
  if (detailed) {
    lathe.turn(gold, 'up', base, n, [
      [744, bell ? 388 : width, bell ? 430 : width + 38],
      [750, bell ? 393 : width + 6, bell ? 435 : width + 46],
      [761, bell ? 388 : width + 4, bell ? 430 : width + 42],
      [765, bell ? 375 : width - 3, bell ? 418 : width + 37],
    ]);
    if (!bell) {
      lathe.turn([surface.leather, pigment.leather], 'up', base, 24, [
        [683, width + 2, width + 42],
        [750, width + 1, width + 41],
      ]);
      lathe.inlay(brass, 'up', base, 32, [
        [706, width + 5, width + 45, 0, 0.035],
        [722, width + 5, width + 45, 0.025, 0.035],
      ]);
    }
    // Each onion dome is chased with fine rays from its winding crown.
    const a = bell ? 381 : width,
      b = bell ? 282 : barrel ? 410 : 310,
      c = barrel ? 371 : 189;
    lathe.inlay(brass, 'up', base, 8, [
      [750, a + 7, a + 46, 0, 0.018],
      [peak - 84, b + 4, b + (bell ? 37 : barrel ? 40 : 47), 0, 0.019],
      [peak - 17, c + 4, c + (barrel ? 46 : 31), 0, 0.027],
      [peak + 1, 94, 94, 0, 0.04],
    ]);
    const crest = [0, 765, bell ? 383 : width - 3] as const;
    lathe.turn(gold, 'front', crest, 12, [
      [-60, 73],
      [23, 75],
      [32, 65],
      [32, 40],
    ]);
    lathe.turn([surface.enamel, profile.trim], 'front', crest, 8, [
      [21, 52],
      [43, 37],
      [51, 0],
    ]);
  }
  const knob = [0, peak, -42] as const;
  lathe.turn(
    brass,
    'up',
    knob,
    detailed ? 16 : 6,
    detailed
      ? [
          [-23, 103],
          [18, 116],
          [61, 92],
          [68, 0],
        ]
      : [
          [-17, 116],
          [60, 90],
          [68, 0],
        ],
    detailed ? 0.1 : 0,
  );
  if (detailed)
    lathe.turn(blue, 'up', knob, 12, [
      [60, 67],
      [74, 61],
      [81, 0],
    ]);
}

export function head(profile: Portrait, detailed = true) {
  const lathe = new Lathe();
  const { id, tool } = profile;
  const enamel =
    tool === 'blank' || tool === 'drawing' ? petrol : [bronze, ivory, petrol, blue, ivory][id % 5];
  const accent: Finish = [surface.enamel, profile.hat];
  // A narrower chin clears the high collar. The dark brow disappears
  // under the crown while the loupes seat against the cheek plates.
  lathe.turn(enamel, 'up', origin, detailed ? 18 : 8, [
    [-35, 102, 108, 91, 0.56],
    [26, 194, 211, 94, 0.82],
    [144, 288, 314, 51],
    [269, 355, 378, 1],
    [454, 383, 425, -35],
    [655, 373, 422, -42, 0.84],
  ]);
  if (detailed) {
    // Side plates lock the asymmetric optics together at the brow.
    lathe.turn(blue, 'front', [0, 464, 0], 16, [
      [263, 322, 155],
      [381, 253, 121],
      [420, 161, 93],
      [439, 0],
    ]);
    lathe.turn(brass, 'front', [0, 507, 0], 10, [
      [399, 135, 36],
      [462, 116, 29],
      [471, 0],
    ]);
    lathe.turn(gold, 'front', [0, 507, 0], 8, [
      [462, 23],
      [478, 16],
      [481, 0],
    ]);
    lathe.turn(blue, 'up', origin, 18, [
      [364, 377, 384, -36],
      [390, 386, 419, -36],
      [470, 390, 432, -36],
      [485, 379, 412, -36],
    ]);
    // Adjustable ear hooks follow the chin and the rear bearing race.
    lathe.turn(bronze, 'up', origin, 18, [
      [-10, 119, 184, 72],
      [21, 195, 217, 95],
      [41, 206, 228, 93],
    ]);
    lathe.turn(brass, 'up', origin, 18, [
      [184, 311, 341, 39],
      [201, 327, 357, 33],
      [224, 338, 367, 22],
    ]);
    for (const s of [-1, 1]) {
      lathe.inlay(gold, 'up', origin, 1, [
        [24, 200, 311, s * 0.3, 0.117],
        [124, 280, 356, s * 0.67, 0.068],
        [206, 331, 389, s * 1.02, 0.056],
        [309, 370, 402, s * 1.36, 0.05],
        [413, 387, 422, s * 1.61, 0.048],
      ]);
    }
    // Recessed speaking grille and a pair of captured cheek screws.
    for (let i = 0; i < 4; i++) {
      const z = 346 + i * 14,
        w = 81 + i * 15;
      const center = [0, 97 + i * 36, z] as const;
      lathe.turn(black, 'front', center, 10, [
        [-49, w, 19],
        [13, w, 17],
        [14, 0],
      ]);
      lathe.turn(brass, 'front', [0, center[1] + 9, z + 13], 8, [
        [-3, w, 7],
        [7, 0],
      ]);
    }
    for (const s of [-1, 1]) {
      lathe.turn(bronze, 'front', [s * 225, 187, 236], 10, [
        [-71, 37],
        [21, 37],
        [26, 22],
      ]);
      lathe.turn(gold, 'front', [s * 225, 187, 236], 10, [
        [24, 25],
        [35, 0],
      ]);
    }
  } else {
    lathe.turn(blue, 'up', origin, 8, [
      [408, 394, 438, -36],
      [467, 396, 440, -36],
    ]);
    lathe.turn(black, 'front', [0, 150, 365], 6, [
      [0, 105, 58],
      [30, 0],
    ]);
  }
  const precision = tool === 'watch' || tool === 'oil';
  const reach = (precision ? 678 : 564) + (id % 3) * 23;
  const aperture = (precision ? 236 : 206) + (id % 3) * 5;
  for (const side of [-1, 1] as const) {
    pivot(lathe, side, detailed, accent);
    const large = side === (id % 2 ? 1 : -1);
    loupe(lathe, side, large, reach, large ? aperture : 388 - aperture, detailed);
  }
  crown(lathe, profile, detailed);
  return lathe.finish();
}
