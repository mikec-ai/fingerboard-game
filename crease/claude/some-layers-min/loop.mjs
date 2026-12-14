// "Loop parity" observation: once creases a<b (consecutive members of one fold) are folded
// together, does every later fold contain an even number of creases strictly between them?
import { makeStrip, initialState, folds } from './sim.mjs'
let seed = 99; const rnd = () => (seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff
let seqs = 0, viol = 0, ex = '', withLoops = 0
function dfs(s, st, pairs, hist) {
  const fs = folds(s, st)
  if (!fs.length) { seqs++; return }
  for (const f of fs) {
    let bad = false
    for (const [a, b] of pairs) { const k = f.S.filter(c => c > a && c < b).length; if (k % 2) bad = true; if (k) withLoops++ }
    if (bad) { viol++; if (!ex) ex = JSON.stringify({ p: s.req.slice(1).map(v => v > 0 ? 'V' : 'M').join(''), L: s.L, hist: [...hist, f.S] }) }
    const np = pairs.slice(); for (let i = 0; i + 1 < f.S.length; i++) np.push([f.S[i], f.S[i + 1]])
    dfs(s, f.next, np, [...hist, f.S])
  }
}
for (let n = 2; n <= 7; n++) for (let m = 0; m < (1 << (n - 1)); m++) dfs(makeStrip([...Array(n)].map((_, i) => (m >> i) & 1 ? 'V' : 'M').join('')), null ?? initialState(makeStrip('M'.repeat(n))), [], [])
console.log(`unit n<=7, every maximal fold sequence: ${seqs} sequences, later folds meeting a loop interior: ${withLoops}, odd intersections: ${viol} ${ex}`)
seqs = 0; viol = 0; withLoops = 0; ex = ''
for (let t = 0; t < 400; t++) { const n = 3 + Math.floor(rnd() * 4); const p = [...Array(n)].map(() => rnd() < .5 ? 'M' : 'V').join(''), L = [...Array(n + 1)].map(() => 1 + Math.floor(rnd() * 3)); const s = makeStrip(p, L); dfs(s, initialState(s), [], []) }
console.log(`random spacing n<=6: ${seqs} sequences, later folds meeting a loop interior: ${withLoops}, odd intersections: ${viol} ${ex}`)
