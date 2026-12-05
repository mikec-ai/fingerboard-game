import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { RIDE_HEIGHT } from '../src/contracts.ts';
import { flatgroundSupport } from '../src/flatground-contact.ts';

interface AssetNode {
  name: string;
  mesh?: number;
  children?: number[];
  translation?: [number, number, number];
  extras?: { radius_mm?: number };
}

interface AssetIndex {
  nodes: AssetNode[];
  meshes: { primitives: { attributes: { POSITION: number } }[] }[];
  accessors: { bufferView: number; byteOffset?: number; count: number; componentType: number; type: string }[];
  bufferViews: { byteOffset?: number; byteStride?: number }[];
}

const asset = readFileSync(new URL('../public/boards/teak-34/board.glb', import.meta.url));
const chunkEnd = 20 + asset.readUInt32LE(12);
const model = JSON.parse(asset.toString('utf8', 20, chunkEnd)) as AssetIndex;

test('the starter board GLB retains its inspectable parts and wheel contact height', () => {
  assert.equal(asset.toString('ascii', 0, 4), 'glTF');
  assert.equal(asset.readUInt32LE(4), 2);
  assert.equal(asset.readUInt32LE(8), asset.length);
  assert.equal(asset.toString('ascii', 16, 20), 'JSON');

  const { nodes } = model;
  for (const part of ['Deck', 'Trucks', 'Wheels', 'Bushings', 'Grip']) {
    assert.ok(nodes.find(node => node.name === part)?.children?.length, `Missing part: ${part}`);
  }

  for (const name of ['Wheel_FL', 'Wheel_FR', 'Wheel_RL', 'Wheel_RR']) {
    const wheel = nodes.find(node => node.name === name);
    assert.ok(wheel?.children?.length && wheel.translation && wheel.extras?.radius_mm, `Missing wheel pivot: ${name}`);
    const bottom = wheel.translation[1] - wheel.extras.radius_mm / 1000;
    assert.ok(Math.abs(bottom + RIDE_HEIGHT) < 0.0001, `Wheel height differs from simulation: ${name}`);
  }
});

function positions(node: AssetNode, translation: [number, number, number] = [0, 0, 0]) {
  assert.notEqual(node.mesh, undefined);
  const binOffset = chunkEnd + 8;
  return model.meshes[node.mesh!].primitives.flatMap(primitive => {
    const accessor = model.accessors[primitive.attributes.POSITION];
    const view = model.bufferViews[accessor.bufferView];
    assert.equal(accessor.componentType, 5126);
    assert.equal(accessor.type, 'VEC3');
    const stride = view.byteStride ?? 12;
    const start = binOffset + (view.byteOffset ?? 0) + (accessor.byteOffset ?? 0);
    return Array.from({ length: accessor.count }, (_, i) => {
      const offset = start + i * stride;
      return translation.map((coordinate, axis) => coordinate + asset.readFloatLE(offset + axis * 4));
    });
  });
}

test('flatground support agrees with the starter deck and wheel meshes in tilted poses', () => {
  const { nodes } = model;
  const deck = nodes.filter(node => node.name.includes('Figured maple') || node.name === 'Foam · die-cut surface')
    .flatMap(node => positions(node));
  const tyres = ['Wheel_RL', 'Wheel_RR', 'Wheel_FL', 'Wheel_FR'].map(name => {
    const parent = nodes.find(node => node.name === name);
    assert.ok(parent?.translation);
    const tread = parent.children?.map(index => nodes[index]).find(node => node.name.startsWith('Lathed wheel'));
    assert.ok(tread);
    return positions(tread, parent.translation);
  });
  assert.ok(deck.length > 1000);

  for (const pitch of [-1.6, -0.8, -0.35, 0, 0.36, 0.82, 1.6]) {
    for (const roll of [-2.6, -1.2, -0.4, 0, 0.33, 1.15, 2.5, Math.PI]) {
      const up = [Math.sin(pitch), Math.cos(roll) * Math.cos(pitch), -Math.sin(roll) * Math.cos(pitch)];
      const lowest = (mesh: number[][]) => Math.max(...mesh.map(([x, y, z]) => -(x * up[0] + y * up[1] + z * up[2])));
      const supports = flatgroundSupport(pitch, roll);
      assert.ok(Math.abs(supports.deckHeight - lowest(deck)) < 0.00008, `Deck differs at pitch ${pitch}, roll ${roll}`);
      for (const [i, tread] of tyres.entries()) {
        assert.ok(Math.abs(supports.wheels[i] - lowest(tread)) < 0.000025, `Wheel ${i} differs at pitch ${pitch}, roll ${roll}`);
      }
    }
  }
});
