import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { NEUTRAL_INPUT, STEP } from '../src/contracts.ts';
import type { BoardEvent, BoardInput } from '../src/contracts.ts';
import { FixedStepClock } from '../src/fixed-step-clock.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP } from '../src/simulation.ts';
import { measureAttempts } from '../scripts/attempt-measurements.ts';
import { parseTrace, simulateTrace } from '../scripts/replay-trace.ts';

const flatground = { ...DEFAULT_BOARD_SETUP, surface: 'flatground' } as const;

function recordedInputs(mirror = 1, scoop = 1, flick = 0.86): BoardInput[] {
  return Array.from({ length: 75 }, (_, tick) => ({
    ...NEUTRAL_INPUT,
    ...(tick === 0 ? { pop: 0.95, scoop: scoop * mirror, flick: flick * mirror, contact: { x: -0.040, z: 0 } } : {}),
    catch: tick === 27,
  }));
}

test('preloading the rear finger raises the nose before takeoff', () => {
  const board = new BoardSimulation(undefined, undefined, flatground);
  for (let tick = 0; tick < 10; tick++) board.step({ ...NEUTRAL_INPUT, load: 0.8 });
  const state = board.snapshot();
  assert.equal(state.phase, 'rolling');
  assert.ok(state.pitch > 0.07);
});

test('a held load and an inboard impulse do not launch the board', () => {
  const board = new BoardSimulation(undefined, undefined, flatground);
  const load = { ...NEUTRAL_INPUT, load: 1, contact: { x: -0.047, z: 0 } };
  const inputs = [
    ...Array.from({ length: 30 }, () => load),
    { ...NEUTRAL_INPUT, pop: 1, contact: { x: -0.020, z: 0 } },
    ...Array.from({ length: 30 }, () => NEUTRAL_INPUT),
  ];
  const { events, popDiagnostics } = measureAttempts(board, inputs);
  assert.deepEqual(events, []);
  assert.deepEqual(popDiagnostics.map(reading => reading.type), ['input']);
  const [inboard] = popDiagnostics;
  assert.ok(inboard.type === 'input' && !inboard.pivotStarted);
  assert.equal(inboard.lever, 0);
  assert.deepEqual(inboard.point, { x: -0.020, z: 0 });
  assert.equal(board.snapshot().phase, 'rolling');
  assert.ok(board.snapshot().pitch < 0.002);
});

test('a weak impulse at the tip is measured even when the pivot stalls before strike', () => {
  const board = new BoardSimulation(undefined, undefined, flatground);
  const pop = { ...NEUTRAL_INPUT, pop: 0.12, contact: { x: -0.043, z: 0 } };
  const { events, popDiagnostics } = measureAttempts(board, [pop, ...Array.from({ length: 40 }, () => NEUTRAL_INPUT)]);
  assert.deepEqual(events, []);
  assert.deepEqual(popDiagnostics.map(reading => reading.type), ['input', 'pivot-stalled']);
  const [input, stall] = popDiagnostics;
  assert.ok(input.type === 'input' && input.pivotStarted && input.lever > 0);
  assert.ok(stall.tick > input.tick);
});

test('both kick profiles produce a strike before wheel and deck separation', () => {
  for (const end of ['nose', 'tail'] as const) {
    const board = new BoardSimulation(undefined, undefined, flatground);
    const pop = { ...NEUTRAL_INPUT, pop: 0.80, popEnd: end, contact: { x: end === 'nose' ? 0.043 : -0.043, z: 0 } };
    const { attempts, events, popDiagnostics } = measureAttempts(board, [pop, ...Array.from({ length: 100 }, () => NEUTRAL_INPUT)]);
    assert.deepEqual(events.map(event => event.type), ['deck-strike', 'pop', 'land']);
    const [{ strike, takeoff, landing }] = attempts;
    assert.ok(strike && strike.tick < takeoff.tick);
    assert.equal(strike.result.end, end);
    assert.ok(strike.result.speed > 0 && strike.result.impulsePerMass > 0);
    assert.ok(takeoff.heightMm > strike.heightMm);
    assert.equal(Math.sign(strike.pitchDegrees), end === 'tail' ? 1 : -1);
    assert.equal(landing?.result.type === 'land' && landing.result.trick, end === 'tail' ? 'Ollie' : 'Nollie');
    assert.deepEqual(popDiagnostics.map(reading => reading.type), ['input', 'strike', 'separation']);
    const [input, impact, separation] = popDiagnostics;
    assert.ok(input.type === 'input' && impact.type === 'strike' && separation.type === 'separation');
    assert.ok(input.tick < impact.tick);
    assert.equal(impact.tick, strike.tick);
    assert.equal(impact.impulsePerMass, strike.result.impulsePerMass);
    assert.equal(Math.sign(impact.momentArm), end === 'tail' ? -1 : 1);
    assert.equal(separation.tick, takeoff.tick);
    assert.ok(separation.airborne && separation.clearance > 0);
  }
});

