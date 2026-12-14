// Phase-capacity tables and lemma checks over EVERY phase (every folded state
// reachable from flat), for a given model.  For each fold count k:
//   maxSur  = max (correct - wrong)        maxWr = max distinct creases written
//   maxA    = max correct writes           G     = max potential drop  sum_{i=b+1}^{b+a} w(i)
// Also asserts, on every single fold: (A) creases written alternate M,V in
// material order; capacity: fold number t of a phase writes <= 2^(t-1) creases.
// With rays, (B): |#M-#V| <= 1 in every folded state.
import {makeSim, pop} from './sim.mjs'
const w = i => { const s = 31 - Math.clz32(i); return (s + 1) / 2 ** s }
const drop = (a, b) => { let t = 0; for (let i = b + 1; i <= b + a; i++) t += w(i); return t }
const [mode, ends, n0, n1] = process.argv.slice(2)
for (let n = +n0; n <= +n1; n++) {
  const rays = ends === 'rays', s = makeSim(n, {rays}), r = s.phases(mode)
  const full = (1 << n) - 1, odd = 0x55555555 & full
  let foldsChecked = 0
  const idx = new Map(r.keys.map((k, i) => [k, i]))
  for (let i = 0; i < r.keys.length; i++) for (const f of s.folds(r.keys[i], mode)) {
    foldsChecked++
    let last = 0, cnt = 0
    for (let q = 0; q < n; q++) { const sgn = f.M >> q & 1 ? 1 : f.V >> q & 1 ? -1 : 0; if (!sgn) continue; cnt++; if (sgn === last) throw new Error('alternation fails'); last = sgn }
    if (cnt > 2 ** r.depth[i]) throw new Error('capacity fails')
    if (cnt !== f.cnt) throw new Error('count')
  }
  const rows = {}
  for (const tgt of ['uniform', 'pleat']) {
    const R = []
    for (let i = 1; i < r.keys.length; i++) {
      const M = r.MM[i], V = r.VV[i], k = r.depth[i]
      if (rays && Math.abs(pop(M) - pop(V)) > 1) throw new Error('ray lemma fails')
      for (const flip of [0, 1]) {
        let A = tgt === 'uniform' ? M : (M & odd) | (V & ~odd & full); let B = (M | V) & ~A
        if (flip) [A, B] = [B, A]
        const a = pop(A), b = pop(B)
        const row = R[k] ??= {k, maxSur: -99, maxWr: 0, maxA: 0, G: 0, arg: ''}
        row.maxSur = Math.max(row.maxSur, a - b); row.maxWr = Math.max(row.maxWr, a + b); row.maxA = Math.max(row.maxA, a)
        const g = drop(a, b); if (g > row.G) { row.G = g; row.arg = `a=${a},b=${b}` }
      }
    }
    rows[tgt] = R.slice(1)
  }
  console.log(`# ${mode}-layers, ${ends}, n=${n}: ${r.keys.length} folded states, ${foldsChecked} folds checked (alternation, capacity${rays ? ', ray lemma' : ''}: all hold)`)
  for (const tgt of ['uniform', 'pleat']) { console.log(`  target ${tgt}:  k | max(correct-wrong) | max written | max correct | max potential drop (at)`)
    for (const x of rows[tgt]) console.log(`    ${x.k} | ${x.maxSur} | ${x.maxWr} | ${x.maxA} | ${x.G} (${x.arg})`) }
}
