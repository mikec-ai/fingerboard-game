// Exhaustive agreement of independent references and the lab solvers.
// usage: node check_small.mjs [maxGeo=11] [maxAll=16] [maxConf=11]
import { geometric, cubic, conflictFree, words } from './ref.mjs'
import { quadratic, verify } from '../../lab/quadratic.mjs'
import { sparse } from '../../lab/sparse.mjs'
import { dyadic } from '../../lab/dyadic.mjs'
const [maxGeo, maxAll, maxConf] = [11, 16, 11].map((d, i) => Number(process.argv[2 + i] ?? d))
let c = { geo: 0, all: 0, conf: 0, mono: 0, lip: 0 }
for (let n = 1; n <= maxAll; n++) for (const s of words(n)) {
  const { F, opt } = cubic(s), N = n + 1
  if (n <= maxGeo) { if (geometric(s) !== opt) throw Error('geometric != cubic on ' + s); c.geo++ }
  if (n <= maxConf) { if (conflictFree(s) !== opt) throw Error('Lemma C fails on ' + s); c.conf++ }
  const q = quadratic(s), sp = sparse(s).moves, dy = dyadic(s).moves
  for (const [name, m] of [['quadratic', q], ['sparse', sp], ['dyadic', dy]]) {
    if (m.length !== opt) throw Error(`${name} ${m.length} != ${opt} on ${s}`)
    verify(s, m)
  }
  if (n <= 12) for (const b of [1, 2, 3, 5]) if (b <= N && sparse(s, {threshold: b}).moves.length !== opt) throw Error('sparse b=' + b + ' on ' + s)
  // restriction monotonicity and unit Lipschitz property of the cubic table
  for (let l = 0; l < N; l++) for (let r = l + 2; r <= N; r++) {
    if (F[l][r-1] > F[l][r] || F[l+1][r] > F[l][r]) throw Error('monotonicity fails ' + s)
    if (F[l][r] > F[l][r-1] + 1 || F[l][r] > F[l+1][r] + 1) throw Error('Lipschitz fails ' + s)
    c.mono++
  }
  c.all++
}
console.log(JSON.stringify({ maxGeo, maxAll, maxConf, words: c }))
