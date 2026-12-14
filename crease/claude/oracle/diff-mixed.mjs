// Differential test: mixed decision, common schedule, count exponent.
// Solvers: review/scan.mjs schedule (both tie policies), mixed/ordinal.ts,
// mixed/linear.ts, mixed/baseline.ts, mixed/assignments.ts (+ minimumPins).
import { foldable, completions, longest } from './oracle.mjs';
import { tables } from './tables.mjs';
import { replayPlan as replayMoves, intervalDP, words, widthVecs, randWord, unfoldStrip, reporter, rng, U, flip , ROOT } from './lib.mjs';
const { schedule, scan } = await import(ROOT + '/review/scan.mjs');
const { ordinal } = await import(ROOT + '/mixed/ordinal.ts');
const { linear } = await import(ROOT + '/mixed/linear.ts');
const { baseline } = await import(ROOT + '/mixed/baseline.ts');
const { assignments } = await import(ROOT + '/mixed/assignments.ts');

const LONG = process.argv.includes('--long');
const rep = reporter('mixed decision / schedule / exponent' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };

const solvers = [
  ['schedule(leftOnTie)', (s) => schedule(s, true), true],
  ['schedule(rightOnTie)', (s) => schedule(s, false), true],
  ['ordinal', (s) => ordinal(s), false],
  ['linear', (s) => linear(s), false],
  ['baseline', (s) => baseline(s), false],
];

// want: {count} from an exact reference; feasibleCompletions: list (optional) to test the common schedule
function check(gaps, signs, count, { comps = null, replayGaps = gaps, only = null, longestLen = null } = {}) {
  const strip = { gaps, signs };
  for (const [name, f, hasExp] of solvers) {
    if (only && !only.includes(name)) continue;
    const a = tryCall(name, strip, () => f(strip));
    if (!a) continue;
    rep.tick('solver runs');
    if (a.foldable !== (count > 0)) { rep.fail('wrong decision', { solver: name, gaps, signs, got: a.foldable, want: count > 0 }); continue; }
    if (hasExp) {
      const want = count > 0 ? Math.log2(count) : null;
      if (a.exponent !== want) rep.fail('wrong exponent', { solver: name, gaps, signs, got: a.exponent, want });
    }
    if (!a.foldable) continue;
    const r = replayMoves(replayGaps, signs, a.moves);
    if (!r.ok) rep.fail('illegal plan', { solver: name, gaps, signs, reason: r.reason });
    if (longestLen !== null && name !== 'linear' && name !== 'baseline' && a.moves.length !== longestLen)
      rep.fail('schedule is not a longest program', { solver: name, gaps, signs, got: a.moves.length, want: longestLen });
    if (comps && name !== 'linear' && name !== 'baseline') for (const c of comps) {
      // the same hinges and sides must work for every feasible completion (senses may differ)
      const rc = replayMoves(replayGaps, c, a.moves, { checkSense: false });
      if (!rc.ok) rep.fail('schedule not common to all completions', { solver: name, gaps, signs, completion: c, reason: rc.reason });
      rep.tick('common-schedule replays');
    }
  }
}

// 1. exhaustive: widths 1..W, N panels, all M/V/? words, vertex-oracle tables
{
  const plan = LONG ? [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 3], [8, 2], [9, 2], [5, 5], [6, 4]] : [[1, 3], [2, 3], [3, 3], [4, 3], [5, 3], [6, 3], [7, 2], [8, 2], [5, 4]];
  for (const [N, W] of plan) for (const g of widthVecs(N, W)) {
    if (!LONG && N === 8 && (g[1] + 2 * g[4] + g[6]) % 3) continue;
    const T = tables(g);
    const allQ = '?'.repeat(N - 1);
    const L = T.countOf(allQ) ? longest(g, allQ) : null;
    for (const w of words(N - 1, 'MV?')) {
      const count = T.countOf(w);
      let comps = null;
      if (count && N <= 6) comps = completions(w).filter((c) => T.countOf(c));
      check(g, w, count, { comps, longestLen: count ? L : null });
      rep.tick(`exhaustive strips (plan ${JSON.stringify(plan)})`);
    }
  }
}
// 1b. unit strips (always foldable): exponent must equal number of '?'-only classes; exhaustive to 11 marks
{
  for (let n = 1; n <= (LONG ? 12 : 10); n++) { const T = tables(U(n + 1)); for (const w of words(n, 'MV?')) { check(U(n + 1), w, T.countOf(w), { only: ['schedule(leftOnTie)', 'schedule(rightOnTie)', 'ordinal'] }); rep.tick('exhaustive unit mixed words'); } }
}

