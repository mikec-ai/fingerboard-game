import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as T from 'three';
import { villagers } from '../src/watch/people.ts';
import { Village } from '../src/watch/sim.ts';
import { duty, sections } from '../src/watch/world/duties.ts';
import { traffic } from '../src/watch/people/traffic.ts';
import { cloth } from '../src/watch/people/cloth.ts';
import { surface } from '../src/watch/people/surface.ts';

test('A detailed keeper carries all seven finishes and a glowing lens pair in one draw', () => {
  const cast = villagers(1);
  const actors = [{ name: 'Alma', job: 'Winder', walking: false, x: 0, z: 0 }];
  cast.update(actors, 1.2);
  const meshes = cast.group.children.filter((obj): obj is T.SkinnedMesh => obj instanceof T.SkinnedMesh);
  assert.equal(meshes.length, 1);
  const actor = meshes[0];
  const { position, surface: regions, skinIndex } = actor.geometry.attributes;
  assert.equal(position.count, regions.count);
  assert.deepEqual(new Set(regions.array), new Set(Object.values(surface)));
  const eyes = new Set<number>();
  for (let i = 0; i < position.count; i++) {
    if (regions.getX(i) === surface.reticle) {
      assert.equal(actor.skeleton.bones[skinIndex.getX(i)].name, 'Neck');
      assert.ok(position.getZ(i) > 20);
      eyes.add(Math.sign(position.getX(i)));
    }
  }
  assert.deepEqual(eyes, new Set([-1, 1]));
  const material = actor.material as ReturnType<typeof cloth>;
  assert.equal(material.clock.value, 1.2);
  cast.update(actors, 1.39);
  assert.equal(material.clock.value, 1.39);
});

test('The full street cast keeps both loupes and every trade under the shared geometry budget', () => {
  const village = new Village();
  const roster = village.pedestrians.map(({ name }, i) => duty(name, i, false));
  const { actors } = traffic(village.pedestrians, roster);
  assert.deepEqual(new Set(actors.map((p) => p.section)), new Set(sections));
  const cast = villagers(actors.length);
  cast.update(actors, 0.5);
  const ensemble = cast.group.getObjectByName('Street ensemble') as T.SkinnedMesh;
  const { skinIndex, position, surface: regions } = ensemble.geometry.attributes;
  const lenses = new Set<string>();
  for (let i = 0; i < position.count; i++) {
    if (regions.getX(i) === surface.reticle)
      lenses.add([skinIndex.getX(i), Math.sign(position.getX(i))].join('/'));
  }
  assert.equal(lenses.size, actors.length * 2);
  const triangles = ensemble.geometry.getIndex()!.count / 3;
  assert.ok(triangles < 60000, 'crowd including tools renders ' + triangles + ' triangles');
});

test('Casts share the 64 KiB fabric scan but own their clock and texture handles', () => {
  const a = cloth(),
    b = cloth();
  assert.notEqual(a.clock, b.clock);
  assert.notEqual(a.swatch, b.swatch);
  assert.equal(a.swatch.source, b.swatch.source);
  assert.equal(a.swatch.image.data.byteLength, 65536);
  assert.equal(a.swatch.generateMipmaps, true);
  assert.equal(a.swatch.minFilter, T.LinearMipmapLinearFilter);
});
