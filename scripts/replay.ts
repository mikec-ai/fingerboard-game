import { readFileSync } from 'node:fs';
import { isDeepStrictEqual } from 'node:util';
import { MAX_TRACE_TICKS, TICK_RATE } from '../src/contracts.ts';
import type { BoardInput } from '../src/contracts.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP, DEFAULT_BOARD_TUNE, TUNE_ID } from '../src/simulation.ts';
import type { ResetPosition } from '../src/simulation.ts';

const path = process.argv[2];
if (!path) {
  console.error('Usage: npm run replay -- path/to/attempt.json');
  process.exit(2);
}

const trace = JSON.parse(readFileSync(path, 'utf8'));
if (trace.schema !== 1 || trace.scene !== 'offcut-bench' || trace.tickRate !== TICK_RATE
    || !Array.isArray(trace.inputs) || trace.inputs.length > MAX_TRACE_TICKS
    || !Array.isArray(trace.events) || !trace.spawn) {
  throw new Error('This file is not a supported Offcut Bench trace.');
}

const spawn = trace.spawn as ResetPosition;
if (![spawn.x, spawn.z, spawn.yaw, spawn.speed].every(Number.isFinite)) {
  throw new Error('The replay spawn is invalid.');
}

const tuning = trace.boardTune ?? DEFAULT_BOARD_TUNE;
if (!Number.isFinite(tuning.truckTightness) || tuning.truckTightness < 0 || tuning.truckTightness > 1) {
  throw new Error('The replay truck setting is invalid.');
}

const setup = trace.boardSetup ?? DEFAULT_BOARD_SETUP;
if (!['bench', 'flatground'].includes(setup.surface) || !['regular', 'goofy'].includes(setup.stance)
    || typeof setup.switch !== 'boolean') {
  throw new Error('The replay board setup is invalid.');
}

const board = new BoardSimulation(spawn, tuning, setup);
const events = [];
for (const input of trace.inputs as BoardInput[]) {
  if (!input || ![input.push, input.steer, input.load, input.pop, input.flick].every(Number.isFinite)
      || typeof input.catch !== 'boolean'
      || (input.popEnd !== undefined && input.popEnd !== 'nose' && input.popEnd !== 'tail')
      || (input.contact !== undefined && (!input.contact
        || ![input.contact.x, input.contact.z].every(Number.isFinite)))) {
    throw new Error('The replay contains an invalid board input.');
  }
  events.push(...board.step(input));
}

const match = isDeepStrictEqual(events, trace.events);
console.log(JSON.stringify({
  build: trace.build,
  recordedTune: trace.tune,
  localTune: TUNE_ID,
  match,
  snapshot: board.snapshot(),
  events,
}, null, 2));
if (!match) process.exitCode = 1;
