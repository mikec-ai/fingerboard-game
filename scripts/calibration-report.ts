import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { TICK_RATE } from '../src/contracts.ts';
import type { DeckContact, Stance, Trick, Wheel } from '../src/contracts.ts';
import { TUNE_ID } from '../src/simulation.ts';
import type { TuneId } from '../src/simulation.ts';
import { landingTick } from './attempt-measurements.ts';
import { parseTrace, simulateTrace } from './replay-trace.ts';

const REQUIRED_TRICKS = ['Ollie', 'Nollie', 'Kickflip'] as const;
const FLATGROUND_TRICKS: readonly Trick[] = [
  ...REQUIRED_TRICKS, 'Heelflip', '360 Flip', 'Switch Ollie', 'Switch Nollie',
  'Switch Kickflip', 'Switch Heelflip', 'Switch 360 Flip',
];
const LANDMARKS = ['strike', 'takeoff', 'apex', 'catch', 'landing'] as const;
const POP_PHASES = ['pivot', 'strike', 'takeoff'] as const;
const OPTIONAL_LANDMARKS = ['pivot', 'guide', 'flick', 'scoop'] as const;
const TIMED_CONTACTS = ['strike', 'scoop', 'flick', 'guide', 'apex', 'catch', 'landing'] as const;
const ORIENTATION_LANDMARKS = new Set(['takeoff', ...TIMED_CONTACTS]);
const ANGLES = ['pitchDegrees', 'rollDegrees', 'yawDegrees'] as const;
const WHEELS: readonly Wheel[] = ['tail-left', 'tail-right', 'nose-left', 'nose-right'];

type Interval = readonly [number, number];
type RequiredLandmark = typeof LANDMARKS[number];
type Landmark = 'takeoff' | typeof TIMED_CONTACTS[number];
type Angle = typeof ANGLES[number];
type FrameLabel = Interval | 'absent' | 'occluded';
type ContactBounds = { x: Interval; z: Interval };

interface Reference {
  id: string;
  split: 'fit' | 'held-out';
  session: string;
  source: string;
  permission: string;
  frameRate: number;
  captureTimesMs?: Record<number, number>;
  mmPerPixel: Interval;
  stance: Stance;
  switch: boolean;
  travel: 'left' | 'right' | 'stationary';
  popEnd: 'nose' | 'tail' | 'absent' | 'occluded';
  intended: Trick;
  recognized: Trick | null;
  frames: Record<RequiredLandmark, FrameLabel> & Partial<Record<typeof OPTIONAL_LANDMARKS[number], FrameLabel>>;
  apexPx?: Interval;
  popMm?: { x: Interval; z?: Interval };
  flickMm?: ContactBounds;
  catchMm?: ContactBounds;
  scoopMm?: ContactBounds;
  landingTravelMm?: ContactBounds;
  orientation: { at: Landmark; axis: Angle; degrees: Interval }[];
  wheels?: Wheel[];
  deckContact?: boolean;
  trace: string;
}

interface Corpus {
  schema: 1;
  kind: 'real' | 'synthetic';
  attempts: Reference[];
}

function interval(value: unknown): value is Interval {
  return Array.isArray(value) && value.length === 2 && value.every(Number.isFinite) && value[0] <= value[1];
}

function midpoint(range: Interval) {
  return (range[0] + range[1]) / 2;
}

function nonempty(value: unknown) {
  return typeof value === 'string' && value.trim().length > 0;
}

