// Machine checks for the theorems of REPORT.md.  Deterministic.
import { buildTable, decode, encode } from './table.mjs'
import { fixedOpt, rng } from './lib.mjs'
import { solve } from './solver.mjs'
import { boundWithRuns as relaxBound } from './relax.mjs'
import { spanBound, capacityBound, singletonBound } from '../../review/explore/span.mjs'
import assert from 'node:assert/strict'
const NB = +(process.argv[2] ?? 14)
const T = buildTable(NB)
const lg = N => Math.ceil(Math.log2(N))

console.log('== Theorem 1 (sandwich): lg N <= opt <= lg N + max(p-1,0); exhaustive n<=' + NB)
{ let words = 0; const tight = {}
  for (let n = 1; n <= NB; n++) for (let c = 0; c < 3 ** n; c++) {
    let x = c, p = 0; for (let i = 0; i < n; i++) { if (x % 3) p++; x = (x / 3) | 0 }
    const o = T[n][c]; words++
    assert(o >= lg(n + 1) && o <= lg(n + 1) + Math.max(p - 1, 0), decode(c, n))
    if (p <= 6 && o === lg(n + 1) + Math.max(p - 1, 0)) tight[p] = (tight[p] ?? 0) + 1
  }
  console.log('words', words, 'violations 0; words attaining the upper bound by p:', JSON.stringify(tight)) }

console.log('== Theorem 2 (power-of-two characterisation), exhaustive N=4,8 (and N=16 if table allows)')
{ const chi = b => (b % 4 === 1 ? 1 : -1)
  const predicted = w => { const cls = new Map()
    for (let i = 1; i <= w.length; i++) { if (w[i - 1] === '?') continue; let a = 0, b = i; while (b % 2 === 0) { b /= 2; a++ }
      const v = (w[i - 1] === 'M' ? 1 : -1) * chi(b); if (cls.has(a) && cls.get(a) !== v) return false; cls.set(a, v) } return true }
  for (const n of [3, 7, 15]) { if (n > NB) { // sample with the solver
      const R = rng(15); let cnt = 0
      for (let i = 0; i < 4000; i++) { const w = Array.from({ length: n }, () => R() < .6 ? '?' : R() < .5 ? 'M' : 'V').join(''); assert.equal(solve(w, { pdb: 0 }).turns === lg(n + 1), predicted(w), w); cnt++ }
      console.log('N', n + 1, 'random words checked with solver', cnt); continue }
    let yes = 0; for (let c = 0; c < 3 ** n; c++) { const w = decode(c, n); const p = predicted(w); assert.equal(T[n][c] === lg(n + 1), p, w); if (p) yes++ }
    console.log('N', n + 1, 'all', 3 ** n, 'words agree;', yes, 'fold in lg N turns') } }

console.log('== Theorem 4 (gap of the walk/capacity/singleton bounds)')
console.log('n  opt  span capacity singleton relax | mixed variant (every 5th mark free): opt>=ceil(n/4)  opt  span capacity singleton relax')
for (const n of [8, 16, 32, 64, 128, 256]) {
  const w = Array.from({ length: n }, (_, i) => 'MMVV'[i % 4]).join('')
  const o = fixedOpt(w); assert.equal(o, Math.floor(n / 2) + 1)
  const u = Array.from({ length: n }, (_, i) => (i + 1) % 5 === 0 ? '?' : 'MMVV'[i % 4]).join('')
  let mo = '-'; if (n <= 64) { mo = solve(u).turns; assert(mo >= Math.ceil(n / 4)) }
  assert(relaxBound(u) >= Math.ceil(n / 4))
  console.log(n, o, spanBound(w), capacityBound(w), singletonBound(w), relaxBound(w), '|', Math.ceil(n / 4), mo, spanBound(u), capacityBound(u), singletonBound(u), relaxBound(u))
}

console.log('== Proposition 6 (deep-recursion bound with pinned runs): soundness and tightness, exhaustive n<=' + NB)
{ let tot = 0, rT = 0, cT = 0, sT = 0, rcT = 0, rsT = 0, maxgap = 0, ex = ''
  for (let n = 1; n <= NB; n++) for (let c = 0; c < 3 ** n; c++) { const w = decode(c, n), o = T[n][c], r = relaxBound(w), cp = capacityBound(w), sg = singletonBound(w); tot++
    assert(r <= o && cp <= o && sg <= o, w)
    if (r === o) rT++; if (cp === o) cT++; if (sg === o) sT++; if (Math.max(r, cp) === o) rcT++; if (Math.max(r, sg) === o) rsT++
    if (o - Math.max(r, sg) > maxgap) { maxgap = o - Math.max(r, sg); ex = w } }
  console.log(JSON.stringify({ words: tot, violations: 0, tight: { relax: rT, capacity: cT, singleton: sT, 'max(relax,capacity)': rcT, 'max(relax,singleton)': rsT }, maxGapOfBest: maxgap, example: ex })) }

console.log('== Restriction and pin monotonicity (Lemma R), exhaustive n<=' + Math.min(NB, 12))
{ let checks = 0
  for (let n = 2; n <= Math.min(NB, 12); n++) for (let c = 0; c < 3 ** n; c++) { const w = decode(c, n), o = T[n][c]
    assert(T[n - 1][encode(w.slice(1))] <= o && T[n - 1][encode(w.slice(0, -1))] <= o); checks += 2
    for (let i = 0; i < n; i++) if (w[i] !== '?') { assert(T[n][encode(w.slice(0, i) + '?' + w.slice(i + 1))] <= o); checks++ } }
  console.log('checks', checks, 'violations 0') }

console.log('== Theorem 5 (two rigid runs): opt(M^a ?^g (MV)^(a/2)) >= 2a-2; measured optimum and bounds')
console.log('a g n opt 2a-2 deepBound capacity singleton')
for (const [a, g] of [[4, 0], [4, 1], [4, 3], [6, 0], [6, 5], [8, 2], [4, 4], [6, 6], [8, 8], [10, 10], [12, 12], [14, 14], [16, 16]]) {
  const w = 'M'.repeat(a) + '?'.repeat(g) + 'MV'.repeat(a / 2), o = solve(w).turns
  assert(o >= 2 * a - 2, w)
  console.log(a, g, w.length, o, 2 * a - 2, relaxBound(w), capacityBound(w), singletonBound(w))
}
