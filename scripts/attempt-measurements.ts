import { TICK_RATE } from '../src/contracts.ts';
import type { BoardEvent, BoardInput, BoardSnapshot } from '../src/contracts.ts';
import type { BoardSimulation } from '../src/simulation.ts';

type Landing = Extract<BoardEvent, { type: 'land' | 'bail' }>;

interface Landmark {
  tick: number;
  heightMm: number;
  pitchDegrees: number;
  rollDegrees: number;
  yawDegrees: number;
}

interface Attempt {
  takeoff: Landmark;
  apex: Landmark;
  peaks: Pick<Landmark, 'pitchDegrees' | 'rollDegrees' | 'yawDegrees'>;
  catch?: Landmark;
  landing?: Landmark & { result: Landing };
}

function angleDelta(from: number, to: number) {
  return Math.atan2(Math.sin(to - from), Math.cos(to - from));
}

const degrees = (radians: number) => Math.round(radians * 1800 / Math.PI) / 10;
const signedPeak = (current: number, next: number) => Math.abs(next) > Math.abs(current) ? next : current;

export function measureAttempts(board: BoardSimulation, inputs: readonly Readonly<BoardInput>[]) {
  const attempts: Attempt[] = [];
  const events: BoardEvent[] = [];
  let previous = board.snapshot();
  let attempt: Attempt | undefined;
  let startingY = 0;
  let accumulatedRoll = 0;
  let accumulatedYaw = 0;

  function mark(pose: BoardSnapshot): Landmark {
    return {
      tick: pose.tick,
      heightMm: Math.round((pose.y - startingY) * 1000),
      pitchDegrees: degrees(pose.pitch),
      rollDegrees: degrees(accumulatedRoll),
      yawDegrees: degrees(accumulatedYaw),
    };
  }

  for (const input of inputs) {
    const tickEvents = board.step(input);
    const current = board.snapshot();
    events.push(...tickEvents);
    if (tickEvents.some(event => event.type === 'pop')) {
      startingY = previous.y;
      accumulatedRoll = 0;
      accumulatedYaw = 0;
      const takeoff = mark(current);
      attempt = {
        takeoff,
        apex: takeoff,
        peaks: { pitchDegrees: takeoff.pitchDegrees, rollDegrees: 0, yawDegrees: 0 },
      };
      attempts.push(attempt);
    } else if (attempt) {
      accumulatedRoll += angleDelta(previous.roll, current.roll);
      accumulatedYaw += angleDelta(previous.yaw, current.yaw);
      const landmark = mark(current);
      if (landmark.heightMm > attempt.apex.heightMm) attempt.apex = landmark;
      attempt.peaks.pitchDegrees = signedPeak(attempt.peaks.pitchDegrees, landmark.pitchDegrees);
      attempt.peaks.rollDegrees = signedPeak(attempt.peaks.rollDegrees, landmark.rollDegrees);
      attempt.peaks.yawDegrees = signedPeak(attempt.peaks.yawDegrees, landmark.yawDegrees);
      if (tickEvents.some(event => event.type === 'catch')) attempt.catch = landmark;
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
    attempts: attempts.map(attempt => ({
      ...attempt,
      airtimeMs: attempt.landing ? Math.round((attempt.landing.tick - attempt.takeoff.tick) * 1000 / TICK_RATE) : null,
    })),
  };
}
