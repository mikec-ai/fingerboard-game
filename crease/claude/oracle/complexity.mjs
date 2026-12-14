// Empirical check of the asymptotic claims by counting work (loop iterations +
// function calls in instrumented copies of Codex's sources; see instrument.mjs).
// For each solver and input family, prints work / f(N) for doubling N, where f
// is the claimed bound. A flat or falling column supports the claim on that
// family; a steadily rising one is a candidate blow-up.
import { build } from './instrument.mjs';
import { rng, randWord, paperfold, fibWord, thueMorse, unfoldStrip, flip } from './lib.mjs';

const LONG = process.argv.includes('--long');
const dir = await build();
if (!dir) { console.log('complexity: parser not available, skipped'); process.exit(0); }
globalThis.__c = { n: 0 };
const { sparse } = await import(dir + '/lab/sparse.mjs');
const { dyadic } = await import(dir + '/lab/dyadic.mjs');
const { shortestAssigned, shortestIndex } = await import(dir + '/lab/assigned.mjs');
const { cutIndex } = await import(dir + '/lab/cuts.mjs');
const { mixedIndex } = await import(dir + '/frontier/mixed.mjs');
const { schedule } = await import(dir + '/review/scan.mjs');
const { ordinal } = await import(dir + '/mixed/ordinal.ts');
const { assignments } = await import(dir + '/mixed/assignments.ts');
const { repair } = await import(dir + '/mixed/repair.ts');

const neg = (s) => { let o = ''; for (let i = s.length - 1; i >= 0; i--) o += s[i] === 'M' ? 'V' : 'M'; return o; };
// accordion(L): hinges every L marks, each with antisymmetry radius >= L (many "heavy" centres)
function accordion(n, L, R) { let w = randWord(R, Math.max(1, L - 1)); while (w.length < n) w = w + (R() < 0.5 ? 'M' : 'V') + neg(w.slice(w.length - (L - 1))); return w.slice(0, n); }
function runs(n, R, lens) { let s = '', c = 'M'; while (s.length < n) { s += c.repeat(lens[Math.floor(R() * lens.length)]); c = flip(c); } return s.slice(0, n); }
function genPaper(n, R) { let s = randWord(R, 2); while (s.length < n) s = s + (R() < 0.5 ? 'M' : 'V') + neg(s); return s.slice(0, n); }
const signFamilies = {
  equal: (n) => 'M'.repeat(n),
  alternating: (n) => 'MV'.repeat(n).slice(0, n),
  random: (n, R) => randWord(R, n),
  paperfold: (n) => paperfold(n),
  paperSuffix: (n, R) => { const s = genPaper(2 * n, R); return s.slice(s.length - n); },
  fibonacciWord: (n) => fibWord(n),
  thueMorse: (n) => thueMorse(n),
  runs23: (n, R) => runs(n, R, [2, 3]),
  runs2: (n) => 'MMVV'.repeat(n).slice(0, n),
  'accordion sqrt(n/2)': (n, R) => accordion(n, Math.ceil(Math.sqrt(n / 2)), R),
  'accordion sqrt(2n)': (n, R) => accordion(n, Math.ceil(Math.sqrt(2 * n)), R),
  'accordion n^(1/3)': (n, R) => accordion(n, Math.ceil(Math.cbrt(n)), R),
  'accordion 8': (n, R) => accordion(n, 8, R),
  unfolded: (n, R) => unfoldStrip(R, n + 1, { unit: true }).signs,
  'multi-scale accordion': (n, R) => { let w = randWord(R, 3); let L = 4; while (w.length < n) { for (let j = 0; j < 4 && w.length < n; j++) w = w + (R() < 0.5 ? 'M' : 'V') + neg(w.slice(w.length - Math.min(w.length, L - 1))); L *= 2; } return w.slice(0, n); },
};
const ruler = (N) => Array.from({ length: N }, (_, i) => { let k = i + 1, c = 1; while (!(k & 1)) { k >>= 1; c++; } return c; });
const gapFamilies = {
  unit: (N) => Array(N).fill(1),
  ruler: (N) => ruler(N),
  'valley K,1..1,K': (N) => [N, ...Array(N - 2).fill(1), N],
  'nested valleys': (N) => Array.from({ length: N }, (_, i) => 1 + Math.min(i, N - 1 - i) % 7 + (Math.min(i, N - 1 - i) === 0 ? 100 : 0)),
  'V shape': (N) => Array.from({ length: N }, (_, i) => 1 + Math.abs(i - (N >> 1))),
  'tent': (N) => Array.from({ length: N }, (_, i) => 1 + Math.min(i, N - 1 - i)),
  'random 1..3': (N, R) => Array.from({ length: N }, () => 1 + Math.floor(R() * 3)),
  'unfolded widths': (N, R) => unfoldStrip(R, N, { maxW: 3 }).gaps,
  'ruler mod 3': (N) => ruler(N).map((x) => 1 + (x % 3)),
  'comb 2,1': (N) => Array.from({ length: N }, (_, i) => (i % 2 ? 1 : 2)),
  'staircase blocks': (N) => Array.from({ length: N }, (_, i) => 1 + Math.floor(Math.sqrt(i))),
};

