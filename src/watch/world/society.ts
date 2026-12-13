import { addRounds } from './errands.ts';
import { edges, nodes } from '../map.ts';
import type { Arrival, Errand, Point, SocietyPlan } from '../sim.ts';

const FIRST_BELL = 16 * 60;

const places: Record<string, string> = {
  west: 'the mill race',
  east: 'the arcades',
  north: 'the upper lane',
  lane: 'the orchard lane',
  fork: 'the railway crossing',
  bend: 'the garden gate',
  ridge: 'the ridge',
  square: 'the square',
  tower: 'the clock tower',
  bakery: 'the bakery',
  mill: 'the mill',
  station: 'the station',
  farm: 'the farm',
  garden: 'the garden',
  well: 'the well',
  market: 'the market',
};

type Profile = [name: string, job: string, workplace: string, task: string, visit: string, story: string];
const villagers: Profile[] = [
  [
    'Alma',
    'Farmer',
    'farm',
    'Binding sheaves',
    'market',
    'Keeps the first sheaf of rye for a winter wreath.',
  ],
  ['Pietro', 'Farmer', 'farm', 'Turning the hay', 'well', 'Can tell the hour by the shadow on the barn.'],
  [
    'Greta',
    'Farmer',
    'farm',
    'Threshing rye',
    'bakery',
    'Grows an old strain of rye from her grandmother’s valley.',
  ],
  [
    'Otto',
    'Miller',
    'mill',
    'Dressing the millstones',
    'tower',
    'Hears when a tooth is missing, even across the square.',
  ],
  ['Leni', 'Miller', 'mill', 'Sifting flour', 'market', 'Sews little blue stars onto the flour sacks.'],
  [
    'Marta',
    'Baker',
    'bakery',
    'Shaping rye loaves',
    'mill',
    'Scores each loaf with the outline of a mountain.',
  ],
  ['Nico', 'Baker', 'bakery', 'Tending the oven', 'garden', 'Is learning to twist a loaf into a swallow.'],
  [
    'Emil',
    'Clockmaker',
    'tower',
    'Oiling the escapement',
    'mill',
    'Still winds the little watch his father left him.',
  ],
  [
    'Rosa',
    'Bell keeper',
    'tower',
    'Checking the chimes',
    'square',
    'Rings a tiny fourth note for her sister across the pass.',
  ],
  [
    'Clara',
    'Postwoman',
    'station',
    'Sorting letters',
    'market',
    'Knows every door by the sound of its latch.',
  ],
  [
    'Max',
    'Porter',
    'station',
    'Unloading trunks',
    'square',
    'Collects the bright paper labels from lost cases.',
  ],
  [
    'Franz',
    'Stationmaster',
    'station',
    'Setting the signals',
    'tower',
    'Sets his own watch by Rosa’s smallest bell.',
  ],
  [
    'Ida',
    'Gardener',
    'garden',
    'Pruning the pear trees',
    'well',
    'Keeps a bench free for whoever needs a quiet minute.',
  ],
  [
    'Berta',
    'Herbalist',
    'garden',
    'Drying mountain mint',
    'market',
    'Can name seven flowers with her eyes closed.',
  ],
  [
    'Flora',
    'Florist',
    'market',
    'Tying posies',
    'garden',
    'Leaves a single blue gentian on the station steps.',
  ],
  ['Jan', 'Merchant', 'market', 'Weighing apples', 'farm', 'Trades the bruised ones for a slice of hot pie.'],
  ['Elsa', 'Tailor', 'market', 'Mending coats', 'station', 'Slips a red stitch into every travelling coat.'],
  ['Alois', 'Weaver', 'market', 'Weaving linen', 'mill', 'Is making a scarf the exact colour of evening.'],
  ['Bruno', 'Carpenter', 'mill', 'Planing oak', 'farm', 'Makes small boats from the curled shavings.'],
  [
    'Theo',
    'Joiner',
    'tower',
    'Fitting a new stair',
    'station',
    'Carved his initials under the highest step.',
  ],
  ['Ines', 'Potter', 'well', 'Mixing clay', 'market', 'Glazes the inside of every cup a different blue.'],
  [
    'Luc',
    'Painter',
    'square',
    'Sketching rooftops',
    'garden',
    'Paints the same window every time the light changes.',
  ],
  [
    'Vera',
    'Violinist',
    'square',
    'Practising a waltz',
    'station',
    'Is finishing a tune she heard through a train window.',
  ],
  [
    'Anna',
    'Teacher',
    'square',
    'Teaching arithmetic',
    'well',
    'Counts the gear teeth with her class each morning.',
  ],
  [
    'Felix',
    'Student',
    'square',
    'Learning fractions',
    'mill',
    'Wants to build a waterwheel small enough for a pocket.',
  ],
  [
    'Lina',
    'Student',
    'square',
    'Drawing a map',
    'tower',
    'Has drawn a secret path between every pair of houses.',
  ],
  ['Hugo', 'Shepherd', 'farm', 'Mending a fence', 'well', 'Names the lambs after books he has borrowed.'],
  [
    'Ada',
    'Beekeeper',
    'garden',
    'Checking the hives',
    'bakery',
    'Saves the palest honey for the first snowfall.',
  ],
  [
    'Jakob',
    'Bookseller',
    'market',
    'Binding a book',
    'square',
    'Lends a different atlas to Lina every week.',
  ],
  [
    'Dora',
    'Innkeeper',
    'bakery',
    'Simmering onion soup',
    'station',
    'Keeps a bowl warm for the last arrival.',
  ],
];

