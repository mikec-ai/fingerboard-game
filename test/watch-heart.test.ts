import { relay } from '../src/watch/heart/relay.ts';
import { bearing } from '../src/watch/heart/bearing.ts';
import assert from 'node:assert/strict';
import test from 'node:test';
import * as T from 'three';
import { keeper } from '../src/watch/heart/keeper.ts';
import { Performance, score } from '../src/watch/heart/score.ts';
import { setCamera, shot, stone, workshop } from '../src/watch/heart/camera.ts';
import { movement } from '../src/watch/world/movement.ts';

test('one timed release at tool contact across refresh rates, including a dropped frame', () => {
  for (const rate of [4, 24, 30, 60, 90, 120]) {
    const show = new Performance();
    let fired = 0;
    for (let i = 0; i < rate * 16; i++) {
      if (show.advance(1 / rate)) {
        fired++;
        assert.ok(show.chamber);
        assert.ok(show.time >= 9.01 && show.time < 9.01 + 1 / rate + 1e-7);
        assert.ok(show.state.press > 0.93);
      }
    }
    assert.equal(fired, 1);
    assert.equal(show.state.turns, 1);
    assert.ok(show.finished);
    assert.equal(show.time, 15);
    assert.ok(!show.chamber);
  }
});

test('taking over cancels a future cue and preserves an in-flight release', () => {
  const early = new Performance(score.dive + 1);
  early.work();
  assert.ok(!early.advance(30));
  assert.equal(early.state.turns, 0);
  assert.ok(early.chamber);
  const midway = new Performance(score.reach + 0.3);
  midway.touch();
  assert.ok(midway.advance(0.37));
  assert.equal(midway.state.press, 1);
  assert.ok(!midway.advance(0.1));
  assert.ok(midway.chamber && !midway.playing);
  assert.equal(new Performance(score.town).advance(1), false);
});

test('rapid taps cannot queue extra teeth, a second settled stroke adds one', () => {
  const ruby = new Performance(0, true);
  const keeperModel = keeper();
  assert.equal(ruby.canFollow, false);
  for (let i = 0; i < 3; i++) {
    ruby.touch();
    assert.equal(ruby.state.turns, i);
    assert.ok(!ruby.advance(0.65));
    assert.equal(ruby.canFollow, false);
    ruby.touch();
    assert.ok(ruby.advance(0.02));
    const { seconds, press, impulse } = ruby.state;
    keeperModel.update(seconds, press, impulse);
    const tip = keeperModel.group.getObjectByName('Ruby contact')!;
    assert.ok(tip.getWorldPosition(new T.Vector3()).distanceTo(new T.Vector3(0.38, 0.94, 0)) < 1e-7);
    ruby.touch();
    assert.ok(!ruby.advance(1.1));
    assert.equal(ruby.state.turns, i + 1);
    assert.equal(ruby.canFollow, true);
  }
});

test('the jewel stays within reach on both phone orientations and desktop', () => {
  for (const aspect of [320 / 568, 390 / 844, 844 / 390, 16 / 9, 1]) {
    const camera = new T.PerspectiveCamera(32, aspect);
    const check = () => {
      const v = stone.clone().project(camera);
      assert.ok(Math.abs(v.x) < 0.91 && Math.abs(v.y) < 0.7 && Math.abs(v.z) < 1, v.toArray().join());
    };
    setCamera(camera, workshop(aspect), true);
    check();
    for (let i = 0; i <= 900; i++) {
      const t = i / 60;
      const inside = t >= score.dive && t < score.town;
      const view = shot(movement, aspect, t);
      setCamera(camera, view, inside);
      assert.ok(camera.near > 0 && camera.far > view.distance);
      assert.ok(camera.matrixWorld.elements.every(Number.isFinite));
      if (inside) check();
    }
  }
});

test('both silhouettes fit at the instant of contact even on a narrow phone', () => {
  const model = keeper(),
    jewel = bearing();
  const pose = new Performance(9.04).state;
  model.update(pose.seconds, pose.press, pose.impulse);
  jewel.update(pose.seconds, pose.turns, pose.press, pose.impulse);
  const camera = new T.PerspectiveCamera(32);
  const point = new T.Vector3(),
    projection = new T.Matrix4();
  for (const [w, h] of [
    [320, 568],
    [390, 844],
    [430, 932],
    [768, 1024],
    [844, 390],
    [1280, 720],
  ]) {
    camera.aspect = w / h;
    setCamera(camera, shot(movement, camera.aspect, 9.04), true);
    for (const { group } of [model, jewel]) {
      group.updateMatrixWorld();
      let extent = 0;
      group.traverse((mesh) => {
        if (!(mesh instanceof T.Mesh)) return;
        projection
          .multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
          .multiply(mesh.matrixWorld);
        const attr = mesh.geometry.getAttribute('position');
        for (let i = 0; i < attr.count; i++) {
          point.fromBufferAttribute(attr, i).applyMatrix4(projection);
          extent = Math.max(extent, Math.abs(point.x), Math.abs(point.y));
        }
      });
      assert.ok(extent > 0 && extent < 1, w + 'px crops ' + group.name);
    }
  }
});

test('the lamp nearest the bridge leads the response and exiting restores ordinary light', () => {
  const lamps = [8, 4, 1, 6].map((x) => {
    const bulb = new T.Sprite();
    bulb.position.x = x;
    return bulb;
  });
  const scene = new T.Scene();
  const pulse = relay(scene, new T.Vector3(), lamps, new T.Texture());
  pulse(0.5);
  assert.ok(scene.children.some((s) => s.visible));
  assert.ok(lamps.every((lamp) => lamp.scale.x < 1));
  pulse(1.01);
  assert.deepEqual(
    lamps.map((lamp) => lamp.scale.x > 1),
    [false, false, true, false],
  );
  pulse(2.5);
  assert.ok(lamps.every((lamp) => lamp.scale.x > 2));
  pulse();
  assert.ok(lamps.every((lamp) => lamp.scale.x === 1.67));
  assert.ok(!scene.children.some((s) => s.visible));
});
