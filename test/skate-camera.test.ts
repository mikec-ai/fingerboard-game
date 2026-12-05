import assert from 'node:assert/strict';
import { test } from 'node:test';
import { Object3D, Vector3 } from 'three';
import { NEUTRAL_INPUT } from '../src/contracts.ts';
import { createSkateCamera } from '../src/skate-camera.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP } from '../src/simulation.ts';

test('an airborne deck stays in frame through a tip pop above the old camera', () => {
  const bounds = { left: 0, top: 0, width: 852, height: 393 };
  const canvas = { getBoundingClientRect: () => bounds } as HTMLCanvasElement;
  const view = createSkateCamera(canvas);
  view.resize(bounds.width, bounds.height);
  const model = new Object3D();
  model.rotation.order = 'YZX';
  const simulation = new BoardSimulation(undefined, undefined, { ...DEFAULT_BOARD_SETUP, surface: 'flatground' });
  simulation.step({ ...NEUTRAL_INPUT, pop: 1, contact: { x: -0.047, z: 0 } });
  let peak = 0;
  for (let tick = 0; tick < 100; tick++) {
    const pose = simulation.snapshot();
    peak = Math.max(peak, pose.y);
    model.position.set(pose.x, pose.y, pose.z);
    model.rotation.set(pose.roll, -pose.yaw, pose.pitch);
    view.update(pose);
    for (const x of [-0.0485, 0.0485]) {
      for (const z of [-0.017, 0.017]) {
        const projected = model.localToWorld(new Vector3(x, 0.006, z)).project(view.camera);
        assert.ok(Math.abs(projected.x) < 1 && Math.abs(projected.y) < 1 && Math.abs(projected.z) < 1);
      }
    }
    simulation.step(NEUTRAL_INPUT);
  }
  assert.ok(peak > 0.32);
});
