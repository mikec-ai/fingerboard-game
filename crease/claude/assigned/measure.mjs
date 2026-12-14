// Work counters (not wall time) for the lab's dyadic and sparse solvers.
// usage: node measure.mjs <solver:dyadic|sparse> <family> <log2 N>   -> one JSON line
globalThis.C = { words: 0, levelSlots: [], reach: 0, lift: 0, seg: 0, maxRollback: 0, states: 0, heavyIter: 0, maxHeavy: 0, jumpCalls: 0, rows: 0, expire: 0 }
const [solver, fam, lg] = process.argv.slice(2)
const { families } = await import('./families.mjs')
const { radii } = await import('./ref.mjs')
const N = 2 ** Number(lg), n = N - 1, s = families[fam](n)
let sumRad = 0; if (N <= 2 ** 16) { const rad = radii(s); for (const x of rad) sumRad += x }
const C = globalThis.C, t0 = performance.now()
let out
if (solver === 'dyadic') {
  const { dyadic } = await import('./inst_dyadic.mjs')
  const res = dyadic(s)
  const slots = C.levelSlots.reduce((a, b) => a + b, 0)
  const work = C.states + C.heavyIter + C.lift + C.seg + C.jumpCalls * N + slots
  out = { solver, fam, lg, N, turns: res.moves.length, states: res.states, slots, maxLevelSlotsPerN: +(Math.max(...C.levelSlots) / N).toFixed(3),
    heavyIter: C.heavyIter, maxHeavy: C.maxHeavy, reach: C.reach, lift: C.lift, seg: C.seg, maxRollback: C.maxRollback, allocWords: C.words, work,
    workPerNlog2: +(work / (N * lg * lg)).toFixed(4), slotsPerNlog: +(slots / (N * lg)).toFixed(4), allocPerNlog: +(C.words / (N * lg)).toFixed(3), sumRad }
} else {
  const { sparse } = await import('./inst_sparse.mjs')
  const res = sparse(s)
  const work = res.bandStates + res.wideStates + C.expire
  out = { solver, fam, lg, N, turns: res.moves.length, threshold: res.threshold, heavy: res.heavy, rows: C.rows, bandStates: res.bandStates, wideStates: res.wideStates,
    expire: C.expire, allocWords: C.words, work, workPerN15: +(work / N ** 1.5).toFixed(4), sumRad }
}
out.ms = Math.round(performance.now() - t0)
console.log(JSON.stringify(out))
