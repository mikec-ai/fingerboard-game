import type { Theme } from '../realms/path.ts';
import type { CameraPose, Lookout, Placement, RoomPlan } from './blueprint.ts';
import { hourvaleSociety } from './society.ts';

const quarter = Math.PI / 2;
type Keepsake = 'mechanism' | 'bouquet' | 'papers' | 'sewing' | 'violin' | 'bell' | 'tea' | 'books' | 'bread';
type StillLife = readonly [kind: Keepsake, across: number, forward: number, yaw?: number];

// Keep objects in the frame of the worktop. Moving or turning a desk moves
// every book, cup and instrument with it. All measurements are in metres.
function desk(x: number, z: number, angle: number, ...objects: StillLife[]): Placement[] {
  const c = Math.cos(angle),
    s = Math.sin(angle);
  const contents: Placement[] = [['table', x, z, angle]];
  for (const [kind, u, v, angleOffset = 0] of objects) {
    contents.push([kind, x + c * u + s * v, z - s * u + c * v, angle + angleOffset, 0.82]);
  }
  return contents;
}

type Home = RoomPlan & { title: string; yaw: number; elevation: number };

// One cutaway per household. The open side faces +Z and the entry is in
// the left wall, 1.347 m from the front. Leave an aisle from that threshold.
const rooms: Home[] = [
  {
    // Felix's pocket waterwheel lies unfinished. Ida keeps the window seat empty.
    title: 'Alma’s first sheaf',
    width: 6.5,
    depth: 5.4,
    yaw: 0.42,
    elevation: 0.43,
    contents: [
      ['shelf', -2.02, -2.18],
      ['wheat', -2.67, -1.49],
      ['wheat', -2.04, -1.38],
      ['bench', 0, -1.99],
      ['fern', 1.19, -1.93],
      ['clock', 2.37, -2.23],
      ['rug', 0.15, 0.25, -0.12],
      ...desk(
        0.15,
        0.25,
        -0.12,
        ['mechanism', -0.39, 0.03, 0.19],
        ['bouquet', 0.57, -0.12],
        ['bread', 0.12, 0.17, -0.23],
      ),
      ['chair', -0.23, 1.14, 2.83],
      ['chair', 1.53, 0.51, -1.62],
      ['trunk', 2.54, 1.62, -quarter],
      ['fern', -2.55, -0.24],
    ],
  },
  {
    title: 'Lina’s secret map',
    width: 6.3,
    depth: 5.8,
    yaw: 0.61,
    elevation: 0.52,
    contents: [
      ['bed', -2.02, -1.51],
      ['trunk', -2.04, 0.02],
      ['shelf', 2.07, -2.41],
      ...desk(0.04, -1.95, 0, ['bouquet', -0.6, -0.04], ['papers', 0.21, 0.04, -0.17]),
      ['chair', 0.06, -0.97, -2.8],
      ['wheat', 1.53, -1.74],
      ['fern', 2.43, -1.47],
      ['rug', 0.14, 0.94, 0.13],
      ['bench', 1.91, 0.94, -quarter],
      ['books', 1.91, 1.28, -quarter, 0.47],
      ['fern', 2.48, 2.13],
    ],
  },
  {
    title: 'Flora’s blue gentian',
    width: 6.8,
    depth: 5.1,
    yaw: 0.32,
    elevation: 0.46,
    contents: [
      ['shelf', -2.18, -2.03],
      ['trunk', -0.49, -1.88],
      ['wheat', 0.41, -1.93],
      ['bed', 2.28, -1.24],
      ['fern', 1.11, -1.9],
      ['wheat', -2.78, -0.99],
      ['rug', -0.21, 0.54, 0.19],
      ...desk(
        -0.23,
        0.54,
        0.19,
        ['bouquet', -0.61, -0.11],
        ['books', 0, 0.12, -0.24],
        ['bouquet', 0.62, -0.11],
      ),
      ['bench', -0.07, 1.58, 0.19],
      ['chair', 1.17, 0.11, -1.25],
      ['fern', 2.58, 0.41],
      ['fern', 2.2, 1.58],
    ],
  },
  {
    title: 'Ada’s winter honey',
    width: 7,
    depth: 5.6,
    yaw: 0.53,
    elevation: 0.39,
    contents: [
      ['oven', -2.12, -1.9],
      ['bench', 0.02, -2.15],
      ['wheat', 1.11, -2.01],
      ['shelf', 2.36, -2.31],
      ['barrel', -2.81, -0.77],
      ['barrel', -2.13, -0.4],
      ['rug', 0.62, 0.33, -quarter],
      ...desk(
        0.62,
        0.33,
        -quarter,
        ['tea', -0.4, 0.03, 0.09],
        ['bread', 0.45, 0.18, -0.15],
        ['bread', 0.28, -0.13, 0.4],
        ['bread', 0.66, -0.1],
      ),
      ['bench', -0.29, 0.37, -quarter],
      ['chair', 1.6, 0.13, -1.8],
      ['chair', 0.85, 1.82, 3.38],
      ['trunk', 2.83, 1.48, -quarter],
      ['wheat', 2.71, -1.46],
    ],
  },
  {
    title: 'Elsa’s red stitch',
    width: 6.8,
    depth: 5.8,
    yaw: 0.64,
    elevation: 0.53,
    contents: [
      ['clock', -2.53, -2.48],
      ['trunk', -2.29, -1.69],
      ['shelf', 2.12, -2.44],
      ...desk(0.04, -1.95, 0, ['books', -0.56, 0.02, 0.16], ['papers', 0.26, 0.06, 0.04]),
      ['chair', 0.49, -1.05, 2.69],
      ['books', 2.31, -2.44, 0, 1.991],
      ['rug', -0.57, 0.73, -0.15],
      ...desk(-0.57, 0.73, -0.15, ['sewing', -0.44, 0.07, 0.11], ['books', 0.42, -0.06, -0.23]),
      ['chair', -0.96, 1.62, 2.9],
      ['chair', 0.84, 1.05, -1.73],
      ['bench', 2.46, 0.52, -quarter],
      ['sewing', 2.46, 0.21, -quarter, 0.47],
    ],
  },
  {
    title: 'Dora’s last table',
    width: 7.3,
    depth: 5.3,
    yaw: 0.38,
    elevation: 0.42,
    contents: [
      ['shelf', -2.42, -2.16],
      ['oven', 2.13, -1.79],
      ['barrel', 2.93, -0.8],
      ...desk(0, -1.69, 0, ['sewing', 0.49, 0.03], ['bouquet', -0.57, -0.08]),
      ['fern', -2.95, -1.05],
      ['rug', 0.26, 0.51, 0.06],
      ...desk(
        0.26,
        0.51,
        0.06,
        ['tea', -0.43, 0.05],
        ['bread', 0.31, 0.13, 0.2],
        ['bread', 0.57, -0.17, 0.5],
      ),
      ['bench', 0.4, 1.46, 0.06],
      ['chair', -1.15, 0.74, 1.76],
      ['chair', 1.74, 0.41, -1.34],
      ['barrel', 2.97, 1.84],
      ['barrel', 2.35, 1.98],
    ],
  },
  {
    title: 'Bruno’s boat plans',
    width: 6.6,
    depth: 5.4,
    yaw: 0.5,
    elevation: 0.49,
    contents: [
      ['shelf', -2.21, -2.21],
      ['bed', 2.19, -1.29],
      ['trunk', 2.19, 0.21],
      ['bench', 0.23, -1.99],
      ['bread', 0.74, -1.94, -0.34, 0.47],
      ['barrel', -2.75, -1.2],
      ['barrel', -2.37, -0.52],
      ['wheat', -1.82, -1.08],
      ['rug', -0.04, 0.48, -0.34],
      ...desk(
        -0.04,
        0.48,
        -0.34,
        ['papers', -0.35, 0.06, 0.09],
        ['bread', 0.26, 0.16, 0.35],
        ['bread', 0.66, -0.14, -0.21],
      ),
      ['chair', -0.64, 1.62, 2.72],
      ['chair', 1.4, 1.34, -1.81],
      ['trunk', 2.34, 2.04],
    ],
  },
  {
    title: 'Emil’s inheritance',
    width: 6.1,
    depth: 5.05,
    yaw: 0.52,
    elevation: 0.37,
    contents: [
      ['clock', -2.43, -2.08],
      ['clock', -1.67, -2.08],
      ['shelf', 1.95, -2.04],
      ['trunk', -0.04, -1.84],
      ['clock', -2.54, -0.86, quarter],
      ['rug', 0.06, 0.38, 0.16],
      ...desk(0.06, 0.38, 0.16, ['mechanism', -0.4, -0.03, -0.1], ['books', 0.45, 0.1, 0.09]),
      ['chair', 0.2, 1.36, 3.02],
      ['bench', 1.87, 0.17, -quarter],
      ['papers', 1.87, -0.08, -quarter, 0.47],
      ['trunk', 2.14, 1.83],
    ],
  },
  {
    title: 'Rosa’s fourth bell',
    width: 7,
    depth: 5.6,
    yaw: 0.44,
    elevation: 0.4,
    contents: [
      ['oven', -2.12, -1.91],
      ['shelf', 2.19, -2.31],
      ['shelf', -2.95, -0.5, quarter],
      ['clock', 1.17, -2.3],
      ['bench', -0.03, -2.04],
      ['rug', 0.2, 0.31, -0.11],
      ...desk(0.2, 0.31, -0.11, ['bell', -0.46, 0.08], ['tea', 0.41, 0.01, 0.05]),
      ['chair', -0.48, 1.21, 2.8],
      ['chair', 1.59, 0.59, -1.66],
      ['fern', 2.58, -1.16],
      ['trunk', 2.67, 1.78],
    ],
  },
  {
    title: 'Luc’s changing light',
    width: 6.7,
    depth: 5.55,
    yaw: 0.65,
    elevation: 0.53,
    contents: [
      ['bed', -2.11, -1.4],
      ['fern', -1.02, -1.92],
      ...desk(0.5, -1.83, 0, ['bouquet', -0.51, -0.06], ['papers', 0.32, 0.03, 0.15]),
      ['chair', 0.24, -0.92, 3.32],
      ['clock', 2.49, -2.33],
      ['trunk', -2.18, 0.12],
      ['rug', 0.54, 0.99, 0.1],
      ['bench', 1.86, 0.8, -quarter],
      ['books', 1.86, 0.41, -quarter, 0.47],
      ['fern', 2.67, 1.86],
      ['barrel', 2.64, -1.34],
    ],
  },
  {
    title: 'Vera’s railway waltz',
    width: 6.15,
    depth: 5.65,
    yaw: 0.32,
    elevation: 0.54,
    contents: [
      ['clock', -2.36, -2.38],
      ['shelf', 2.05, -2.3],
      ['bench', -0.28, -2.14],
      ['trunk', -2.27, -1.39],
      ['rug', -0.19, 0.36, -0.07],
      ...desk(-0.19, 0.36, -0.07, ['violin', -0.28, 0.09, 0.1], ['papers', 0.52, -0.06, -0.15]),
      ['chair', -0.72, 1.24, 2.92],
      ['chair', -0.09, -0.62, 0.33],
      ['trunk', 2.12, 1.73, 0.12],
      ['fern', 2.48, -0.61],
    ],
  },
  {
    title: 'Anna’s counting room',
    width: 6.65,
    depth: 5.36,
    yaw: 0.58,
    elevation: 0.47,
    contents: [
      ['shelf', -2.22, -2.2],
      ['clock', 2.42, -2.23],
      ['fern', 1.4, -1.92],
      ...desk(0.05, -1.73, 0, ['books', -0.48, 0.03], ['bell', 0.46, -0.07]),
      ['chair', -0.3, -0.87, 3.1],
      ['rug', 0.41, 0.58],
      ...desk(0.41, 0.58, 0, ['papers', -0.42, 0.01, 0.14], ['books', 0.52, 0.06, -0.18]),
      ['bench', 0.41, 1.49],
      ['chair', 1.78, 0.48, -1.42],
      ['trunk', -2.14, -0.83],
      ['fern', 2.6, 1.96],
    ],
  },
];

