// Differential test: mixed/repair.ts (priced repair, null = forbidden sign,
// at/target/conflict) and mixed/load.ts (minimumPeak and top-k load sums).
import { programs } from './oracle.mjs';
import { tables, untern } from './tables.mjs';
import { replayPlan as replayMoves, words, widthVecs, reporter, rng, U , ROOT } from './lib.mjs';
const { repair } = await import(ROOT + '/mixed/repair.ts');
const { minimumPeak } = await import(ROOT + '/mixed/load.ts');

const LONG = process.argv.includes('--long');
const rep = reporter('repair and peak load' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };
const R = rng(1717);

function checkRepair(g, steps) {
  const n = g.length - 1, T = tables(g);
  const fixedWords = []; // foldable complete words
  for (let w = 0; w < 2 ** n; w++) if (T.turnsFixed[w] !== 255) fixedWords.push(Array.from({ length: n }, (_, i) => ((w >> i) & 1 ? 'V' : 'M')).join(''));
  const ed = tryCall('repair', g, () => repair(g));
  if (!ed) return;
  const prices = Array.from({ length: n }, () => [0n, 0n]);
  for (let s = 0; s <= steps; s++) {
    if (s > 0 && n > 0) {
      const i = 1 + Math.floor(R() * n);
      const style = R();
      const hugeSet = [0, 1, Number.MAX_SAFE_INTEGER, Number.MAX_SAFE_INTEGER - 1, 2n ** 70n, 2n ** 70n + 1n];
      const draw = () => (style > 0.92 ? hugeSet[Math.floor(R() * 6)] : style < 0.25 ? (R() < 0.35 ? null : 0) : style < 0.6 ? Math.floor(R() * 3) : style < 0.8 ? BigInt(Math.floor(R() * 5)) : (R() < 0.2 ? null : Math.floor(R() * 4)));
      let m = draw(), v = draw();
      if (m === null && v === null) v = 0;
      const ok = tryCall('repair.set', { g, i, m: String(m), v: String(v) }, () => (ed.set(i, m, v), true));
      if (!ok) return;
      prices[i - 1] = [m === null ? null : BigInt(m), v === null ? null : BigInt(v)];
    }
    let best = null; const opt = [];
    for (const w of fixedWords) {
      let c = 0n, bad = false;
      for (let i = 0; i < n && !bad; i++) { const p = prices[i][w[i] === 'M' ? 0 : 1]; if (p === null) bad = true; else c += p; }
      if (bad) continue;
      if (best === null || c < best) { best = c; opt.length = 0; opt.push(w); } else if (c === best) opt.push(w);
    }
    const info = { g, prices: JSON.stringify(prices, (k, v) => (typeof v === 'bigint' ? String(v) : v)) };
    const got = tryCall('repair.optimum', info, () => ed.optimum());
    if (got === undefined) return;
    if (best === null) { if (got !== null) rep.fail('repair optimum on infeasible', info); }
    else if (!got || got.cost !== best || got.exponent !== Math.log2(opt.length)) rep.fail('wrong repair optimum', { ...info, got: got && { cost: String(got.cost), e: got.exponent }, want: { cost: String(best), n: opt.length } });
    const target = tryCall('repair.target', info, () => ed.target());
    if (best === null) { if (target !== null && target !== undefined) rep.fail('target on infeasible', info); }
    else if (!opt.includes(target)) rep.fail('target is not an optimal foldable word', { ...info, target });
    for (let i = 1; i <= n; i++) {
      const a = tryCall('repair.at', info, () => ed.at(i));
      if (best === null) { if (a !== null) rep.fail('at on infeasible', info); continue; }
      const set = new Set(opt.map((w) => w[i - 1]));
      const want = set.size === 2 ? '?' : [...set][0];
      if (a !== want) rep.fail('wrong repair.at', { ...info, i, got: a, want });
    }
    const conf = tryCall('repair.conflict', info, () => ed.conflict());
    if (best !== null) { if (conf !== null) rep.fail('conflict on feasible', { ...info, conf }); }
    else if (!conf) rep.fail('no conflict on infeasible', info);
    else if (conf.kind === 'geometry') { if (fixedWords.length) rep.fail('geometry conflict but geometry folds', info); }
    else {
      if (!fixedWords.length) rep.fail('pins conflict but geometry is infeasible', info);
      const [a, b] = conf.marks;
      if (!(a >= 1 && a <= n && b >= 1 && b <= n)) rep.fail('conflict marks out of range', { ...info, conf });
      else {
        // the bans on these two marks alone must already exclude every foldable word
        const alive = fixedWords.some((w) => [a, b].every((i) => prices[i - 1][w[i - 1] === 'M' ? 0 : 1] !== null));
        if (alive) rep.fail('conflict pair does not explain infeasibility', { ...info, conf });
      }
    }
    rep.tick('repair states checked');
  }
}