function parseCorpus(source: string): Corpus {
  const corpus = JSON.parse(source) as Corpus;
  assert(corpus?.schema === 1 && ['real', 'synthetic'].includes(corpus.kind)
    && Array.isArray(corpus.attempts) && corpus.attempts.length, 'Expected a nonempty schema-1 corpus.');
  const sessions = new Map<string, Reference['split']>();
  const ids = new Set<string>();
  for (const row of corpus.attempts) {
    assert(row && [row.id, row.session, row.source, row.permission, row.trace].every(nonempty),
      'Each reference needs an ID, session, source, permission, and trace path.');
    assert(!ids.has(row.id), `Duplicate reference ${row.id}.`);
    ids.add(row.id);
    assert(row.split === 'fit' || row.split === 'held-out', `${row.id}: invalid split.`);
    const split = sessions.get(row.session);
    assert(!split || split === row.split, `${row.id}: session ${row.session} is in both splits.`);
    sessions.set(row.session, row.split);
    assert(Number.isFinite(row.frameRate) && row.frameRate > 0
      && interval(row.mmPerPixel) && row.mmPerPixel[0] > 0, `${row.id}: invalid timebase or scale.`);
    assert(['regular', 'goofy'].includes(row.stance) && typeof row.switch === 'boolean'
      && ['left', 'right', 'stationary'].includes(row.travel)
      && ['nose', 'tail', 'absent', 'occluded'].includes(row.popEnd)
      && FLATGROUND_TRICKS.includes(row.intended)
      && (row.recognized === null || FLATGROUND_TRICKS.includes(row.recognized)),
    `${row.id}: invalid stance or trick label.`);
    for (const event of LANDMARKS) {
      const label = row.frames?.[event];
      if (label === 'absent' || label === 'occluded') continue;
      assert(interval(label) && label.every(Number.isSafeInteger) && label[0] >= 0,
        `${row.id}: invalid ${event} frame bounds.`);
    }
    const { pivot, strike, takeoff, guide, flick, scoop, apex, catch: caught, landing } = row.frames;
    for (const event of OPTIONAL_LANDMARKS) {
      const label = row.frames[event];
      assert(label === undefined || label === 'absent' || label === 'occluded'
        || (interval(label) && label.every(Number.isSafeInteger) && label[0] >= 0), `${row.id}: invalid ${event} frame bounds.`);
    }
    // A front finger can catch the board on either side of the apex.
    for (const [before, after] of [
      [pivot, strike], [pivot, takeoff], [strike, takeoff], [takeoff, guide], [takeoff, apex], [takeoff, caught],
      [apex, landing], [caught, landing], [guide, landing], [flick, landing], [scoop, landing],
    ]) {
      assert(!interval(before) || !interval(after) || before[0] <= after[1], `${row.id}: out-of-order landmarks.`);
    }
    if (row.captureTimesMs !== undefined) {
      assert(row.captureTimesMs && typeof row.captureTimesMs === 'object' && !Array.isArray(row.captureTimesMs),
        `${row.id}: captureTimesMs must map frame numbers to timestamps.`);
      const numbered = Object.values(row.frames).flatMap(label => interval(label) ? label : []);
      let precedingTime = -Infinity;
      for (const frame of [...new Set(numbered)].sort((a, b) => a - b)) {
        const time = row.captureTimesMs[frame];
        assert(Number.isFinite(time) && time > precedingTime,
          `${row.id}: missing or out-of-order acquisition timestamp for frame ${frame}.`);
        precedingTime = time;
      }
    }
    assert(row.apexPx === undefined || (interval(row.apexPx) && row.apexPx[0] > 0 && interval(row.frames.apex)),
      `${row.id}: invalid apex height or missing apex frame.`);
    assert(row.popMm === undefined || (row.popMm && interval(row.popMm.x)
      && (row.popMm.z === undefined || interval(row.popMm.z))), `${row.id}: invalid pop position.`);
    for (const [event, position] of [
      ['flick', row.flickMm], ['catch', row.catchMm], ['scoop', row.scoopMm], ['landing', row.landingTravelMm],
    ] as const) {
      assert(position === undefined || (position && interval(position.x)
        && interval(position.z) && interval(row.frames[event])), `${row.id}: invalid ${event} position or missing frame.`);
    }
    assert(row.recognized === null || (interval(row.frames.takeoff) && interval(row.frames.landing)
      && row.frames.landing[0] > row.frames.takeoff[1] && row.apexPx !== undefined),
    `${row.id}: recognized landings need measured takeoff, apex height, and landing.`);
    assert(Array.isArray(row.orientation)
      && row.orientation.every(label => label
        && ORIENTATION_LANDMARKS.has(label.at)
        && ANGLES.includes(label.axis)
        && interval(label.degrees) && interval(row.frames[label.at]))
      && new Set(row.orientation.map(({ at, axis }) => `${at}/${axis}`)).size === row.orientation.length,
    `${row.id}: invalid, missing, or duplicate orientation landmark.`);
    assert(row.wheels === undefined || (interval(row.frames.landing) && Array.isArray(row.wheels)
      && new Set(row.wheels).size === row.wheels.length
      && row.wheels.every(wheel => WHEELS.includes(wheel))), `${row.id}: invalid first-wheel labels.`);
    assert(row.deckContact === undefined || (typeof row.deckContact === 'boolean' && interval(row.frames.landing)),
      `${row.id}: invalid deck-contact label.`);
  }
  return corpus;
}

function measurement(reference: Interval, simulation: number | undefined, relative = false) {
  const expected = midpoint(reference);
  return {
    reference,
    simulation: simulation ?? null,
    error: simulation === undefined ? null
      : Math.abs(simulation - expected) * (relative ? 100 / expected : 1),
  };
}

function contactMeasurement(reference?: ContactBounds, point?: DeckContact) {
  if (!reference) return null;
  return {
    x: measurement(reference.x, point && point.x * 1000),
    z: measurement(reference.z, point && point.z * 1000),
  };
}