// Fit the nearest corner of the plinth and the opposite top beam in the
// 32-degree lens. Reserve more space below for the resident controls.
export function roomView(room: RoomPlan, yaw = 0.46, elevation = 0.45): CameraPose {
  const halfDepth = (room.depth / 2 + 0.2) * Math.cos(yaw) + (room.width / 2 + 0.2) * Math.sin(yaw);
  const s = Math.sin(elevation),
    c = Math.cos(elevation);
  const field = 2 * Math.tan((16 * Math.PI) / 180);
  const focus = 0.2;
  const below = focus + 0.41;
  const above = 2.79 - focus;
  const near = halfDepth * c - below * s + (halfDepth * s + below * c) / (0.31 * field);
  const far = -halfDepth * c + above * s + (halfDepth * s + above * c) / (0.36 * field);
  return { target: [0, focus, 0], distance: Math.max(near, far), yaw, elevation };
}

export const homeViews: Lookout[] = rooms.map(({ title, yaw, elevation, ...room }, i) => {
  const names = hourvaleSociety.residents.filter((r) => r.home === 'h' + i).map((r) => r.name);
  return {
    id: i === 0 ? 'cottage' : 'cottage-' + (i + 1),
    label: title,
    description: names.slice(0, -1).join(', ') + ' & ' + names.at(-1),
    room,
    ...roomView(room, yaw, elevation),
  };
});

