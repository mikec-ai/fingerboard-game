import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { test } from 'node:test';
import { reportCalibration } from '../scripts/calibration-report.ts';

const directory = fileURLToPath(new URL('./fixtures/', import.meta.url));

const corpus = JSON.parse(readFileSync(new URL('./fixtures/calibration-synthetic.json', import.meta.url), 'utf8'));
const [reference] = corpus.attempts;

function score(attempts: unknown[]) {
  return reportCalibration(JSON.stringify({ ...corpus, attempts }), directory);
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
  assert.throws(() => score([{ ...reference, captureTimesMs: { ...captureTimesMs, 101: undefined } }]),
    /missing or out-of-order acquisition timestamp for frame 101/);
  assert.throws(() => score([{ ...reference, captureTimesMs: { ...captureTimesMs, 101: 997 } }]),
    /missing or out-of-order acquisition timestamp for frame 101/);
});

test('calibration can compare the start of a front-finger guide', () => {
  const [attempt] = score([{
    ...reference,
    id: 'synthetic-guide',
    intended: 'Ollie',
    recognized: 'Ollie',
    frames: { ...reference.frames, scoop: 'absent', flick: 'absent', guide: [104, 104], catch: 'absent' },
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
