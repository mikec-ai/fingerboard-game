import assert from 'node:assert/strict';
import { chromium } from 'playwright';

// Run against a Vite build or a published watch. watch-touch.mjs checks
// actual pixels. Here we measure the camera the game sends to the GPU.
const url = process.env.WATCH_URL || 'http://localhost:3015/watch/';
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH,
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
});

function instrumentCamera() {
  const gl = WebGL2RenderingContext.prototype;
  const location = gl.getUniformLocation;
  const matrix = gl.uniformMatrix4fv;
  const uniforms = new WeakMap();
  const programs = new WeakMap();
  const use = gl.useProgram;
  let current;
  gl.useProgram = function (program) {
    current = program;
    return use.call(this, program);
  };
  gl.getUniformLocation = function (program, name) {
    const result = location.call(this, program, name);
    if (result && (name === 'projectionMatrix' || name === 'viewMatrix')) {
      uniforms.set(result, { program, name });
    }
    return result;
  };
  gl.uniformMatrix4fv = function (loc, transpose, value) {
    const uniform = uniforms.get(loc);
    if (uniform) {
      let pose = programs.get(uniform.program);
      if (!pose) {
        pose = {};
        programs.set(uniform.program, pose);
      }
      pose[uniform.name === 'projectionMatrix' ? 'projection' : 'view'] = [...value];
    }
    return matrix.call(this, loc, transpose, value);
  };
  // Exercise the complete event and camera paths without software rasterization.
  for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced']) {
    gl[name] = () => {
      // Three caches uniforms per shader. When a room closes, the previous
      // outdoor view may be reused without another matrix upload.
      const pose = programs.get(current);
      if (pose?.view && pose.projection?.[11] === -1) window.watchPose = pose;
    };
  }
  const raf = window.requestAnimationFrame;
  let time = 1;
  window.requestAnimationFrame = (callback) => raf(() => callback((time += window.tickStep ?? 250)));
}

// Unproject a screen point onto the watch face using the rigid view transform.
function ground({ view: v, projection: p }, x = 0.5, y = 0.5) {
  const rotate = (a, b, c) => [0, 4, 8].map((i) => a * v[i] + b * v[i + 1] + c * v[i + 2]);
  const eye = rotate(-v[12], -v[13], -v[14]);
  const ray = rotate((2 * x - 1) / p[0], (1 - 2 * y) / p[5], -1);
  return [0, 2].map((i) => eye[i] - (ray[i] * eye[1]) / ray[1]);
}

const delta = (a, b) => Math.max(...a.map((n, i) => Math.abs(n - b[i])));
const errors = [];

