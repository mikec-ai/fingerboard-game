import type { Arrival, Errand, Point, SocietyPlan, StreetGraph } from '../sim.ts';

import type { Theme } from './path.ts';

type Role = [job: string, activity: string, story: string];
interface Almanac {
  names: string[];
  roles: Role[];
  station: string;
  goods: [string, string, string];
  visit: string;
  finish: string;
  rest: string;
  meeting: string;
  news: string[];
}

const almanacs: Record<Theme, Almanac> = {
  tide: {
    names: [
      'Marin',
      'Tove',
      'Finn',
      'Isla',
      'Nils',
      'Cora',
      'Bran',
      'Sula',
      'Edda',
      'Oren',
      'Mae',
      'Roan',
      'Mira',
      'Kitt',
      'Pia',
      'Leif',
    ],
    roles: [
      [
        'Lightkeeper',
        'Polishing the lantern',
        'Leaves a thin line of salt on the pane to mark the winter sun.',
      ],
      ['Shipwright', 'Caulking a tender', 'Every boat has a little brass star beneath its keel.'],
      ['Pilot', 'Reading the shoals', 'Knows the deep channel by the colour of the gulls’ feet.'],
      ['Ropemaker', 'Twisting hemp', 'Can tie a bowline in the dark by listening to the fibres.'],
      ['Diver', 'Clearing the moorings', 'Found a white teacup on the reef, still upright.'],
      ['Bell tender', 'Testing the fog bell', 'Waits for the cliff to sing the second note.'],
      ['Sailmaker', 'Patching signal flags', 'Hides a scrap of a first sail in every new hem.'],
      ['Lamplighter', 'Cleaning the chimneys', 'Lights the smallest lamp first, for the smallest boats.'],
      ['Tide reader', 'Chalking the waterline', 'Keeps thirty years of tides on one blue door.'],
    ],
    station: 'quay',
    goods: ['Hemp', 'Wicks', 'Lamps'],
    visit: 'Braiding lamp wicks',
    finish: 'Filling the oil lamps',
    rest: 'Watching the channel',
    meeting: 'braid a wick together.',
    news: ['lights a way through the mist.', 'hangs a lamp for the mail boat.', 'signals the outer reef.'],
  },
  stars: {
    names: [
      'Elio',
      'Vega',
      'Sol',
      'Astra',
      'Lyra',
      'Altair',
      'Sena',
      'Leo',
      'Hale',
      'Oona',
      'Milo',
      'Aria',
      'Luz',
      'Orion',
      'Dana',
      'Io',
    ],
    roles: [
      ['Astronomer', 'Measuring an orbit', 'Waited eleven winters for a comet to come back.'],
      ['Optician', 'Grinding a lens', 'Tests every lens on the same crater of the moon.'],
      ['Timekeeper', 'Setting the sidereal clock', 'Gains four minutes of starlight each night.'],
      ['Cartographer', 'Inking the meridian', 'Draws a tiny boat between the twin stars.'],
      ['Spectroscopist', 'Aligning the prism', 'Can find the dark lines of iron in a ribbon of sunlight.'],
      ['Engraver', 'Cutting brass scales', 'Etches a crescent inside every telescope cap.'],
      ['Observer', 'Counting meteors', 'Always leaves a spare blanket on the roof.'],
      ['Navigator', 'Taking a star sight', 'Found the way home once with just a bowl of water and a star.'],
      ['Archivist', 'Dating glass plates', 'Keeps a drawer for stars that have vanished.'],
    ],
    station: 'dome',
    goods: ['Plates', 'Prints', 'Charts'],
    visit: 'Developing glass plates',
    finish: 'Tracing constellations',
    rest: 'Reading the sky',
    meeting: 'develop a silver print.',
    news: ['pins a new chart to the dome.', 'maps a pair of blue stars.', 'marks a comet’s path in red.'],
  },
  bloom: {
    names: [
      'Fern',
      'Ivo',
      'Iris',
      'Basil',
      'Hazel',
      'Yves',
      'Lin',
      'Olive',
      'Juno',
      'Rowan',
      'Rue',
      'Moss',
      'Sorrel',
      'Dahlia',
      'Aster',
      'Willow',
    ],
    roles: [
      ['Botanist', 'Cataloguing orchids', 'Discovered a flower that opens only in rain.'],
      ['Glassblower', 'Turning a cloche', 'Traps one bubble in the glass to catch the dawn.'],
      ['Apiarist', 'Listening to the hive', 'Recognises a returning queen by the change in pitch.'],
      ['Gardener', 'Tying up vines', 'Trains the beans into a green arch each spring.'],
      ['Perfumer', 'Distilling petals', 'Has spent years trying to bottle the scent of wet stone.'],
      ['Seed keeper', 'Sorting poppy seeds', 'Keeps a paper envelope from every island.'],
      ['Illustrator', 'Painting leaf veins', 'Draws the beetle first, then the leaf it came for.'],
      ['Pond keeper', 'Dividing water lilies', 'Knows where the frogs sleep when the lagoon turns cold.'],
      ['Orchardist', 'Binding pear shoots', 'Grows five kinds of pear on a single tree.'],
    ],
    station: 'glasshouse',
    goods: ['Cuttings', 'Sprigs', 'Posies'],
    visit: 'Choosing fragrant sprigs',
    finish: 'Binding posies',
    rest: 'Tending the window box',
    meeting: 'trade sweet sprigs.',
    news: ['hangs a posy by the gate.', 'leaves lavender on the sill.', 'sets a posy afloat on the lagoon.'],
  },
};

