export type Department = 'spring' | 'gears' | 'balance' | 'dial' | 'chime';
export type Tool =
  'drawing' | 'blank' | 'coil' | 'wheel' | 'oil' | 'watch' | 'case' | 'hammers' | 'bell' | 'fork';
export type Duty = Readonly<{ section: Department; tool: Tool; title: string; task: string; detail: string }>;

// A lunch break or a social visit should never put energy in the spring.
// Travellers can carry a tool, but only a keeper at a post can use it.
const breaks = new Set([
  'Sleeping',
  'Visiting friends',
  'Taking a morning break',
  'Taking an evening stroll',
  'Playing a waltz',
]);
export function onShift(person: { activity: string; destination: string; home: string }) {
  return person.destination !== person.home && !breaks.has(person.activity);
}

type Bench = readonly [keeper: string, tool: Tool, title: string, task: string, detail: string];

// Keep the work attached to a name when the street plan or departure order
// changes. Inner watches draw from the same trades without importing the town.
const benches: Record<Department, readonly Bench[]> = {
  spring: [
    [
      'Alma',
      'wheel',
      'Winder',
      'Winding the mainspring',
      'Each turn stores energy in the spring for the gears to draw on between windings.',
    ],
    [
      'Pietro',
      'wheel',
      'Pinion fitter',
      'Fitting the winding pinion',
      'The pinion carries the turn of the winding shaft to the next wheel.',
    ],
    [
      'Greta',
      'wheel',
      'Ratchet fitter',
      'Testing the ratchet',
      'A tiny catch slips between the teeth to keep the winding wheel from turning back.',
    ],
    [
      'Leni',
      'oil',
      'Barrel oiler',
      'Oiling the barrel bearings',
      'A film of oil lets the spring barrel turn freely on its shaft.',
    ],
    [
      'Bruno',
      'wheel',
      'Arbor maker',
      'Fitting the spring hook',
      'The hook catches the inner end of the steel ribbon as the shaft turns.',
    ],
    [
      'Hugo',
      'coil',
      'Spring maker',
      'Gauging the steel ribbon',
      'Even a slight change in thickness alters the force of the mainspring.',
    ],
  ],
  gears: [
    [
      'Otto',
      'oil',
      'Pivot oiler',
      'Oiling the wheel pivots',
      'A drop at each bearing keeps friction from stealing power on the way to the hands.',
    ],
    [
      'Marta',
      'wheel',
      'Steel temperer',
      'Tempering steel pinions',
      'The second heat takes the brittleness out of the hardened teeth.',
    ],
    [
      'Nico',
      'wheel',
      'Wheel finisher',
      'Polishing the gear teeth',
      'One rough edge can catch on the next wheel with every revolution.',
    ],
    [
      'Jan',
      'wheel',
      'Wheel sorter',
      'Matching gears by pitch',
      'The spaces between teeth must match where two wheels meet.',
    ],
    [
      'Anna',
      'drawing',
      'Gear planner',
      'Checking the tooth counts',
      'The number of teeth on each wheel decides how fast its neighbour turns.',
    ],
    [
      'Felix',
      'wheel',
      'Fit tester',
      'Checking play between teeth',
      'A hair of clearance keeps the teeth from wedging tight.',
    ],
  ],
  balance: [
    [
      'Emil',
      'watch',
      'Watchmaker',
      'Setting the pallet stones',
      'Two stones take turns holding and releasing the escape wheel, one tick at a time.',
    ],
    [
      'Ida',
      'oil',
      'Jewel cleaner',
      'Cleaning the pivot holes',
      'A speck of grit in a jewel can shorten the swing of the balance.',
    ],
    [
      'Berta',
      'oil',
      'Oil tester',
      'Testing the balance oil',
      'Oil that thickens in the cold makes it harder for the balance to swing.',
    ],
    [
      'Elsa',
      'coil',
      'Spring setter',
      'Levelling the hairspring',
      'Each coil needs room to breathe without brushing the wheel beneath it.',
    ],
    [
      'Alois',
      'watch',
      'Regulator',
      'Timing the balance',
      'Shortening the working length of the hairspring quickens the beat.',
    ],
    [
      'Ada',
      'case',
      'Jewel setter',
      'Seating the balance jewels',
      'Two ruby bearings hold the fine ends of the balance shaft in line.',
    ],
  ],
  dial: [
    [
      'Clara',
      'watch',
      'Hand setter',
      'Checking the hands at noon',
      'At noon the two hands should meet in a single line over twelve.',
    ],
    [
      'Flora',
      'blank',
      'Engraver',
      'Cutting the minute marks',
      'Equal spaces around the rim give each minute the same arc.',
    ],
    [
      'Ines',
      'blank',
      'Enameller',
      'Glazing the dial',
      'A pale ground keeps the dark hands easy to read in low light.',
    ],
    [
      'Luc',
      'blank',
      'Dial painter',
      'Painting the hour marks',
      'Each numeral sits on a line from the centre to the tip of the hour hand.',
    ],
    [
      'Lina',
      'drawing',
      'Dial tracer',
      'Dividing the hour circle',
      'Twelve equal sectors give the hour hand thirty degrees to travel each hour.',
    ],
    [
      'Dora',
      'case',
      'Hand finisher',
      'Bluing the steel hands',
      'Gentle heat leaves a blue film that stands out against the enamel.',
    ],
  ],
  chime: [
    [
      'Rosa',
      'bell',
      'Bell keeper',
      'Testing the hour bell',
      'The hammer must spring back at once so the bell can ring freely.',
    ],
    [
      'Max',
      'hammers',
      'Hammer fitter',
      'Balancing the hammers',
      'The weight of the hammer shapes the strength of each strike.',
    ],
    [
      'Franz',
      'watch',
      'Timekeeper',
      'Matching bell and dial',
      'The first stroke should sound just as the minute hand reaches twelve.',
    ],
    [
      'Theo',
      'drawing',
      'Bell hanger',
      'Securing the bell frame',
      'The frame holds the bell by its crown so the rim can vibrate.',
    ],
    [
      'Vera',
      'fork',
      'Bell tuner',
      'Comparing the bell tones',
      'A slow pulse between a bell and a tuning fork gives away a slight mismatch.',
    ],
    [
      'Jakob',
      'drawing',
      'Strike counter',
      'Counting the hour strokes',
      'The final stroke must agree with the hour shown on the dial.',
    ],
  ],
};

export const sections = Object.keys(benches) as Department[];
const named = new Map<string, Duty>();
for (const section of sections) {
  for (const [name, tool, title, task, detail] of benches[section]) {
    named.set(name, { section, tool, title, task, detail });
  }
}

export function duty(name: string, index: number, nested: boolean): Duty {
  if (!nested) {
    const assignment = named.get(name);
    if (!assignment) throw new Error('Unassigned Hourvale keeper ' + name);
    return assignment;
  }
  // An island has six to nine keepers. The first five cover the movement.
  // Each additional keeper selects a different trade within that department.
  const section = sections[index % sections.length];
  const trades = benches[section];
  const half = trades.length / 2;
  let seed = 0;
  for (const c of name) seed = (Math.imul(31, seed) + c.charCodeAt(0)) >>> 0;
  const seat = Math.floor(index / sections.length) % 2;
  return named.get(trades[seat * half + (seed % half)][0])!;
}