async function run(width, height) {
  const viewport = { width, height };
  const page = await browser.newPage({ viewport, hasTouch: true, isMobile: true });
  page.setDefaultTimeout(120000);
  const cdp = await page.context().newCDPSession(page);
  page.on('pageerror', (error) => errors.push(error.message));
  await page.addInitScript(instrumentCamera);
  await page.goto(url);
  await page.waitForFunction(() => document.body.dataset.ready === 'true' && window.watchPose);
  await page.evaluate(() => document.getElementById('pause').click());

  const pose = () =>
    page.evaluate(async () => {
      // Let ease-out settle before comparing camera transforms.
      for (let i = 0; i < 7; i++) await new Promise(requestAnimationFrame);
      return window.watchPose;
    });
  // Start on the exposed movement, clear of roofs and the portrait HUD.
  const x = Math.round(width / 2) + 102,
    y = Math.round(height * 0.51);
  const touch = (type, ...points) =>
    cdp.send('Input.dispatchTouchEvent', {
      type,
      touchPoints: points.map(([id, x]) => ({ id, x, y })),
    });
  function check(what, value, limit) {
    const label = width + 'px ' + what + ' ' + value.toFixed(4);
    console.log(label);
    if (!(value <= limit)) errors.push(label + ' exceeds ' + limit);
  }
  async function tap(selector) {
    const { x, y, hit } = await page.evaluate((sel) => {
      const button = document.querySelector(sel);
      const r = button.getBoundingClientRect();
      const x = r.left + r.width / 2,
        y = r.top + r.height / 2;
      const target = document.elementFromPoint(x, y);
      return {
        x,
        y,
        hit: button.contains(target) ? 'ok' : target?.id || target?.tagName || 'outside viewport',
      };
    }, selector);
    assert.equal(hit, 'ok', width + 'px ' + selector + ' at ' + x + ', ' + y + ' hit ' + hit);
    await page.touchscreen.tap(x, y);
  }
  const home = await pose();
  await touch('touchStart', [1, x - 90]);
  await touch('touchMove', [1, x - 40]);
  await touch('touchMove', [1, x]);
  await touch('touchEnd');
  const orbit = await pose();
  assert.ok(delta(home.view, orbit.view) > 0.05, 'Drag should move the camera');
  const sky = width < height ? [54, 205] : [78, 152];
  assert.equal(await page.evaluate(([a, b]) => document.elementFromPoint(a, b)?.id, sky), 'world');
  await page.touchscreen.tap(...sky);
  const beforePinch = await pose();
  check('sky tap drift', delta(orbit.view, beforePinch.view), 0.01);

  await touch('touchStart', [1, x - 34], [2, x + 34]);
  await touch('touchMove', [1, x - 49], [2, x + 49]);
  await touch('touchMove', [1, x - 80], [2, x + 80]);
  const pinch = await pose();
  check('pinch depth ratio', pinch.view[14] / beforePinch.view[14], 0.78);
  const anchor = (camera, offset = 0) => ground(camera, (x + offset) / width, y / height);
  check('pinch anchor drift', delta(anchor(pinch), anchor(beforePinch)), 0.15);

  // The same point should now track both fingers moving in parallel.
  await touch('touchMove', [1, x - 102], [2, x + 58]);
  const pan = await pose();
  check('pan anchor drift', delta(anchor(pan, -22), anchor(beforePinch)), 0.15);

  // Leave contact 1 on the glass and continue with it after lifting contact 2.
  await touch('touchEnd', [2, x + 58]);
  check('one finger lifted', delta((await pose()).view, pan.view), 0.01);
  await touch('touchMove', [1, x - 100]);
  check('remaining finger drift', delta((await pose()).view, pan.view), 0.01);
  await touch('touchEnd');
  const lifted = await pose();
  check('both fingers lifted', delta(lifted.view, pan.view), 0.01);

  await touch('touchStart', [1, x]);
  await touch('touchCancel');
  const cancelled = await pose();
  check('cancel drift', delta(cancelled.view, lifted.view), 0.01);

  // A change in browser chrome should preserve where we are looking.
  await page.setViewportSize({ width, height: height - 59 });
  const resized = await pose();
  check('resize rotation drift', delta(resized.view.slice(0, 12), cancelled.view), 0.001);
  check('resize focus drift', delta(ground(resized), ground(cancelled)), 0.05);
  check('resize depth change', Math.abs(1 - resized.view[14] / cancelled.view[14]), 0.01);

  await page.setViewportSize(viewport);
  await pose();
  await touch('touchStart', [1, x - 64]);
  await touch('touchMove', [1, x - 33]);
  await touch('touchMove', [1, x]);
  await touch('touchEnd');
  const recovered = await pose();
  assert.ok(delta(recovered.view.slice(0, 12), resized.view) > 0.05, 'Drag should recover after cancel');
  // Both temporary modes must restore the manual camera, including its pan.
  await tap('#homes');
  await tap('#doors [data-lookout="cottage"]');
  await page.waitForFunction(() => document.body.dataset.inside === 'cottage', null, { timeout: 15000 });
  const room = await pose();
  assert.ok(delta(room.view, recovered.view) > 0.1, 'The room needs its own camera');
  await tap('#return');
  const outside = await pose();
  assert.equal(await page.evaluate(() => document.body.dataset.inside), undefined);
  check('room return drift', delta(outside.view, recovered.view), 0.01);

  await tap('#residents');
  await tap('#registry button:nth-child(2)');
  const followed = await pose();
  assert.ok(delta(followed.view, outside.view) > 0.1, 'The follow camera must move');
  await tap('#stop');
  check('stop following drift', delta((await pose()).view, outside.view), 0.01);
  await tap('#reset');
  check('explicit reset drift', delta((await pose()).view, home.view), 0.01);
  // Probe the actual hardware as it appears in the opening shot. The
  // left edge of the bell used to activate the house behind the tower.
  if (width === 390) {
    const points = [
      ['Mainspring', 216, 507],
      ['Wheel train', 279, 476],
      ['Escapement', 139, 509],
      ['Time dial', 75, 450],
      ['Hour bell', 197, 377],
    ];
    for (const [label, x, y] of points) {
      for (const delta of [0, -8, 8]) {
        await page.touchscreen.tap(x + delta, y);
        assert.equal((await page.textContent('#return')).split('  ×')[0], label, label + ' offset ' + delta);
        await tap('#return');
        await pose();
      }
    }
    console.log('15 direct taps selected the intended mechanisms');
  }
  // Small phones previously clipped the stop control and the second
  // choice. Hit-test both targets at their actual screen coordinates.
  await page.setViewportSize(width < height ? { width: 320, height: 568 } : { width: 568, height: 320 });
  await tap('#residents');
  await tap('#registry button:nth-child(2)');
  await tap('#stop');
  assert.ok(await page.isHidden('#begin'));
  await tap('#trace');
  assert.equal(await page.getAttribute('body', 'data-paused'), null);
  await page.waitForFunction(() => /7[5-9]%/.test(document.getElementById('wind').textContent), null, {
    timeout: 8000,
  });
  await tap('#wind');
  assert.match(await page.textContent('#wind'), /Wind/);
  await tap('#tourNext');
  assert.match(await page.textContent('#return'), /Wheel train/);
  await tap('#keeper');
  assert.ok(await page.isVisible('#person'));
  await tap('#activity');
  await tap('#return');
  await tap('#stop');

  // Freeze the test clock between samples. Chrome still sends real touch
  // events through the overlay and the game still submits camera matrices.
  await page.setViewportSize(viewport);
  await tap('#reset');
  await tap('#pause');
  const original = await pose();
  await page.evaluate(() => {
    window.tickStep = 0;
  });
  const frames = (n) =>
    page.evaluate(async (n) => {
      for (let i = 0; i < n; i++) {
        window.tickStep = 250;
        await new Promise(requestAnimationFrame);
        window.tickStep = 0;
      }
    }, n);
  const reserve = async () => {
    await tap('#journal');
    const percent = parseInt(await page.textContent('#stores'));
    await tap('#close');
    return percent;
  };
  const start = await reserve();
  await tap('#enterHeart');
  await page.waitForFunction(() => document.body.dataset.heart === 'bench');
  const atBench = await pose();
  await tap('#playHeart');
  await frames(4);
  check('paused film drift', delta((await pose()).view, atBench.view), 0.001);
  await tap('#playHeart');
  await frames(6);
  assert.ok(delta((await pose()).view, atBench.view) > 0.1);
  await tap('#toRuby');
  const inside = await pose();
  assert.ok(await page.isHidden('#toTown'));
  await touch('touchStart', [1, x - 100]);
  await touch('touchMove', [1, x - 60]);
  await touch('touchEnd');
  const manual = await pose();
  assert.ok(delta(manual.view, inside.view) > 0.01);
  assert.equal(await page.getAttribute('#operate', 'aria-disabled'), 'false');

  // Swap orientation twice while holding a custom camera angle.
  await page.setViewportSize({ width: height, height: width });
  const turned = await pose();
  assert.ok((width > height ? -turned.view[14] : -manual.view[14]) > 7);
  await page.setViewportSize(viewport);
  check('workshop rotation return', delta((await pose()).view, manual.view), 0.001);
  await touch('touchStart', [1, x - 50], [2, x + 50]);
  await touch('touchMove', [1, x - 69], [2, x + 69]);
  await touch('touchEnd');
  const closer = await pose();
  assert.ok(Math.abs(closer.view[14]) < Math.abs(manual.view[14]) * 0.9);
  assert.equal(await page.getAttribute('#operate', 'aria-disabled'), 'false');

  // Aim at the jewel in the panned, magnified view, using the exact
  // projection submitted to WebGL rather than the default centre point.
  const { view: v, projection: p } = closer;
  const coord = (i) => v[i] * 0.38 + v[4 + i] * 0.84 + v[12 + i];
  const releaseBox = await page.locator('#operate').boundingBox();
  await page.touchscreen.tap(
    width * 0.5 * (1 - (p[0] * coord(0)) / coord(2)),
    height * 0.5 * (1 + (p[5] * coord(1)) / coord(2)),
  );
  assert.equal(await page.getAttribute('#operate', 'aria-disabled'), 'true');
  assert.ok(await page.isHidden('#toTown'));
  await tap('#operate');
  await frames(2);
  assert.ok(await page.isHidden('#toTown'));
  await frames(10);
  const settledBox = await page.locator('#operate').boundingBox();
  assert.equal(settledBox.x, releaseBox.x, 'the release target must stay under the finger');
  assert.equal(settledBox.y, releaseBox.y);
  await tap('#toTown');
  await frames(15);
  assert.equal(await page.textContent('#playHeart'), 'Replay');
  await tap('#playHeart');
  assert.equal(await page.getAttribute('body', 'data-heart'), 'bench');
  await tap('#leaveHeart');
  await page.evaluate(() => {
    delete window.tickStep;
  });
  check('workshop return', delta((await pose()).view, original.view), 0.01);
  assert.equal(await reserve(), start + 4, 'one completed release winds exactly four clicks');
  console.log(width + 'px ruby tap, release, town, replay and return passed');
  await page.close();
}

try {
  await run(390, 844);
  await run(844, 390);
  assert.deepEqual(errors, []);
} finally {
  await browser.close();
}
