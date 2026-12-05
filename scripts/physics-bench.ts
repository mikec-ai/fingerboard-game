import { NEUTRAL_INPUT, TICK_RATE } from '../src/contracts.ts';
import type { BoardInput } from '../src/contracts.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP, DEFAULT_BOARD_TUNE, TUNE_ID } from '../src/simulation.ts';
import { measureAttempts } from './attempt-measurements.ts';

interface Probe {
  name: string;
  pop: Partial<BoardInput>;
  guide?: BoardInput['guide'];
  catchTick?: number;
  catchContact?: BoardInput['catchContact'];
  switch?: boolean;
}

const probes: readonly Probe[] = [
  { name: 'tail-tip', pop: { pop: 0.8, contact: { x: -0.043, z: 0 } } },
  { name: 'guided-tail-tip', pop: { pop: 0.8, contact: { x: -0.043, z: 0 } },
    guide: { x: 0.036, z: 0, strength: 0.7 } },
  { name: 'inboard-tail', pop: { pop: 0.8, contact: { x: -0.008, z: 0 } } },
  { name: 'weak-tail-tip', pop: { pop: 0.12, contact: { x: -0.043, z: 0 } } },
  { name: 'off-center-tail', pop: { pop: 0.8, contact: { x: -0.043, z: 0.012 } } },
  { name: 'nose-pop', pop: { pop: 0.8, popEnd: 'nose', contact: { x: 0.041, z: 0 } } },
  { name: 'switch-tail', pop: { pop: 0.8, contact: { x: -0.043, z: 0 } }, switch: true },
  { name: 'caught-flip', pop: { pop: 0.8, flick: 0.83 }, catchTick: 21 },
  { name: 'grip-caught-flip', pop: { pop: 0.8, flick: 0.83 }, catchTick: 27, catchContact: { x: 0, z: 0 } },
  { name: 'underside-tap', pop: { pop: 0.8, flick: 0.83 }, catchTick: 19, catchContact: { x: 0, z: 0 } },
  { name: 'nose-flick', pop: { pop: 0.8, flick: 0.83, flickContact: { x: 0.040, z: 0 } }, catchTick: 21 },
  { name: 'inboard-flick', pop: { pop: 0.8, flick: 0.83, flickContact: { x: 0.018, z: 0 } }, catchTick: 21 },
  { name: 'uncaught-flip', pop: { pop: 0.8, flick: 0.83 } },
  { name: 'partial-flip', pop: { pop: 0.8, flick: 0.32 } },
  { name: 'scoop-and-flick', pop: { pop: 0.95, scoop: 1, flick: 0.86, contact: { x: -0.040, z: 0 } }, catchTick: 27 },
  { name: 'insufficient-scoop', pop: { pop: 0.95, scoop: 0.45, flick: 0.86, contact: { x: -0.040, z: 0 } }, catchTick: 27 },
];

function measure(probe: Probe) {
  const board = new BoardSimulation(undefined, DEFAULT_BOARD_TUNE, {
    ...DEFAULT_BOARD_SETUP, surface: 'flatground', switch: probe.switch ?? false,
  });
  const inputs = Array.from({ length: TICK_RATE }, (_, tick) => ({
    ...NEUTRAL_INPUT,
    ...(tick === 0 ? probe.pop : {}),
    ...(probe.guide && tick >= 5 && tick < 14 ? { guide: probe.guide } : {}),
    catch: tick === probe.catchTick,
    ...(tick === probe.catchTick && probe.catchContact ? { catchContact: probe.catchContact } : {}),
  }));
  const { attempts, events, strikes, popDiagnostics } = measureAttempts(board, inputs);
  const attempt = attempts[0];
  const landed = attempt?.landing?.result;

  return {
    probe: probe.name,
    popDiagnostics,
    strike: strikes[0],
    strikeToTakeoffMs: attempt?.strikeToTakeoffMs,
    guide: attempt?.guide,
    flick: attempt?.flick,
    scoop: attempt?.scoop,
    catch: attempt?.catch,
    apexMm: attempt?.apex.heightMm,
    airMs: attempt?.airtimeMs,
    peakPitchDeg: attempt?.peaks.pitchDegrees,
    peakRollDeg: attempt?.peaks.rollDegrees,
    peakYawDeg: attempt?.peaks.yawDegrees,
    forwardMm: attempt?.landing?.forwardMm,
    lateralMm: attempt?.landing?.lateralMm,
    firstWheels: landed?.ground?.wheels ?? (landed?.type === 'land' ? landed.wheels : undefined),
    contact: landed?.ground,
    outcome: landed?.type === 'land' ? (landed.trick ?? 'unnamed landing')
      : (landed?.reason ?? (attempt ? 'incomplete' : 'no takeoff')),
    events: events.map(({ type }) => type),
  };
}

console.log(JSON.stringify({ data: 'synthetic input probes', tune: TUNE_ID, tickRate: TICK_RATE, results: probes.map(measure) }, null, 2));