// 2. assignments(gaps): incremental edits, exponent, minimumPins
{
  const R = rng(4242);
  for (let N = 2; N <= (LONG ? 8 : 7); N++) for (const g of widthVecs(N, N <= 6 ? 3 : 2)) {
    const T = tables(g), n = N - 1;
    const ed = tryCall('assignments', g, () => assignments(g));
    if (!ed) continue;
    const cur = Array(n).fill('?');
    for (let step = 0; step < 40; step++) {
      const i = 1 + Math.floor(R() * n), s = 'MV?'[Math.floor(R() * 3)];
      ed.set(i, s); cur[i - 1] = s;
      const w = cur.join(''), count = T.countOf(w);
      const e = ed.exponent();
      if (e !== (count ? Math.log2(count) : null)) rep.fail('assignments wrong exponent', { g, w, got: e, want: count });
      const pins = ed.minimumPins();
      if ((pins === null) !== (count === 0)) rep.fail('minimumPins null mismatch', { g, w });
      if (pins && step % 4 === 0) {
        // for every feasible target extending w: revealing `pins` determines it; no smaller set does
        const targets = completions(w).filter((c) => T.countOf(c));
        const free = []; for (let k = 0; k < n; k++) if (cur[k] === '?') free.push(k + 1);
        if (pins.some((p) => cur[p - 1] !== '?')) rep.fail('minimumPins lists an already pinned mark', { g, w, pins });
        for (const t of targets.slice(0, 4)) {
          const reveal = (set) => { const a = [...w]; for (const p of set) a[p - 1] = t[p - 1]; return T.countOf(a.join('')); };
          if (reveal(pins) !== 1) rep.fail('minimumPins does not force the target', { g, w, t, pins });
          // minimality: no subset of free marks of size |pins|-1 forces
          if (pins.length && free.length <= 10) {
            const k = pins.length - 1;
            const idx = Array.from({ length: k }, (_, j) => j);
            let found = false;
            for (;;) {
              if (reveal(idx.map((j) => free[j])) === 1) { found = true; break; }
              let p = k - 1; while (p >= 0 && idx[p] === free.length - k + p) p--;
              if (p < 0) break;
              idx[p]++; for (let q = p + 1; q < k; q++) idx[q] = idx[q - 1] + 1;
            }
            if (found) rep.fail('minimumPins not minimal', { g, w, t, pins });
          }
          rep.tick('minimumPins targets');
        }
      }
      rep.tick('assignment edits');
    }
  }
}

// 3. medium N with few free marks: count by enumerating completions with my interval DP
{
  const R = rng(99);
  const T = LONG ? 2500 : 500;
  for (let t = 0; t < T; t++) {
    const N = 9 + Math.floor(R() * (t % 5 === 0 ? 80 : 30));
    let { gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 4), unit: t % 6 === 5 });
    const a = [...signs];
    const f = Math.floor(R() * 9);
    for (let j = 0; j < f; j++) a[Math.floor(R() * a.length)] = '?';
    if (t % 3 === 1) { const p = Math.floor(R() * a.length); a[p] = flip(a[p]); }
    if (t % 3 === 2) { // make more '?' but keep one or two adversarial pins
      for (let j = 0; j < a.length; j++) if (R() < 0.7 && a.filter((c) => c === '?').length < 10) a[j] = '?';
    }
    signs = a.join('');
    let count = 0; const comps = [];
    for (const c of completions(signs)) if (intervalDP(gaps, c).feasible()) { count++; if (comps.length < 6) comps.push(c); }
    check(gaps, signs, count, { comps });
    if (t % 5 === 0) {
      const big = gaps.map((x) => BigInt(x) * (2n ** 70n + 3n));
      check(big, signs, count, { comps, replayGaps: gaps, only: ['schedule(leftOnTie)', 'schedule(rightOnTie)', 'ordinal'] });
      const mx = Math.max(...gaps), near = gaps.map((x) => Number.MAX_SAFE_INTEGER - (mx - x));
      check(near, signs, count, { comps, replayGaps: gaps, only: ['schedule(leftOnTie)', 'schedule(rightOnTie)', 'ordinal'] });
    }
    rep.tick('medium strips (N 9..88, <=10 free marks) vs enumerated interval DP');
  }
}

// 4. long strips: Codex vs Codex (schedule both policies, ordinal, linear, baseline) + replay in my model
{
  const R = rng(31337);
  const sizes = LONG ? [200, 500, 1000, 3000, 6000] : [200, 500, 1500];
  for (const N of sizes) for (let t = 0; t < (LONG ? 30 : 10); t++) {
    let { gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 3), unit: t % 5 === 4 });
    const a = [...signs];
    for (let j = 0; j < a.length; j++) if (R() < [0, 0.3, 0.9, 1][t % 4]) a[j] = '?';
    if (t % 2) { const p = Math.floor(R() * a.length); a[p] = a[p] === '?' ? '?' : flip(a[p]); }
    signs = a.join('');
    const strip = { gaps, signs };
    const res = solvers.map(([name, f]) => [name, tryCall(name, { N }, () => f(strip))]);
    const dec = res.map(([, a]) => a?.foldable);
    if (new Set(dec).size !== 1) rep.fail('solvers disagree on decision (long strip)', { N, t, dec, gaps: gaps.join(''), signs });
    if (res[0][1]?.exponent !== res[1][1]?.exponent) rep.fail('tie policies disagree on exponent', { N, t });
    for (const [name, a] of res) if (a?.foldable) {
      const r = replayMoves(gaps, signs, a.moves);
      if (!r.ok) rep.fail('illegal plan (long strip)', { solver: name, N, t, reason: r.reason, gaps: gaps.join(','), signs });
      rep.tick('long-strip replays');
    }
    // infeasible answers cannot be confirmed by brute force here; for fully pinned strips use my interval DP
    if (!signs.includes('?') && N <= 1500) {
      const want = intervalDP(gaps, signs).feasible();
      if (dec[0] !== want) rep.fail('wrong decision (long pinned strip)', { N, t, got: dec[0], want });
      rep.tick('long pinned strips vs interval DP');
    }
    rep.tick('long strips cross-compared');
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
