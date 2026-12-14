// Long strips. Fixed-sign unit words up to 10^5 marks (3*10^5 with --long):
// sparse, dyadic, shortestAssigned and quadratic must agree with each other and
// with my own references (cubic all-hinges DP up to ~3000 marks; my own
// quadratic deepest-hinge DP, validated against the cubic one, up to 16385),
// and every plan must replay (linear reduced replay). Then shortestIndex /
// cutIndex / mixedIndex on long unequal-width strips against my interval DP.
import { replayReduced, intervalDP, unitCubic, randWord, paperfold, fibWord, thueMorse, unfoldStrip, nestedGeometry, reporter, rng, flip, ROOT } from './lib.mjs';
const { sparse } = await import(ROOT + '/lab/sparse.mjs');
const { dyadic } = await import(ROOT + '/lab/dyadic.mjs');
const { quadratic } = await import(ROOT + '/lab/quadratic.mjs');
const { shortestAssigned, shortestIndex } = await import(ROOT + '/lab/assigned.mjs');
const { cutIndex } = await import(ROOT + '/lab/cuts.mjs');
const { mixedIndex } = await import(ROOT + '/frontier/mixed.mjs');

const LONG = process.argv.includes('--long');
const rep = reporter('long strips' + (LONG ? ' (long)' : ''));
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };
const R = rng(555);
const neg = (s) => { let o = ''; for (let i = s.length - 1; i >= 0; i--) o += s[i] === 'M' ? 'V' : 'M'; return o; };
const accordion = (n, L) => { let w = randWord(R, Math.max(1, L - 1)); while (w.length < n) w = w + (R() < 0.5 ? 'M' : 'V') + neg(w.slice(w.length - (L - 1))); return w.slice(0, n); };
const families = {
  random: (n) => randWord(R, n),
  paperfold: (n) => paperfold(n),
  'paperfold suffix + noise': (n) => { let s = randWord(R, 2); while (s.length < 2 * n) s = s + (R() < 0.5 ? 'M' : 'V') + neg(s); const a = [...s.slice(s.length - n)]; for (let j = 0; j < 3; j++) { const p = Math.floor(R() * n); a[p] = flip(a[p]); } return a.join(''); },
  'accordion sqrt(2n)': (n) => accordion(n, Math.ceil(Math.sqrt(2 * n))),
  'accordion n^(1/3)': (n) => accordion(n, Math.ceil(Math.cbrt(n))),
  'accordion 33': (n) => accordion(n, 33),
  unfolded: (n) => unfoldStrip(R, n + 1, { unit: true }).signs,
  runs23: (n) => { let s = '', c = 'M'; while (s.length < n) { s += c.repeat(2 + Math.floor(R() * 2)); c = flip(c); } return s.slice(0, n); },
  fibonacciWord: (n) => fibWord(n),
  thueMorse: (n) => thueMorse(n),
  equal: (n) => 'M'.repeat(n),
  'antisymmetric about the middle': (n) => { const a = [...randWord(R, n)], h = n >> 1; for (let d = 1; h + d < n && h - d >= 0; d++) a[h + d] = flip(a[h - d]); return a.join(''); },
};

// my own quadratic two-ends DP (deepest legal overlap from each end suffices for fixed signs)
function ownQuadratic(pattern) {
  const n = pattern.length + 1, rad = unitRad(pattern);
  const idx = (l, r) => r * (r - 1) / 2 + l;
  const cost = new Uint16Array(n * (n + 1) / 2 + 1), deepL = new Int32Array(n + 1), deepR = new Int32Array(n + 1);
  for (let x = 0; x <= n; x++) { deepL[x] = 1; deepR[x] = 1; }
  for (let w = 2; w <= n; w++) for (let l = 0; l + w <= n; l++) {
    const r = l + w;
    if (w % 2 === 0) { const k = w / 2; if (rad[l + k] >= k) { deepL[l] = k; deepR[r] = k; } }
    const a = cost[idx(l + deepL[l], r)], b = cost[idx(l, r - deepR[r])];
    cost[idx(l, r)] = 1 + Math.min(a, b);
  }
  return cost[idx(0, n)];
}
function unitRad(pattern) {
  const n = pattern.length + 1, rad = new Int32Array(n + 1);
  for (let h = 1; h < n; h++) { let k = 1; while (h - k >= 1 && h + k <= n - 1 && pattern[h - k - 1] !== pattern[h + k - 1]) k++; rad[h] = k; }
  return rad;
}