function table(title, claim, f, sizes, families, run) {
  console.log(`\n== ${title}   claimed ${claim};  columns: work / f(N) at N = ${sizes.join(', ')}`);
  let worst = { growth: 0 };
  for (const [name, gen] of Object.entries(families)) {
    const row = [];
    for (const N of sizes) {
      const R = rng(1000 + N);
      const input = gen(N, R);
      globalThis.__c.n = 0;
      let ok = true;
      try { run(input, N, R); } catch (e) { ok = String(e).slice(0, 60); }
      row.push(ok === true ? globalThis.__c.n / f(N) : NaN);
      if (ok !== true) console.log(`   !! ${name} N=${N}: ${ok}`);
    }
    const growth = row.at(-1) / row[Math.max(0, row.length - 4)];
    const slope = Math.log2(row.at(-1) * f(sizes.at(-1)) / (row.at(-2) * f(sizes.at(-2)))) / Math.log2(sizes.at(-1) / sizes.at(-2));
    if (growth > worst.growth) worst = { growth, name };
    console.log(`   ${name.padEnd(24)} ${row.map((x) => x.toFixed(2).padStart(8)).join('')}   last-doubling exponent ${slope.toFixed(2)}`);
  }
  console.log(`   worst normalised growth over the last three doublings: x${worst.growth.toFixed(2)} (${worst.name})`);
}
const pow2 = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => 2 ** (a + i));
const lg = Math.log2;

table('sparse (unit, fixed signs)', 'O(N sqrt N)', (n) => n * Math.sqrt(n), pow2(10, LONG ? 16 : 14), signFamilies, (w) => sparse(w));
table('dyadic (unit, fixed signs)', 'O(N log^2 N)', (n) => n * lg(n) ** 2, pow2(10, LONG ? 18 : 16), signFamilies, (w) => dyadic(w));
table('dyadic vs N log N (for reference)', '-', (n) => n * lg(n), pow2(10, LONG ? 18 : 16), signFamilies, (w) => dyadic(w));
// unequal-width optimiser: foldable strips built by unfolding, plus gap families with random signs
const fixedFamilies = {
  'unfolded widths 1..3': (N, R) => unfoldStrip(R, N, { maxW: 3 }),
  'unfolded unit': (N, R) => unfoldStrip(R, N, { unit: true }),
  'unit accordion sqrt(2n)': (N, R) => ({ gaps: Array(N).fill(1), signs: accordion(N - 1, Math.ceil(Math.sqrt(2 * N)), R) }),
  'unit paperfold': (N) => ({ gaps: Array(N).fill(1), signs: paperfold(N - 1) }),
  'ruler + paperfold': (N) => ({ gaps: ruler(N), signs: paperfold(N - 1) }),
  'tent + random': (N, R) => ({ gaps: gapFamilies.tent(N), signs: randWord(R, N - 1) }),
  'comb 2,1 + accordion': (N, R) => ({ gaps: gapFamilies['comb 2,1'](N), signs: accordion(N - 1, 2 * Math.ceil(Math.sqrt(N / 2)), R) }),
};
table('shortestAssigned (unequal widths, fixed signs)', 'O(N log^2 N)', (n) => n * lg(n) ** 2, pow2(10, LONG ? 17 : 15), fixedFamilies, (s) => shortestAssigned(s));
table('shortestIndex build + 1000 cost queries', 'O(N log^2 N) + 1000 O(log N)', (n) => n * lg(n) ** 2, pow2(10, LONG ? 16 : 14), fixedFamilies, (s, N, R) => { const ix = shortestIndex(s); for (let q = 0; q < 1000; q++) { const l = Math.floor(R() * N), r = l + 1 + Math.floor(R() * (N - l)); ix.cost(l, r); } });
table('cutIndex build (fixed signs)', 'O(N)', (n) => n, pow2(10, LONG ? 20 : 18), fixedFamilies, (s) => cutIndex(s));

