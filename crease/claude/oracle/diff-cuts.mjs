// Differential test: all-cuts indices.
//   lab/cuts.mjs cutIndex (fixed signs): possible, blocker, count
//   frontier/mixed.mjs mixedIndex: possible, blocker, count, exponent, optimum (prices)
// Reference: per-cut tables from the vertex oracle (small) and enumerated
// interval DP (medium, few free marks).
import { completions } from './oracle.mjs';
import { tables } from './tables.mjs';
import { intervalDP, words, widthVecs, randWord, unfoldStrip, reporter, rng, U, flip , ROOT } from './lib.mjs';
const { cutIndex } = await import(ROOT + '/lab/cuts.mjs');
const { mixedIndex } = await import(ROOT + '/frontier/mixed.mjs');

const LONG = process.argv.includes('--long');
const rep = reporter('cut indices' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };

// cnt(l,r) -> number of foldable completions of the cut (exact). Checks an index.
function checkIndex(name, idx, N, cnt, info, { exponent = false, blockerEvery = true } = {}) {
  let feasibleSections = 0n;
  const ok = (l, r) => cnt(l, r) > 0;
  for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) {
    const c = cnt(l, r);
    if (c > 0) feasibleSections++;
    const p = tryCall(name + '.possible', { ...info, l, r }, () => idx.possible(l, r));
    if (p === undefined) continue;
    if (p !== (c > 0)) rep.fail('wrong cut decision', { solver: name, ...info, l, r, got: p, want: c > 0 });
    if (exponent) {
      const e = tryCall(name + '.exponent', { ...info, l, r }, () => idx.exponent(l, r));
      const want = c > 0 ? Math.log2(c) : null;
      if (e !== want) rep.fail('wrong cut exponent', { solver: name, ...info, l, r, got: e, want });
    }
    if (blockerEvery) {
      const b = tryCall(name + '.blocker', { ...info, l, r }, () => idx.blocker(l, r));
      if (b === undefined) continue;
      if (c > 0) { if (b !== null) rep.fail('blocker on feasible cut', { solver: name, ...info, l, r, b }); }
      else {
        // documented: rightmost failing start within [l,r], then earliest failing end
        let want = null;
        for (let x = r - 1; x >= l && !want; x--) for (let y = x + 1; y <= r; y++) if (!ok(x, y)) { want = { l: x, r: y }; break; }
        if (!b || b.l !== want.l || b.r !== want.r) rep.fail('wrong blocker', { solver: name, ...info, l, r, got: b, want });
        else {
          // minimal obstruction: every proper sub-piece folds
          if ((b.r - b.l > 1) && !(ok(b.l + 1, b.r) && ok(b.l, b.r - 1))) rep.fail('blocker not minimal', { solver: name, ...info, l, r, b });
        }
      }
    }
    rep.tick('cut queries');
  }
  if (idx.count !== feasibleSections) rep.fail('wrong feasible-section count', { solver: name, ...info, got: String(idx.count), want: String(feasibleSections) });
  // default arguments = whole strip
  if (tryCall(name, info, () => idx.possible()) !== ok(0, N)) rep.fail('default-arg decision', { solver: name, ...info });
}

// prices: optimum(l,r) = {cost, exponent}: cheapest foldable completion, log2 of how many
function checkPrices(idx, gaps, signs, prices, feasibleWord, info) {
  const N = gaps.length;
  for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) {
    const sub = signs.slice(l, r - 1);
    let best = null, ties = 0;
    for (const c of completions(sub)) {
      if (!feasibleWord(l, r, c)) continue;
      let cost = 0n;
      for (let i = 0; i < c.length; i++) cost += BigInt(prices[l + i][c[i] === 'M' ? 0 : 1]);
      if (best === null || cost < best) { best = cost; ties = 1; } else if (cost === best) ties++;
    }
    const got = tryCall('mixedIndex.optimum', { ...info, l, r }, () => idx.optimum(l, r));
    if (got === undefined) continue;
    if (best === null) { if (got !== null) rep.fail('optimum on infeasible cut', { ...info, l, r, got }); }
    else if (!got || got.cost !== best || got.exponent !== Math.log2(ties)) rep.fail('wrong priced optimum', { ...info, prices: JSON.stringify(prices), l, r, got: got && { cost: String(got.cost), exponent: got.exponent }, want: { cost: String(best), ties } });
    rep.tick('priced cut queries');
  }
}