function routine(index: number, home: string): Errand[] {
  const [name, job, workplace, task, visit] = villagers[index];
  const shift = (index * 11) % 23;
  const plan: Errand[] = [];
  function go(minute: number, place: string, activity: string, onArrival?: Arrival) {
    plan.push({ minute, place, activity, onArrival });
  }
  if (index < 7) {
    // Five rounds. Each of three farmers delivers two sacks. Two millers
    // and two bakers process three apiece. Daily output feeds all 30.
    for (const start of [335, 465, 595, 725, 855]) {
      if (start < 855) {
        const cycle = (start - 335) / 130;
        if (job === 'Farmer') {
          go(start + 58 + index * 6, 'farm', task);
          go(
            start + 96 + index * 5,
            ['lane', 'west', 'market', 'north'][(cycle + index) % 4],
            [
              'Stacking straw',
              'Sharpening a scythe',
              'Checking the price of rye',
              'Inspecting the grain store',
            ][(cycle + index) % 4],
          );
        } else if (job === 'Miller') {
          go(start + 105 + (index - 3) * 8, 'mill', task);
          go(
            start + 144 + (index - 3) * 6,
            cycle % 2 ? 'west' : 'north',
            cycle % 2 ? 'Checking the sluice' : 'Collecting empty sacks',
          );
        } else {
          go(
            start + 133 + (index - 5) * 8,
            cycle % 2 ? 'station' : 'square',
            cycle % 2 ? 'Delivering bread for the train' : 'Selling warm loaves',
          );
          go(start + 164 + (index - 5) * 9, 'bakery', 'Feeding the starter');
        }
      }
      if (job === 'Farmer') {
        go(start + index * 4, 'farm', task);
        go(start + 36 + index * 4, 'mill', 'Unloading rye', harvest);
      } else if (job === 'Miller') {
        go(start + 57 + (index - 3) * 5, 'mill', task);
        go(start + 78 + (index - 3) * 5, 'bakery', 'Delivering flour', mill);
      } else {
        go(start + 67 + (index - 5) * 8, 'market', 'Collecting firewood');
        go(start + 100 + (index - 5) * (start === 855 ? 9 : 8), 'bakery', task, bake);
      }
    }
    go(990 + shift, visit, 'Visiting friends');
  } else {
    go(377 + shift * 2, workplace, task);
    go(562 + shift, visit, 'Taking a morning break');
    go(640 + shift, workplace, task);
    go(711 + shift, home, 'Having lunch');
    go(808 + shift, workplace, task);
    if (name === 'Flora') go(962, 'station', 'Leaving a gentian on the steps', flowers);
    else if (name === 'Jakob') go(974, 'tower', 'Showing Lina a new atlas', atlas);
    else if (name === 'Lina') go(960, 'tower', 'Waiting for Jakob');
    else if (name === 'Rosa') go(976, 'square', 'Listening for the echo');
    else go(923 + ((index * 17) % 85) + Math.floor(index / 5), visit, 'Making the afternoon rounds');
    go(1020 + shift, workplace, 'Finishing work');
  }
  go(1080 + index * 3 + Number(name === 'Dora'), home, 'Sharing supper', supper);
  if (name === 'Vera') go(1194, 'square', 'Playing a waltz', music);
  else {
    const stroll = ['garden', 'square', 'market', 'well', 'tower', 'bakery', 'square', 'mill', 'farm'];
    go(1194 + shift, stroll[index % stroll.length], 'Taking an evening stroll');
  }
  go(1280 + shift * 2, home, 'Sleeping');
  return addRounds(name, plan);
}

