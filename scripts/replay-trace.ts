import { MAX_TRACE_TICKS, TICK_RATE } from '../src/contracts.ts';
import type { BoardEvent, BoardInput, BoardSnapshot } from '../src/contracts.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP, DEFAULT_BOARD_TUNE, TUNE_ID, TUNE_VERSIONS } from '../src/simulation.ts';
import type { ResetPosition, TuneId } from '../src/simulation.ts';
import { measureAttempts } from './attempt-measurements.ts';

export function parseTrace(source: string) {
  const trace = JSON.parse(source);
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
        || (input.scoopContact !== undefined && (!input.scoopContact
          || ![input.scoopContact.x, input.scoopContact.z].every(Number.isFinite)))
        || (input.popEnd !== undefined && input.popEnd !== 'nose' && input.popEnd !== 'tail')
        || (input.contact !== undefined && (!input.contact
          || ![input.contact.x, input.contact.z].every(Number.isFinite)))
        || (input.flickContact !== undefined && (!input.flickContact
          || ![input.flickContact.x, input.flickContact.z].every(Number.isFinite)))
        || (input.catchContact !== undefined && (!input.catch || !input.catchContact
          || ![input.catchContact.x, input.catchContact.z].every(Number.isFinite)))
        || (input.guide !== undefined && (!input.guide
          || ![input.guide.x, input.guide.z, input.guide.strength].every(Number.isFinite)
          || input.guide.strength < 0 || input.guide.strength > 1))) {
      throw new Error('The replay contains an invalid board input.');
    }
  }
  return {
    build: trace.build as string,
    tune: trace.tune as string,
    frameTiming: trace.frameTiming as { frames: number; longestMs: number; over25Ms: number } | undefined,
    speedChanges: trace.speedChanges as Array<{ tick: number; speed: number }> | undefined,
    events: trace.events as BoardEvent[],
    spawn, tuning, setup, inputs,
  };
}

export function simulateTrace(
  trace: ReturnType<typeof parseTrace>,
  tune?: TuneId,
  observe?: (pose: Readonly<BoardSnapshot>) => void,
) {
  const version = tune ?? TUNE_VERSIONS.find(value => value === trace.tune) ?? TUNE_ID;
  return {
    version,
    ...measureAttempts(new BoardSimulation(trace.spawn, trace.tuning, trace.setup, version), trace.inputs, observe),
  };
}
