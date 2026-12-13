import type { Person } from './rig.ts';

type Action = 'converse' | 'tend' | 'measure' | 'read' | 'teach' | 'music' | 'rest';
const trades = new Map<string, Action>([
  ['Teacher', 'teach'],
  ['Bell keeper', 'teach'],
  ['Stationmaster', 'teach'],
  ['Violinist', 'music'],
  ['Musician', 'music'],
  ...[
    'Gardener',
    'Herbalist',
    'Florist',
    'Beekeeper',
    'Farmer',
    'Potter',
    'Baker',
    'Innkeeper',
    'Miller',
  ].map((job) => [job, 'tend'] as const),
  ...['Clockmaker', 'Carpenter', 'Joiner', 'Weaver', 'Tailor', 'Painter', 'Porter'].map(
    (job) => [job, 'measure'] as const,
  ),
  ...['Student', 'Schoolchild', 'Postwoman', 'Bookseller', 'Timekeeper'].map((job) => [job, 'read'] as const),
]);
function action(p: Person): Action {
  const task = p.activity ?? '';
  if (/friends|rounds|lunch|break|supper|market|visiting|meeting/i.test(task)) return 'converse';
  if (/resting|stroll|listening|waiting|watching/i.test(task)) return 'rest';
  if (/waltz|violin/i.test(task)) return 'music';
  if (/reading|tracing|binding|letter|checking|studying|learning/i.test(task)) return 'read';
  return trades.get(p.job) ?? 'measure';
}
const ease = (x: number) => (x <= 0 ? 0 : x >= 1 ? 1 : x * x * (3 - 2 * x));
function hold(t: number, start: number, end: number, fade: number) {
  return ease((t - start) / fade) * ease((end - t) / fade);
}

// Stage a small sequence of movements, with pauses and a change of attention.
// The clock freezes the performance exactly when the player pauses.
export function business(person: Person, time: number, index: number) {
  const role = action(person);
  const seconds = time * (0.92 + ((index * 13) % 17) * 0.011) + index * 3.84;
  const t = ((seconds % 12.8) + 12.8) % 12.8;
  const side = index % 2 ? -1 : 1;
  const first = hold(t, 0, 5.4, 1.15),
    second = hold(t, 6, 9.5, 0.76);
  const task = first + second;
  const pause = hold(t, 9.4, 12.75, 0.88);
  const shift = Math.sin(seconds * 1.08);
  const pulse = 0.5 - 0.5 * Math.cos(seconds * 3.43);
  const glance = side * (hold(t, 3.35, 5.3, 0.42) - 0.8 * pause);
  let turn = glance * 0.16,
    bow = 0.017 * shift,
    nod = 0.07 * pulse,
    look = glance * 0.42;
  let lean = side * (shift * 0.026 + pause * 0.037),
    reach = 0,
    bend = 0,
    otherReach = 0,
    otherBend = 0;
  switch (role) {
    case 'music':
      bow += 0.06;
      turn += shift * 0.17;
      lean += 0.054 * shift;
      reach = 0.6 + 0.23 * shift;
      otherReach = 0.73;
      bend = 0.98 - 0.32 * shift;
      otherBend = 0.58;
      break;
    case 'read':
      reach = 0.26 * task;
      otherReach = 0.36 * task;
      bend = (1.11 + 0.2 * pulse) * task;
      otherBend = 0.93 * task;
      nod += 0.32 * task;
      turn += 0.12 * shift * task;
      look += 0.08 * Math.sin(time * 3);
      break;
    case 'tend':
      bow += task * (0.22 + 0.15 * pulse);
      turn += side * 0.29 * (first - second);
      nod += 0.26 * task;
      lean += 0.075 * shift * task;
      reach = task * (0.46 + 0.22 * shift);
      otherReach = 0.34 * task;
      bend = task * (0.52 - 0.17 * shift);
      otherBend = 0.66 * task;
      break;
    case 'measure':
      turn += 0.24 * task * shift;
      bow += task * 0.17;
      nod += 0.19 * task;
      reach = task * (0.51 + 0.18 * pulse);
      bend = (0.83 - 0.42 * pulse) * task;
      otherReach = 0.49 * task;
      otherBend = 0.61 * task;
      break;
    case 'teach':
      reach = first * (1.01 + 0.19 * shift) + second * 0.33;
      bend = 0.26 * first + 0.96 * second;
      otherBend = 0.41 * task;
      turn += 0.25 * (second - first);
      nod -= 0.15 * first;
      break;
    case 'converse':
      turn += 0.22 * (first - second);
      nod += 0.1 * second * Math.sin(seconds * 5.1);
      bend = first * (0.93 + 0.23 * shift);
      reach = 0.21 * first;
      otherReach = 0.31 * second;
      otherBend = 0.62 * second;
      break;
    case 'rest':
      reach = 0.2 * second;
      bend = 1.23 * second;
      look += 0.24 * shift;
      turn += 0.21 * shift;
      nod -= 0.2 * first;
      break;
  }
  return { turn, bow, nod, look, lean, reach, bend, otherReach, otherBend };
}
