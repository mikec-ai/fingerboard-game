import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NEUTRAL_INPUT } from '../src/contracts.ts';
import type { BoardEvent, BoardInput } from '../src/contracts.ts';
import { FixedStepClock } from '../src/fixed-step-clock.ts';
import { BoardSimulation, DEFAULT_BOARD_SETUP } from '../src/simulation.ts';
import { measureAttempts } from '../scripts/attempt-measurements.ts';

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
