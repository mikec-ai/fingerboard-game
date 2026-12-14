// Cross-check symbolic.mjs against direct.mjs: every n <= N, default and wide, four targets,
// plus mutated transcripts on which the two verdicts must agree (and most must be rejections).
import { verify } from './symbolic.mjs'
import { direct } from './direct.mjs'
const dir = process.env.CODEX_DIR || '/Users/collier/projects/fingerboard-game-codex/crease/construction'
const { grid } = await import(dir + '/grid.mjs')
const N = Number(process.argv[2] || 2000)
const goals = [{}, { first: 'V' }, { first: 'M', pleat: true }, { first: 'V', pleat: true }]
let seed = 12345
const rnd = k => { seed = (seed * 1103515245 + 12345) % 2147483648; return seed % k }
let runs = 0, mut = 0, mutRejected = 0, mutAccepted = 0, forced = 0
const same = (a, b, what) => { if (a.ok !== b.ok) throw new Error(`DISAGREE ${what}: symbolic ${JSON.stringify(a)} direct ${JSON.stringify(b)}`) }
for (let n = 1; n <= N; n++) {
  for (const wide of [false, true]) for (let gi = 0; gi < 4; gi++) {
    if (n > 300 && gi !== (n + (wide ? 1 : 0)) % 4 && gi !== 0) continue     // all four targets to 300, then M + one rotating
    const goal = goals[gi], P = grid(n, { wide, ...goal })
    const s = verify(n, P, goal), d = direct(n, P, goal)
    if (s.unsupported) throw new Error('unsupported at n=' + n)
    same(s, d, `n=${n} wide=${wide} goal=${gi}`)
    if (!s.ok) throw new Error(`REJECTED n=${n} wide=${wide}: ${s.reason}`)
    if (s.stats.cost !== d.cost) throw new Error('cost mismatch')
    if (s.stats.periods) { const f = verify(n, P, goal, { forceResidues: true }); if (!f.ok) throw new Error('residue cover test disagrees at n=' + n); forced++ }
    runs++
    if (wide || gi) continue
    // mutations
    const reps = n <= 200 ? 12 : 4
    for (let rep = 0; rep < reps; rep++) {
      const Q = P.map(ph => ph.map(t => ({ ...t })))
      const i = rnd(Q.length), ph = Q[i], k = rnd(ph.length), kind = rnd(6)
      if (kind === 0) ph[k].sense = ph[k].sense === 'M' ? 'V' : 'M'
      else if (kind === 1) ph[k].h += rnd(2) ? 1 : -1
      else if (kind === 2) ph.splice(k, 1)
      else if (kind === 3) ph[k].left = !ph[k].left
      else if (kind === 4) ph[k].h += (rnd(2) ? 1 : -1) * (2 + rnd(40))
      else { const j = rnd(ph.length); const t = ph[k]; ph[k] = ph[j]; ph[j] = t }
      const s2 = verify(n, Q, goal), d2 = direct(n, Q, goal)
      if (s2.unsupported) throw new Error('unsupported mutation at n=' + n)
      same(s2, d2, `mutation kind ${kind} n=${n} phase ${i} turn ${k}`)
      mut++; s2.ok ? mutAccepted++ : mutRejected++
    }
  }
}
console.log(`n = 1..${N}: ${runs} transcripts (default and wide) accepted by both checkers, costs equal; residue-class cover test re-run on ${forced}`)
console.log(`${mut} mutated transcripts: verdicts agree on all; ${mutRejected} rejected, ${mutAccepted} still legal and correct (harmless mutation)`)