function shuffled<T>(values: T[], seed: number) {
  const result = values.slice();
  for (let i = result.length - 1; i > 0; i--) {
    seed = (Math.imul(1664525, seed) + 1013904223) >>> 0;
    const j = Math.floor((seed / 0x100000000) * (i + 1));
    [result[i], result[j]] = [result[j], result[i]];
  }
  return result;
}

export function residentsFor(theme: Theme, seed: number, count: number): string[] {
  return shuffled(almanacs[theme].names, seed).slice(0, count);
}

export function society(theme: Theme, seed: number, graph: StreetGraph): SocietyPlan {
  const count = Object.keys(graph.nodes).filter((key) => /^h\d+$/.test(key)).length;
  const book = almanacs[theme];
  const names = residentsFor(theme, seed, count);
  const roles = shuffled(book.roles, seed ^ 0x9e3779b9);
  const [raw, prepared, finished] = book.goods;
  const places: Record<string, string> = {};
  const stops: Record<string, Point[]> = {};

  // Six overlapping watches keep the causeways busy. Larger communities
  // fill gaps between these shifts, preserving the handoff to a neighbour.
  const shifts = [0, 10, 20, 30, 40, 50, 5, 25, 45].slice(0, count).sort((a, b) => a - b);
  const residents = names.map((name, i) => {
    const home = 'h' + i,
      work = 'w' + i;
    const [x, z] = graph.nodes[work];
    const [hx, hz] = graph.nodes[home];
    const [job, activity, story] = roles[i];
    places[work] = name + '’s ' + book.station;
    // Enough distinct reservations even if all residents share a destination.
    stops[work] = names.map((_, k) => {
      const angle = Math.atan2(z, x) + k * 2.4;
      return [x + 0.17 * Math.cos(angle), z + 0.17 * Math.sin(angle)];
    });

    const neighbour = (i + 1) % count;
    const workOfNeighbour = 'w' + neighbour;
    const gather: Arrival = (v) => {
      v.stock[raw]++;
    };
    const visit: Arrival = (v, person) => {
      if (!v.stock[raw]) return;
      v.stock[raw]--;
      v.stock[prepared]++;
      const host = v.people[neighbour];
      if (host.destination === workOfNeighbour && !host.walking) {
        v.note(person.name + ' and ' + host.name + ' ' + book.meeting);
      }
    };
    const finish: Arrival = (v) => {
      if (!v.stock[prepared]) return;
      v.stock[prepared]--;
      v.stock[finished]++;
    };
    const use: Arrival = (v, person) => {
      if (!v.stock[finished]) return;
      v.stock[finished]--;
      person.delivered++;
      v.note(name + ' ' + book.news[(person.delivered + i) % book.news.length]);
    };
    const routine: Errand[] = [];
    const phase = (shifts[i] + ((seed >>> 0) % 60)) % 60;
    for (let t = phase; t < 1440; t += 60) {
      routine.push(
        { minute: t, place: work, activity, onArrival: gather },
        { minute: (t + 15) % 1440, place: workOfNeighbour, activity: book.visit, onArrival: visit },
        { minute: (t + 30) % 1440, place: work, activity: book.finish, onArrival: finish },
        { minute: (t + 45) % 1440, place: home, activity: book.rest, onArrival: use },
      );
    }
    routine.sort((a, b) => a.minute - b.minute);
    // A shift can start at midnight with a visit to a neighbour. Everyone
    // starts at home on the first day. Allow the extra walk across the hub
    // and the reserved standing spot, leaving one minute before departure.
    const [nx, nz] = graph.nodes[workOfNeighbour];
    const commute = Math.hypot(hx - x, hz - z);
    const firstVisit = commute + Math.hypot(nx - x, nz - z) + 0.17;
    const pace = Math.max(commute / 7.5, firstVisit / 13.5);
    return { name, home, job, story, pace, activity: book.rest, routine };
  });
  return {
    graph,
    residents,
    places,
    stops,
    startMinute: 960,
    stock: { [raw]: 0, [prepared]: 0, [finished]: 0 },
  };
}