function comparePop(
  row: Reference,
  replay: ReturnType<typeof simulateTrace>,
  elapsedMs: (from: number, to: number) => number,
) {
  if (row.frames.pivot === undefined && row.popMm === undefined) return null;
  const inputs = replay.popDiagnostics.filter(reading => reading.type === 'input');
  assert(inputs.length <= 1, `${row.id}: pop comparison needs one snap per replay.`);
  const [input] = inputs;
  const ticks = {
    pivot: input?.pivotStarted ? input.tick : undefined,
    strike: replay.strikes[0]?.tick,
    takeoff: replay.attempts[0]?.takeoff.tick,
  };
  const phases = POP_PHASES.flatMap(at => {
    const label = row.frames[at];
    if (label === undefined) return [];
    const reference = interval(label) ? 'present' : label;
    const simulation = ticks[at] !== undefined;
    return [{ at, reference, simulation, match: reference === 'occluded' ? null : simulation === (reference === 'present') }];
  });
  const intervals = ([['pivot', 'strike'], ['strike', 'takeoff']] as const).flatMap(([from, to]) => {
    const start = row.frames[from];
    const end = row.frames[to];
    if (!interval(start) || !interval(end)) return [];
    const startTick = ticks[from];
    const endTick = ticks[to];
    return [{ from, to, ...measurement(
      [Math.max(0, elapsedMs(start[1], end[0])), elapsedMs(start[0], end[1])],
      startTick !== undefined && endTick !== undefined ? (endTick - startTick) * 1000 / TICK_RATE : undefined,
    ) }];
  });
  const point = input?.point;
  return {
    phases,
    intervals,
    contact: row.popMm ? {
      x: measurement(row.popMm.x, point && point.x * 1000),
      z: row.popMm.z ? measurement(row.popMm.z, point && point.z * 1000) : null,
    } : null,
  };
}

function compare(row: Reference, directory: string, tune: TuneId) {
  const path = resolve(directory, row.trace);
  const trace = parseTrace(readFileSync(path, 'utf8'));
  assert(trace.setup.surface === 'flatground' && trace.setup.stance === row.stance && trace.setup.switch === row.switch,
    `${row.id}: replay needs matching stance and a flatground setup.`);
  const replay = simulateTrace(trace, tune);
  assert(replay.attempts.length <= 1 && replay.events.filter(event => event.type === 'land' || event.type === 'bail').length <= 1,
    `${row.id}: supply one attempt per replay.`);
  const [attempt] = replay.attempts;
  const finish = replay.events.find(event => event.type === 'land' || event.type === 'bail');
  const result = finish?.type === 'land' ? finish.trick ?? null : null;
  const state = finish?.type ?? (attempt ? 'incomplete' : 'no takeoff');
  const landing = finish?.type === 'land';
  const touchdown = landing || finish?.ground ? attempt?.landing : undefined;
  const frameMs = 1000 / row.frameRate;
  const elapsedMs = (from: number, to: number) => row.captureTimesMs
    ? row.captureTimesMs[to] - row.captureTimesMs[from]
    : (to - from) * frameMs;
  const { takeoff, landing: touchDown } = row.frames;
  const airtime = interval(takeoff) && interval(touchDown) && touchDown[0] > takeoff[1]
    ? measurement([elapsedMs(takeoff[1], touchDown[0]), elapsedMs(takeoff[0], touchDown[1])],
      landing && touchdown && attempt ? (landingTick(touchdown) - attempt.takeoff.tick) * 1000 / TICK_RATE : undefined, true)
    : null;
  const apex = row.apexPx ? measurement(
    [row.apexPx[0] * row.mmPerPixel[0], row.apexPx[1] * row.mmPerPixel[1]],
    attempt?.apex.heightMm, true,
  ) : null;
  function poseAt(at: Landmark) {
    if (at === 'guide') return attempt?.guide?.first;
    if (at === 'strike') return attempt?.strike ?? replay.strikes[0];
    return at === 'landing' ? touchdown : attempt?.[at];
  }
  const timing = TIMED_CONTACTS.flatMap(at => {
    const frames = row.frames[at];
    if (!interval(takeoff) || !interval(frames)) return [];
    const pose = poseAt(at);
    const tick = at === 'landing' && touchdown ? landingTick(touchdown) : pose?.tick;
    return [{
      at,
      ...measurement([elapsedMs(takeoff[1], frames[0]), elapsedMs(takeoff[0], frames[1])],
        attempt && tick !== undefined ? (tick - attempt.takeoff.tick) * 1000 / TICK_RATE : undefined),
    }];
  });
  const orientation = row.orientation.map(({ at, axis, degrees }) => {
    return { at, axis, ...measurement(degrees, poseAt(at)?.[axis]) };
  });
  const actualWheels = finish?.ground?.wheels ?? (finish?.type === 'land' ? finish.wheels ?? [] : []);
  const wheelAgreement = row.wheels
    ? actualWheels.length === row.wheels.length && row.wheels.every(wheel => actualWheels.includes(wheel))
    : null;
  return {
    id: row.id, split: row.split, intended: row.intended, expected: row.recognized, result, state,
    timebase: row.captureTimesMs ? 'acquisition timestamps' : 'constant acquisition rate',
    stance: row.stance, switch: row.switch, travel: row.travel, popEnd: row.popEnd,
    matches: state !== 'incomplete' && result === row.recognized,
    namedMiss: row.recognized === null && result !== null,
    airtime, apex, timing, orientation,
    pop: comparePop(row, replay, elapsedMs),
    flickContact: contactMeasurement(row.flickMm, attempt?.flick?.result.contact),
    catchContact: contactMeasurement(row.catchMm, attempt?.catch?.result.contact),
    scoopContact: contactMeasurement(row.scoopMm, attempt?.scoop?.result.contact),
    landingTravel: row.landingTravelMm ? {
      x: measurement(row.landingTravelMm.x, touchdown?.forwardMm),
      z: measurement(row.landingTravelMm.z, touchdown?.lateralMm),
    } : null,
    firstWheels: row.wheels ? { reference: row.wheels, simulation: actualWheels, match: wheelAgreement } : null,
    deckContact: row.deckContact === undefined ? null : {
      reference: row.deckContact,
      simulation: finish?.ground?.deck ?? null,
      match: finish?.ground?.deck === row.deckContact,
    },
    inputHash: createHash('sha256').update(JSON.stringify([trace.spawn, trace.tuning, trace.setup, trace.inputs])).digest('hex'),
  };
}

