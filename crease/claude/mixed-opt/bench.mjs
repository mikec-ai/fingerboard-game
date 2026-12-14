// State counts: Codex shortestMixed (defaults) against the budgeted solver.
import { solve } from './solver.mjs'
import { rng } from './lib.mjs'
import { shortestMixed } from '../../review/mixed.mjs'
import { replay } from '../../mixed/oracle.mjs'
import { readFileSync } from 'node:fs'
const unit = w => ({ gaps: Array(w.length + 1).fill(1), signs: w })
const variants = { 'budget only': { pdb: 0, relax: false }, 'budget+relax': { pdb: 0, relax: true }, 'budget+relax+pdb12': { pdb: 12, relax: true } }
console.log('== frozen 40 inputs of review/ablation.json (states = nonterminal states expanded)')
{ const fr = JSON.parse(readFileSync(new URL('../../review/ablation.json', import.meta.url)))
  const tot = { codex: 0 }
  for (const row of fr.cases) { const a = shortestMixed(unit(row.signs)); if (a.turns !== row.turns || a.stats.states !== row.capacity) throw Error('frozen drift'); tot.codex += a.stats.states
    for (const [k, o] of Object.entries(variants)) { const r = solve(row.signs, o); if (r.turns !== row.turns) throw Error('mismatch ' + row.signs)
      replay(unit(row.signs), { foldable: true, moves: r.moves }); tot[k] = (tot[k] ?? 0) + r.stats.states } }
  console.log(JSON.stringify(tot)) }
console.log('== random unit words, seed 77, 10 per cell, free-mark probability q; all optima agree; plans replayed')
console.log('n q | codex: total max ms | ' + Object.keys(variants).map(k => k + ': total max ms').join(' | '))
const R = rng(77), sizes = (process.argv[2] ?? '40,56,72').split(',').map(Number)
for (const n of sizes) for (const q of [.3, .5]) {
  const res = { codex: [0, 0, 0] }; for (const k in variants) res[k] = [0, 0, 0]
  for (let i = 0; i < 10; i++) { const w = Array.from({ length: n }, () => R() < q ? '?' : R() < .5 ? 'M' : 'V').join('')
    let t = Date.now(); const a = shortestMixed(unit(w)); res.codex[2] += Date.now() - t; res.codex[0] += a.stats.states; res.codex[1] = Math.max(res.codex[1], a.stats.states)
    for (const [k, o] of Object.entries(variants)) { t = Date.now(); const b = solve(w, o); res[k][2] += Date.now() - t; res[k][0] += b.stats.states; res[k][1] = Math.max(res[k][1], b.stats.states)
      if (a.turns !== b.turns) throw Error('mismatch ' + w); replay(unit(w), { foldable: true, moves: b.moves }) } }
  console.log(n, q, '|', Object.values(res).map(v => v.join(' ')).join(' | '))
}
