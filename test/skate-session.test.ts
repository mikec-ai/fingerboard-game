import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NEUTRAL_INPUT, TICK_RATE } from '../src/contracts.ts';
import { LINE_PRESETS } from '../src/line-route.ts';
import { BoardSimulation } from '../src/simulation.ts';
import { SkateSession } from '../src/skate-session.ts';

const identity = { build: 'test-build', setup: 'teak-34' };

test('auto line starts on a touch and exports its actual simulation inputs', () => {
  const session = new SkateSession(identity, 'left');
  session.selectLine(LINE_PRESETS[0], 'left');
  session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  assert.equal(session.current.tick, 0);
  assert.equal(Boolean(session.exportableTrace), false);

  const first = session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, true);
  assert.equal(first.started, true);
  for (let tick = 0; tick < 3 * TICK_RATE && !session.finished; tick++) {
    session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  }
  assert.equal(session.finished, true);

  const trace = session.exportableTrace;
  assert.ok(trace);
  assert.equal(trace.direction, 'left');
  assert.equal(trace.route?.id, 'tape');
  assert.ok(trace.inputs.some(({ push }) => push > 0.5));

  const replay = new BoardSimulation(trace.spawn, trace.boardTune);
  assert.deepEqual(trace.inputs.flatMap(input => replay.step(input)), trace.events);
  assert.deepEqual(replay.snapshot(), session.current);
});

test('flatground responds to lean and pop without forward travel', () => {
  const session = new SkateSession(identity, 'right', { flatgroundPace: 0 });
  const position = session.current;
  assert.equal(session.mode, 'flatground');
  for (let tick = 0; tick < 15; tick++) {
    session.step(NEUTRAL_INPUT, { ...NEUTRAL_INPUT, steer: 0.8 }, tick === 0);
  }
  assert.ok(session.current.roll < -0.02);
  const pop = session.step(NEUTRAL_INPUT, { ...NEUTRAL_INPUT, pop: 0.7 }, false);
  assert.equal(session.current.phase, 'rolling');
  assert.deepEqual(pop.events, []);
  const strike = session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  assert.deepEqual(strike.events.map(event => event.type), ['deck-strike']);
  const lift = session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  assert.deepEqual(lift.events.map(event => event.type), ['pop']);
  assert.equal(session.current.phase, 'airborne');

  for (let tick = 0; tick < TICK_RATE; tick++) session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  assert.equal(session.current.phase, 'rolling');
  assert.equal(session.current.x, position.x);
  assert.equal(session.current.z, position.z);
  assert.ok(session.exportableTrace?.inputs.every(({ push }) => push === 0));
  assert.equal(session.score, 100);
});

test('the line pace can change without changing the route or board tune', () => {
  const slow = new SkateSession(identity, 'right', { linePaceScale: 0.55 });
  const fast = new SkateSession(identity, 'right', { linePaceScale: 0.85 });
  for (const session of [slow, fast]) {
    session.selectLine(LINE_PRESETS[0], 'right');
    for (let tick = 0; tick < 90; tick++) session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, tick === 0);
  }
  assert.ok(fast.current.speed > slow.current.speed + 0.05);
  assert.deepEqual(fast.route, slow.route);
  assert.deepEqual(fast.exportableTrace?.boardTune, slow.exportableTrace?.boardTune);
  assert.equal(slow.exportableTrace?.paceScale, 0.55);
});

test('an explicitly selected physics tune survives a stance change and is exported', () => {
  const session = new SkateSession(identity, 'right', { tune: 'bench-10', flatgroundPace: 0 });
  session.setStance('goofy', true);
  session.step(NEUTRAL_INPUT, { ...NEUTRAL_INPUT, pop: 0.8, scoop: 0.9, flick: 0.85 }, true);
  for (let tick = 0; tick < TICK_RATE * 0.15; tick++) session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  const trace = session.exportableTrace;
  assert.ok(trace);
  assert.equal(session.tune, 'bench-10');
  assert.equal(trace.tune, session.tune);
  assert.equal(trace.boardSetup.stance, 'goofy');
  assert.equal(trace.boardSetup.switch, true);
  assert.ok(!trace.events.some(event => event.type === 'scoop'));

  const replay = new BoardSimulation(trace.spawn, trace.boardTune, trace.boardSetup, trace.tune);
  assert.deepEqual(trace.inputs.flatMap(input => replay.step(input)), trace.events);
  assert.deepEqual(replay.snapshot(), session.current);
});

test('a challenge retry preserves the timer and banked score while starting a fresh trace', () => {
  const session = new SkateSession(identity, 'right');
  session.reset('challenge');
  session.step({ ...NEUTRAL_INPUT, pop: 0.67 }, NEUTRAL_INPUT, false);
  for (let tick = 0; tick < TICK_RATE; tick++) session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  assert.equal(session.score, 100);

  for (let tick = 0; tick < 4 * TICK_RATE && !session.awaitingRetry; tick++) {
    session.step({ ...NEUTRAL_INPUT, push: 1 }, NEUTRAL_INPUT, false);
  }
  assert.equal(session.awaitingRetry, true);

  const remaining = session.challengeTicksLeft;
  const previousTrace = session.exportableTrace;
  assert.equal(session.retry(), 'restaged');
  assert.equal(session.challengeTicksLeft, remaining);
  assert.equal(session.score, 100);
  assert.equal(session.exportableTrace, previousTrace);
  assert.equal(session.current.tick, 0);
  assert.equal(session.awaitingRetry, false);

  session.step(NEUTRAL_INPUT, NEUTRAL_INPUT, false);
  assert.equal(session.challengeTicksLeft, remaining - 1);
  assert.equal(session.exportableTrace?.inputs.length, 1);
});
