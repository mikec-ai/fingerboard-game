import assert from 'node:assert/strict';
import { chromium } from 'playwright';

const url = process.env.FACTORY_URL || 'http://localhost:3012/factory/';
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH,
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
});
const sizes = { landscape: { width: 844, height: 390 }, portrait: { width: 390, height: 844 } };
async function run(layout) {
  const viewport = sizes[layout];
  const page = await browser.newPage({ viewport, hasTouch: true, isMobile: true });
  const session = await page.context().newCDPSession(page);
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  page.on('response', (r) => {
    if (r.status() >= 400 && !r.url().endsWith('favicon.ico')) errors.push(r.status() + ' ' + r.url());
  });
  const phase = () => page.locator('body').getAttribute('data-phase');
  const point = (id) =>
    page.locator('#' + id + '-anchor').evaluate((node) => {
      const rect = node.getBoundingClientRect();
      return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
    });
  async function expectPhase(value) {
    await page.waitForFunction((v) => document.body.dataset.phase === v, value, { timeout: 30000 });
    assert.equal(await phase(), value);
  }
  const touch = (type, point) =>
    session.send('Input.dispatchTouchEvent', { type, touchPoints: point ? [{ ...point, id: 1 }] : [] });
  async function drag(from, to) {
    await touch('touchStart', from);
    for (let step = 1; step <= 5; step++) {
      const t = step / 5;
      await touch('touchMove', { x: from.x + t * (to.x - from.x), y: from.y + t * (to.y - from.y) });
    }
    await touch('touchEnd');
  }
  try {
    await page.goto(url, { waitUntil: 'networkidle', timeout: 45000 });
    await expectPhase('ready');
    await page.locator('#action').tap();
    await expectPhase('charged');
    await page.locator('#reset').tap();
    await expectPhase('ready');
    for (let i = 1; i <= 3; i++) {
      if (i > 1) {
        await page.locator('#action').tap();
        await expectPhase('ready');
      }
      await page.locator('#action').tap();
      await expectPhase('charged');
      const amber = await point('amber');
      const ball = await point('ball');
      const bell = await point('bell');
      console.log(layout, 'level', i, JSON.stringify({ amber, ball, bell }));
      for (const p of [amber, ball, bell]) {
        assert.ok(
          p.x > 0 && p.x < viewport.width && p.y > 0 && p.y < viewport.height,
          'Anchor out of viewport',
        );
      }
      await drag(amber, ball);
      await expectPhase('aimed');
      await drag(ball, bell);
      await expectPhase('aimed');
      const ready = await point('amber');
      await page.touchscreen.tap(ready.x, ready.y);
      await expectPhase('won');
      console.log(layout, 'won', i);
    }
    await page.locator('#reset').tap();
    await expectPhase('ready');
    assert.deepEqual(errors, []);
  } catch (e) {
    console.error(layout, String(e), 'phase', await phase(), errors, await page.locator('body').innerText());
    process.exitCode = 1;
  } finally {
    await page.close();
  }
}
try {
  for (const layout of process.env.FACTORY_LAYOUT ? [process.env.FACTORY_LAYOUT] : Object.keys(sizes)) {
    await run(layout);
  }
} finally {
  await browser.close();
}
