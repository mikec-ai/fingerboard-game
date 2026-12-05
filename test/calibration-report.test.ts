import assert from 'node:assert/strict';
import { mkdtempDisposableSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { test } from 'node:test';
import { NEUTRAL_INPUT, TICK_RATE } from '../src/contracts.ts';
import { reportCalibration } from '../scripts/calibration-report.ts';

const directory = fileURLToPath(new URL('./fixtures/', import.meta.url));

const corpus = JSON.parse(readFileSync(new URL('./fixtures/calibration-synthetic.json', import.meta.url), 'utf8'));
const [reference] = corpus.attempts;

function score(attempts: unknown[]) {
  return reportCalibration(JSON.stringify({ ...corpus, attempts }), directory, 'bench-12');
}

test('calibration compares independent frame intervals, pose, and wheel contact from a replay', () => {
  const report = score([reference]);
  const [attempt] = report.attempts;
  assert.equal(attempt.state, 'land');
  assert.equal(attempt.result, '360 Flip');
  assert.ok(attempt.airtime && attempt.airtime.simulation !== null);
  assert.ok(attempt.airtime.reference[0] < attempt.airtime.simulation && attempt.airtime.reference[1] > attempt.airtime.simulation);
  assert.ok(attempt.airtime.error !== null);
  assert.ok(Math.abs(attempt.airtime.error - Math.abs(attempt.airtime.simulation - 325) * 100 / 325) < 1e-10);
  assert.ok(attempt.apex && attempt.apex.error !== null && attempt.apex.error < 0.1);
  assert.ok(attempt.orientation[0].error !== null && attempt.orientation[0].error < 0.01);
  assert.equal(attempt.firstWheels?.match, true);
  assert.deepEqual(attempt.deckContact, { reference: false, simulation: false, match: true });
  const flick = attempt.timing.find(item => item.at === 'flick');
  assert.ok(flick && flick.simulation === 0 && flick.error === 0);
  const contact = attempt.flickContact;
  assert.ok(contact && contact.x.error !== null && contact.x.error < 0.5);
  assert.ok(contact.z.error !== null && contact.z.error < 0.5);
  const caught = attempt.catchContact;
  assert.ok(caught && caught.x.error !== null && caught.x.error < 0.5);
  assert.ok(caught.z.error !== null && caught.z.error < 0.5);
  const scoop = attempt.scoopContact;
  assert.ok(scoop && scoop.x.error !== null && scoop.x.error < 0.5);
  assert.ok(scoop.z.error !== null && scoop.z.error < 0.5);
  assert.equal(attempt.landingTravel?.x.error, 0);
  assert.equal(attempt.landingTravel?.z.error, 0);
  assert.equal(report.byTrick['360 Flip'].correct, 1);
  assert.equal(report.passesPhysicsTargets, false);
  assert.equal(report.passesMissCheck, false);
});

test('a trick named on a labeled miss counts as a false positive', () => {
  const report = score([{ ...reference, recognized: null }]);
  assert.equal(report.namedMisses, 1);
  assert.equal(report.byTrick['360 Flip'].correct, 0);
  assert.equal(report.passesMissCheck, false);
});

test('calibration rejects sessions and frozen inputs that cross the held-out split', () => {
  const fit = { ...reference, id: 'fit', split: 'fit' };
  assert.throws(() => score([fit, reference]), /session .* is in both splits/);
  assert.throws(() => score([{ ...fit, session: 'separate-session' }, reference]), /input is used in both splits/);
});

test('frame validation permits a catch before apex and rejects a catch before takeoff', () => {
  assert.doesNotThrow(() => score([{ ...reference, frames: { ...reference.frames, catch: [130, 130] } }]));
  assert.throws(() => score([{ ...reference, frames: { ...reference.frames, catch: [96, 97] } }]), /out-of-order/);
});

test('calibration uses acquisition timestamps when adjacent frame durations differ', () => {
  const captureTimesMs = {
    96: 985,
    98: 994,
    99: 998,
    101: 1007,
    135: 1143,
    137: 1151,
    151: 1208,
    153: 1220,
    177: 1316,
    179: 1326,
  };
  const [attempt] = score([{ ...reference, captureTimesMs }]).attempts;
  assert.deepEqual(attempt.airtime?.reference, [309, 328]);
  assert.deepEqual(attempt.timing.find(event => event.at === 'strike')?.reference, [-13, -4]);
  assert.deepEqual(attempt.timing.find(event => event.at === 'catch')?.reference, [201, 222]);
  assert.deepEqual(attempt.pop?.intervals.map(interval => interval.reference), [[9, 9], [4, 13]]);
  assert.deepEqual(attempt.pop?.intervals.map(interval => interval.simulation), [1000 / TICK_RATE, 1000 / TICK_RATE]);
  assert.ok(attempt.pop?.phases.every(phase => phase.match));
  assert.ok(attempt.pop?.contact && attempt.pop.contact.x.error !== null && attempt.pop.contact.x.error < 0.01);
  assert.equal(attempt.pop.contact.z, null);
  assert.throws(() => score([{ ...reference, captureTimesMs: { ...captureTimesMs, 101: undefined } }]),
    /missing or out-of-order acquisition timestamp for frame 101/);
  assert.throws(() => score([{ ...reference, captureTimesMs: { ...captureTimesMs, 101: 997 } }]),
    /missing or out-of-order acquisition timestamp for frame 101/);
});

test('a visible pivot on a grounded miss is scored without a takeoff time', () => {
  using scratch = mkdtempDisposableSync(join(tmpdir(), 'offcut-grounded-'));
  const trace = {
    schema: 1, scene: 'offcut-bench', tickRate: TICK_RATE,
    spawn: { x: 0, z: 0, yaw: 0, speed: 0 },
    boardSetup: { surface: 'flatground', stance: 'regular', switch: false },
    inputs: [
      { ...NEUTRAL_INPUT, pop: 0.12, contact: { x: -0.043, z: 0 } },
      ...Array.from({ length: 40 }, () => NEUTRAL_INPUT),
    ],
    events: [],
  };
  writeFileSync(join(scratch.path, 'weak.json'), JSON.stringify(trace));

  const row = {
    ...reference,
    intended: 'Ollie', recognized: null, trace: 'weak.json',
    frames: { pivot: [95, 96], strike: 'occluded', takeoff: 'absent', apex: 'absent', catch: 'absent', landing: 'absent' },
    popMm: { x: [-43.5, -42.5] },
    orientation: [],
    apexPx: undefined, flickMm: undefined, catchMm: undefined, scoopMm: undefined,
    wheels: undefined, deckContact: undefined, landingTravelMm: undefined,
  };
  const [attempt] = reportCalibration(JSON.stringify({ ...corpus, attempts: [row] }), scratch.path).attempts;
  assert.equal(attempt.state, 'no takeoff');
  assert.equal(attempt.airtime, null);
  assert.deepEqual(attempt.pop?.phases, [
    { at: 'pivot', reference: 'present', simulation: true, match: true },
    { at: 'strike', reference: 'occluded', simulation: false, match: null },
    { at: 'takeoff', reference: 'absent', simulation: false, match: true },
  ]);
  assert.equal(attempt.pop?.contact?.x.error, 0);
});

test('calibration can compare the start of a front-finger guide', () => {
  const [attempt] = score([{
    ...reference,
    id: 'synthetic-guide',
    intended: 'Ollie',
    recognized: 'Ollie',
    frames: { ...reference.frames, pivot: undefined, scoop: 'absent', flick: 'absent', guide: [104, 104], catch: 'absent' },
    popMm: undefined,
    flickMm: undefined,
    catchMm: undefined,
    scoopMm: undefined,
    landingTravelMm: undefined,
    orientation: [{ at: 'guide', axis: 'pitchDegrees', degrees: [59.5, 60.5] }],
    trace: 'guide-touch-quarter.json',
  }]).attempts;
  const guide = attempt.timing.find(item => item.at === 'guide');
  assert.ok(guide && guide.error === 0);
  assert.equal(attempt.orientation[0].error, 0);
});
