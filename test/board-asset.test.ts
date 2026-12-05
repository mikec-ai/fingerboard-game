import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { RIDE_HEIGHT } from '../src/contracts.ts';

interface AssetNode {
  name: string;
  children?: number[];
  translation?: [number, number, number];
  extras?: { radius_mm?: number };
}

test('the starter board GLB retains its inspectable parts and wheel contact height', () => {
  const asset = readFileSync(new URL('../public/boards/teak-34/board.glb', import.meta.url));
  assert.equal(asset.toString('ascii', 0, 4), 'glTF');
  assert.equal(asset.readUInt32LE(4), 2);
  assert.equal(asset.readUInt32LE(8), asset.length);
  assert.equal(asset.toString('ascii', 16, 20), 'JSON');

  const chunkEnd = 20 + asset.readUInt32LE(12);
  const { nodes } = JSON.parse(asset.toString('utf8', 20, chunkEnd)) as { nodes: AssetNode[] };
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
