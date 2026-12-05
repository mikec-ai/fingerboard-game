import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NEUTRAL_INPUT } from '../src/contracts.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP, DEFAULT_BOARD_TUNE, SPAWN } from '../src/simulation.ts';
import { recognizeLanding } from '../src/trick-recognition.ts';
import type { LandingMotion } from '../src/trick-recognition.ts';

const tailPop: LandingMotion = {
  popEnd: 'tail', stance: 'regular', switch: false,
  grinded: false, airSeconds: 0.3, roll: 0, yaw: 0,
};
const turn = 2 * Math.PI;

test('unsupported or incomplete outcomes do not acquire a trick name', () => {
  assert.equal(recognizeLanding({ ...tailPop, popEnd: undefined }), undefined);
  assert.equal(recognizeLanding({ ...tailPop, roll: turn / 2 }), undefined);
  assert.equal(recognizeLanding({ ...tailPop, roll: 2 * turn }), undefined);
  assert.equal(recognizeLanding({ ...tailPop, roll: turn, yaw: -Math.PI }), undefined);
  assert.equal(recognizeLanding({ ...tailPop, roll: turn, yaw: -turn }), '360 Flip');
});

test('stance and actual pop end are recognized separately', () => {
  assert.equal(recognizeLanding({ ...tailPop, popEnd: 'nose' }), 'Nollie');
  assert.equal(recognizeLanding({ ...tailPop, switch: true }), 'Switch Ollie');
  assert.equal(recognizeLanding({ ...tailPop, roll: turn }), 'Kickflip');
  assert.equal(recognizeLanding({ ...tailPop, roll: -turn, stance: 'goofy' }), 'Kickflip');
});

test('moving a pop inward reduces lift, and moving it off center changes roll', () => {
  const setup = { ...DEFAULT_BOARD_SETUP, surface: 'flatground' } as const;
  const tip = new BoardSimulation(SPAWN, DEFAULT_BOARD_TUNE, setup);
  const center = new BoardSimulation(SPAWN, DEFAULT_BOARD_TUNE, setup);
  const edge = new BoardSimulation(SPAWN, DEFAULT_BOARD_TUNE, setup);

  tip.step({ ...NEUTRAL_INPUT, pop: 0.8, contact: { x: -0.043, z: 0 } });
  center.step({ ...NEUTRAL_INPUT, pop: 0.8, contact: { x: -0.008, z: 0 } });
  edge.step({ ...NEUTRAL_INPUT, pop: 0.8, contact: { x: -0.043, z: 0.012 } });
  for (let tick = 0; tick < 8; tick++) {
    for (const board of [tip, center, edge]) board.step(NEUTRAL_INPUT);
  }
  assert.ok(tip.snapshot().y > center.snapshot().y + 0.01);
  assert.ok(tip.snapshot().pitch > center.snapshot().pitch);
  assert.ok(edge.snapshot().roll < -0.03);
});
