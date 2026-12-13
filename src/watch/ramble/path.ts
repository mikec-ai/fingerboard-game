export type Point = [x: number, y: number, z: number];
export const halfWidth = 0.42;
export type Link = [string, string];
// Stand just outside the eastern end of the station canopy. Rise above
// the chimney, cross the railway, then descend to the instrument bridge.
export const deck: Record<string, Point> = {
  entry: [1.25, 0.025, 5.58],
  rise: [0.94, 0.92, 6.98],
  pier: [2.2, 1.52, 8.38],
  landing: [2.22, 1.52, 9.67],
};
export const spans: Link[] = [
  ['entry', 'rise'],
  ['rise', 'pier'],
  ['pier', 'landing'],
  ['landing', 'junction'],
];
const bearings: [string, number][] = [
  ['dial', -49],
  ['span1', -40],
  ['span2', -31],
  ['span3', -22],
  ['balance', -13],
  ['span4', -4],
  ['south', 4],
  ['junction', 12],
  ['spring', 22],
  ['span5', 32],
  ['span6', 42],
  ['ruby', 52],
];
for (const [i, [name, deg]] of bearings.entries()) {
  const a = (deg * Math.PI) / 180;
  deck[name] = [10.85 * Math.sin(a), name === 'junction' ? 1.21 : 1, 10.85 * Math.cos(a)];
  if (i) spans.push([bearings[i - 1][0], name]);
}
