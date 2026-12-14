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
console.log(`claims ok: ${n} README statements reproduced by the independent oracle`);
