import { chromium } from 'playwright';
import assert from 'node:assert/strict';
const b = await chromium.launch({
  executablePath: process.env.CHROMIUM_PATH,
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
});
const errors = [];
try {
  const p = await b.newPage({ viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true });
  p.setDefaultTimeout(120000);
  p.on('pageerror', (error) => {
    console.log(error.message);
    errors.push(error.message);
  });
  p.on('response', (r) => {
    if (r.status() >= 400) errors.push(r.status() + ' ' + r.url());
  });
  p.on('console', (m) => {
    if (m.type() === 'error') errors.push(m.text().slice(0, 325));
  });
  // Render the first frame of each world and selected room frames. Keep the real touch test in watch-touch
  // for motion and use this test to catch broken history or lazy imports quickly.
  await p.addInitScript(() => {
    const raf = window.requestAnimationFrame;
    window.requestAnimationFrame = (cb) => {
      if (document.body?.dataset.ready === 'true') {
        window.nextDraw = () =>
          new Promise((resolve) =>
            raf.call(window, (time) => {
              cb(time);
              resolve();
            }),
          );
        return 0;
      }
      return raf.call(window, (time) => {
        cb(time);
        if (document.body?.dataset.ready !== 'true') return;
        // Sample the WebGL canvas before Chrome discards the drawing buffer.
        const frame = document.createElement('canvas');
        frame.width = frame.height = 48;
        const ctx = frame.getContext('2d');
        ctx.drawImage(document.querySelector('#world'), 0, 0, 48, 48);
        const pixels = ctx.getImageData(0, 0, 48, 48).data;
        const ink = [];
        for (let i = 0; i < pixels.length; i += 4)
          if (pixels[i + 3] > 96) ink.push(pixels[i] + pixels[i + 1] + pixels[i + 2]);
        window.watchFrame = {
          path: location.search,
          count: ink.length,
          range: Math.max(...ink) - Math.min(...ink),
        };
      });
    };
  });
  await p.goto((process.env.WATCH_URL || 'http://localhost:3015/watch/') + '#book');
  const ready = async (path) => {
    await p.waitForFunction((x) => document.body?.dataset.ready === 'true' && location.search === x, path, {
      polling: 200,
      timeout: 105000,
    });
    const frame = await p.evaluate(() => window.watchFrame);
    assert.equal(frame.path, path);
    assert.ok(frame.count > 80 && frame.range > 65, 'Blank frame ' + JSON.stringify(frame));
    assert.equal(
      await p.textContent('h1'),
      { '': 'Hourvale', '?at=9.04': 'Hourvale', '?w=1': 'Auriwater', '?w=1.1': 'Eleris' }[path],
    );
    if (path.startsWith('?w='))
      assert.match(await p.textContent('#subtitle'), path === '?w=1' ? /Alma’s watch/ : /Sula’s watch/);
    console.log(
      path,
      await p.evaluate(() => [
        document.title,
        document.querySelector('#subtitle').textContent,
        document.querySelector('time').textContent,
      ]),
    );
  };
  const tap = async (selector) => {
    const xy = await p.evaluate((sel) => {
      const node = document.querySelector(sel);
      const r = node.getBoundingClientRect();
      const x = r.left + r.width / 2,
        y = r.top + r.height / 2;
      const hit = document.elementFromPoint(x, y);
      if (!node.contains(hit)) throw Error([sel, hit?.tagName, hit?.id, x, y, node.textContent].join(' '));
      return [x, y];
    }, selector);
    await p.touchscreen.tap(...xy);
  };
  const person = async () => {
    await tap('#residents');
    await tap('#registry button:nth-child(2)');
    console.log(await p.evaluate(() => document.getElementById('descend').textContent));
    if (await p.evaluate(() => location.search === '?w=1')) {
      await tap('#visit');
      await p.waitForFunction(() => document.body.dataset.inside === 'home-1', null, {
        polling: 200,
        timeout: 15000,
      });
      assert.match(await p.textContent('#household'), /Sula/);
      await p.evaluate(() => window.nextDraw());
      await tap('#return');
      assert.match(await p.textContent('#name'), /Sula/);
    }
    await tap('#descend');
  };
  await ready('');
  await tap('#pause');
  await tap('#begin');
  for (let index of [0, 0, 0, 0, 0, 0, 1]) await tap('#choices button:nth-child(' + (index + 1) + ')');
  assert.equal(await p.textContent('#headline'), 'Both ends of the line');
  await tap('#choices button:first-child');
  await tap('#explore');
  assert.ok(await p.isVisible('#halt'));
  await tap('#close');
  await person();
  await ready('?w=1');
  await tap('#journal');
  assert.match(await p.textContent('#stores'), /power reserve/);
  assert.equal(await p.locator('#events button').count(), 5);
  await tap('#events button:last-child');
  assert.match(await p.textContent('#return'), /Island bell/);
  await tap('#keeper');
  const keeper = await p.textContent('#name');
  await tap('#activity');
  assert.match(await p.textContent('#return'), /Island bell/);
  await tap('#return');
  assert.equal(await p.textContent('#name'), keeper);
  await tap('#stop');
  await person();
  await ready('?w=1.1');
  await tap('#begin');
  await ready('?w=1');
  await tap('#begin');
  await ready('');
  assert.equal(await p.getAttribute('body', 'data-paused'), '');
  await tap('#begin');
  assert.equal(await p.textContent('#headline'), 'Both ends of the line');
  await tap('#choices button:nth-child(2)');
  for (let index of [1, 0, 0, 0, 1, 0, 0]) await tap('#choices button:nth-child(' + (index + 1) + ')');
  assert.equal(await p.textContent('#headline'), 'Two marks, level');
  console.log('both endings', await p.textContent('#headline'));
  await tap('#choices button:first-child');
  await tap('#journal');
  assert.match(await p.textContent('#events'), /Rosa and Nell/);
  assert.doesNotMatch(await p.textContent('#events'), /five-second stop/);
  await tap('#close');
  await tap('#explore');
  assert.ok(await p.isHidden('#halt'));
  await p.goto((process.env.WATCH_URL || 'http://localhost:3015/watch/') + '?at=9.04#heart');
  await ready('?at=9.04');
  assert.equal(await p.getAttribute('body', 'data-heart'), 'ruby');
  assert.equal(await p.getAttribute('#operate', 'aria-disabled'), 'true');
  assert.deepEqual(errors, []);
} finally {
  console.log('errors', errors);
  await b.close();
}
