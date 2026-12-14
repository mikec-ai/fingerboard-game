// Differential test: fixed-sign shortest programs.
// Solvers: sparse (all thresholds on small words), dyadic, quadratic, twoEnds,
// search (+ per-opening costs), batch, shortestAssigned, shortestIndex.
// References: the vertex oracle (small), then the all-hinges interval DPs of
// lib.mjs (validated here against the vertex oracle first).
import { solve, maskAfter } from './oracle.mjs';
import { replayPlan as replayMoves, intervalDP, unitCubic, words, widthVecs, randWord, paperfold, fibWord, thueMorse, unfoldStrip, reporter, rng, U, flip , ROOT } from './lib.mjs';
const { sparse } = await import(ROOT + '/lab/sparse.mjs');
const { dyadic } = await import(ROOT + '/lab/dyadic.mjs');
const { quadratic, families } = await import(ROOT + '/lab/quadratic.mjs');
const { shortestAssigned, shortestIndex } = await import(ROOT + '/lab/assigned.mjs');
const { twoEnds } = await import(ROOT + '/strip/two-ends.ts');
const { search } = await import(ROOT + '/strip/search.ts');
const { batch } = await import(ROOT + '/strip/shared.ts');

const LONG = process.argv.includes('--long');
const rep = reporter('fixed-sign shortest program' + (LONG ? ' (long)' : ''));

function tryCall(name, input, f) {
  try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; }
}

// Check one unit word against expected optimum `opt`.
function checkUnit(word, opt, { thresholds = false, small = true } = {}) {
  const gaps = U(word.length + 1);
  const cands = [
    ['sparse', () => sparse(word).moves],
    ['dyadic', () => dyadic(word).moves],
    ['assigned', () => shortestAssigned({ gaps, signs: word })?.moves],
  ];
  if (word.length <= 6000) cands.push(['quadratic', () => quadratic(word)]);
  if (word.length <= 64) {
    cands.push(['twoEnds', () => twoEnds(word).moves], ['search', () => search(word).program().moves]);
    if (small) cands.push(['batch', () => bat.solve(word).moves]);
  }
  if (thresholds) for (let b = 1; b <= word.length + 1; b++) cands.push(['sparse@' + b, () => sparse(word, { threshold: b }).moves]);
  for (const [name, f] of cands) {
    const moves = tryCall(name, word, f);
    if (moves === undefined) continue;
    if (!Array.isArray(moves)) { rep.fail('no plan', { solver: name, word }); continue; }
    if (moves.length !== opt) rep.fail('wrong optimum', { solver: name, word, got: moves.length, want: opt });
    const r = replayMoves(gaps, word, moves);
    if (!r.ok) rep.fail('illegal plan', { solver: name, word, reason: r.reason });
    rep.tick('unit solver runs');
  }
}
const bat = batch();

// 0. validate my interval DPs against the vertex oracle
{
  for (let n = 1; n <= (LONG ? 15 : 12); n++) for (const w of words(n, 'MV')) {
    const a = solve(U(n + 1), w, false).turns, b = unitCubic(w).cost(), c = intervalDP(U(n + 1), w).cost();
    if (a !== b || a !== c) rep.fail('reference DP mismatch (my own bug or reduced view wrong)', { w, a, b, c });
    rep.tick('reference DP validated, unit words');
  }
  for (let N = 2; N <= (LONG ? 8 : 7); N++) for (const g of widthVecs(N, N <= 6 ? 3 : 2)) for (const w of words(N - 1, 'MV')) {
    const a = solve(g, w, false).turns, c = intervalDP(g, w).cost();
    if (a !== c) rep.fail('reference DP mismatch (widths)', { g, w, a, c });
    rep.tick('reference DP validated, width strips');
  }
}

// 1. exhaustive unit words against the vertex oracle
{
  const maxN = LONG ? 17 : 13, thrN = LONG ? 12 : 10;
  for (let n = 1; n <= maxN; n++) for (const w of words(n, 'MV')) {
    const o = solve(U(n + 1), w, false).turns;
    checkUnit(w, o, { thresholds: n <= thrN, small: n <= 12 });
    rep.tick(`exhaustive unit words (1..${maxN} marks; all sparse thresholds through ${thrN})`);
  }
}