test('strike speed changes smoothly when the strike moves to an earlier tick', () => {
  function strikeAt(x: number, tune: 'bench-12' | 'bench-13') {
    const board = new BoardSimulation(undefined, undefined, flatground, tune);
    const pop = { ...NEUTRAL_INPUT, pop: 1, contact: { x, z: 0 } };
    const { strikes } = measureAttempts(board, [pop, NEUTRAL_INPUT, NEUTRAL_INPUT]);
    assert.ok(strikes[0]);
    return strikes[0].result;
  }

  const contacts = Array.from({ length: 50 }, (_, index) => -0.039 - index * 0.0001);
  for (const tune of ['bench-12', 'bench-13'] as const) {
    const strikes = contacts.map(x => strikeAt(x, tune));
    const earlier = strikes.findIndex((strike, index) => index > 0 && strike.tick < strikes[index - 1].tick);
    assert.ok(earlier > 0);
    const jump = strikes[earlier].speed - strikes[earlier - 1].speed;
    if (tune === 'bench-12') assert.ok(jump > 0.3);
    else assert.ok(jump > 0 && jump < 0.025);
  }
});

test('guiding at the end of the deck has more leverage than guiding near its center', () => {
  function attempt(x?: number, z = 0) {
    const board = new BoardSimulation(undefined, undefined, flatground);
    const inputs = Array.from({ length: 90 }, (_, tick): BoardInput => ({
      ...NEUTRAL_INPUT,
      ...(tick === 0 ? { pop: 0.8 } : {}),
      ...(x !== undefined && tick >= 5 && tick < 14 ? { guide: { x, z, strength: 0.7 } } : {}),
    }));
    return measureAttempts(board, inputs).attempts[0];
  }
  const free = attempt();
  const center = attempt(0.009);
  const end = attempt(0.036);
  const heel = attempt(0.036, 0.007);
  const toe = attempt(0.036, -0.007);
  assert.deepEqual(end.takeoff, free.takeoff);
  assert.equal(end.guide?.ticks, 9);
  assert.equal(end.guide?.impulsePerMass, center.guide?.impulsePerMass);
  assert.ok(center.peaks.pitchDegrees < free.peaks.pitchDegrees);
  assert.ok(end.guide && center.guide && end.guide.last.pitchDegrees < center.guide.last.pitchDegrees);
  assert.ok(end.apex.pitchDegrees < center.apex.pitchDegrees);
  assert.ok(end.apex.heightMm < free.apex.heightMm);
  assert.ok(heel.peaks.rollDegrees > 5);
  assert.equal(heel.peaks.rollDegrees, -toe.peaks.rollDegrees);
});

test('scoop, flick and catch generate a measured 360 landing in either stance', () => {
  for (const { stance, switchActive, mirror, trick } of [
    { stance: 'regular', switchActive: false, mirror: 1, trick: '360 Flip' },
    { stance: 'goofy', switchActive: false, mirror: -1, trick: '360 Flip' },
    { stance: 'regular', switchActive: true, mirror: -1, trick: 'Switch 360 Flip' },
  ] as const) {
    const board = new BoardSimulation(undefined, undefined, { ...flatground, stance, switch: switchActive });
    const { attempts } = measureAttempts(board, recordedInputs(mirror));
    const landing = attempts[0].landing;
    assert.ok(attempts[0].catch);
    assert.ok(landing?.result.type === 'land');
    assert.equal(landing.result.trick, trick);
    assert.ok(landing.result.wheels?.length);
    assert.ok(Math.abs(landing.rollDegrees - 360 * mirror) < 47);
    assert.ok(Math.abs(landing.yawDegrees + 360 * mirror) < 40);
  }
});

