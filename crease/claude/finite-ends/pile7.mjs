// The pile of Theorem 1, Step 1, reads [M+VVV+M]: 7 crease positions on a stack of width 8.
// "Mountain-fold five times at each place with label V or +" asks for positions 2..6 to be
// creased, all the same way on the forward layers, with positions 1 and 7 left alone.
// Each layer of the pile is a copy of one strip of 8 panels, so the question is whether a
// single strip with 7 sites has a phase (no unfolding) after which sites 2..6 are M and
// sites 1, 7 are untouched.  Exhaustive search, for: every-layer folds or some-layers folds;
// both pile edges free (finite strip, model B) or a ray leaving the right edge (model A / C
// after a centred pile).  node pile7.mjs
import { Strip } from './sim.mjs'
function search(opts, some, freeSense) {
  const n = 7, s = new Strip(n, opts), seen = new Set(); let found = null, states = 0, bestPartial = 0, bestTrail = null
  const senses = freeSense ? ['M', 'V'] : [undefined]
  ;(function grow(trail) {
    if (found) return
    const key = s.x.join(',') + '|' + [...s.lay].sort((a, b) => a[0] - b[0]).map(([k, l]) => k + ':' + l.join('.')).join(';') + '|' + s.mark.join('')
    if (seen.has(key)) return; seen.add(key); states++
    const m = s.mark
    if (m[1] !== 'x' || m[7] !== 'x') return
    let okc = 0; for (let i = 2; i <= 6; i++) { if (m[i] === 'V') return; if (m[i] === 'M') okc++ }
    if (okc > bestPartial) { bestPartial = okc; bestTrail = trail }
    if (okc === 5) { found = trail; return }
    const hs = new Set(); for (let i = 1; i <= n; i++) if (s.straight(s.site(i))) hs.add(s.pos(i))
    for (const h of hs) { const nc = s.crossings(h).length
      for (const side of ['L', 'R']) for (const dir of ['up', 'down']) for (const count of ['all', ...(some ? Array.from({ length: nc - 1 }, (_, j) => j + 1) : [])]) for (const sense of senses) {
        const save = s.mark.slice(); const r = s.fold(h, { side, dir, count, sense }); if (!r.ok) continue
        grow([...trail, `${h}${side}${dir}${count}${sense ?? ''}:` + r.written.map(([i, q]) => i + q).join(',')])
        s.unfold(1); s.mark = save; s.folds--; s.log.pop(); if (found) return
      } }
  })([])
  return { found, states, bestPartial, bestTrail }
}
for (const [name, opts] of [['both edges free (finite strip)', {}], ['ray on the right edge', { padRight: 20 }]])
  for (const [rule, some, free] of [['every layer at the hinge, sense free', false, true], ['some-layers, sense tied to direction (up = valley)', true, false], ['some-layers, sense free (unphysical control)', true, true]]) {
    const r = search(opts, some, free)
    console.log(JSON.stringify({ pile: name, rule, sites2to6MountainWith1and7Untouched: !!r.found, witness: r.found, statesSearched: r.states, mostOf2to6Achieved: r.bestPartial, example: r.found ? undefined : r.bestTrail }))
  }