const U = (n) => Array(n).fill(1);
function runUnit(word, ref, refName) {
  const n = word.length, gaps = U(n + 1);
  const res = [['dyadic', () => dyadic(word).moves], ['shortestAssigned', () => shortestAssigned({ gaps, signs: word }).moves]];
  if (n <= 140000) res.unshift(['sparse', () => sparse(word).moves]); // sparse tables would need several GB beyond this
  if (n <= 12000) res.push(['quadratic', () => quadratic(word)]);
  const lens = [];
  for (const [name, f] of res) {
    const moves = tryCall(name, { n }, f);
    if (!moves) continue;
    lens.push(moves.length);
    const r = replayReduced(gaps, word, moves);
    if (!r.ok) rep.fail('illegal plan', { solver: name, n, reason: r.reason, word: n < 400 ? word : undefined });
    if (ref !== null && moves.length !== ref) rep.fail('wrong optimum', { solver: name, n, got: moves.length, want: ref, refName, word: n < 400 ? word : undefined });
    rep.tick('solver runs on long unit words');
  }
  if (new Set(lens).size > 1) rep.fail('solvers disagree on a long word', { n, lens, word: n < 400 ? word : undefined });
}

// A. own quadratic reference validated against the cubic all-hinges DP
for (const n of [50, 127, 128, 129, 255, 256, 257, 600, 1000]) for (const [name, f] of Object.entries(families)) {
  const w = f(n);
  if (ownQuadratic(w) !== unitCubic(w).cost()) rep.fail('own quadratic reference disagrees with own cubic reference (harness bug)', { name, n });
  rep.tick('own quadratic reference validated against cubic (words)');
}
// B. cubic reference at ~3000 marks
for (const n of LONG ? [2500, 3000, 4095, 4096, 4097] : [3000]) for (const name of LONG ? Object.keys(families) : ['accordion sqrt(2n)', 'paperfold suffix + noise', 'unfolded']) {
  const w = families[name](n);
  runUnit(w, unitCubic(w).cost(), 'cubic all-hinges DP');
  rep.tick('words vs cubic all-hinges DP (' + (LONG ? '2500..4097' : '3000') + ' marks)');
}
// C. own quadratic reference up to 16385 marks
for (const n of LONG ? [4095, 4096, 4097, 8191, 8192, 8193, 10000, 16383, 16384, 16385] : [4095, 4096, 4097, 8191, 8192, 8193]) for (const [name, f] of Object.entries(families)) {
  const w = f(n);
  runUnit(w, ownQuadratic(w), 'own quadratic');
  rep.tick('words vs own quadratic DP (4095..' + (LONG ? 16385 : 8193) + ' marks)');
}
// D. beyond: solvers against each other only (+ replay)
for (const n of LONG ? [32767, 32768, 32769, 65535, 65536, 65537, 100000, 131071, 131072, 131073, 200003, 262144, 300000] : [32767, 32768, 32769, 65535, 65536, 65537, 100000]) for (const [name, f] of Object.entries(families)) {
  if (!LONG && !['random', 'accordion sqrt(2n)', 'paperfold suffix + noise', 'unfolded', 'accordion 33'].includes(name)) continue;
  runUnit(f(n), null, null);
  rep.tick('words cross-compared only (32767..' + (LONG ? 300000 : 100000) + ' marks)');
}