test('an incomplete scoop or a scoop without a flip does not earn a 360', () => {
  for (const inputs of [recordedInputs(1, 0), recordedInputs(1, 0.45), recordedInputs(1, 1, 0)]) {
    const board = new BoardSimulation(undefined, undefined, flatground);
    const { events } = measureAttempts(board, inputs);
    assert.ok(events.some(event => event.type === 'land' || event.type === 'bail'));
    assert.ok(events.every(event => event.type !== 'land' || event.trick !== '360 Flip'));
  }
});

test('a deck-first flip miss reports the impact without a trick name', () => {
  const board = new BoardSimulation(undefined, undefined, flatground);
  const inputs = [{ ...NEUTRAL_INPUT, pop: 0.8, flick: 0.32 }, ...Array.from({ length: 90 }, () => NEUTRAL_INPUT)];
  const { attempts } = measureAttempts(board, inputs);
  const impact = attempts[0].landing?.result;
  assert.equal(impact?.type, 'bail');
  assert.ok(impact.ground?.deck);
  assert.deepEqual(impact.ground.wheels, []);
  assert.ok(impact.ground.fraction > 0 && impact.ground.fraction < 1);
  assert.ok(!('trick' in impact));
});

test('the flick at the raised nose has more leverage than the same swipe inboard', () => {
  function attempt(x: number, direction = 1) {
    const board = new BoardSimulation(undefined, undefined, flatground);
    const inputs = Array.from({ length: 90 }, (_, tick) => ({
      ...NEUTRAL_INPUT,
      ...(tick === 0 ? { pop: 0.8, flick: direction * 0.83, flickContact: { x, z: 0 } } : {}),
      catch: tick === 21,
    }));
    return measureAttempts(board, inputs).attempts[0];
  }
  const nose = attempt(0.040);
  const inboard = attempt(0.018);
  const heel = attempt(0.040, -1);
  assert.ok(nose.flick && inboard.flick && heel.flick);
  assert.equal(nose.flick.tick, nose.takeoff.tick);
  assert.ok(nose.flick.result.rollRateDelta > inboard.flick.result.rollRateDelta);
  assert.equal(nose.flick.result.rollRateDelta, -heel.flick.result.rollRateDelta);
  assert.equal(nose.landing?.result.type === 'land' && nose.landing.result.trick, 'Kickflip');
  assert.equal(heel.landing?.result.type === 'land' && heel.landing.result.trick, 'Heelflip');
  assert.ok(nose.peaks.rollDegrees > inboard.peaks.rollDegrees);
});

test('a touch catch takes effect at the tapped point and never queues an underside tap', () => {
  function attempt(tapTick: number, z = 0) {
    const board = new BoardSimulation(undefined, undefined, flatground);
    const inputs = Array.from({ length: 90 }, (_, tick) => ({
      ...NEUTRAL_INPUT,
      ...(tick === 0 ? { pop: 0.8, flick: 0.83 } : {}),
      ...(tick === tapTick ? { catch: true, catchContact: { x: 0, z } } : {}),
    }));
    return measureAttempts(board, inputs).attempts[0];
  }
  const underneath = attempt(19);
  assert.equal(underneath.catch, undefined);
  assert.equal(underneath.landing?.result.type, 'bail');

  const early = attempt(4);
  assert.equal(early.catch?.tick, 5);
  assert.equal(early.landing?.result.type === 'land' && early.landing.result.trick, 'Ollie');

  const center = attempt(27);
  const rail = attempt(27, 0.014);
  assert.equal(center.catch?.tick, 28);
  assert.equal(rail.catch?.tick, 28);
  assert.equal(rail.catch?.result.contact?.z, 0.014);
  assert.ok(center.catch?.result.rollRateDelta && rail.catch?.result.rollRateDelta);
  assert.ok(rail.catch.result.rollRateDelta < center.catch.result.rollRateDelta);
  assert.equal(center.landing?.result.type === 'land' && center.landing.result.trick, 'Kickflip');
});

