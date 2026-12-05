import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NEUTRAL_INPUT, RAIL } from '../src/contracts.ts';
import type { BoardEvent, BoardInput } from '../src/contracts.ts';
import { BoardSimulation, SPAWN } from '../src/simulation.ts';

function play(board: BoardSimulation, inputs: readonly Partial<BoardInput>[]) {
  return inputs.flatMap((input) => board.step({ ...NEUTRAL_INPUT, ...input }));
}

function attempt(pop: number, flick: number, catchTick: number) {
  return Array.from({ length: 85 }, (_, tick): Partial<BoardInput> => {
    if (tick === 0) return { pop, flick };
    return tick === catchTick ? { catch: true } : {};
  });
}

const rollingSpawn = { ...SPAWN, x: -0.2, speed: 0.5 };

test('a level ollie catches, lands and retains its rolling speed', () => {
  const board = new BoardSimulation(rollingSpawn);
  const events = play(board, attempt(0.65, 0, 20));
  assert.deepEqual(events.map(({ type }) => type), ['pop', 'catch', 'land']);
  assert.equal(events[2].type === 'land' && events[2].trick, 'Ollie');
  assert.equal(board.snapshot().phase, 'rolling');
  assert.ok(board.snapshot().speed > 0.35);
});

test('the same kickflip flick can land with a catch and bail without it', () => {
  const board = new BoardSimulation(rollingSpawn);
  const caught = play(board, attempt(0.8, 0.83, 21));
  assert.equal(caught[2].type === 'land' && caught[2].trick, 'Kickflip');
  board.reset(rollingSpawn);
  const missed = play(board, attempt(0.8, 0.83, -1));
  assert.equal(missed[1].type === 'bail' && missed[1].reason, 'angle');
});

test('an aligned rail approach enters a grind and rolls off the end', () => {
  const board = new BoardSimulation({ ...SPAWN, x: -0.006, z: RAIL.z, speed: 0.49 });
  const events = play(board, attempt(0.75, 0, 19));
  assert.deepEqual(events.map(({ type }) => type), ['pop', 'catch', 'grind', 'land']);
  assert.equal(events[3].type === 'land' && events[3].trick, '50–50');
});

test('wheel contact with the side of a curb bails before the deck goes over it', () => {
  const board = new BoardSimulation({ ...SPAWN, x: 0.05, z: 0.108, speed: 0.45 });
  const events = play(board, [{}, {}, {}]);
  assert.equal(events[0].type === 'bail' && events[0].reason, 'curb');
  assert.ok(board.snapshot().x < 0.085);
});

test('reset and replay reproduce contact events and pose across batches', () => {
  const board = new BoardSimulation(rollingSpawn);
  const inputs = attempt(0.8, -0.83, 21);
  const expected = play(board, inputs);
  const pose = board.snapshot();
  board.reset(rollingSpawn);

  const batched: BoardEvent[] = [];
  for (let tick = 0; tick < inputs.length; tick += 3) {
    batched.push(...play(board, inputs.slice(tick, tick + 3)));
  }
  assert.deepEqual(batched, expected);
  assert.deepEqual(board.snapshot(), pose);
});

test('a front-finger flick can add rotation after the tail leaves the bench', () => {
  const board = new BoardSimulation(rollingSpawn);
  const inputs = attempt(0.95, 0, 30);
  inputs[7] = { flick: 0.95 };
  const events = play(board, inputs);
  assert.deepEqual(events.map(event => event.type), ['pop', 'catch', 'land']);
  assert.equal(events[2].type === 'land' && events[2].trick, 'Kickflip');
});

test('looser trucks turn and lean more under the same input', () => {
  const loose = new BoardSimulation(rollingSpawn, { truckTightness: 0 });
  const tight = new BoardSimulation(rollingSpawn, { truckTightness: 1 });
  const steer = Array.from({ length: 22 }, () => ({ steer: 0.8 }));
  play(loose, steer);
  play(tight, steer);
  assert.ok(loose.snapshot().yaw > tight.snapshot().yaw);
  assert.ok(Math.abs(loose.snapshot().roll) > Math.abs(tight.snapshot().roll));
});

test('a late catch can settle a nearly completed flip before landing', () => {
  const board = new BoardSimulation(rollingSpawn);
  const events = play(board, attempt(0.967, -0.936, 29));
  assert.deepEqual(events.map(event => event.type), ['pop', 'catch', 'land']);
  assert.equal(events[2].type === 'land' && events[2].trick, 'Heelflip');
});