// 1b. search(pattern).openings: cost of the best program after each legal opening
{
  for (let n = 1; n <= (LONG ? 12 : 10); n++) for (const w of words(n, 'MV')) {
    const g = U(n + 1);
    const ops = tryCall('search.openings', w, () => search(w).openings);
    if (!ops) continue;
    const seen = new Set();
    for (const { at, cost } of ops) {
      seen.add(at);
      const m = maskAfter(g, w, [at]);
      const want = m === null ? Infinity : 1 + solve(g, w, false, m).turns;
      if (want !== cost) rep.fail('wrong opening cost', { w, at, got: cost, want });
    }
    // openings omitted by search must be dead ends in the vertex model
    for (let at = 1; at <= n; at++) if (!seen.has(at)) {
      const m = maskAfter(g, w, [at]);
      if (m !== null && solve(g, w, false, m).turns !== Infinity) rep.fail('missing opening', { w, at });
    }
    rep.tick('search openings words');
  }
}

// 2. medium/long unit words against my cubic all-hinges DP
function adversarialWords(R, n) {
  const out = [];
  out.push(randWord(R, n));
  const fam = families(n);
  out.push(fam.equal, fam.alternating, fam.paperfold, fam.fibonacci, fam.random);
  out.push(paperfold(n), fibWord(n), thueMorse(n));
  // antisymmetric about the middle (deep legal fold), and punctured
  for (const base of [randWord(R, n), paperfold(n)]) {
    const a = [...base], h = Math.floor(n / 2);
    for (let d = 1; h + d < n && h - d >= 0; d++) a[h + d] = flip(a[h - d]);
    out.push(a.join(''));
    const p = Math.floor(R() * n); a[p] = flip(a[p]); out.push(a.join(''));
  }
  // periodic with period p and doubled runs
  for (const p of [2, 3, 4, 5, 7, 8, 16]) { const u = randWord(R, p); out.push(u.repeat(Math.ceil(n / p)).slice(0, n)); }
  out.push(Array.from({ length: n }, (_, i) => ((i >> 1) & 1 ? 'V' : 'M')).join(''));
  out.push(Array.from({ length: n }, (_, i) => ((i >> 2) & 1 ? 'V' : 'M')).join(''));
  // unfolded (many deep folds available): cost about log n
  out.push(unfoldStrip(R, n + 1, { unit: true }).signs);
  // repeated doubling from random seeds = generalized paperfolding, then noise
  let s = randWord(R, 1 + Math.floor(R() * 3));
  while (s.length < n) s = s + (R() < 0.5 ? 'M' : 'V') + [...s].reverse().map(flip).join('');
  out.push(s.slice(0, n), s.slice(s.length - n));
  const t = [...s.slice(0, n)]; for (let j = 0; j < 3; j++) { const p = Math.floor(R() * n); t[p] = flip(t[p]); } out.push(t.join(''));
  return out;
}
{
  const R = rng(2026);
  const sizes = [15, 16, 17, 30, 31, 32, 33, 34, 62, 63, 64, 65, 66, 95, 96, 97, 127, 128, 129, 130, 255, 256, 257, 300, 511, 512, 513];
  if (LONG) sizes.push(1023, 1024, 1025, 1500, 2047, 2048, 2049);
  for (const n of sizes) for (let rounds = 0; rounds < (n <= 130 ? (LONG ? 40 : 8) : n <= 600 ? (LONG ? 6 : 2) : 1); rounds++) {
    for (const w of adversarialWords(R, n)) {
      checkUnit(w, unitCubic(w).cost(), { small: false });
      rep.tick('long unit words vs cubic DP (15..' + sizes.at(-1) + ' marks)');
    }
  }
  // random lengths
  for (let t = 0; t < (LONG ? 6000 : 1200); t++) {
    const n = 14 + Math.floor(R() * 120);
    const ws = adversarialWords(R, n);
    const w = ws[Math.floor(R() * ws.length)];
    checkUnit(w, unitCubic(w).cost(), { thresholds: t % 20 === 0, small: false });
    rep.tick('random-length unit words vs cubic DP (14..133 marks)');
  }
}

