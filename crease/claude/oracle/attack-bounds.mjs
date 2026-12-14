// Targeted attack on the lower bounds of review/explore/span.mjs.
// A bound is unsound iff it exceeds the optimum, so the dangerous inputs are
// words that fold in FEW turns. Generate exactly those by unfolding: starting
// from one panel, reverse a turn T times (mirror-negate a prefix or suffix
// outward around a new hinge). Every word produced folds in <= T turns, so
// any bound value > T is a counterexample. Exhaustive for T <= 6 (all unit words
// with optimum <= 6, up to 63 marks; T <= 7 and 127 marks with --long), random for larger T, plus random
// replacement of pins by '?' (which can only lower the optimum).
import { reporter, rng, flip , ROOT } from './lib.mjs';
const { spanBound, capacityBound, singletonBound } = await import(ROOT + '/review/explore/span.mjs');
const { shortestMixed } = await import(ROOT + '/review/mixed.mjs');

const LONG = process.argv.includes('--long');
const rep = reporter('lower-bound attack by unfolding' + (LONG ? ' (long)' : ''));
const neg = (s) => { let o = ''; for (let i = s.length - 1; i >= 0; i--) o += s[i] === 'M' ? 'V' : 'M'; return o; };
function* unfolds(w) {
  const m = w.length; // panels = m+1; add k panels, 1 <= k <= m+1
  for (let k = 1; k <= m + 1; k++) {
    const L = neg(w.slice(0, k - 1)), Rr = neg(w.slice(m - (k - 1)));
    yield L + 'M' + w; yield L + 'V' + w; yield w + 'M' + Rr; yield w + 'V' + Rr;
  }
}
const bounds = { spanBound, capacityBound, singletonBound, width: (s) => Math.ceil(Math.log2(s.length + 1)) };
function checkWord(w, T, R) {
  for (const [name, f] of Object.entries(bounds)) {
    const v = f(w);
    if (v > T) rep.fail('unsound bound', { bound: name, word: w, value: v, foldsIn: T });
  }
  if (R) {
    const a = [...w];
    for (let j = 0; j < a.length; j++) if (R() < 0.3) a[j] = '?';
    const q = a.join('');
    for (const [name, f] of Object.entries(bounds)) { const v = f(q); if (v > T) rep.fail('unsound bound', { bound: name, word: q, value: v, foldsIn: T }); }
  }
}
const R = rng(424242);
let level = new Set(['']);
const STORE = LONG ? 6 : 5, EX = STORE + 1;
for (let T = 1; T <= EX; T++) {
  if (T <= STORE) {
    const next = new Set();
    for (const w of level) for (const u of unfolds(w)) next.add(u);
    for (const w of next) { checkWord(w, T, R); rep.tick(`T=${T}: all distinct words reachable by ${T} unfoldings`); }
    // the solver itself on these: must report <= T (sound upper check) on a sample
    let i = 0; for (const w of next) if (i++ % (T <= 4 ? 1 : 97) === 0) {
      const a = shortestMixed({ gaps: Array(w.length + 1).fill(1), signs: w });
      if (a.turns > T) rep.fail('shortestMixed above a known program length', { w, got: a.turns, T });
      rep.tick('shortestMixed on unfolded words');
    }
    level = next;
  } else {
    // one more level without storing (long mode): all words with optimum <= 6
    for (const w of level) for (const u of unfolds(w)) { checkWord(u, T, LONG ? null : R); rep.tick(`T=${T}: words reachable by ${T} unfoldings (not deduplicated)`); }
  }
}
// random deep unfoldings, biased to deep (large k) steps so length ~ 2^T
for (let t = 0; t < (LONG ? 2000000 : 200000); t++) {
  const T = 3 + Math.floor(R() * 9);
  let w = '';
  for (let s = 0; s < T; s++) {
    const m = w.length, k = R() < 0.7 ? m + 1 - Math.floor(R() * R() * (m + 1)) : 1 + Math.floor(R() * (m + 1));
    const c = R() < 0.5 ? 'M' : 'V';
    w = R() < 0.5 ? neg(w.slice(0, k - 1)) + c + w : w + c + neg(w.slice(m - (k - 1)));
    if (w.length > 3000) break;
  }
  checkWord(w, T, R);
  rep.tick('random unfoldings, T 3..11');
}
// Monotonicity: freeing a pin must never raise a lower bound (if it did, soundness on
// fixed words would not carry over to mixed words). Random single-pin releases.
for (let t = 0; t < (LONG ? 3000000 : 300000); t++) {
  const n = 1 + Math.floor(R() * (t % 5 === 0 ? 300 : 40));
  let w = '';
  const alpha = ['MV', 'MV?', 'MMMV?', 'MV????'][t % 4];
  for (let i = 0; i < n; i++) w += alpha[Math.floor(R() * alpha.length)];
  const i = Math.floor(R() * n);
  if (w[i] === '?') continue;
  const q = w.slice(0, i) + '?' + w.slice(i + 1);
  for (const [name, f] of Object.entries(bounds)) if (f(q) > f(w)) rep.fail('bound rises when a pin is freed', { bound: name, pinned: w, freed: q, before: f(w), after: f(q) });
  rep.tick('pin releases (bound monotonicity)');
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
