import assert from 'node:assert/strict';
import { chromium } from 'playwright';

const url = process.env.WATCH_URL || 'http://localhost:3015/watch/';
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH,
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
});
const sizes = { landscape: { width: 844, height: 390 }, portrait: { width: 390, height: 844 } };

async function run(layout) {
  const viewport = sizes[layout];
  const page = await browser.newPage({ viewport, hasTouch: true, isMobile: true });
  page.setDefaultTimeout(120000);
  const session = await page.context().newCDPSession(page);
  const errors = [];
  page.on('pageerror', (error) => errors.push(String(error)));
  page.on('response', (r) => {
    if (r.status() >= 400 && !r.url().endsWith('favicon.ico')) errors.push(r.status() + ' ' + r.url());
  });
  const wait = (selector) => page.waitForFunction((s) => !!document.querySelector(s), selector);
  const text = (selector) => page.evaluate((s) => document.querySelector(s).textContent, selector);
  async function tap(selector) {
    const { x, y, hit } = await page.evaluate((s) => {
      const node = document.querySelector(s);
      const rect = node.getBoundingClientRect();
      const x = rect.left + rect.width / 2;
      const y = rect.top + rect.height / 2;
      return { x, y, hit: node.contains(document.elementFromPoint(x, y)) };
    }, selector);
    assert.ok(hit, selector + ' unreachable at ' + x + ', ' + y);
    await page.touchscreen.tap(x, y);
  }
  // Sample the rendered canvas during a frame, before WebGL discards the drawing buffer.
  const sample = () =>
    page.evaluate(async () => {
      for (let n = 0; n < 3; n++) await new Promise(requestAnimationFrame);
      const canvas = document.createElement('canvas');
      canvas.width = 48;
      canvas.height = 32;
      const ctx = canvas.getContext('2d');
      ctx.drawImage(document.querySelector('#world'), 0, 0, 48, 32);
      return [...ctx.getImageData(0, 0, 48, 32).data];
    });
  const touch = (type, ...xs) =>
    session.send('Input.dispatchTouchEvent', {
      type,
      touchPoints: xs.map((x, id) => ({ x: x * viewport.width, y: viewport.height / 2, id: id + 1 })),
    });
  try {
    await page.goto(url, { waitUntil: 'domcontentloaded' });
    await wait('body[data-ready=true]');
    await tap('#pause');
    await wait('body[data-paused]');
    const frozen = await text('time');
    await sample();
    assert.equal(await text('time'), frozen);
    for (const rate of [30, 5, 1]) {
      const selector = '[data-speed="' + rate + '"]';
      await tap(selector);
      await wait('body:not([data-paused]) ' + selector + '[aria-pressed=true]');
      if (rate === 30)
        await page.waitForFunction((t) => document.querySelector('time').textContent !== t, frozen);
    }
    await tap('#pause');
    await wait('body[data-paused]');
    console.log(layout, 'clock', frozen, '→', await text('time'));

    await tap('#residents');
    await wait('dialog[open] #registry:not([hidden])');
    const names = await page.locator('#registry button span:first-child').allTextContents();
    assert.equal(names.length, 31);
    await tap('#registry button:nth-child(2)');
    await wait('#person:not([hidden])');
    assert.equal(await text('#name'), names[1]);
    await tap('#next');
    assert.equal(await text('#name'), names[2]);
    await tap('#prev');
    assert.equal(await text('#name'), names[1]);
    await tap('#stop');
    await wait('#person[hidden]');
    console.log(layout, 'followed', names.slice(1, 3));

    await tap('#journal');
    await wait('dialog[open] #log:not([hidden])');
    assert.match(await text('#stores'), /power reserve/);
    assert.ok(await text('#events'));
    await tap('#close');
    await wait('dialog:not([open])');
    for (const state of [true, false]) {
      await tap('#sound');
      await wait('#sound[aria-pressed=' + state + ']');
    }
    console.log(layout, 'journal and sound passed');

    // Keep time paused so camera gestures are responsible for image changes.
    let previous = await sample();
    async function changed(action) {
      const current = await sample();
      const delta = current.reduce((sum, v, i) => sum + Math.abs(v - previous[i]), 0) / current.length;
      console.log(layout, action, 'mean pixel change', delta.toFixed(2));
      assert.ok(delta > 1, action + ' did not move the camera');
      previous = current;
    }
    await touch('touchStart', 0.37);
    await touch('touchMove', 0.49);
    await touch('touchMove', 0.63);
    await touch('touchEnd');
    await changed('orbit');
    await touch('touchStart', 0.43, 0.57);
    await touch('touchMove', 0.39, 0.61);
    await touch('touchMove', 0.31, 0.69);
    await touch('touchEnd');
    await changed('pinch');
    for (const control of ['in', 'out', 'reset']) {
      await tap('#' + control);
      await changed(control);
    }
    assert.deepEqual(errors, []);
    console.log(layout, 'passed');
  } catch (e) {
    console.error(layout, e, errors, await page.evaluate(() => document.body.innerText.slice(0, 800)));
    process.exitCode = 1;
  } finally {
    await page.close();
  }
}

try {
  for (const layout of process.env.WATCH_LAYOUT ? [process.env.WATCH_LAYOUT] : Object.keys(sizes)) {
    await run(layout);
  }
} finally {
  await browser.close();
}
