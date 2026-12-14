// Rigid blocks separated by free marks: optimum against the best polynomial bounds.
import { solve } from './solver.mjs'
import { boundWithRuns as relaxBound } from './relax.mjs'
import { capacityBound, singletonBound } from '../../review/explore/span.mjs'
const fams = {
  'M^a ?^a (MV)^(a/2)': a => 'M'.repeat(a) + '?'.repeat(a) + 'MV'.repeat(a / 2),
  'M^a ?^a (MV)^(a/2) ?^a M^a ?^a (MV)^(a/2)': a => ('M'.repeat(a) + '?'.repeat(a) + 'MV'.repeat(a / 2) + '?'.repeat(a)).repeat(2).slice(0, -a),
  'M^a ?^a M^a (control: mirror-compatible)': a => 'M'.repeat(a) + '?'.repeat(a) + 'M'.repeat(a),
}
for (const [name, f] of Object.entries(fams)) { console.log('== ' + name); console.log('a n opt relax capacity singleton states')
  for (const a of [2, 4, 6, 8, 10, 12, 14, 16]) { const w = f(a); let r; try { r = solve(w, { cap: 3e5 }) } catch { console.log(a, w.length, 'cap reached'); break }
    console.log(a, w.length, r.turns, relaxBound(w), capacityBound(w), singletonBound(w), r.stats.states) } }