const tableCnt = (gaps, signs) => (l, r) => tables(gaps.slice(l, r)).countOf(signs.slice(l, r - 1));

// 1. exhaustive small strips
{
  const R = rng(5);
  const plan = LONG ? [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 3], [8, 2], [9, 2], [5, 5], [6, 4]] : [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 2], [8, 2], [5, 4]];
  for (const [N, W] of plan) for (const g of widthVecs(N, W)) {
    if (!LONG && N === 8 && (g[0] + 2 * g[3] + g[7]) % 4) continue;
    if (LONG && N === 9 && (g[0] + 2 * g[3] + g[7]) % 4) continue;
    for (const w of words(N - 1, 'MV?')) {
      const strip = { gaps: g, signs: w }, info = { gaps: g, signs: w };
      const cnt = tableCnt(g, w);
      const priced = N <= 6 && R() < (LONG ? 0.5 : 0.15);
      let prices;
      if (priced) {
        const style = Math.floor(R() * 5);
        const hugeSet = [0, 1, Number.MAX_SAFE_INTEGER, Number.MAX_SAFE_INTEGER - 1, 2n ** 70n, 2n ** 70n + 1n];
        const huge = () => hugeSet[Math.floor(R() * hugeSet.length)];
        prices = Array.from({ length: N - 1 }, () => style === 4 ? [huge(), huge()] : style === 0 ? [Math.floor(R() * 3), Math.floor(R() * 3)] : style === 1 ? [Math.floor(R() * 2), Math.floor(R() * 2)] : style === 2 ? [BigInt(Math.floor(R() * 4)), BigInt(Math.floor(R() * 4))] : [0, 0]);
        if (style === 3 && N > 1) prices[Math.floor(R() * (N - 1))] = [1, 0];
      }
      const idx = tryCall('mixedIndex', info, () => mixedIndex(strip, priced ? { prices } : { counts: true }));
      if (idx) {
        checkIndex('mixedIndex', idx, N, cnt, info, { exponent: true });
        if (priced) checkPrices(idx, g, w, prices, (l, r, c) => tables(g.slice(l, r)).countOf(c) > 0, info);
      }
      if (N <= 6 || !w.includes('?')) {
        const plain = tryCall('mixedIndex(plain)', info, () => mixedIndex(strip));
        if (plain) checkIndex('mixedIndex(plain)', plain, N, cnt, info);
      }
      if (!w.includes('?')) {
        const ci = tryCall('cutIndex', info, () => cutIndex(strip));
        if (ci) checkIndex('cutIndex', ci, N, cnt, info);
        rep.tick('fixed strips through cutIndex');
      }
      rep.tick(`exhaustive strips through mixedIndex (plan ${JSON.stringify(plan)})`);
    }
  }
}

// 2. unit strips: every cut of a unit strip folds, exponent is the interesting part
{
  for (let n = 1; n <= (LONG ? 11 : 9); n++) for (const w of words(n, 'MV?')) {
    const g = U(n + 1), info = { gaps: 'unit', signs: w };
    const idx = tryCall('mixedIndex', info, () => mixedIndex({ gaps: g, signs: w }, { counts: true }));
    if (idx) checkIndex('mixedIndex', idx, n + 1, tableCnt(g, w), info, { exponent: true });
    rep.tick('exhaustive unit mixed words');
  }
}

