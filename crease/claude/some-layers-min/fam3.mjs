import { allFast } from './allfast.mjs'
import { allLayers } from './heur.mjs'
const comp = p => [...p].map(c => c === 'M' ? 'V' : 'M').join('')
const rev = p => [...p].reverse().join('')
let seed = 7; const rnd = () => (seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff
// cross-check allFast against the plain recursion
{ let bad = 0; for (let t = 0; t < 3000; t++) { const n = 1 + Math.floor(rnd() * 22); const p = [...Array(n)].map(() => rnd() < .5 ? 'M' : 'V').join(''); if (allFast(p) !== allLayers(p)) bad++ } console.log('allFast vs plain recursion on 3000 random strings: mismatches', bad) }
let D = ''
for (let k = 1; k <= 16; k++) {
  D = D + 'V' + comp(rev(D))
  if (k < 6 || k % 2) continue
  const n = D.length, line = []
  for (const j of [1, 2, Math.round(k / 2), k, 2 * k]) {
    let best = 0
    for (let t = 0; t < 20; t++) {
      const pos = [...Array(j)].map((_, i) => Math.floor((i + 0.2 + 0.6 * rnd()) * n / j)).sort((x, y) => y - x)
      let q = D
      for (const i of pos) q = q.slice(0, i) + (rnd() < .5 ? 'MV' : 'VM') + q.slice(i)
      best = Math.max(best, allFast(q))
    }
    line.push(`j=${j}: all=${best}, some<=${k + 2 * j}, ratio>=${(best / (k + 2 * j)).toFixed(2)}`)
  }
  console.log(`k=${k} n=${n}:`, line.join(' | '))
}
