import assert from 'node:assert/strict';
import { test } from 'node:test';
import * as T from 'three';
import { villagers } from '../src/watch/people.ts';
import { cloth } from '../src/watch/people/cloth.ts';
import { surface } from '../src/watch/people/surface.ts';

test('A detailed actor carries seven finishes and a bounded eyelid morph in one draw', () => {
  const cast = villagers(1);
  const actors = [{ name: 'Alma', job: 'Farmer', walking: false, x: 0, z: 0 }];
  cast.update(actors, 1.2);
  const meshes = cast.group.children.filter((obj): obj is T.SkinnedMesh => obj instanceof T.SkinnedMesh);
  assert.equal(meshes.length, 1);
  const actor = meshes[0];
  const { position, surface: regions, blink, skinIndex } = actor.geometry.attributes;
  assert.equal(position.count, regions.count);
  assert.equal(position.count, blink.count);
  assert.equal(blink.itemSize, 2);
  assert.deepEqual(new Set(regions.array), new Set(Object.values(surface)));
  const eyes = new Set<number>();
  for (let i = 0; i < position.count; i++) {
    const y = blink.getX(i),
      z = blink.getY(i);
    assert.ok(Math.abs(y) < 6 && Math.abs(z) < 6);
    if (y || z) {
      assert.equal(actor.skeleton.bones[skinIndex.getX(i)].name, 'Neck');
      eyes.add(Math.sign(position.getX(i)));
    }
  }
  assert.deepEqual(eyes, new Set([-1, 1]));
  const material = actor.material as ReturnType<typeof cloth>;
  assert.equal(material.clock.value, 1.2);
  cast.update(actors, 1.39);
  assert.equal(material.clock.value, 1.39);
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
