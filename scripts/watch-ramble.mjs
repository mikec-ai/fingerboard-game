import assert from 'node:assert/strict';
import { chromium } from 'playwright';
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH,
  args: ['--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
});
const base = process.env.WATCH_URL || 'http://localhost:3015/watch/';
const errors = [];
try {
  const page = await browser.newPage({
    viewport: { width: 390, height: 844 },
    hasTouch: true,
    isMobile: true,
  });
  page.on('pageerror', (e) => {
    console.log(e.message);
    errors.push(e.message);
  });
  page.on('console', (e) => {
    if (e.type() === 'error') errors.push(e.text().slice(0, 150));
  });
  page.setDefaultTimeout(105000);
  await page.addInitScript(() => {
    // CSS, event dispatch and the actual camera are live. Omit rasterization
    // between steps, since the frame suite checks pixels separately.
    const gl = WebGL2RenderingContext.prototype;
    for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced'])
      gl[name] = () => {};
    const raf = window.requestAnimationFrame;
    let t = 100;
    window.requestAnimationFrame = (cb) => raf(() => cb((t += 120)));
  });
  const tap = async (sel) => {
    const xy = await page.evaluate((s) => {
      const node = document.querySelector(s);
      const r = node.getBoundingClientRect();
      const x = r.left + r.width / 2,
        y = r.top + r.height / 2,
        hit = document.elementFromPoint(x, y);
      if (!node.contains(hit))
        throw Error(
          s + ' intercepted by ' + (hit?.id || hit?.textContent?.slice(0, 25)) + ' at ' + x + ',' + y,
        );
      return [x, y];
    }, sel);
    await page.touchscreen.tap(...xy);
  };
  const mode = (name) =>
    page.waitForFunction((name) => document.querySelector('#ramble').dataset.mode === name, name, {
      polling: 100,
    });
  const idle = () =>
    page.waitForFunction(() => !document.querySelector('#ramble').hasAttribute('data-moving'), null, {
      polling: 100,
      timeout: 60000,
    });
  const visit = async (id) => {
    await tap('#walkMap');
    await mode('map');
    await tap('[data-walk-to="' + id + '"]');
    await mode('roam');
    await page.waitForFunction(() => document.querySelector('#ramble').hasAttribute('data-moving'), null, {
      polling: 30,
      timeout: 5000,
    });
    await idle();
    const place = await page.getAttribute('#ramble', 'data-place');
    console.log(id, place, await page.textContent('#walkAction'));
    assert.equal(place, id);
  };
  const cdp = await page.context().newCDPSession(page);
  const touch = (type, points = []) =>
    cdp.send('Input.dispatchTouchEvent', { type, touchPoints: points.map(([id, x, y]) => ({ id, x, y })) });
  await page.goto(base);
  await page.waitForFunction(() => document.body.dataset.ready === 'true', null, { polling: 120 });
  await tap('#goWalk');
  await mode('roam');
  // Start on the actual bridge. No map or introductory gestures required.
  const moving = () =>
    page.waitForFunction(() => document.querySelector('#ramble').hasAttribute('data-moving'), null, {
      polling: 30,
      timeout: 10000,
    });
  const frames = async (n = 3) =>
    page.evaluate(async (n) => {
      for (let i = 0; i < n; i++) await new Promise(requestAnimationFrame);
    }, n);
  // Meet the winder through the actual scene at both aspect ratios.
  for (const [width, height, x, y] of [
    [844, 390, 322, 135],
    [390, 844, 66, 324],
  ]) {
    await page.setViewportSize({ width, height });
    await frames();
    await page.touchscreen.tap(x, y);
    await page.waitForSelector('#walkKeeper', { state: 'visible', timeout: 8000 });
    assert.equal(await page.textContent('#keeperName'), 'Pip');
    assert.equal(await page.textContent('#keeperPath'), 'Walk to Mainspring');
    assert.equal(await page.getAttribute('#ramble', 'data-moving'), null);
    if (width === 844) await tap('#keeperClose');
  }
  await tap('#keeperPath');
  await moving();
  assert.equal(await page.textContent('#walkTitle'), 'Mainspring');
  await page.touchscreen.tap(190, 340);
  await frames();
  assert.equal(await page.getAttribute('#ramble', 'data-moving'), null);
  console.log('The bridge winder offered a route in both orientations');
  await tap('#walkTown');
  await moving();
  assert.equal(await page.textContent('#walkTitle'), 'Town square');
  const stick = await page.locator('.walkStick').boundingBox();
  await touch('touchStart', [[1, stick.x + stick.width / 2, stick.y + stick.height / 2]]);
  await frames();
  assert.equal(await page.getAttribute('#ramble', 'data-moving'), null);
  await touch('touchEnd');
  await tap('#walkJob');
  await moving();
  assert.equal(await page.textContent('#walkTitle'), 'Mainspring');
  await page.touchscreen.tap(185, 260);
  await frames();
  assert.equal(await page.getAttribute('#ramble', 'data-moving'), null);
  console.log('Quick routes, neutral contact takeover and tap to stop passed');
  await tap('#walkMap');
  await mode('map');
  await tap('#chartToggle');
  await tap('[data-walk-place="bakery"]');
  await page.waitForFunction(() => document.querySelector('#ramble').hasAttribute('data-moving'), null, {
    polling: 50,
  });
  await touch('touchStart', [
    [1, 73, 739],
    [2, 278, 318],
  ]);
  await touch('touchMove', [
    [1, 78, 699],
    [2, 237, 361],
  ]);
  await touch('touchCancel');
  await idle();
  await visit('bakery');
  await page.setViewportSize({ width: 844, height: 390 });
  await frames();
  for (const [x, y] of [
    [665, 243],
    [550, 240],
  ]) {
    // Bakery window, then bread on the worktable. Never walk behind them.
    await page.touchscreen.tap(x, y);
    await frames();
    assert.equal(await page.getAttribute('#ramble', 'data-moving'), null);
    if (x === 665) {
      await tap('#walkAction');
      await mode('room');
      await frames();
    }
  }
  await page.setViewportSize({ width: 390, height: 844 });
  await tap('#walkExit');
  await mode('roam');
  assert.equal(await page.getAttribute('#ramble', 'data-place'), 'bakery');
  // The brakes must apply on contact, even if the thumb stays down.
  await tap('#walkMap');
  await tap('[data-walk-to="balance"]');
  await page.waitForFunction(() => document.querySelector('#walkAction').textContent === 'Stop', null, {
    polling: 40,
  });
  const stop = await page.locator('#walkAction').boundingBox();
  await touch('touchStart', [[1, stop.x + stop.width / 2, stop.y + stop.height / 2]]);
  await frames(4);
  assert.equal(await page.getAttribute('#ramble', 'data-moving'), null);
  assert.notEqual(await page.getAttribute('#ramble', 'data-place'), 'balance');
  await touch('touchEnd');
  assert.equal(await page.getAttribute('#ramble', 'data-mode'), 'roam');
  await visit('balance');
  await tap('#walkAction');
  await mode('bench');
  const slider = await page.locator('#benchWork input').boundingBox();
  const y = slider.y + slider.height / 2;
  await touch('touchStart', [[1, slider.x + slider.width * 0.18, y]]);
  await touch('touchMove', [[1, slider.x + slider.width * 0.68, y]]);
  await touch('touchEnd');
  await page.waitForSelector('#benchWork[data-complete]', { state: 'attached', timeout: 12000 });
  await tap('.bench-back');
  await page.setViewportSize({ width: 844, height: 390 });
  await visit('spring');
  await tap('#walkAction');
  await mode('bench');
  const ring = await page.locator('.bench-ring').boundingBox();
  for (let i = 0; i <= 18; i++) {
    const a = (i * Math.PI) / 8;
    await touch(i ? 'touchMove' : 'touchStart', [
      [1, ring.x + ring.width * (0.5 + 0.4 * Math.cos(a)), ring.y + ring.height * (0.5 + 0.4 * Math.sin(a))],
    ]);
  }
  await touch('touchEnd');
  await page.waitForSelector('#benchWork[data-complete]', { state: 'attached', timeout: 10000 });
  await tap('.bench-back');
  await visit('ruby');
  await tap('#walkAction');
  await page.waitForFunction(() => document.body.dataset.heart === 'ruby', null, { polling: 100 });
  await tap('#operate');
  await page.waitForSelector('#toTown', { state: 'visible' });
  await tap('#leaveHeart');
  await mode('roam');
  await page.waitForFunction(() => document.querySelector('#walkCount').textContent.includes('3/3'), null, {
    polling: 50,
    timeout: 10000,
  });
  await page.reload();
  await page.waitForFunction(() => document.body.dataset.ready === 'true', null, { polling: 100 });
  await tap('#goWalk');
  await mode('roam');
  assert.match(await page.textContent('#walkCount'), /3\/3/);
  await visit('dial');
  await tap('#walkAction');
  await mode('room');
  assert.equal(await page.getAttribute('#ramble', 'data-place'), 'dial');
  // A touch on the moon or its armature must not sound the bells behind it.
  const bellCount = async (n) =>
    page.waitForFunction(
      (n) => document.querySelector('#walkCount').textContent.includes(n + '/13 bells'),
      n,
      { polling: 50, timeout: 7000 },
    );
  await bellCount(0);
  await page.touchscreen.tap(422, 189);
  await page.touchscreen.tap(340, 191);
  await page.touchscreen.tap(513, 191);
  await bellCount(0);
  await tap('#walkSound');
  assert.equal(await page.getAttribute('#walkSound', 'aria-pressed'), 'true');
  // Play by physical screen position. Turn with keys and tap a projected
  // target, allowing for the oscillation of its clapper. No game hooks.
  let yaw = 0,
    pitch = 0.065;
  async function pointAt(x, z, h) {
    const aim = Math.atan2(x, -z),
      rise = Math.atan2(h, Math.hypot(x, z));
    const turns = Math.round((aim - yaw) / 0.108),
      tilts = Math.round((rise - pitch) / 0.09);
    yaw += turns * 0.108;
    pitch += tilts * 0.09;
    await page.evaluate(
      ([turns, tilts]) => {
        for (const [n, key] of [
          [turns, turns > 0 ? 'l' : 'j'],
          [tilts, tilts > 0 ? 'i' : 'k'],
        ]) {
          for (let i = 0; i < Math.abs(n); i++) window.dispatchEvent(new KeyboardEvent('keydown', { key }));
        }
      },
      [turns, tilts],
    );
    await page.evaluate(
      () => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(() => r()))),
    );
    const f = 195 / Math.tan(Math.PI / 6),
      forward = x * Math.sin(yaw) - z * Math.cos(yaw);
    const depth = forward * Math.cos(pitch) + h * Math.sin(pitch);
    await page.touchscreen.tap(
      422 + ((x * Math.cos(yaw) + z * Math.sin(yaw)) * f) / depth,
      195 - ((h * Math.cos(pitch) - forward * Math.sin(pitch)) * f) / depth,
    );
  }
  let played = 0;
  async function bell(i, x, z) {
    const a = (i * 2 * Math.PI) / 13,
      r = 5.62 * Math.cos(Math.PI / 13);
    await pointAt(-r * Math.sin(a) - x, -r * Math.cos(a) - z, 0.76);
    await bellCount(++played);
  }
  for (const i of [2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) await bell(i, 0, 4.08);
  // Walk around the moon to get a clear sightline to the last three.
  await pointAt(3.6, -3.24, -1.33);
  await page.waitForFunction(() => document.querySelector('#ramble').hasAttribute('data-moving'), null, {
    polling: 30,
    timeout: 5000,
  });
  await idle();
  yaw = Math.atan2(3.6, 3.24);
  // A floor tap preserves the angle used to aim at the walkway.
  for (const i of [1, 0, 12]) await bell(i, 3.6, 0.84);
  assert.match(await page.textContent('#walkHint'), /Look up/);
  console.log('All thirteen bells reached from two sides of the moon');

  await tap('#walkExit');
  await mode('roam');
  // Give the room-exit guard its deliberate double-tap interval before
  // using the same corner to leave the walk itself.
  await page.waitForTimeout(360);
  await tap('#walkExit');
  await mode('closed');
  assert.ok(await page.isVisible('#goWalk'));
  assert.deepEqual(errors, []);
  console.log('Walk, rooms, all three repairs, saved discovery and return passed');
} finally {
  await browser.close();
}