// E. unequal widths, long: shortestAssigned / shortestIndex / cutIndex / mixedIndex vs my interval DP
{
  const sizes = LONG ? [127, 128, 129, 255, 256, 257, 400, 511, 512, 513, 700, 1023, 1024, 1025] : [127, 128, 129, 255, 256, 257, 400, 513];
  for (const N of sizes) for (let t = 0; t < (LONG ? 10 : 5); t++) {
    let gaps, signs;
    if (t % 5 === 0) ({ gaps, signs } = unfoldStrip(R, N, { maxW: 3 }));
    else if (t % 5 === 1) { ({ gaps, signs } = unfoldStrip(R, N, { maxW: 2 })); const a = [...signs]; const p = Math.floor(R() * a.length); a[p] = flip(a[p]); signs = a.join(''); }
    else if (t % 5 === 2) { gaps = U(N); signs = families[Object.keys(families)[Math.floor(R() * 12)]](N - 1); }
    else if (t % 5 === 3) { gaps = nestedGeometry(R, N, 5); const s = unfoldStrip(R, N, { maxW: 1 }); signs = s.signs; }
    else { gaps = Array.from({ length: N }, (_, i) => (i % 2 ? 1 : 2)); signs = accordion(N - 1, 2 * Math.ceil(Math.sqrt(N / 2))); }
    const dp = intervalDP(gaps, signs), info = { N, t, gaps: N <= 130 ? gaps.join(',') : undefined, signs: N <= 130 ? signs : undefined };
    const one = tryCall('shortestAssigned', info, () => shortestAssigned({ gaps, signs }));
    if (one !== undefined) {
      if (one === null ? dp.cost() !== Infinity : one.moves.length !== dp.cost()) rep.fail('wrong optimum', { solver: 'shortestAssigned', ...info, got: one?.moves.length, want: dp.cost() });
      if (one && !replayReduced(gaps, signs, one.moves).ok) rep.fail('illegal plan', { solver: 'shortestAssigned', ...info });
    }
    const ix = tryCall('shortestIndex', info, () => shortestIndex({ gaps, signs }));
    const ci = tryCall('cutIndex', info, () => cutIndex({ gaps, signs }));
    const mi = tryCall('mixedIndex', info, () => mixedIndex({ gaps, signs }, { counts: true }));
    const all = N <= 257;
    const Q = all ? N * (N + 1) / 2 : 20000;
    let l = 0, r = 0, feasible = 0n;
    for (let q = 0; q < Q; q++) {
      if (all) { r++; if (r > N) { l++; r = l + 1; } } else { l = Math.floor(R() * N); r = l + 1 + Math.floor(R() * (N - l) * (q % 2 ? 1 : 0.2)); r = Math.min(r, N); }
      const want = dp.cost(l, r);
      if (want !== Infinity) feasible++;
      if (ix) {
        const got = ix.cost(l, r);
        if (got !== want) rep.fail('wrong cut cost', { ...info, l, r, got, want });
        if (q % (all ? 7 : 3) === 0) {
          const plan = ix.plan(l, r);
          if (want === Infinity ? plan !== null : (!plan || plan.moves.length !== want || !replayReduced(gaps.slice(l, r), signs.slice(l, r - 1), plan.moves.map((m) => ({ ...m, at: m.at - l }))).ok)) rep.fail('bad cut plan', { ...info, l, r });
        }
      }
      for (const [name, c] of [['cutIndex', ci], ['mixedIndex', mi]]) if (c) {
        if (c.possible(l, r) !== (want !== Infinity)) rep.fail('wrong cut decision', { solver: name, ...info, l, r });
        const b = c.blocker(l, r);
        if (want !== Infinity ? b !== null : (!b || b.l < l || b.r > r || dp.feasible(b.l, b.r) || (b.r - b.l > 1 && !(dp.feasible(b.l + 1, b.r) && dp.feasible(b.l, b.r - 1))))) rep.fail('bad blocker', { solver: name, ...info, l, r, b });
      }
      if (mi && mi.exponent(l, r) !== (want === Infinity ? null : 0)) rep.fail('wrong exponent on pinned cut', { ...info, l, r });
      rep.tick('cut queries on long pinned strips');
    }
    if (all) for (const [name, c] of [['cutIndex', ci], ['mixedIndex', mi]]) if (c && c.count !== feasible) rep.fail('wrong feasible-section count', { solver: name, ...info });
    rep.tick('long pinned width strips (N ' + sizes[0] + '..' + sizes.at(-1) + ')');
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
