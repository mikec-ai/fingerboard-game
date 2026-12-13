import { secondFareEffects } from './second-fare-effects.ts';
import { secondFare } from './second-fare.ts';
import { homes } from '../map.ts';
import { town } from '../town.ts';
import { railway } from '../rail.ts';
import { movement } from './movement.ts';
import { hourvaleSociety } from './society.ts';
import type { WorldPlan, BuildingPlan, Lookout, RoomPlan } from './blueprint.ts';

const bakery: RoomPlan = {
  feature: 'reunion',
  width: 6.6,
  depth: 5,
  contents: [
    ['oven', -2.09, -1.8],
    ['shelf', 2.27, -2.21],
    ['barrel', -2.89, -0.4],
    ['barrel', -2.32, 0.02],
    ['rug', -0.35, 0.65],
    ['table', 0.12, 0.67, 0.09],
    ['bench', 0.16, 1.65, 0.09],
    ['chair', 1.61, 0.63, -1.2],
    ['bread', -0.45, 0.57, 0.34, 0.82],
    ['bread', -0.36, 0.93, 0.67, 0.82],
    ['bread', 0.02, 0.57, 0.4, 0.82],
    ['bread', 0.49, 0.48, -0.4, 0.82],
    ['bread', 0.52, 0.856, -0.47, 0.82],
    ['clock', -3, 0.6, Math.PI / 2],
    ['barrel', 2.7, 1.84],
    ['barrel', 2.14, 2.01],
    ['table', 0.16, -1.92],
    ['bread', 0.57, -1.82, 0, 0.82],
  ],
};
const cottage: RoomPlan = {
  width: 5.9,
  depth: 5.1,
  contents: [
    ['bed', -1.98, -1.32],
    ['shelf', 1.79, -2.32],
    ['clock', -0.83, -2.27],
    ['rug', 0.12, 0.58],
    ['table', 0.82, 0.38, -0.12],
    ['bread', 0.24, 0.35, 0.09, 0.82],
    ['chair', 0.47, 1.35, 2.85],
    ['chair', 2.24, 0.66, -1.7],
    ['bench', 0.1, -1.79],
    ['barrel', -2.5, 0.33],
  ],
};
const roomView = { target: [0, 0.73, 0], distance: 16.6, yaw: 0.46, elevation: 0.49 } as const;
const lookouts: Lookout[] = [
  {
    id: 'village',
    label: 'Market square',
    description: 'The heart of the gear',
    target: [0, 0.6, 0.5],
    distance: 27,
    yaw: 0.25,
    elevation: 0.54,
  },
  {
    id: 'balance',
    label: 'The escapement',
    description: 'Watch the hairspring breathe',
    target: [-3.13, -0.46, 13.56],
    distance: 13.2,
    yaw: -0.11,
    elevation: 1.12,
  },
  {
    id: 'stars',
    label: 'The orrery',
    description: 'Sun and moon above the roofs',
    target: [4.66, 2.21, 1.33],
    distance: 10.4,
    yaw: 0.14,
    elevation: 0.31,
  },
  {
    id: 'mill',
    label: 'Mill hill',
    description: 'From the wheat field to the sails',
    target: [-4.63, 1.52, -1.73],
    distance: 14.9,
    yaw: 0.32,
    elevation: 0.34,
  },
  {
    id: 'pond',
    label: 'The millpond',
    description: 'Copper teeth and falling water',
    target: [4.6, 0.46, 4.55],
    distance: 7.8,
    yaw: 0.25,
    elevation: 0.47,
  },
  {
    id: 'bakery',
    label: 'Inside the bakery',
    description: 'Marta and Nico’s hearth',
    ...roomView,
    room: bakery,
  },
  { id: 'cottage', label: 'Inside a cottage', description: 'A home on the gear', ...roomView, room: cottage },
];
const styles = [5, 6, 4, 3, 5, 2, 1, 4, 5, 3, 5, 2];
const cottages: BuildingPlan[] = homes.map(([x, z, yaw], i) => ({
  id: 'h' + i,
  style: styles[i],
  pose: [x, z, yaw],
  scale: 0.91 + ((4 * i) % 7) * 0.025,
  interior: 'cottage',
}));
export const hourvale: WorldPlan = {
  buildStory: secondFareEffects,
  book: secondFare,
  shots: [
    {
      id: 'station',
      label: 'Station',
      description: '',
      target: [0, 0.6, 7.69],
      distance: 8.9,
      yaw: 0.1,
      elevation: 0.33,
    },
    {
      id: 'tower',
      label: 'The belfry',
      description: '',
      target: [0, 3.54, -1.89],
      distance: 12,
      yaw: 0.28,
      elevation: 0.18,
    },
    {
      id: 'halt',
      requires: 'service',
      label: 'The In-Between',
      description: 'Second stop',
      target: [0, 0.64, -7.67],
      distance: 7.45,
      yaw: 3.22,
      elevation: 0.26,
    },
  ],
  name: 'Hourvale',
  society: hourvaleSociety,
  movement,
  lookouts,
  buildings: [
    ...cottages,
    { id: 'bakery', style: 0, pose: [-2.97, 1.31, 1.15], scale: 1.14, interior: 'bakery' },
  ],
  models: { driver: './gear.glb', housing: './case.glb' },
  buildTown: town,
  buildRail: railway,
};
