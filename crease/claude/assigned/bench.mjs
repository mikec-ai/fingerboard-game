// Wall-clock comparison, same word for every solver, fresh process per cell (see bench.sh).
// usage: node bench.mjs <solver> <family> <log2 N>   (median of 5 calls after a warm-up at N/4)
import { families } from './families.mjs'
const [solver, fam, lg] = process.argv.slice(2)
const f = solver === 'anchored' ? (await import('./anchored.mjs')).anchored
  : solver === 'sparse' ? (await import('../../lab/sparse.mjs')).sparse
  : solver === 'dyadic' ? (await import('../../lab/dyadic.mjs')).dyadic : (await import('../../lab/quadratic.mjs')).quadratic
const len = r => (r.moves ?? r).length
f(families[fam](2 ** (lg - 2) - 1)); f(families[fam](2 ** (lg - 2) - 1))
const s = families[fam](2 ** lg - 1), times = []
let turns
for (let i = 0; i < 5; i++) { globalThis.gc?.(); const t = performance.now(); turns = len(f(s)); times.push(performance.now() - t) }
times.sort((x, y) => x - y)
console.log(JSON.stringify({ solver, fam, lg: +lg, turns, medianMs: +times[2].toFixed(2), minMs: +times[0].toFixed(2), maxMs: +times[4].toFixed(2) }))
