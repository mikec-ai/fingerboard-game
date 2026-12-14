// Phase-1 self-test of the independent oracle: hand-worked examples, plus
// internal consistency (naive coordinate BFS vs bitmask engine vs
// min-over-completions) on exhaustive small ranges.
import assert from 'node:assert/strict';
import { solveNaive, solve, foldable, countCompletions, minOverCompletions, replay, allCuts, rng } from './oracle.mjs';

const U = (n) => Array(n).fill(1);
let checks = 0;
function expect(widths, signs, turns, count) {
  for (const r of [solveNaive(widths, signs), solve(widths, signs)]) {
    assert.equal(r.turns, turns, `${widths} ${signs}: turns ${r.turns} != ${turns}`);
    if (r.foldable) { const p = replay(widths, signs, r.plan); assert.ok(p.ok && p.turns === turns, p.reason); }
  }
  assert.equal(foldable(widths, signs), turns !== Infinity);
  if (count !== undefined) assert.equal(countCompletions(widths, signs), count, `${widths} ${signs} count`);
  checks++;
}

// hand-worked (derivations in REPORT.md, section "Phase 1")
expect([1], '', 0, 1);
expect([5], '', 0, 1);
expect([1, 1], 'M', 1, 1);
expect([3, 7], '?', 1, 2);
expect(U(3), 'MV', 2, 1);
expect(U(3), 'MM', 2, 1);
expect(U(4), 'MMM', 3, 1);   // fold at middle needs marks 1,3 opposite
expect(U(4), 'MVM', 3, 1);
expect(U(4), 'MMV', 2, 1);
expect(U(4), 'MVV', 2, 1);
expect(U(4), 'VMM', 2, 1);
expect(U(4), '???', 2, 8);
expect(U(4), 'M?M', 3, 2);
expect(U(4), 'M??', 2, 4);
expect([2, 1, 2], '??', Infinity, 0); // either first fold leaves a panel across the other mark
expect([2, 1, 2], 'MV', Infinity, 0);
expect([1, 2, 1], 'MM', 2, 1);
expect([1, 2, 1], '??', 2, 4);
expect([1, 1, 2], '??', 2, 4);
expect([2, 1, 1], 'MV', 2, 1);
expect([1, 2], 'V', 1, 1);
// accordion of 8 unit panels, alternating: 4+2+1 = fold in half thrice? marks 1..7 MVMVMVM:
// middle fold needs mirrored marks opposite: (3,5): M,M -> clash. So not 3.
// paperfolding word of order 3 (VVMVVMM up to convention) folds in exactly 3 turns:
expect(U(8), 'VVMVVMM', 3, 1);
expect(U(8), 'MMVMMVV', 3, 1);
// 5 unit panels, MVMV (pleat): fold at 2: marks 1,3 = M,M clash; at 3: marks 2,4 = V,V clash; end folds only -> 4
expect(U(5), 'MVMV', 4, 1);
// illegal replays
assert.equal(replay(U(4), 'MMM', [2, 1]).ok, false);          // sign clash at stacked marks 1,3
assert.equal(replay([2, 1, 2], '??', [1, 2]).ok, false);      // panel across
assert.equal(replay(U(3), 'MV', [1]).ok, false);              // mark left straight
assert.equal(replay(U(4), 'MMV', [2, 1]).ok, true);
assert.equal(replay(U(4), 'MMV', [2, 3]).ok, true);
assert.equal(replay(U(4), 'MMV', [2, 1, 3]).ok, false);       // 3 already bent

// exhaustive agreement naive BFS == bitmask engine == min over completions
function* words(n, alpha) {
  const a = Array(n).fill(0);
  for (;;) {
    yield a.map((i) => alpha[i]).join('');
    let k = 0;
    while (k < n && a[k] === alpha.length - 1) a[k++] = 0;
    if (k === n) return;
    a[k]++;
  }
}
function* widthVecs(n, max) {
  const a = Array(n).fill(1);
  for (;;) {
    yield a.slice();
    let k = 0;
    while (k < n && a[k] === max) a[k++] = 1;
    if (k === n) return;
    a[k]++;
  }
}
let n1 = 0;
for (let N = 1; N <= 9; N++) for (const s of words(N - 1, 'MV?')) {
  if (N > 7 && s.includes('?') && N > 8) continue;
  const a = solveNaive(U(N), s), b = solve(U(N), s);
  assert.equal(a.turns, b.turns, `unit ${s}`);
  assert.equal(b.turns, minOverCompletions(U(N), s), `unit ${s} completions`);
  assert.equal(countCompletions(U(N), s), 2 ** (s.split('?').length - 1)); // unit strips always fold (end folds)
  assert.ok(replay(U(N), s, b.plan).ok);
  n1++;
}
let n2 = 0;
for (let N = 1; N <= 5; N++) for (const w of widthVecs(N, 3)) for (const s of words(N - 1, 'MV?')) {
  const a = solveNaive(w, s), b = solve(w, s);
  assert.equal(a.turns, b.turns, `${w} ${s}`);
  assert.equal(b.turns, minOverCompletions(w, s));
  assert.equal(b.foldable, countCompletions(w, s) > 0);
  assert.equal(b.foldable, foldable(w, s));
  if (b.foldable) assert.ok(replay(w, s, b.plan).ok);
  n2++;
}
const R = rng(12345);
let n3 = 0;
for (let t = 0; t < 3000; t++) {
  const N = 2 + Math.floor(R() * 9);
  const w = Array.from({ length: N }, () => 1 + Math.floor(R() * (R() < 0.5 ? 2 : 5)));
  const s = Array.from({ length: N - 1 }, () => 'MV?'[Math.floor(R() * 3)]).join('');
  const a = solveNaive(w, s), b = solve(w, s);
  assert.equal(a.turns, b.turns, `${w} ${s}`);
  if (b.foldable) assert.ok(replay(w, s, b.plan).ok);
  n3++;
}
// cuts
const cuts = allCuts([1, 2, 1, 2, 1], 'M?V?');
assert.equal(cuts.get('0,5').foldable, false);
assert.equal(cuts.get('1,4').foldable, false); // [2,1,2]
assert.equal(cuts.get('0,3').foldable, true);  // [1,2,1]
assert.equal(cuts.get('0,3').count, 2);
console.log(`selftest ok: ${checks} hand-worked, ${n1} unit words, ${n2} width words, ${n3} random`);