// Standing room in the clearings around each junction. Leave the platform
// aisle, market counters and lamp posts free. Walk via the junction to avoid
// cutting a corner through a stall when approaching from the far side.
const stationEntrance: Point = [0, 7.08];
const stops: Record<string, Point[]> = {
  west: [
    [-2.89, -0.91],
    [-2.4, -0.94],
    [-2.92, -0.36],
    [-2.34, -0.36],
  ],
  east: [
    [2.1, -0.77],
    [2.65, -0.82],
    [2.13, -0.22],
    [2.71, -0.26],
  ],
  north: [
    [-2.67, -4.45],
    [-2.15, -4.47],
    [-2.68, -3.94],
    [-2.2, -3.87],
  ],
  lane: [
    [-1.45, 3.09],
    [-0.93, 3.08],
    [-1.45, 3.63],
    [-0.93, 3.65],
  ],
  fork: [
    [-0.73, 5.43],
    [-0.21, 5.41],
    [-0.75, 5.96],
    [-0.22, 5.99],
  ],
  bend: [
    [4.95, -0.25],
    [5.34, 0.1],
    [4.87, 0.32],
  ],
  ridge: [
    [3.7, -3.86],
    [4.25, -3.9],
    [3.7, -3.34],
    [4.27, -3.31],
  ],
  station: [
    [-0.53, 6.9],
    [0.51, 7.07],
    [-0.54, 6.36],
    [0.36, 6.62],
    [1.02, 6.98],
    [-0.97, 6.36],
  ],
  bakery: [
    [-1.84, 0.91],
    [-1.33, 1.37],
    [-1.79, 1.62],
    [-1.39, 0.78],
    [-1.34, 1.94],
    [-1.85, 0.44],
  ],
  mill: [
    [-4.75, -0.95],
    [-4.13, -0.54],
    [-4.85, -0.36],
    [-3.88, -1.04],
    [-5.28, -0.73],
    [-4.47, -0.1],
    [-4.34, -1.22],
  ],
  market: [
    [1.68, 1.12],
    [2.4, 1.48],
    [1.95, 1.73],
    [1.39, 1.61],
    [2.02, 0.81],
    [2.71, 1.89],
    [1.57, 2.06],
  ],
  square: [
    [0.29, 1.12],
    [-0.49, 0.68],
    [-0.29, 1.6],
    [0.16, 0.48],
    [0.85, 1.33],
    [-0.77, 1.19],
    [0.07, 2.04],
    [0.81, 0.83],
  ],
  tower: [
    [-0.42, -0.62],
    [0.33, -0.47],
    [-0.28, -0.13],
    [-0.87, -0.36],
    [0.14, -0.85],
  ],
  garden: [
    [4.39, 2.84],
    [5.17, 2.72],
    [4.87, 3.11],
    [4.72, 2.41],
    [5.51, 3.12],
  ],
  farm: [
    [-4.6, 2.98],
    [-3.86, 3.15],
    [-4.29, 3.52],
    [-4.1, 2.66],
    [-5.09, 3.15],
  ],
  well: [
    [1.22, -4.11],
    [0.56, -4.31],
    [1.67, -4.22],
    [1.08, -3.7],
  ],
};

const harvest: Arrival = (village, person) => {
  village.grain += 2;
  person.delivered += 2;
  village.note(person.name + ' brought two sacks of rye to the mill.');
};

const mill: Arrival = (village, person) => {
  const sacks = Math.min(village.grain, 3);
  village.grain -= sacks;
  village.flour += sacks;
  person.delivered += sacks;
  if (sacks) village.note(person.name + ' delivered flour to the bakery.');
};

const bake: Arrival = (village, person) => {
  const loaves = Math.min(village.flour, 3);
  village.flour -= loaves;
  village.bread += loaves;
  person.delivered += loaves;
  if (loaves) village.note(person.name + ' baked ' + loaves + ' rye loaves.');
};

const music: Arrival = (village) => {
  village.note('Vera plays a waltz beneath the clock.');
};

const flowers: Arrival = (village) => {
  village.note('Flora leaves a blue gentian at the station.');
};

const atlas: Arrival = (village, person) => {
  const region = ['the Alps', 'the Baltic Sea', 'the Nile', 'the Andes'][(village.day - 1) % 4];
  const student = village.people.find((p) => p.name === 'Lina');
  if (student?.destination === person.destination && !student.walking) {
    student.activity = 'Tracing a map of ' + region;
    village.note('Jakob shows Lina a map of ' + region + '.');
  }
};

const supper: Arrival = (village, person) => {
  if (village.bread) {
    village.bread--;
    if (village.bread === 4) village.note('Supper is served in all twelve houses.');
  } else {
    person.activity = 'Waiting for supper';
  }
};

function doorstep(home: string, index: number): Point {
  const [x, z] = nodes[home];
  const [a, b] = edges.find(([a, b]) => a === home || b === home)!;
  const [nx, nz] = nodes[a === home ? b : a];
  const amount = ((Math.floor(index / 12) - 1) * 0.34) / Math.hypot(nx - x, nz - z);
  return [x + (nx - x) * amount, z + (nz - z) * amount];
}

export const hourvaleSociety: SocietyPlan = {
  graph: { nodes, edges },
  places,
  stops,
  entrances: { station: stationEntrance },
  startMinute: FIRST_BELL,
  eventLimit: 12,
  stock: { bread: 4, grain: 0, flour: 0 },
  residents: villagers.map(([name, job, , , , story], index) => {
    const home = 'h' + (index % 12);
    return {
      name,
      job,
      home,
      story,
      doorstep: doorstep(home, index),
      pace: 0.69 + ((index * 7) % 13) / 100,
      activity: 'Sleeping',
      routine: routine(index, home),
    };
  }),
  onMinute(village, minute) {
    if (minute === FIRST_BELL) village.note('Rosa rings the four o’clock bells.');
  },
};
