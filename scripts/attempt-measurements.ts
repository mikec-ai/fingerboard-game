import { RIDE_HEIGHT, TICK_RATE } from '../src/contracts.ts';
import type { BoardEvent, BoardInput, BoardSnapshot } from '../src/contracts.ts';
import type { BoardSimulation, PopDiagnostic } from '../src/simulation.ts';

type Landing = Extract<BoardEvent, { type: 'land' | 'bail' }>;
type Strike = Landmark & { result: Extract<BoardEvent, { type: 'deck-strike' }> };
type Flick = Landmark & { result: Extract<BoardEvent, { type: 'flick' }> };
type Catch = Landmark & { result: Extract<BoardEvent, { type: 'catch' }> };
type Scoop = Landmark & { result: Extract<BoardEvent, { type: 'scoop' }> };

interface Landmark {
  tick: number;
  heightMm: number;
  forwardMm: number;
  lateralMm: number;
  pitchDegrees: number;
  rollDegrees: number;
  yawDegrees: number;
}

interface Attempt {
  strike?: Strike;
  takeoff: Landmark;
  apex: Landmark;
  peaks: Pick<Landmark, 'pitchDegrees' | 'rollDegrees' | 'yawDegrees'>;
  catch?: Catch;
  flick?: Flick;
  scoop?: Scoop;
  guide?: { first: Landmark; last: Landmark; ticks: number; impulsePerMass: number };
  landing?: Landmark & { result: Landing };
}

function angleDelta(from: number, to: number) {
  return Math.atan2(Math.sin(to - from), Math.cos(to - from));
}

const degrees = (radians: number) => Math.round(radians * 1800 / Math.PI) / 10;
const signedPeak = (current: number, next: number) => Math.abs(next) > Math.abs(current) ? next : current;

export function landingTick(landing: NonNullable<Attempt['landing']>) {
  return landing.tick - 1 + (landing.result.ground?.fraction ?? 1);
}

export function measureAttempts(
  board: BoardSimulation,
  inputs: readonly Readonly<BoardInput>[],
  observe?: (pose: Readonly<BoardSnapshot>) => void,
) {
  const attempts: Attempt[] = [];
  const events: BoardEvent[] = [];
  const strikes: Strike[] = [];
  const popDiagnostics: PopDiagnostic[] = [];
  const reportPop = (reading: PopDiagnostic) => popDiagnostics.push(reading);
  let previous = board.snapshot();
  let attempt: Attempt | undefined;
  let lastStrike: Strike | undefined;
  let startingY = 0;
  let launchPose = previous;
  let accumulatedRoll = 0;
  let accumulatedYaw = 0;

  function mark(pose: BoardSnapshot): Landmark {
    const dx = pose.x - launchPose.x;
    const dz = pose.z - launchPose.z;
    const sin = Math.sin(launchPose.yaw);
    const cos = Math.cos(launchPose.yaw);
    return {
      tick: pose.tick,
      heightMm: Math.round((pose.y - startingY) * 1000),
      forwardMm: Math.round((dx * cos + dz * sin) * 1000),
      lateralMm: Math.round((-dx * sin + dz * cos) * 1000),
      pitchDegrees: degrees(pose.pitch),
      rollDegrees: degrees(accumulatedRoll),
      yawDegrees: degrees(accumulatedYaw),
    };
  }

  for (const input of inputs) {
    const tickEvents = board.step(input, reportPop);
    const current = board.snapshot();
    observe?.(current);
    events.push(...tickEvents);
    const hit = tickEvents.find(event => event.type === 'deck-strike');
    if (hit) {
      launchPose = current;
      startingY = RIDE_HEIGHT;
      accumulatedRoll = 0;
      accumulatedYaw = 0;
      lastStrike = { ...mark(current), result: hit };
      strikes.push(lastStrike);
    }
    const pop = tickEvents.find(event => event.type === 'pop');
    const flick = tickEvents.find(event => event.type === 'flick');
    const scoop = tickEvents.find(event => event.type === 'scoop');
    const caught = tickEvents.find(event => event.type === 'catch');
    if (pop) {
      startingY = pop.fromStrike ? RIDE_HEIGHT : previous.y;
      launchPose = current;
      accumulatedRoll = 0;
      accumulatedYaw = 0;
      const takeoff = mark(current);
      attempt = {
        ...(pop.fromStrike && lastStrike ? { strike: lastStrike } : {}),
        takeoff,
        ...(flick ? { flick: { ...takeoff, result: flick } } : {}),
        ...(scoop ? { scoop: { ...takeoff, result: scoop } } : {}),
        apex: takeoff,
        peaks: { pitchDegrees: takeoff.pitchDegrees, rollDegrees: 0, yawDegrees: 0 },
      };
      attempts.push(attempt);
    } else if (attempt) {
      const incomingCatchPose = caught?.contact ? mark(previous) : undefined;
      accumulatedRoll += angleDelta(previous.roll, current.roll);
      accumulatedYaw += angleDelta(previous.yaw, current.yaw);
      const landmark = mark(current);
      if (flick) attempt.flick = { ...landmark, result: flick };
      if (landmark.heightMm > attempt.apex.heightMm) attempt.apex = landmark;
      attempt.peaks.pitchDegrees = signedPeak(attempt.peaks.pitchDegrees, landmark.pitchDegrees);
      attempt.peaks.rollDegrees = signedPeak(attempt.peaks.rollDegrees, landmark.rollDegrees);
      attempt.peaks.yawDegrees = signedPeak(attempt.peaks.yawDegrees, landmark.yawDegrees);
      if (caught) attempt.catch = { ...(incomingCatchPose ?? landmark), tick: caught.tick, result: caught };
      const guide = tickEvents.find(event => event.type === 'guide');
      if (guide) {
        attempt.guide ??= { first: landmark, last: landmark, ticks: 0, impulsePerMass: 0 };
        attempt.guide.last = landmark;
        attempt.guide.ticks += 1;
        attempt.guide.impulsePerMass += guide.impulsePerMass;
      }
      const result = tickEvents.find(event => event.type === 'land' || event.type === 'bail');
      if (result) {
        attempt.landing = { ...landmark, result };
        attempt = undefined;
      }
    }
    previous = current;
  }

  return {
    events,
    snapshot: previous,
    strikes,
    popDiagnostics,
    attempts: attempts.map(attempt => ({
      ...attempt,
      ...(attempt.strike ? { strikeToTakeoffMs: (attempt.takeoff.tick - attempt.strike.tick) * 1000 / TICK_RATE } : {}),
      airtimeMs: attempt.landing ? Math.round((landingTick(attempt.landing) - attempt.takeoff.tick) * 1000 / TICK_RATE) : null,
    })),
  };
}