// 3. medium N (crossing the 32-wide RMQ blocks), few free marks, enumerated interval DP
{
  const R = rng(808);
  const T = LONG ? 400 : 70;
  for (let t = 0; t < T; t++) {
    const N = [31, 32, 33, 34, 40, 63, 64, 65, 66, 70, 96, 97, 100, 129][t % 14] - (t % 3 === 2 ? Math.floor(R() * 20) : 0);
    let { gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 3), unit: t % 7 === 6 });
    const a = [...signs];
    const f = 1 + Math.floor(R() * (N > 70 ? 5 : 7));
    const freeAt = new Set(); while (freeAt.size < Math.min(f, a.length)) freeAt.add(Math.floor(R() * a.length));
    for (const p of freeAt) a[p] = '?';
    if (t % 4 === 1) { const p = Math.floor(R() * a.length); a[p] = flip(a[p]); }
    if (t % 4 === 2) gaps[Math.floor(R() * N)]++;
    signs = a.join('');
    const comps = completions(signs), dps = comps.map((c) => intervalDP(gaps, c));
    const pre = [0]; for (const c of signs) pre.push(pre.at(-1) + (c === '?' ? 1 : 0));
    const fTot = pre.at(-1);
    const cnt = (l, r) => {
      let k = 0; for (const d of dps) if (d.feasible(l, r)) k++;
      const inside = pre[r - 1] - pre[l];
      return k / 2 ** (fTot - inside); // completions differing only outside the cut are counted repeatedly
    };
    const memo = new Map(); const cntM = (l, r) => { const key = l * 1000 + r; let v = memo.get(key); if (v === undefined) memo.set(key, (v = cnt(l, r))); return v; };
    const info = { N, gaps: gaps.join(','), signs };
    const priced = t % 2 === 0;
    const prices = Array.from({ length: N - 1 }, () => [Math.floor(R() * 3), Math.floor(R() * 3)]);
    const idx = tryCall('mixedIndex', info, () => mixedIndex({ gaps, signs }, priced ? { prices } : { counts: true }));
    if (idx) {
      checkIndex('mixedIndex', idx, N, cntM, info, { exponent: true });
      if (priced) {
        const index = new Map(comps.map((c, i) => [c, i]));
        // feasibleWord(l,r,c): c is a completion of the cut's word; embed in any full completion
        const full = (l, c) => { const b = [...comps[0]]; for (let i = 0; i < c.length; i++) b[l + i] = c[i]; return b.join(''); };
        checkPrices(idx, gaps, signs, prices, (l, r, c) => dps[index.get(full(l, c))].feasible(l, r), info);
      }
    }
    if (t % 3 === 0) {
      const big = gaps.map((x) => BigInt(x) * (2n ** 64n + 1n));
      const bi = tryCall('mixedIndex(bigint)', info, () => mixedIndex({ gaps: big, signs }, { counts: true }));
      if (bi) checkIndex('mixedIndex(bigint)', bi, N, cntM, info, { exponent: true });
    }
    if (!signs.includes('?')) { const ci = tryCall('cutIndex', info, () => cutIndex({ gaps, signs })); if (ci) checkIndex('cutIndex', ci, N, cntM, info); }
    rep.tick('medium strips (N 11..129, <=7 free marks)');
  }
  // fully pinned medium/large for cutIndex and mixedIndex
  for (let t = 0; t < (LONG ? 300 : 60); t++) {
    const N = 2 + Math.floor(R() * (t % 10 === 0 ? 300 : 90));
    let { gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 3), unit: t % 5 === 4 });
    const a = [...signs];
    for (let j = 0; j < t % 4; j++) { const p = Math.floor(R() * a.length); if (a.length) a[p] = flip(a[p]); }
    if (t % 6 === 3) gaps[Math.floor(R() * N)] += 1;
    signs = a.join('');
    const dp = intervalDP(gaps, signs), cnt = (l, r) => (dp.feasible(l, r) ? 1 : 0), info = { N, gaps: gaps.join(','), signs };
    const ci = tryCall('cutIndex', info, () => cutIndex({ gaps, signs })); if (ci) checkIndex('cutIndex', ci, N, cnt, info);
    const mi = tryCall('mixedIndex', info, () => mixedIndex({ gaps, signs }, { counts: true })); if (mi) checkIndex('mixedIndex', mi, N, cnt, info, { exponent: true });
    rep.tick('pinned strips (N 2..301) through both indices');
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
