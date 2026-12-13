import type { Tailor } from '../cut.ts';
import type { Rig } from '../rig.ts';

// The centre of the palm is also the grip target in work.ts. Shape the
// fingers around it rather than extending the reach of the carry animation.
function hand(
  c: Tailor,
  joint: number,
  side: number,
  x: number,
  skin: number,
  rolled: boolean,
  elbowX: number,
) {
  if (!c.detailed) {
    c.loft(
      joint,
      skin,
      [
        [141, 3, 6, x - 3 * side, 7],
        [158, 6, 10, x, 4],
        [176, 6, 8, x, 2],
        [rolled ? 227 : 179, rolled ? 12 : 6, rolled ? 12 : 8, rolled ? elbowX : x, rolled ? -5 : 2],
      ],
      { sections: 5 },
    );
    return;
  }
  c.loft(
    joint,
    skin,
    [
      [151, 3.8, 7, x, 4],
      [154, 5.1, 9.8, x + side, 4],
      [159, 6, 10, x, 4],
      [165, 5.7, 8, x, 3],
      [170, 5.4, 7.5, x, 2],
      [179, 6.7, 8, x, 1],
      ...(rolled
        ? ([
            [192, 8, 9, x * 0.71 + elbowX * 0.29, -1],
            [207, 10.5, 11, x * 0.26 + elbowX * 0.74, -3],
            [225, 11.5, 12, elbowX, -5],
          ] as const)
        : []),
    ],
    { sections: 10 },
  );
  // Split below the knuckles. The little finger is shorter and curls
  // inwards first. The thumb sits obliquely across the palm.
  for (let i = 0; i < 4; i++) {
    const z = -3 + i * 4.45;
    const y = [141, 137, 136, 138][i];
    const curl = side * (8 - i * 1.45);
    c.loft(
      joint,
      skin,
      [
        [y, 1.2, 1.1, x - curl, z + 0.8],
        [y + 1.4, 1.95, 1.92, x - 0.84 * curl, z + 0.6],
        [y + 6, 2.25, 2.08, x - 0.33 * curl, z + 0.35],
        [151, 2.5, 2.1, x + side, z],
        [155 + i * 0.6, 2.6, 2.3, x + 1.3 * side, z],
      ],
      { sections: 6 },
    );
  }
  c.loft(
    joint,
    skin,
    [
      [149, 1.1, 1.4, x - side * 7, 16],
      [151, 2.4, 2.55, x - side * 6.6, 16],
      [156, 2.85, 2.7, x - side * 5, 14.5],
      [161, 3.6, 3.7, x - side * 3, 11.7],
      [167, 3, 3.5, x - side * 2, 6],
    ],
    { sections: 7 },
  );
}

export function sleeves(
  c: Tailor,
  arm: Rig['limbs'][number],
  feminine: boolean,
  skin: number,
  cloth: number,
  rolled: boolean,
  blouse: boolean,
) {
  const { side, shoulder, elbow } = arm;
  const x = (n: number) => side * n;
  const palm = x(feminine ? 61 : 52),
    elbowX = x(feminine ? 54 : 51);
  const sewn = [elbow.id, shoulder.id, 211, 248] as const;
  const rich = c.detailed;
  hand(c, elbow.id, side, palm, skin, rolled, elbowX);
  const cuff = rolled ? 216 : 174;
  const centre = rolled ? elbowX : palm;
  const radius = rolled ? 13 : 9;
  const puff = blouse ? (feminine ? 2 : 1) : 0;
  type Rows = [number, number, number, number, number][];
  const lower: Rows = rolled
    ? []
    : [
        [181, 9, 11, palm, 2],
        [187, 12, 13, palm, 1],
        [194, 12.6, 13, palm * 0.58 + elbowX * 0.42, -1],
        [207, 13, 14, palm * 0.24 + elbowX * 0.76, -3],
        [219, 13, 14, elbowX, -4],
      ];
  const upper: Rows = [
    [224, 13.5, 14.5, elbowX, -4],
    [230, 14, 15, elbowX, -5],
    [235, 13, 14, elbowX, -5],
    [241, 14, 15, elbowX, -4],
    [254, 13.4, 15, x(50), -3],
    [269, 14 + puff, 15 + puff, x(48), -1],
    [282, 15 + puff, 16 + puff, x(45), 0],
    [294, 15 + puff * 0.72, 16 + puff, x(42), -1],
    [302, 13, 13, x(39), -2],
    [307, 9, 8, x(35), -3],
    [309, 4, 4, x(32), -4],
  ];
  const rows = [...lower, ...upper];
  c.loft(sewn, cloth, rich ? rows : rows.filter((_, i) => i % 2 === 0 || i === rows.length - 1), {
    sections: rich ? 18 : 7,
    warp(x, y, z, a) {
      // Compressed fabric gives diagonal ridges above the cuff and at
      // the bent elbow. Pleating runs along the upper sleeve into the armhole.
      const gathers = blouse ? 1 : 0.5;
      const wrinkle =
        Math.cos(y * 0.54 + 2.2 * Math.sin(a * 2) + side) * Math.exp(-Math.pow((y - 231) / 18, 2));
      const pull = Math.cos(a * 7 + Math.sin(y * 0.085) + side) * gathers;
      const crease = (wrinkle * 1.35 + pull * 0.99) * Number(rich);
      const contrast = 0.92 + crease * 0.09;
      return [
        x + Math.sin(a) * crease,
        y + Math.sin(a * 2 + side + y * 0.12) * 1.95,
        z + Math.cos(a) * crease,
        contrast,
      ];
    },
  });
  const front = rolled ? -4 : 2;
  if (rich) {
    c.loft(
      sewn,
      cloth,
      [
        [cuff, radius - 0.65, radius + 0.4, centre, front],
        [cuff + 2, radius + 1, radius + 2, centre, front],
        [cuff + 6, radius + 0.7, radius + 1.7, centre, front],
        [cuff + 8, radius + 1.5, radius + 2.8, centre, front],
        [cuff + 11, radius + 1, radius + 2, centre, front - 0.6],
      ],
      {
        sections: 15,
        warp: (x, y, z, a) => [
          x,
          y + Math.sin(a * 2 + side) * 1.6,
          z,
          0.86 + 0.12 * Math.cos((y - cuff) * 0.7),
        ],
      },
    );
    if (!rolled) c.bead(elbow.id, 0x998261, centre + x(radius + 1), cuff + 5, front + 1, 1.1);
  }
}