test('moving a recorded 360 catch earlier leaves the yaw incomplete', () => {
  const trace = parseTrace(readFileSync(new URL('./fixtures/catch-contact-quarter.json', import.meta.url), 'utf8'));
  const catchIndex = trace.inputs.findIndex(input => input.catchContact !== undefined);
  const catchContact = trace.inputs[catchIndex].catchContact;
  const inputs = trace.inputs.map((input, index) => {
    if (index === catchIndex - 2) return { ...input, catch: true, catchContact };
    if (index === catchIndex) return { ...input, catch: false, catchContact: undefined };
    return input;
  });
  const [early] = simulateTrace({ ...trace, inputs }).attempts;
  const [late] = simulateTrace(trace).attempts;
  assert.ok(early.landing?.result.type === 'land' && late.landing?.result.type === 'land');
  assert.equal(early.catch?.tick, catchIndex - 1);
  assert.equal(early.landing.result.trick, undefined);
  assert.equal(late.landing.result.trick, '360 Flip');
  assert.ok(Math.abs(early.landing.yawDegrees) < Math.abs(late.landing.yawDegrees));
});

test('scoop leverage changes spin while the airborne board follows its launch velocity', () => {
  function launch(x: number) {
    const board = new BoardSimulation({ x: 0, z: 0, yaw: Math.PI / 2, speed: 0.15 }, undefined, flatground);
    const input = { ...NEUTRAL_INPUT, pop: 0.8, scoop: 1, scoopContact: { x, z: 0 } };
    const events = [...board.step(input)];
    for (let tick = 0; tick < 8 && board.snapshot().phase !== 'airborne'; tick++) {
      events.push(...board.step(NEUTRAL_INPUT));
    }
    const event = events.find(event => event.type === 'scoop');
    assert.ok(event);
    const initial = board.snapshot();
    let earlier = initial;
    for (let tick = 0; tick < 10; tick++) {
      board.step(NEUTRAL_INPUT);
      const pose = board.snapshot();
      assert.equal(pose.phase, 'airborne');
      assert.ok(Math.abs(pose.x - earlier.x + event.lateralLaunchSpeed * STEP) < 1e-10);
      assert.ok(Math.abs(pose.z - earlier.z - initial.speed * STEP) < 1e-10);
      earlier = pose;
    }
    return { spin: event.yawRateDelta, side: event.lateralLaunchSpeed, pose: earlier };
  }
  const tip = launch(-0.044);
  const inboard = launch(-0.020);
  assert.ok(tip.spin < inboard.spin && inboard.spin < 0);
  assert.equal(tip.side, inboard.side);
  assert.equal(tip.pose.x, inboard.pose.x);
  assert.equal(tip.pose.z, inboard.pose.z);
  assert.notEqual(tip.pose.yaw, inboard.pose.yaw);
});

test('identical tick inputs retain the same poses and outcomes across frame times and speed settings', () => {
  const inputs = recordedInputs();
  const baselineBoard = new BoardSimulation(undefined, undefined, flatground);
  const baseline = inputs.map(input => ({ events: baselineBoard.step(input), pose: baselineBoard.snapshot() }));
  for (const rate of [0.25, 0.5, 1]) {
    for (const cadence of [[1 / 30], [1 / 144], [1 / 60, 1 / 144, 1 / 35]]) {
      const board = new BoardSimulation(undefined, undefined, flatground);
      const clock = new FixedStepClock();
      const checkpoints: Array<{ events: readonly BoardEvent[]; pose: ReturnType<BoardSimulation['snapshot']> }> = [];
      for (let frame = 0; frame < 1000 && checkpoints.length < inputs.length; frame++) {
        const fraction = clock.advance(cadence[frame % cadence.length], rate, () => {
          if (checkpoints.length === inputs.length) return;
          checkpoints.push({ events: board.step(inputs[checkpoints.length]), pose: board.snapshot() });
        });
        assert.ok(fraction >= 0 && fraction < 1);
      }
      assert.deepEqual(checkpoints, baseline);
    }
  }
});