const collections: Record<Theme, readonly [Keepsake, Keepsake, Keepsake]> = {
  tide: ['bell', 'papers', 'tea'],
  stars: ['mechanism', 'books', 'papers'],
  bloom: ['bouquet', 'tea', 'books'],
};

export function islandRoom(theme: Theme, i: number): RoomPlan {
  const [main, ...keepsakes] = collections[theme];
  const left = i % 2 === 0;
  const sign = left ? 1 : -1;
  const rotation = ((i % 3) - 1) * 0.16;
  const alcove: Placement[] =
    theme === 'tide'
      ? [
          ['oven', 1.88 * sign, -1.83],
          ['trunk', 2.26 * sign, -0.73],
        ]
      : theme === 'stars'
        ? [
            ['clock', 2.46 * sign, -2.22],
            ['clock', 1.66 * sign, -2.22],
            ['trunk', 2.13 * sign, -1.42],
          ]
        : [
            ['shelf', 2.07 * sign, -2.22],
            ['fern', 2.26 * sign, -1.19],
            ['wheat', 1.54 * sign, -1.63],
          ];
  if (i >= 6)
    alcove.push([
      theme === 'tide' ? 'bread' : theme === 'bloom' ? 'bouquet' : 'books',
      0.45 * sign,
      -1.85,
      0,
      0.47,
    ]);
  return {
    width: 6.3,
    depth: 5.4,
    contents: [
      ['bed', -2.04 * sign, -1.32],
      ...alcove,
      ['bench', 0, -1.85],
      ['rug', 0.22 * sign, 0.48, rotation],
      ...desk(
        0.22 * sign,
        0.48,
        rotation,
        [main, -0.4, 0.02, -0.09],
        [keepsakes[Math.floor(i / 3) % 2], 0.42, -0.03, 0.15],
      ),
      ['chair', 0.22 * sign - 0.36, 1.44, 2.96],
      ['chair', 1.66 * sign, 0.51, -quarter * sign],
      [theme === 'bloom' ? 'fern' : 'trunk', 2.31, 1.92],
    ],
  };
}