const mixedFamilies = {};
for (const [name, gen] of Object.entries(gapFamilies)) for (const mode of ['free', 'sparse pins', 'pinned'])
  mixedFamilies[`${name} / ${mode}`] = (N, R) => ({ gaps: gen(N, R), signs: mode === 'free' ? '?'.repeat(N - 1) : randWord(R, N - 1, mode === 'pinned' ? 'MV' : 'MV??????????????') });
mixedFamilies['unfolded, half freed'] = (N, R) => { const s = unfoldStrip(R, N, { maxW: 3 }); return { gaps: s.gaps, signs: [...s.signs].map((c) => (R() < 0.5 ? '?' : c)).join('') }; };
mixedFamilies['ruler + paperfold signs'] = (N) => ({ gaps: ruler(N), signs: paperfold(N - 1) });
const big = pow2(10, LONG ? 20 : 18);
table('review/scan.mjs schedule', 'O(N)', (n) => n, big, mixedFamilies, (s) => schedule(s));
table('mixed/ordinal.ts', 'O(N)', (n) => n, big, mixedFamilies, (s) => ordinal(s));
table('frontier mixedIndex build (plain)', 'O(N)', (n) => n, big, mixedFamilies, (s) => mixedIndex(s));
table('frontier mixedIndex build (counts) + 1000 exponent/blocker queries', 'O(N) + 1000 O(1)', (n) => n, big, mixedFamilies, (s, N, R) => { const ix = mixedIndex(s, { counts: true }); for (let q = 0; q < 1000; q++) { const l = Math.floor(R() * N), r = l + 1 + Math.floor(R() * (N - l)); ix.exponent(l, r); ix.blocker(l, r); } });
table('frontier mixedIndex build (prices)', 'O(N)', (n) => n, pow2(10, LONG ? 18 : 16), mixedFamilies, (s, N, R) => mixedIndex(s, { prices: Array.from({ length: N - 1 }, () => [Math.floor(R() * 3), Math.floor(R() * 3)]) }));
table('mixed assignments() build + N edits', 'O(N) + N O(1)', (n) => n, pow2(10, LONG ? 18 : 16), gapFamilies, (g, N, R) => { const ed = assignments(g); for (let i = 0; i < N; i++) { ed.set(1 + Math.floor(R() * (N - 1)), 'MV?'[Math.floor(R() * 3)]); ed.exponent(); } });

// per-query work of the online optimiser: claimed O(log N) per cost query
{
  console.log('\n== shortestIndex.cost(l,r): work per query (claimed O(log N)); mean and max over 20000 random cuts');
  for (const [name, gen] of Object.entries(fixedFamilies)) {
    const row = [];
    for (const N of pow2(10, LONG ? 16 : 14)) {
      const R = rng(4000 + N), s = gen(N, R), ix = shortestIndex(s);
      let sum = 0, max = 0;
      for (let q = 0; q < 20000; q++) {
        const l = Math.floor(R() * N), r = l + 1 + Math.floor(R() * (N - l) * (q % 2 ? 1 : 0.1));
        globalThis.__c.n = 0; ix.cost(l, Math.min(N, r));
        sum += globalThis.__c.n; if (globalThis.__c.n > max) max = globalThis.__c.n;
      }
      row.push(`${(sum / 20000).toFixed(0)}/${max}`);
    }
    console.log(`   ${name.padEnd(26)} ${row.map((x) => x.padStart(10)).join('')}`);
  }
}
