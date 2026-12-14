// Lead reviewer's cross-check of claude/assigned/anchored.mjs, written separately
// from that agent's harness. Ground truth: Codex's geometric BFS (crease/oracle.mjs)
// for every word through 16 marks; Codex's quadratic and sparse solvers beyond.
// Every plan is replayed by Codex's verifier. Fixed seed. Usage: node check-anchored.mjs
import { anchored, counters } from '../assigned/anchored.mjs'
import { minimum } from '../../oracle.mjs'
import { quadratic, verify } from '../../lab/quadratic.mjs'
import { sparse } from '../../lab/sparse.mjs'
let seed = 20261214
const rnd = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 2 ** 32
const cost = r => Array.isArray(r) ? r.length : r.moves.length
let exhaustive = 0
for (let n = 1; n <= 16; n++) for (let mask = 0; mask < 2 ** n; mask++) {
  let w = ''; for (let i = 0; i < n; i++) w += mask >> i & 1 ? 'M' : 'V'
  const a = anchored(w)
  if (a.cost !== minimum(w)) throw Error('optimum mismatch on ' + w)
  verify(w, a.moves); exhaustive++
}
console.log('exhaustive vs geometric BFS, 1-16 marks:', exhaustive, 'words, all equal, all plans replayed')
const comp = c => c === 'M' ? 'V' : 'M'
const gens = {
  random: n => Array.from({ length: n }, () => rnd() < .5 ? 'M' : 'V').join(''),
  biased: n => Array.from({ length: n }, () => rnd() < .9 ? 'M' : 'V').join(''),
  nested: n => { let u = 'M'; while (u.length < n) u = u + (rnd() < .5 ? 'M' : 'V') + [...u].reverse().map(comp).join(''); return u.slice(0, n) },
  nestedNoisy: n => { const a = [...gens.nested(n)]; for (let k = 0; k < 3; k++) { const i = Math.floor(rnd() * n); a[i] = comp(a[i]) } return a.join('') },
  periodic: n => { const p = gens.random(2 + Math.floor(rnd() * 9)); return p.repeat(Math.ceil(n / p.length)).slice(0, n) },
}
let mid = 0
for (let t = 0; t < 3000; t++) for (const g of Object.keys(gens)) {
  const n = 17 + Math.floor(rnd() * 700), w = gens[g](n), a = anchored(w)
  if (a.cost !== cost(quadratic(w))) throw Error('quadratic mismatch on ' + w)
  verify(w, a.moves); mid++
}
console.log('vs Codex quadratic, 17-716 marks:', mid, 'words, all equal, all plans replayed')
let large = 0
for (const n of [4095, 20000, 65535, 131071]) for (const g of Object.keys(gens)) {
  const w = gens[g](n), a = anchored(w)
  if (a.cost !== cost(sparse(w))) throw Error('sparse mismatch ' + g + ' ' + n)
  verify(w, a.moves); large++
}
console.log('vs Codex sparse, up to 131071 marks:', large, 'words, all equal, all plans replayed')
// Growth of stored states on the worst family the agent reported.
const fib = n => { const s = [...'MMVVV']; let a = 2, b = 3; while (s.length < n) { const h = a + b; for (let j = s.length + 1; j < 2 * h && j <= n; j++) s.push(comp(s[2 * h - j - 1])); a = b; b = h } return s.join('').slice(0, n) }
for (let e = 12; e <= 20; e += 2) {
  const n = 2 ** e - 1; counters.S = counters.T = counters.queries = 0
  const t = performance.now(); anchored(fib(n), { costOnly: true })
  console.log(`fibhinge N=2^${e}: states ${(counters.S + counters.T)}, per N lg N ${((counters.S + counters.T) / (2 ** e * e)).toFixed(3)}, queries per N lg N ${(counters.queries / (2 ** e * e)).toFixed(3)}, ${Math.round(performance.now() - t)} ms`)
}
