// Spot-check concrete statements made in Codex's READMEs against the vertex oracle.
import assert from 'node:assert/strict';
import { solve, foldable, countCompletions, maskAfter, completions, allCuts } from './oracle.mjs';
import { replayMoves, U } from './lib.mjs';
let n = 0; const ok = (c, msg) => { assert.ok(c, msg); n++; };

// lab/README: strip MVVMMMM, gaps 3,1,1,2,2,1,1,3
{
  const g = [3, 1, 1, 2, 2, 1, 1, 3], s = 'MVVMMMM';
  const cuts = allCuts(g, s);
  let feasible = 0; for (const v of cuts.values()) if (v.foldable) feasible++;
  ok(feasible === 31 && cuts.size === 36, '31 of 36 sections fold');
  ok(!cuts.get('0,8').foldable && cuts.get('0,7').foldable && cuts.get('0,7').turns === 3, 'cost(0,7) = 3, whole strip impossible');
  ok(!cuts.get('4,8').foldable && cuts.get('5,8').foldable && cuts.get('4,7').foldable, 'blocker {4,8} is a minimal obstruction');
  ok(replayMoves(g.slice(0, 7), s.slice(0, 6), [4, 2, 1].map((at) => ({ at, left: false, sense: s[at - 1] })), { checkSense: false }).ok, 'right turns at 4, 2, 1');
}
// frontier/README: gaps 3,1,1,2,2,1,1,3 signs M???V??
{
  const g = [3, 1, 1, 2, 2, 1, 1, 3], s = 'M???V??';
  const cuts = allCuts(g, s);
  let feasible = 0; for (const v of cuts.values()) if (v.foldable) feasible++;
  ok(feasible === 35, '35 feasible sections');
  ok(cuts.get('0,7').count === 8 && cuts.get('1,8').count === 16 && cuts.get('0,8').count === 0, 'exponents 3, 4, null');
  // soft prices: one unit for violating M at mark 1 or V at mark 5: cheapest cost 1 with 8 patterns
  let best = Infinity, ties = 0;
  for (const c of completions('???????')) if (foldable(g, c)) { const cost = (c[0] !== 'M') + (c[4] !== 'V'); if (cost < best) { best = cost; ties = 1; } else if (cost === best) ties++; }
  ok(best === 1 && ties === 8, 'optimum cost 1, exponent 3');
}
// mixed/README: four equal panels, end-first admits all 8 words, middle-first only 4
{
  const g = U(4);
  let viaMiddle = 0, all = 0;
  for (const c of completions('???')) { if (foldable(g, c)) all++; const m = maskAfter(g, c, [2]); if (m !== null && solve(g, c, false, m).foldable) viaMiddle++; }
  ok(all === 8 && viaMiddle === 4, '8 words, 4 through the middle opening');
  ok(countCompletions([2, 1, 1, 2], 'M??') === 2, 'gaps 2,1,1,2 with mark 1 = M: two labelings');
  ok(countCompletions([2, 1, 1, 2], 'M?M') === 0, 'marks 1 and 3 both M: none');
  ok(countCompletions([2, 1, 1, 2], 'MM?') === 1 && countCompletions([2, 1, 1, 2], 'MV?') === 1, 'revealing mark 2 determines the labeling');
}
// review/README: eight unit panels M????VM
{
  const g = U(8), s = 'M????VM';
  ok(solve(g, s).turns === 4, 'best completion needs 4 turns');
  const a = maskAfter(g, s, [7, 4]), b = maskAfter(g, s, [6, 4]);
  ok(a !== null && b !== null, 'both openings legal');
  ok(solve(g, s, false, a).turns === 2 && solve(g, s, false, b).turns === 3, 'after 7,4: two more turns; after 6,4: three');
  ok(countCompletions(g, 'M???V??') === 32 && solve(g, 'M???V??').turns === 4, 'M???V??: 32 words, 4 turns');
}
// lab/README: greedy counterexample MMMMVVM has optimum 4
ok(solve(U(8), 'MMMMVVM').turns === 4, 'MMMMVVM optimum 4');
// review/README + paper: on all 88,573 unit words through ten marks the bounds equal the optimum
// width 56,801, combined walk 75,729, capacity 76,329, singleton 77,725 times
{
  const { tables, untern } = await import('./tables.mjs');
  const { spanBound, capacityBound, singletonBound } = await import('../../review/explore/span.mjs');
  let total = 1, width = 1, span = 1, cap = 1, single = 1; // the empty word
  for (let m = 1; m <= 10; m++) {
    const T = tables(U(m + 1));
    for (let t = 0; t < 3 ** m; t++) {
      const w = untern(t, m), opt = T.turns[t], wb = Math.ceil(Math.log2(m + 1));
      total++; if (wb === opt) width++; if (Math.max(wb, spanBound(w)) === opt) span++; if (capacityBound(w) === opt) cap++; if (singletonBound(w) === opt) single++;
    }
  }
  ok(total === 88573 && width === 56801 && span === 75729 && cap === 76329 && single === 77725, `bound tightness counts ${[total, width, span, cap, single]}`);
}
// mixed/longest.mjs census (2..7 panels, widths 1..3): 3276 strips, 973 feasible, 18870 complete
// histories, 9754 of maximal length, 732 geometries with histories of different lengths, 32222 foldable words
{
  const { programs, longest } = await import('./oracle.mjs');
  const { widthVecs } = await import('./lib.mjs');
  let strips = 0, feasible = 0, routes = 0, longestRoutes = 0, different = 0, words = 0;
  for (let N = 2; N <= 7; N++) for (const g of widthVecs(N, 3)) {
    strips++;
    const q = '?'.repeat(N - 1), c = countCompletions(g, q);
    words += c;
    if (!c) continue;
    feasible++;
    const L = longest(g, q); let shorter = false;
    for (const p of programs(g, q)) { routes++; if (p.length === L) longestRoutes++; else shorter = true; }
    if (shorter) different++;
  }
  ok(strips === 3276 && feasible === 973 && routes === 18870 && longestRoutes === 9754 && different === 732 && words === 32222, `census ${[strips, feasible, routes, longestRoutes, different, words]}`);
}
console.log(`claims ok: ${n} README statements reproduced by the independent oracle`);