// 3. unequal widths: shortestAssigned and shortestIndex (cost + plan for every cut)
function checkAssigned(gaps, signs, ref, allCuts, rg = gaps) {
  const strip = { gaps, signs };
  const N = gaps.length;
  const one = tryCall('shortestAssigned', strip, () => shortestAssigned(strip));
  if (one !== undefined) {
    const want = ref(0, N);
    if (one === null) { if (want !== Infinity) rep.fail('wrong optimum', { solver: 'shortestAssigned', gaps, signs, got: null, want }); }
    else {
      if (one.moves.length !== want) rep.fail('wrong optimum', { solver: 'shortestAssigned', gaps, signs, got: one.moves.length, want });
      const r = replayMoves(rg, signs, one.moves);
      if (!r.ok) rep.fail('illegal plan', { solver: 'shortestAssigned', gaps, signs, reason: r.reason });
    }
    rep.tick('shortestAssigned strips');
  }
  if (!allCuts) return;
  const idx = tryCall('shortestIndex', strip, () => shortestIndex(strip));
  if (!idx) return;
  for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) {
    const want = ref(l, r);
    const got = tryCall('shortestIndex.cost', { gaps, signs, l, r }, () => idx.cost(l, r));
    if (got === undefined) continue;
    if (got !== want) rep.fail('wrong cut cost', { gaps, signs, l, r, got, want });
    const plan = tryCall('shortestIndex.plan', { gaps, signs, l, r }, () => idx.plan(l, r));
    if (plan === undefined) continue;
    if (want === Infinity) { if (plan !== null) rep.fail('plan for impossible cut', { gaps, signs, l, r }); }
    else if (!plan) rep.fail('no plan for possible cut', { gaps, signs, l, r });
    else {
      if (plan.moves.length !== want) rep.fail('wrong cut plan length', { gaps, signs, l, r, got: plan.moves.length, want });
      const rr = replayMoves(rg.slice(l, r), signs.slice(l, r - 1), plan.moves.map((m) => ({ ...m, at: m.at - l })));
      if (!rr.ok) rep.fail('illegal cut plan', { gaps, signs, l, r, reason: rr.reason });
    }
    rep.tick('shortestIndex cuts');
  }
}
{
  // exhaustive small, against the vertex oracle directly
  const maxN = LONG ? 8 : 7;
  for (let N = 1; N <= maxN; N++) for (const g of widthVecs(N, N <= 6 ? 3 : (N <= 7 ? 3 : 2))) for (const w of words(N - 1, 'MV')) {
    if (N === 7 && !LONG && (g[0] + g[3] + w.length) % 3) continue; // thin the largest layer in the quick run
    checkAssigned(g, w, (l, r) => solve(g.slice(l, r), w.slice(l, r - 1), false).turns, N <= 6);
    rep.tick(`exhaustive width strips vs vertex oracle (N<=${maxN}; widths 1..3 through 7 panels, 1..2 at 8)`);
  }
  // random: mostly foldable-by-construction, perturbed; against interval DP
  const R = rng(777);
  const T = LONG ? 6000 : 1200;
  for (let t = 0; t < T; t++) {
    const N = 2 + Math.floor(R() * (t % 10 === 0 ? 120 : 34));
    let { gaps, signs } = unfoldStrip(R, N, { maxW: 1 + Math.floor(R() * 4) });
    const mode = t % 4;
    if (mode === 1) { const a = [...signs]; const p = Math.floor(R() * a.length); if (a.length) a[p] = flip(a[p]); signs = a.join(''); }
    if (mode === 2) { gaps = gaps.slice(); gaps[Math.floor(R() * N)] += R() < 0.5 ? 1 : -0; }
    if (mode === 3) { gaps = Array.from({ length: N }, () => 1 + Math.floor(R() * 2)); signs = randWord(R, N - 1); }
    const dp = intervalDP(gaps, signs);
    checkAssigned(gaps, signs, dp.cost, N <= 40 || t % 50 === 0);
    rep.tick('random width strips vs interval DP (N 2..121)');
    if (t % 7 === 0) {
      // bigint twin, scaled past 2^53: same order structure, must give the same answer
      const big = gaps.map((x) => BigInt(x) * (2n ** 60n) + 1n * BigInt(x));
      checkAssigned(big, signs, dp.cost, N <= 24, gaps);
      // number twin near 2^53 (order preserved exactly): 2^53 - 1 - (maxW - g)
      const mx = Math.max(...gaps);
      const near = gaps.map((x) => Number.MAX_SAFE_INTEGER - (mx - x));
      checkAssigned(near, signs, dp.cost, N <= 24, gaps);
      rep.tick('bigint / near-2^53 twins');
    }
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
