import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NEUTRAL_INPUT, TICK_RATE } from '../src/contracts.ts';
import { LINE_PRESETS, lineComplete, linePush, lineSpawn } from '../src/line-route.ts';
import { BoardSimulation } from '../src/simulation.ts';

test('automatic push carries the board through Tape Lane without steering', () => {
  const route = LINE_PRESETS[0];
  const board = new BoardSimulation(lineSpawn(route));
  for (let tick = 0; tick < 4 * TICK_RATE && !lineComplete(route, board.snapshot()); tick++) {
    board.step({ ...NEUTRAL_INPUT, push: linePush(route, board.snapshot().speed) });
  }
  assert.ok(lineComplete(route, board.snapshot()));
  assert.equal(board.snapshot().z, route.start.z);
  assert.ok(board.snapshot().speed <= route.pace + 0.01);
});

test('a custom diagonal stages the board facing the finish', () => {
  const route = {
    id: 'custom', name: 'Custom line', start: { x: -0.38, z: -0.16 },
    finish: { x: 0.12, z: 0.02 }, pace: 0.4,
  };
  const board = new BoardSimulation(lineSpawn(route));
  for (let tick = 0; tick < 4 * TICK_RATE && !lineComplete(route, board.snapshot()); tick++) {
    board.step({ ...NEUTRAL_INPUT, push: linePush(route, board.snapshot().speed) });
  }
  assert.ok(lineComplete(route, board.snapshot()));
  assert.ok(Math.abs(board.snapshot().z - route.finish.z) < 0.01);
});
