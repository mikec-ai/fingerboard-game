import { NEUTRAL_INPUT, TICK_RATE } from '../src/contracts.ts';
import type { BoardEvent, BoardInput } from '../src/contracts.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP, DEFAULT_BOARD_TUNE, TUNE_ID } from '../src/simulation.ts';

interface Probe {
  name: string;
  pop: Partial<BoardInput>;
  catchTick?: number;
  switch?: boolean;
}

const probes: readonly Probe[] = [
  { name: 'tail-tip', pop: { pop: 0.8, contact: { x: -0.043, z: 0 } } },
  { name: 'inboard-tail', pop: { pop: 0.8, contact: { x: -0.008, z: 0 } } },
  { name: 'off-center-tail', pop: { pop: 0.8, contact: { x: -0.043, z: 0.012 } } },
  { name: 'nose-pop', pop: { pop: 0.8, popEnd: 'nose', contact: { x: 0.041, z: 0 } } },
  { name: 'switch-tail', pop: { pop: 0.8, contact: { x: -0.043, z: 0 } }, switch: true },
  { name: 'caught-flip', pop: { pop: 0.8, flick: 0.83 }, catchTick: 21 },
  { name: 'uncaught-flip', pop: { pop: 0.8, flick: 0.83 } },
  { name: 'partial-flip', pop: { pop: 0.8, flick: 0.32 } },
];

const degrees = (radians: number) => Math.round(radians * 1800 / Math.PI) / 10;

function measure(probe: Probe) {
  const board = new BoardSimulation(undefined, DEFAULT_BOARD_TUNE, {
    ...DEFAULT_BOARD_SETUP, surface: 'flatground', switch: probe.switch ?? false,
  });
  const startY = board.snapshot().y;
  let maxHeight = 0;
  let maxPitch = 0;
  let maxRoll = 0;
  let landed: Extract<BoardEvent, { type: 'land' | 'bail' }> | undefined;
  const events: string[] = [];

  for (let tick = 0; tick < TICK_RATE && !landed; tick++) {
    const changes = tick === 0 ? probe.pop : tick === probe.catchTick ? { catch: true } : {};
    const result = board.step({ ...NEUTRAL_INPUT, ...changes });
    const pose = board.snapshot();
    maxHeight = Math.max(maxHeight, pose.y - startY);
    maxPitch = Math.abs(pose.pitch) > Math.abs(maxPitch) ? pose.pitch : maxPitch;
    maxRoll = Math.abs(pose.roll) > Math.abs(maxRoll) ? pose.roll : maxRoll;
    events.push(...result.map(({ type }) => type));
    landed = result.find(event => event.type === 'land' || event.type === 'bail');
  }

  return {
    probe: probe.name,
    apexMm: Math.round(maxHeight * 1000),
    airMs: landed ? Math.round((landed.tick - 1) / TICK_RATE * 1000) : null,
    peakPitchDeg: degrees(maxPitch),
    peakRollDeg: degrees(maxRoll),
    outcome: landed?.type === 'land' ? (landed.trick ?? 'unnamed landing') : (landed?.reason ?? 'incomplete'),
    events,
  };
}

console.log(JSON.stringify({ data: 'synthetic input probes', tune: TUNE_ID, tickRate: TICK_RATE, results: probes.map(measure) }, null, 2));
