import assert from 'node:assert/strict';
import { tmpdir } from 'node:os';
import { mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { chromium } from 'playwright';
import { build, preview } from 'vite';

// Keep the framing and time of each review fixed across builds. A shot is
// [title, address, width, height, optional saved story decisions].
const shots = {
  walk: ['The service bridge', '#walk', 844, 390],
  stroll: ['First steps', '#walk', 390, 844],
  threshold: ['Bakery threshold', '?place=bakery#walk', 840, 480],
  street: ['Beneath the tower', '?place=square#walk', 1080, 640],
  crown: ['Winding station', '?place=spring#walk', 844, 390],
  horizon: ['The railway crossing', '?place=junction#walk', 1120, 690],
  heart: ['The heart of the watch', '#heart', 1100, 700],
  arrival: ['Over the bridge', '?at=3.83#heart', 1100, 700],
  closeup: ['Inside the ruby', '?at=5.38#heart', 1100, 700],
  ruby: ['The ruby keeper', '#ruby', 1280, 720],
  bearing: ['Tool contact', '?at=9.04#heart', 1280, 720],
  strike: ['Portrait contact', '?at=9.04#heart', 390, 844],
  jewel: ['Portrait study', '#ruby', 390, 844],
  small: ['Landscape study', '#ruby', 844, 390],
  relay: ['The first lamp', '?at=12.32#heart', 960, 610],
  town: ['The lamps return', '?at=13.78#heart', 1100, 700],
  watch: ['The whole watch', '', 1280, 850],
  alma: ['Alma at the mill', '#follow-alma', 390, 844],
  marta: ['Marta in the square', '#follow-marta', 390, 844],
  cottage: ['Alma’s first sheaf', '#cottage', 1100, 765],
  reunion: ['Two marks, level', '#story', 390, 844, [1, 0, 0, 0, 1, 0, 0]],
  spring: ['Mainspring', '#spring', 390, 844],
  gears: ['Wheel train', '#gears', 1120, 746],
  dial: ['Time dial', '#dial', 844, 390],
  chime: ['Hour bell', '#chime', 1030, 710],
  phone: ['Pocket watch', '', 390, 844],
  balance: ['The escapement', '#balance', 844, 390],
  dusk: ['Dusk', '?hour=19', 1280, 850],
  sula: ['Sula’s home', '?w=1#home-1', 844, 390],
};
const usual = ['watch', 'alma', 'marta', 'cottage', 'reunion'];

function firstFrame(choices) {
  if (choices) localStorage.setItem('hourvale/second-fare-1', JSON.stringify(choices));
  const gl = WebGL2RenderingContext.prototype;
  const raf = window.requestAnimationFrame;
  let draws = 0,
    triangles = 0;
  for (const key of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced']) {
    const draw = gl[key];
    gl[key] = function (...args) {
      draws++;
      const instances = key.endsWith('Instanced') ? args.at(-1) : 1;
      const count = args[key.includes('Elements') ? 1 : 2];
      if (args[0] === this.TRIANGLES) triangles += Math.floor(count / 3) * instances;
      if (args[0] === this.TRIANGLE_FAN || args[0] === this.TRIANGLE_STRIP)
        triangles += Math.max(0, count - 2) * instances;
      return draw.apply(this, args);
    };
  }
  // Skip further animation once the world draws. Count only work submitted
  // in that frame, excluding setup such as the environment prefilter.
  window.requestAnimationFrame = (callback) => {
    if (document.body?.dataset.ready === 'true') return 0;
    return raf.call(window, (now) => {
      if (window.shot) return;
      draws = triangles = 0;
      callback(now);
      if (document.body?.dataset.ready === 'true') window.shot = { draws, triangles };
    });
  };
}

async function capture(browser, base, dir, id) {
  const [title, suffix, width, height, choices] = shots[id];
  const page = await browser.newPage({
    viewport: { width, height },
    deviceScaleFactor: 1,
    isMobile: true,
    hasTouch: true,
  });
  const errors = [];
  page.setDefaultTimeout(150000);
  page.on('pageerror', (e) => errors.push(e.message));
  page.on('console', (m) => {
    if (m.type() === 'error') errors.push(m.text());
  });
  try {
    await page.addInitScript(firstFrame, choices ?? null);
    await page.goto(new URL(suffix, base).href);
    await page.waitForFunction(() => window.shot || document.body.hasAttribute('data-load-failed'), null, {
      polling: 150,
    });
    const result = await page.evaluate(async () => {
      await document.fonts.ready;
      document.querySelector('#loading').hidden = true;
      const canvas = document.querySelector('#world');
      return {
        ...window.shot,
        surface: [canvas.width, canvas.height],
        build: document.querySelector('script[type=module]')?.src.split('/').pop(),
        time: document.querySelector('time').textContent,
        room: document.body.dataset.inside,
        subject: document.querySelector('#name').textContent,
        headline: document.querySelector('#headline').textContent,
      };
    });
    assert.deepEqual(errors, []);
    assert.ok(result.draws && result.triangles, 'Empty drawing pass');
    if (choices) assert.equal(result.headline, title);
    if (id === 'cottage' || id === 'sula') assert.equal(result.room, suffix.split('#')[1]);
    if (id === 'alma' || id === 'marta') assert.equal(result.subject.toLowerCase(), id);
    const file = join(dir, id);
    await page.screenshot({ path: file + '.png', animations: 'disabled' });
    const record = { title, suffix, width, height, choices, ...result };
    await writeFile(file + '.json', JSON.stringify(record, null, 2) + '\n');
    console.log(
      file + '.png',
      result.time,
      result.build,
      result.draws,
      'draws',
      result.triangles,
      'triangles',
    );
  } finally {
    await page.close();
  }
}

async function series(dir, ids, studio) {
  for (const id of ids) assert.ok(Object.hasOwn(shots, id), 'Unknown shot ' + id);
  await mkdir(dir, { recursive: true });
  const target = studio ? undefined : process.env.WATCH_URL;
  const outDir = studio ? await mkdtemp(join(tmpdir(), 'hourvale-')) : undefined;
  let browser, server;
  try {
    const config = outDir ? { logLevel: 'error', build: { outDir } } : {};
    if (studio) await build(config);
    if (!target) server = await preview({ ...config, preview: { host: '127.0.0.1', port: 0 } });
    const base = target || 'http://127.0.0.1:' + server.httpServer.address().port + '/watch/';
    browser = await chromium.launch({
      executablePath: process.env.CHROMIUM_PATH,
      args: ['--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
    });
    for (const id of ids) await capture(browser, base, dir, id);
  } finally {
    await browser?.close();
    await server?.close();
    if (outDir) await rm(outDir, { recursive: true, force: true });
  }
}

const [action, dir, ...options] = process.argv.slice(2);
if (['studio', 'capture'].includes(action) && dir)
  await series(dir, options.length ? options : usual, action === 'studio');
else if (action === 'compare' && dir && options.length === 2) await compare(dir, ...options);
else {
  console.log('node scripts/watch-shots.mjs studio|capture DIR [SHOT ...]');
  console.log('node scripts/watch-shots.mjs compare BEFORE_DIR AFTER_DIR OUTPUT.html');
  console.log('Available shots', Object.keys(shots).join(', '));
  process.exitCode = action === '--help' ? 0 : 1;
}

async function compare(before, after, destination) {
  const cards = [];
  for (const [id, [title]] of Object.entries(shots)) {
    const read = async (dir) => {
      try {
        return JSON.parse(await readFile(join(dir, id + '.json'), 'utf8'));
      } catch (e) {
        if (e.code !== 'ENOENT') throw e;
      }
    };
    const a = await read(before),
      b = await read(after);
    if (!a || !b) {
      if (a || b) console.warn('Skipping unmatched shot', id);
      continue;
    }
    for (const key of ['width', 'height', 'time', 'suffix', 'choices', 'room', 'subject', 'headline']) {
      assert.deepEqual(a[key], b[key], id + ' changed ' + key);
    }
    const image = (dir) => readFile(join(dir, id + '.png'), 'base64');
    const count = (value) => value.toLocaleString('en-US');
    const metric = (key, label) => {
      const change = 100 * (b[key] / a[key] - 1);
      return `<tr><th scope="row">${label}</th><td>${count(a[key])}</td><td>${count(b[key])}</td>
        <td>${change > 0 ? '+' : ''}${change.toFixed(1)}%</td></tr>`;
    };
    const safe = (text) => String(text).replaceAll('&', '&amp;').replaceAll('<', '&lt;');
    cards.push(`<article class="${a.width > a.height ? 'wide' : ''}">
      <h2>${title}</h2>
      <p>${Number(a.width)} × ${Number(a.height)} &nbsp; · &nbsp; ${safe(a.time)} &nbsp; · &nbsp; ${safe(a.suffix || '/watch/')}</p>
      <div class="scene">
        <img alt="After" src="data:image/png;base64,${await image(after)}">
        <img alt="Before" src="data:image/png;base64,${await image(before)}">
        <input type="range" value="50" aria-label="Reveal before for ${title}">
      </div>
      <table><thead><tr><th>Per frame</th><th>Before</th><th>After</th><th>Change</th></tr></thead>
        <tbody>${metric('draws', 'Draws')}${metric('triangles', 'Triangles')}</tbody></table>
      <small>${safe(a.build)} → ${safe(b.build)}</small>
    </article>`);
  }
  assert.ok(cards.length, 'No matching shots between capture folders');
  await writeFile(
    destination,
    `<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hourvale · Visual review</title>
<style>
*{box-sizing:border-box}
body{background:#071218;color:#faebd0;margin:auto;max-width:1180px;padding:clamp(14px,4vw,52px);font:15px/1.55 system-ui}
header{padding-bottom:28px}
h1,h2{font:normal 32px Georgia,serif;margin:0}
h1{font-size:clamp(34px,5.5vw,68px);margin:6px 0 12px}
p,small{color:#adc2c8;margin:4px 0 16px}
strong,thead{color:#e3bd7d;letter-spacing:.13em;text-transform:uppercase;font-size:11px}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(295px,100%),1fr));gap:20px;align-items:start}
article{background:#10222b;border:1px solid #435157;border-radius:16px;padding:clamp(12px,1.7vw,22px);min-width:0}
.wide{grid-column:1/-1}
.scene{position:relative;--split:50%}
.scene:focus-within{outline:3px solid #ffcc7a;outline-offset:3px}
img{width:100%;display:block;border-radius:6px}
img+img,input{position:absolute;inset:0}
img+img{clip-path:inset(0 calc(100% - var(--split)) 0 0)}
.scene::after{content:"";position:absolute;left:var(--split);top:0;height:100%;width:2px;background:#ffda95;box-shadow:0 0 6px #0a1217;pointer-events:none}
input{appearance:none;outline:none;left:-9px;background:transparent;width:calc(100% + 18px);height:100%;margin:0;cursor:ew-resize;z-index:1;touch-action:pan-y}
input::-webkit-slider-thumb{appearance:none;width:18px;height:40px;border-radius:20px;background:#ffda95;border:5px solid #142b36;box-shadow:0 1px 10px #04111b}
input::-moz-range-thumb{background:#ffda95;border:5px solid #142b36;border-radius:20px;width:12px;height:26px}
table{width:100%;font-size:clamp(11px,1.2vw,14px);font-variant-numeric:tabular-nums;text-align:right;margin:16px 0 12px;border-collapse:collapse}
th{font-weight:500}thead{font-size:10px;letter-spacing:.07em}
th:first-child{text-align:left}
td,th{padding:5px 0;border-bottom:1px solid #26404d}
small{font:11px ui-monospace,monospace;overflow-wrap:anywhere}
</style></head><body>
<header><strong>Hourvale · Visual review</strong><h1>Through the loupe</h1>
<p>Drag the divider or use the arrow keys. The original is on the left. The revision is on the right.<br>
Counts include shadows and post-processing. Measure frame rate and touch response separately on a phone.</p></header>
<main>${cards.join('\n')}</main>
<script>for(const slider of document.querySelectorAll('input'))slider.oninput=()=>slider.parentNode.style.setProperty('--split',slider.value+'%')</script>
</body></html>`,
  );
  console.log(destination, cards.length, 'comparisons');
}
