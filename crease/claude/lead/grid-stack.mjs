// Lead reviewer's layer-order check of Codex's Grid (and Sweep, for contrast) transcripts
// against the review's own stack simulator crease/claude/some-layers/sim.mjs in all-layers
// mode with rays. The geometry adapter (tracking the simulator's world flips) follows
// Codex's cross.mjs, which covered Sweep, Pebble and Crimp but not Grid.
// Usage: node grid-stack.mjs <path to Codex's crease/construction directory>
import { pathToFileURL } from 'node:url'
import { resolve } from 'node:path'
import { makeSim } from '../some-layers/sim.mjs'
const dir = resolve(process.argv[2])
const { grid } = await import(pathToFileURL(dir + '/grid.mjs').href)
const { sweep } = await import(pathToFileURL(dir + '/sweep.mjs').href)
for (const [name, gen] of [['sweep', sweep], ['grid', grid]]) {
  let ok = 0, fail = 0, steps = 0, first = null
  for (let n = 1; n <= 58; n++) {
    const sim = makeSim(n)
    let good = true
    outer: for (const phase of gen(n, {})) {
      let key = sim.keyOf(sim.flat()), sign = 1, base = 1
      for (const [t, { h, left, sense }] of phase.entries()) {
        const p = 1 + sign * (h - base), sd = (left ? -1 : 1) * sign, top = (sense === 'V') === (sign === 1)
        const all = sim.folds(key, 'all')
        const m = all.filter(f => f.p === p && f.sd === sd && f.top === top)
        if (m.length !== 1) {
          good = false
          first ??= { n, turnInPhase: t + 1, phaseLength: phase.length, hinge: h, candidatesAtThatPoint: all.filter(f => f.p === p).length }
          break outer
        }
        key = m[0].key; steps++
        if (sd === -1 && p >= 1) { sign = -sign; base = 2 * h - base }
      }
    }
    good ? ok++ : fail++
  }
  console.log(name, { sizesAccepted: ok, sizesRejected: fail, movesChecked: steps, firstRejection: first })
}
