import type { StreetGraph } from '../sim.ts';

export type Theme = 'tide' | 'stars' | 'bloom';
export interface Realm {
  seed: number;
  theme: Theme;
  name: string;
  count: number;
}
const beginnings = [
  'Aster',
  'Ori',
  'Vir',
  'Helle',
  'Dawn',
  'Pere',
  'Cande',
  'Bell',
  'Brio',
  'Trell',
  'Auri',
  'Mere',
  'North',
  'Eve',
  'El',
  'Mir',
  'Fen',
  'Lux',
  'Calla',
  'Val',
  'Elder',
  'Arca',
];
const endings = {
  tide: ['haven', 'tide', 'port', 'bay', 'wick', 'cove', 'quay', 'water', 'strand'],
  stars: ['lune', 'ion', 'stella', 'ora', 'lux', 'dusk', 'eris', 'night', 'astra'],
  bloom: ['lea', 'wood', 'vale', 'wold', 'mere', 'thorn', 'grove', 'rose', 'briar'],
};
const themes: Theme[] = ['tide', 'stars', 'bloom'];
export function nextRealm(parent: Realm | undefined, index: number): Realm {
  // Each generation rotates the available design families. Adjacent worlds
  // always have different skies and siblings have distinct names.
  const available = themes.filter((t) => t !== parent?.theme);
  const theme = available[index % available.length];
  const base = parent?.seed ?? 0x48304c;
  let n = Math.imul(base ^ index, 0x45d9f3b);
  n = Math.imul(n ^ (n >>> 16), 0x7feb352d);
  const seed = (n ^ (n >>> 15)) >>> 0;
  const prefix = beginnings[(index * 7 + base) % beginnings.length];
  const suffix = endings[theme][(seed >>> 8) % endings[theme].length];
  return { seed, theme, count: 6 + (seed % 4), name: prefix + suffix };
}
export function resolvePath(path: string, rootCount: number) {
  let realm: Realm | undefined, parent: Realm | undefined;
  const indices: number[] = [];
  if (path)
    for (const part of path.split('.')) {
      const id = Number(part) - 1;
      if (!Number.isInteger(id) || id < 0 || id >= (realm?.count ?? rootCount)) break;
      parent = realm;
      realm = nextRealm(realm, id);
      indices.push(id);
    }
  return { realm, parent, indices };
}
export function islandMap(realm: Realm, random: () => number) {
  const phase = (random() * Math.PI * 2) / realm.count;
  const nodes: Record<string, [number, number]> = {},
    edges: [string, string][] = [];
  const ring = Array.from({ length: realm.count }, (_, i) => {
    const angle = phase + ((i + 0.18 * (random() - 0.5)) * 2 * Math.PI) / realm.count;
    const radius = (realm.count === 9 ? 5.54 : 5.06) + random() * (realm.count === 9 ? 1.11 : 1.59);
    const at = (r: number): [number, number] => [Math.sin(angle) * r, Math.cos(angle) * r];
    nodes['h' + i] = at(radius - 0.94);
    nodes['w' + i] = at(1.84);
    edges.push(['h' + i, 'w' + i], ['w' + i, 'w' + ((i + 1) % realm.count)]);
    return { angle, radius, at };
  });
  const graph: StreetGraph = { nodes, edges };
  return { ring, graph };
}
