import { readFileSync } from 'node:fs';
import { isDeepStrictEqual } from 'node:util';
import { MAX_TRACE_TICKS, TICK_RATE } from '../src/contracts.ts';
import type { BoardInput } from '../src/contracts.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP, DEFAULT_BOARD_TUNE, PREVIOUS_TUNE_ID, TUNE_ID } from '../src/simulation.ts';
import type { ResetPosition } from '../src/simulation.ts';
import { measureAttempts } from './attempt-measurements.ts';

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

const inputs = trace.inputs as BoardInput[];
for (const input of inputs) {
  if (!input || ![input.push, input.steer, input.load, input.pop, input.flick].every(Number.isFinite)
      || typeof input.catch !== 'boolean'
      || (input.scoop !== undefined && (!Number.isFinite(input.scoop) || Math.abs(input.scoop) > 1))
      || (input.popEnd !== undefined && input.popEnd !== 'nose' && input.popEnd !== 'tail')
      || (input.contact !== undefined && (!input.contact
        || ![input.contact.x, input.contact.z].every(Number.isFinite)))) {
    throw new Error('The replay contains an invalid board input.');
  }
}

const version = trace.tune === PREVIOUS_TUNE_ID ? PREVIOUS_TUNE_ID : TUNE_ID;
const { events, snapshot, attempts, strikes } = measureAttempts(new BoardSimulation(spawn, tuning, setup, version), inputs);
// Older traces did not include wheel-contact estimates. Compare the fields
// those traces recorded while printing the complete measurements.
const comparable = events.map((event, index) => {
  if (event.type !== 'land' || !trace.events[index] || Object.hasOwn(trace.events[index], 'wheels')) return event;
  const { wheels: _wheels, ...legacy } = event;
  return legacy;
});
const match = isDeepStrictEqual(JSON.parse(JSON.stringify(comparable)), trace.events);
console.log(JSON.stringify({
  build: trace.build,
  recordedTune: trace.tune,
  localTune: version,
  match,
  snapshot,
  strikes,
  attempts,
  events,
}, null, 2));
if (!match) process.exitCode = 1;
