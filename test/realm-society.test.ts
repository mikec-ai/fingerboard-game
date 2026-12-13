import assert from 'node:assert/strict';
import { test } from 'node:test';
import { islandMap, nextRealm, resolvePath } from '../src/watch/realms/path.ts';
import { residentsFor, society } from '../src/watch/realms/society.ts';
import { seed } from '../src/watch/land.ts';
import { Village } from '../src/watch/sim.ts';

test('Realm names resolve without building the ancestors or changing another simulation', () => {
  let realm = nextRealm(undefined, 0);
  for (let depth = 0; depth < 36; depth++) {
    const { theme, seed, count } = realm;
    const names = residentsFor(theme, seed, count);
    const { graph } = islandMap(realm, () => 0.5);
    const plan = society(theme, seed, graph);
    assert.deepEqual(
      names,
      plan.residents.map((p) => p.name),
    );
    assert.equal(new Set(names).size, count);
    assert.equal(new Set(plan.residents.map((p) => p.job)).size, count);
    assert.ok(plan.residents.every((p) => p.story.length > 20));
    const first = new Village(plan);
    const second = new Village(plan);
    first.advance(57.5);
    for (let j = 0; j < 230; j++) second.advance(0.25);
    assert.deepEqual(first, second);
    realm = nextRealm(realm, (depth + 1) % count);
  }
});

test('Every archipelago keeps moving and turns over its stock across days', () => {
  for (const theme of ['tide', 'stars', 'bloom'] as const) {
    for (const count of [6, 7, 8, 9]) {
      for (const seed of [0, 28349751, 0xffffffff]) {
        let n = seed;
        const { graph } = islandMap({ theme, count, seed, name: 'Test' }, () => {
          n = (Math.imul(1664525, n) + 1013904223) >>> 0;
          return n / 0x100000000;
        });
        const plan = society(theme, seed, graph);
        for (const [key, spots] of Object.entries(plan.stops!)) {
          const [x, z] = graph.nodes[key];
          assert.ok(spots.length >= count);
          assert.ok(spots.every(([u, v]) => Math.hypot(u - x, v - z) <= 0.22));
        }
        const village = new Village(plan);
        const delivered = village.people.map((p) => p.delivered);
        const stock = { ...village.stock };
        assert.equal(Object.keys(stock).length, 3);
        assert.ok(village.events.some((event) => event.includes(' and ')));
        for (let minute = 0; minute < 1440; minute++) {
          assert.ok(village.people.some((p) => p.walking));
          assert.ok(Object.values(village.stock).every((value) => value >= 0));
          village.advance(1);
        }
        village.advance(1440 * 2);
        assert.deepEqual(village.stock, stock);
        assert.deepEqual(
          village.people.map((p) => p.delivered),
          delivered.map((n) => n + 72),
        );
      }
    }
  }
});

test('All thirty tenants own distinct, repeatable watches. Deep links need no 3D ancestors.', () => {
  const count = 30;
  const roots = Array.from({ length: count }, (_, i) => nextRealm(undefined, i));
  assert.equal(new Set(roots.map((w) => w.seed)).size, count);
  assert.equal(new Set(roots.map((w) => w.name)).size, count);
  for (const [i, root] of roots.entries()) {
    const children = Array.from({ length: root.count }, (_, j) => nextRealm(root, j));
    assert.equal(new Set(children.map((w) => w.name)).size, root.count);
    for (const [j, child] of children.entries()) {
      assert.notEqual(child.theme, root.theme);
      const path = [i + 1, j + 1].join('.');
      const result = resolvePath(path, count);
      assert.deepEqual(result, { realm: child, parent: root, indices: [i, j] });
      assert.deepEqual(resolvePath(path + '.0.3', count), result);
      assert.deepEqual(resolvePath(path + '.' + (child.count + 1), count), result);
      let n = child.seed;
      const { ring } = islandMap(child, () => ((n = Math.imul(n, 1664525) + 1013904223) >>> 0) / 4294967296);
      const islands = ring.map((r) => r.at(r.radius));
      for (const [i, [x, z]] of islands.entries()) {
        assert.ok(Math.hypot(x, z) + 1.42 < 8.55);
        assert.ok(islands.slice(0, i).every(([u, v]) => Math.hypot(x - u, z - v) > 2.84));
      }
    }
  }
  const deep = resolvePath(Array(500).fill(1).join('.'), count);
  assert.equal(deep.indices.length, 500);
  assert.deepEqual(deep.realm, nextRealm(deep.parent, 0));
});

test('Midnight visitors in all thirty watches reach their first shift before the next departure', () => {
  const hourvale = new Village();
  for (const [index, owner] of hourvale.people.entries()) {
    const spec = nextRealm(undefined, index);
    const { graph } = islandMap(spec, seed(spec.seed));
    const town = new Village(society(spec.theme, spec.seed, graph));
    const before = { ...town.stock };
    const deliveries = town.people.map((p) => p.delivered);
    town.advance(1440);
    assert.deepEqual(town.stock, before, owner.name);
    assert.deepEqual(
      town.people.map((p) => p.delivered),
      deliveries.map((n) => n + 24),
      owner.name,
    );
  }
});
