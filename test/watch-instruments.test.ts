import assert from 'node:assert/strict';
import test from 'node:test';
import { Crown, Regulator, beatRate } from '../src/watch/ramble/instruments/action.ts';
import { mainspring, service } from '../src/watch/mechanism/service.ts';

function sample(crown: Crown, angle: number) {
  const a = (angle * Math.PI) / 180;
  crown.sample(100 * Math.cos(a), 100 * Math.sin(a), 16);
}

test('the winding ring crosses the angular seam, taking three real winding strokes at any sampling rate', () => {
  for (const step of [5, 12, 30, 90, 120]) {
    const crown = new Crown();
    const power = mainspring();
    const crew = service([], false, power);
    const strokes: number[] = [];
    for (let angle = 0; angle <= 720; angle += step) {
      const before = crown.clicks;
      sample(crown, angle + 173);
      if (crown.clicks !== before) {
        strokes.push(angle);
        crew.wind();
      }
    }
    assert.deepEqual(
      strokes,
      [120, 240, 360].map((stop) => Math.ceil(stop / step) * step),
    );
    assert.ok(crown.done);
    assert.equal(power.winding, 12);
  }
});

test('the pawl protects stored turns against reverse motion, a new grip and crossing the hub', () => {
  const crown = new Crown();
  for (let a = 0; a >= -360; a -= 15) sample(crown, a);
  assert.ok(crown.fraction < 1e-8);
  for (let a = 0; a <= 125; a += 5) sample(crown, a);
  sample(crown, 61);
  assert.equal(crown.clicks, 1);
  crown.release();
  sample(crown, 179);
  crown.sample(2, 2, 16);
  sample(crown, 0);
  assert.equal(crown.clicks, 1);
  assert.ok(Math.abs(crown.fraction - 1 / 3) < 1e-8);
  for (let i = 0; i < 100; i++) {
    sample(crown, 3);
    sample(crown, 0);
  }
  assert.equal(crown.clicks, 1);
});

test('keyboard steps have the same end stop as a single complete turn', () => {
  const crown = new Crown();
  for (let i = 1; i <= 14; i++) {
    crown.rotate(Math.PI / 6);
    assert.equal(crown.clicks, Math.min(3, Math.floor(i / 4)));
    assert.equal(crown.done, i >= 12);
  }
});

test('the regulator moves from slow to fast and must stay in tune for three consecutive beats', () => {
  const dial = new Regulator();
  assert.equal(dial.deviation, -1);
  dial.set(60);
  assert.ok(dial.deviation < 0 && dial.deviation > -0.1);
  dial.set(68);
  dial.advance(2.9 / beatRate);
  assert.equal(dial.beats, 2);
  dial.set(78);
  assert.ok(dial.deviation > 0);
  dial.advance(100);
  assert.equal(dial.beats, 0);
  dial.set(64);
  dial.advance(1 / beatRate);
  dial.set(72);
  dial.advance(2 / beatRate);
  assert.ok(dial.done);
  dial.set(0);
  assert.equal(dial.deviation, 0);
});

test('the balance settles identically on low and high refresh screens', () => {
  for (const rate of [12, 30, 60, 90, 120]) {
    const dial = new Regulator();
    dial.set(68);
    const frames = Math.ceil((3 * rate) / beatRate);
    for (let i = 1; i < frames; i++) dial.advance(1 / rate);
    assert.equal(dial.done, false);
    dial.advance(1 / rate);
    assert.equal(dial.done, true);
  }
});
