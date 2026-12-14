// Controls on the paper's own statements.
import {makeSim, pop} from './sim.mjs'
// (1) Lemma 1: fewest folds that leave all n creases folded (any signs), no unfolding.
console.log('Lemma 1 control: fewest folds to have all n creases folded at once ("-" = impossible)')
console.log(' n | ceil(lg(n+1)) | all-layers,rays | some-layers,rays | all-layers,finite | some-layers,finite')
for (let n = 1; n <= 10; n++) {
  const row = []
  for (const [mode, rays] of [['all', true], ['some', true], ['all', false], ['some', false]]) {
    const r = makeSim(n, {rays}).phases(mode); let best = '-'
    for (let i = 0; i < r.keys.length; i++) if (pop(r.MM[i] | r.VV[i]) === n) { best = r.depth[i]; break }
    row.push(best)
  }
  console.log(` ${n} | ${Math.ceil(Math.log2(n + 1))} | ${row.join(' | ')}`)
}
// (2) Theorem 1, Step 1: a pile "[M+VVV+M]" (7 crease positions, end segments free)
// must receive the same world sense at positions 2..6 and nothing at 1 and 7,
// by consecutive folds without unfolding.  Search every phase of a free strip.
for (const mode of ['all', 'some']) {
  const r = makeSim(7, {rays: false}).phases(mode); const want = 0b0111110; let hit = 0
  for (let i = 0; i < r.keys.length; i++) if ((r.MM[i] === want && !r.VV[i]) || (r.VV[i] === want && !r.MM[i])) hit++
  console.log(`Theorem 1 step-1 pile control (${mode}-layers, free strip with 7 creases, ${r.keys.length} states): states with creases 2..6 all of one sense and 1,7 flat: ${hit}`)
}
{ const r = makeSim(3, {rays: false}).phases('all'); let hit = 0
  for (let i = 0; i < r.keys.length; i++) if (r.MM[i] === 7 || r.VV[i] === 7) hit++
  console.log(`Step-0 pile control (roll of 3 creases on a free strip, all-layers): ${hit} states (expected > 0)`) }
