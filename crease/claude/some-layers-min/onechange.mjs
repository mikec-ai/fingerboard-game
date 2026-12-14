import { readFileSync, existsSync } from 'node:fs'
import { allLayers, crimpAll } from './heur.mjs'
const comp = p => [...p].map(c => c === 'M' ? 'V' : 'M').join('')
const val = new Map()
for (let n = 1; n <= 14; n++) { const f = new URL(`./data/n${n}.json`, import.meta.url); if (!existsSync(f)) continue
  for (const r of JSON.parse(readFileSync(f))) { val.set(r.p, r.some); val.set(comp(r.p), r.some) } }
console.log('some(M^a V^b) rows a=0.., cols b=0..  [value / all-layers]')
for (let a = 0; a <= 13; a++) { const row = []
  for (let b = 0; a + b <= 13; b++) { const p = 'M'.repeat(a) + 'V'.repeat(b); if (!p) { row.push('0'); continue }; row.push(`${val.get(p)}${allLayers(p) !== val.get(p) ? '/' + allLayers(p) : ''}`) }
  console.log(String(a).padStart(2), row.join(' ')) }
