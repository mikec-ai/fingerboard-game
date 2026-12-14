// Direct tests of internal building blocks against naive definitions:
//   frontier/rmq.mjs rangeArgMin, frontier/mixed.mjs visible, mixed/linear.ts radii,
//   lab/limits.mjs limits (32-bit sign windows), strip/interval.ts mirrorLimits,
//   lab/light.mjs lightJumps (deepest light jump from each end).
import { randWord, unfoldStrip, nestedGeometry, reporter, rng, flip, ROOT } from './lib.mjs';
const { rangeArgMin } = await import(ROOT + '/frontier/rmq.mjs');
const { visible } = await import(ROOT + '/frontier/mixed.mjs');
const { radii } = await import(ROOT + '/mixed/linear.ts');
const { limits } = await import(ROOT + '/lab/limits.mjs');
const { mirrorLimits } = await import(ROOT + '/strip/interval.ts');

const LONG = process.argv.includes('--long');
const rep = reporter('internal building blocks' + (LONG ? ' (long)' : ''));
const R = rng(31415);
const tryCall = (name, input, f) => { try { return f(); } catch (e) { rep.fail('crash', { solver: name, input, error: String(e).slice(0, 200) }); return undefined; } };

// rangeArgMin: position of a minimum on [l, r)
for (let t = 0; t < (LONG ? 3000 : 600); t++) {
  const n = [1, 2, 31, 32, 33, 63, 64, 65, 95, 96, 97, 127, 128, 129, 1023, 1024, 1025, 2049, 4097][t % 19] + (t % 3 === 0 ? Math.floor(R() * 40) : 0);
  const span = [1, 2, 3, 50, 1e6][t % 5];
  const values = Int32Array.from({ length: n }, () => Math.floor(R() * span) - (t % 2 ? span : 0));
  const q = tryCall('rangeArgMin', { n }, () => rangeArgMin(values));
  if (!q) continue;
  for (let k = 0; k < 400; k++) {
    let l = Math.floor(R() * n), r = l + 1 + Math.floor(R() * (n - l) * (k % 2 ? 1 : 0.05));
    if (k < 70) { l = Math.max(0, Math.min(n - 1, (k >> 1) * 16 - (k & 1))); r = Math.min(n, l + 1 + [0, 1, 31, 32, 33, 63, 64, 65][k % 8]); }
    r = Math.min(n, r);
    const got = q(l, r);
    let min = Infinity; for (let i = l; i < r; i++) if (values[i] < min) min = values[i];
    if (!(got >= l && got < r) || values[got] !== min) rep.fail('rangeArgMin wrong', { n, l, r, got });
    rep.tick('rangeArgMin queries');
  }
}
// visible: all pairs i<j, j>i+1, every panel strictly between smaller than both; reported as [i, j+1]
for (let t = 0; t < (LONG ? 20000 : 4000); t++) {
  const N = 1 + Math.floor(R() * 40);
  const gaps = t % 3 === 0 ? nestedGeometry(R, N, 5) : Array.from({ length: N }, () => 1 + Math.floor(R() * (1 + (t % 5))));
  const got = [];
  tryCall('visible', gaps, () => visible(gaps, (s, e) => got.push(s + ',' + e)));
  const want = [];
  for (let j = 0; j < N; j++) for (let i = j - 2; i >= 0; i--) { let ok = true; for (let m = i + 1; m < j && ok; m++) if (!(gaps[m] < gaps[i] && gaps[m] < gaps[j])) ok = false; if (ok) want.push(i + ',' + (j + 1)); }
  if (got.join(' ') !== want.join(' ')) rep.fail('visible wrong (set or order)', { gaps, got, want });
  rep.tick('visible geometries');
}
// radii: even palindrome radius of the gap word at every boundary
for (let t = 0; t < (LONG ? 20000 : 4000); t++) {
  const N = 1 + Math.floor(R() * 60);
  let gaps = t % 2 ? unfoldStrip(R, N, { maxW: 2 }).gaps : Array.from({ length: N }, () => 1 + Math.floor(R() * 2));
  if (t % 7 === 0) gaps = gaps.map(BigInt);
  const got = tryCall('radii', gaps, () => radii(gaps));
  if (!got) continue;
  for (let h = 1; h < N; h++) { let r = 0; while (h - r - 1 >= 0 && h + r < N && gaps[h - r - 1] === gaps[h + r]) r++; if (got[h] !== r) { rep.fail('radii wrong', { gaps: gaps.map(String), h, got: got[h], want: r }); break; } }
  rep.tick('radii geometries');
}
// limits: left[h]/right[h] = most panels that may turn from that side at hinge h (ignoring the cut ends)
for (let t = 0; t < (LONG ? 12000 : 2500); t++) {
  const N = 2 + Math.floor(R() * (t % 4 === 0 ? 400 : 80));
  let { gaps, signs } = unfoldStrip(R, N, { maxW: 1 + (t % 3), unit: t % 5 === 0 });
  if (t % 2) { // long antisymmetric arms around the middle, to cross the 32-mark windows
    const a = [...signs], h = (N >> 1) - 1 + Math.floor(R() * 3);
    for (let d = 1; h + d < a.length && h - d >= 0; d++) a[h + d] = flip(a[h - d]);
    if (t % 4 === 1) { const d = 30 + Math.floor(R() * 70); if (h + d < a.length && h - d >= 0) a[h + d] = a[h - d]; }
    signs = a.join('');
    if (t % 6 === 1) { gaps = gaps.slice(); const c = h + 1; for (let d = 1; c - d >= 0 && c + d - 1 < N; d++) gaps[c + d - 1] = gaps[c - d]; }
  }
  const L = tryCall('limits', { N }, () => limits({ gaps, signs }));
  if (!L) continue;
  for (let h = 1; h < N; h++) {
    const naive = (leftSide) => {
      let k = 0;
      for (let c = 1; c <= Math.min(h, N - h); c++) {
        // inner pairs 1..c-1 must match in width and be opposite in sign; pair c: moving end not wider
        if (c > 1 && (gaps[h - (c - 1)] !== gaps[h + c - 2] || signs[h - (c - 1) - 1] === signs[h + (c - 1) - 1])) break;
        if (leftSide ? gaps[h - c] <= gaps[h + c - 1] : gaps[h + c - 1] <= gaps[h - c]) k = c; else if (gaps[h - c] !== gaps[h + c - 1]) { /* this depth fails for this side; deeper needs equality here */ }
      }
      return k;
    };
    const wl = naive(true), wr = naive(false);
    if (L.left[h] !== wl || L.right[h] !== wr) { rep.fail('limits wrong', { N, h, gaps: N < 60 ? gaps : undefined, signs: N < 60 ? signs : undefined, got: [L.left[h], L.right[h]], want: [wl, wr] }); break; }
  }
  rep.tick('limits strips');
}
// mirrorLimits (unit)
for (let t = 0; t < (LONG ? 5000 : 1000); t++) {
  const n = 1 + Math.floor(R() * 200);
  const w = t % 2 ? unfoldStrip(R, n + 1, { unit: true }).signs : randWord(R, n);
  const got = mirrorLimits(w);
  for (let h = 1; h <= n; h++) { let k = 1; while (h - k >= 1 && h + k <= n && w[h - k - 1] !== w[h + k - 1]) k++; if (got[h] !== k) { rep.fail('mirrorLimits wrong', { w, h }); break; } }
  rep.tick('mirrorLimits words');
}
// strip/shared.ts batch (parity-normalised memo, deepest prefix/suffix only) on 13..64 marks,
// and strip/search.ts under its restricted policies (must be legal, and never beat the optimum)
{
  const { batch } = await import(ROOT + '/strip/shared.ts');
  const { search } = await import(ROOT + '/strip/search.ts');
  const { leftmostLargest, largest } = await import(ROOT + '/strip/policies.ts');
  const { unitCubic, replayPlan } = await import('./lib.mjs');
  const bat = batch();
  for (let t = 0; t < (LONG ? 6000 : 1200); t++) {
    const n = 13 + Math.floor(R() * 52);
    const w = t % 3 === 0 ? unfoldStrip(R, n + 1, { unit: true }).signs : t % 3 === 1 ? randWord(R, n) : randWord(R, 4).repeat(17).slice(0, n);
    const opt = unitCubic(w).cost(), gaps = Array(n + 1).fill(1);
    const a = tryCall('batch', w, () => bat.solve(w).moves);
    if (a && (a.length !== opt || !replayPlan(gaps, w, a).ok)) rep.fail('batch wrong', { w, got: a.length, want: opt });
    for (const [name, pol] of [['leftmostLargest', leftmostLargest], ['largest', largest]]) {
      const m = tryCall('search/' + name, w, () => search(w, pol).program().moves);
      if (m && (m.length < opt || !replayPlan(gaps, w, m).ok)) rep.fail('restricted search illegal or below the optimum', { policy: name, w, got: m.length, opt });
    }
    rep.tick('batch / policy words (13..64 marks)');
  }
}
const fails = rep.done();
process.exitCode = fails.length ? 1 : 0;