function median(values: (number | null)[]) {
  if (!values.length || values.some(value => value === null)) return null;
  const ordered = (values as number[]).toSorted((a, b) => a - b);
  return (ordered[Math.floor((ordered.length - 1) / 2)] + ordered[Math.floor(ordered.length / 2)]) / 2;
}

export function reportCalibration(source: string, directory: string, tune: TuneId = TUNE_ID) {
  const corpus = parseCorpus(source);
  const attempts = corpus.attempts.map(row => compare(row, directory, tune));
  const heldOut = attempts.filter(row => row.split === 'held-out');
  const fitHashes = new Set(attempts.filter(row => row.split === 'fit').map(row => row.inputHash));
  assert(!heldOut.some(row => fitHashes.has(row.inputHash)), 'A frozen replay input is used in both splits.');
  const thresholds = { airtimePercent: 10, apexPercent: 10, orientationDegrees: 15 };
  const byTrick = Object.fromEntries([...new Set(heldOut.map(row => row.intended))].map(trick => {
    const group = heldOut.filter(row => row.intended === trick);
    return [trick, {
      attempts: group.length,
      correct: group.filter(row => row.matches).length,
      namedMisses: group.filter(row => row.namedMiss).length,
      outcomes: group.map(({ expected, result, state }) => ({ expected, result, state })),
    }];
  }));
  const metrics = REQUIRED_TRICKS.map(trick => {
    const rows = heldOut.filter(row => row.expected === trick && row.intended === trick);
    const airtimePercent = median(rows.map(row => row.airtime?.error ?? null));
    const apexPercent = median(rows.map(row => row.apex?.error ?? null));
    const orientationDegrees = median(rows.map(row => median(row.orientation.map(item => item.error))));
    const pass = airtimePercent !== null && airtimePercent <= thresholds.airtimePercent
      && apexPercent !== null && apexPercent <= thresholds.apexPercent
      && orientationDegrees !== null && orientationDegrees <= thresholds.orientationDegrees;
    return { trick, samples: rows.length, airtimePercent, apexPercent, orientationDegrees, pass };
  });
  const namedMisses = heldOut.filter(row => row.namedMiss).length;
  const missingRecognitionCases = REQUIRED_TRICKS.filter(trick => !heldOut.some(row => row.intended === trick && row.expected === null));
  return {
    kind: corpus.kind,
    tune,
    corpusHash: createHash('sha256').update(source).digest('hex'),
    thresholds, byTrick, metrics, namedMisses, missingRecognitionCases,
    passesPhysicsTargets: corpus.kind === 'real' && metrics.every(metric => metric.pass),
    passesMissCheck: corpus.kind === 'real' && namedMisses === 0 && missingRecognitionCases.length === 0
      && heldOut.every(row => row.state !== 'incomplete'),
    attempts,
  };
}