function checkPeak(g, signs) {
  const n = g.length - 1;
  const weights = Array.from({ length: n }, () => { const x = R(); return x < 0.2 ? 0 : x < 0.8 ? Math.floor(R() * 5) : BigInt(Math.floor(R() * 9)); });
  const info = { g, signs, weights: weights.map(Number) };
  const T = tables(g);
  const got = tryCall('minimumPeak', info, () => minimumPeak({ gaps: g, signs }, weights));
  if (got === undefined) return;
  if (!T.countOf(signs)) { if (got !== null) rep.fail('peak on infeasible strip', info); return; }
  if (!got) { rep.fail('no peak on feasible strip', info); return; }
  const r = replayMoves(g, signs, got.moves);
  if (!r.ok) { rep.fail('illegal peak schedule', { ...info, reason: r.reason }); return; }
  const W = weights.map(BigInt);
  const loads = r.bent.map((b) => b.reduce((s, j) => s + W[j - 1], 0n));
  if (loads.length !== got.loads.length || loads.some((x, i) => x !== got.loads[i])) rep.fail('stated loads differ from replayed loads', { ...info, got: got.loads.map(Number), want: loads.map(Number) });
  const peak = loads.reduce((a, b) => (b > a ? b : a), 0n);
  if (peak !== got.peak) rep.fail('stated peak differs from replay', info);
  // brute force over all programs: best top-k sums for every k
  const sorted = [...loads].sort((a, b) => (a < b ? 1 : a > b ? -1 : 0));
  const mine = []; { let s = 0n; for (const x of sorted) mine.push((s += x)); }
  const bestK = [];
  for (const prog of programs(g, signs)) {
    const l = prog.map((mask) => { let s = 0n; for (let i = 0; i < n; i++) if ((mask >> i) & 1) s += W[i]; return s; }).sort((a, b) => (a < b ? 1 : a > b ? -1 : 0));
    let s = 0n;
    for (let k = 0; k < n; k++) { s += l[k] ?? 0n; if (bestK[k] === undefined || s < bestK[k]) bestK[k] = s; }
  }
  for (let k = 0; k < n; k++) {
    const m = mine[Math.min(k, mine.length - 1)] ?? 0n;
    if (m !== bestK[k]) { rep.fail(k === 0 ? 'peak not minimal' : 'top-k load sum not minimal', { ...info, k: k + 1, got: String(m), want: String(bestK[k]) }); break; }
  }
  rep.tick('peak strips checked');
}

{
  const plan = LONG ? [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 3], [8, 2], [9, 2], [10, 1], [11, 1]] : [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 2], [8, 2], [9, 1]];
  for (const [N, W] of plan) for (const g of widthVecs(N, W)) { checkRepair(g, LONG ? 40 : 14); rep.tick('repair geometries'); }
  const plan2 = LONG ? [[2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 2], [8, 1]] : [[2, 3], [3, 3], [4, 3], [5, 3], [6, 2], [7, 1]];
  for (const [N, W] of plan2) for (const g of widthVecs(N, W)) {
    const T = tables(g);
    if (!T.countOf('?'.repeat(N - 1))) { checkPeak(g, '?'.repeat(N - 1)); continue; }
    let k = 0;
    for (const w of words(N - 1, 'MV?')) { if (N >= 6 && (k++ % (LONG ? 3 : 11))) continue; checkPeak(g, w); }
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
