// (1) lab unequal-width solver vs my geometric BFS: all sign words with <= maxMarks marks, gaps in 1..3.
// (2) lab persistent substrip index vs my cubic table on every interval of every unit word <= maxUnit marks.
import { geometric, cubic, words } from './ref.mjs'
import { shortestAssigned, shortestIndex } from '../../lab/assigned.mjs'
const [maxMarks, maxUnit] = [5, 11].map((d, i) => +(process.argv[2 + i] ?? d))
let a = 0, infeasible = 0, b = 0
for (let n = 1; n <= maxMarks; n++) for (const signs of words(n)) {
  const N = n + 1
  for (let m = 0; m < 3 ** N; m++) {
    const gaps = []; for (let i = 0, x = m; i < N; i++, x = Math.floor(x / 3)) gaps.push(1 + x % 3)
    const g = geometric(signs, gaps), r = shortestAssigned({ signs, gaps })
    const got = r === null ? Infinity : r.moves.length
    if (g !== got) throw Error(`unequal widths: geometric ${g} vs lab ${got} on ${signs} ${gaps}`)
    a++; if (g === Infinity) infeasible++
  }
}
for (let n = 1; n <= maxUnit; n++) for (const signs of words(n)) {
  const { F } = cubic(signs), N = n + 1, idx = shortestIndex({ signs, gaps: Array(N).fill(1) })
  for (let l = 0; l < N; l++) for (let r = l + 1; r <= N; r++) { if (idx.cost(l, r) !== F[l][r]) throw Error(`index ${signs} ${l} ${r}`); b++ }
}
console.log(JSON.stringify({ unequalWidthInputs: a, infeasible, maxMarks, substripQueries: b, maxUnit, result: 'all equal' }))
