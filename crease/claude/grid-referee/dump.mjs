// Dump a Grid transcript in binary for direct.c, and print the symbolic verdict for comparison.
// node dump.mjs <n> <wide|default> <M|V> <uniform|pleat> <out.bin>
import { writeFileSync, openSync, writeSync, closeSync } from 'node:fs'
import { verify } from './symbolic.mjs'
const dir = process.env.CODEX_DIR || '/Users/collier/projects/fingerboard-game-codex/crease/construction'
const { grid } = await import(dir + '/grid.mjs')
const [n, mode, first, kind, out, mutate] = [Number(process.argv[2]), process.argv[3], process.argv[4], process.argv[5], process.argv[6], process.argv[7]]
const goal = { first, pleat: kind === 'pleat' }
const P = grid(n, { wide: mode === 'wide', ...goal })
if (mutate) {                       // deterministic mutation of one turn in the longest phase
  let best = 0; P.forEach((ph, i) => { if (ph.length > P[best].length) best = i })
  const ph = P[best], k = Math.floor(ph.length * 0.6)
  if (mutate === 'sense') ph[k] = { ...ph[k], sense: ph[k].sense === 'M' ? 'V' : 'M' }
  if (mutate === 'hinge') ph[k] = { ...ph[k], h: ph[k].h + 1 }
  if (mutate === 'drop') ph.splice(k, 1)
}
let turns = 0; for (const ph of P) turns += ph.length
const buf = new BigInt64Array(4 + P.length + turns)
buf[0] = BigInt(n); buf[1] = BigInt(P.length); buf[2] = BigInt(turns); buf[3] = BigInt((goal.first === 'M' ? 1 : 0) | (goal.pleat ? 2 : 0))
let o = 4
for (const ph of P) { buf[o++] = BigInt(ph.length); for (const t of ph) buf[o++] = BigInt(t.h) * 4n + (t.left ? 2n : 0n) + (t.sense === 'M' ? 1n : 0n) }
writeFileSync(out, Buffer.from(buf.buffer))
const r = verify(n, P, goal)
console.log(`symbolic: n=${n} ${mode} ${first} ${kind}${mutate ? ' mutation=' + mutate : ''} turns=${turns} verdict=${r.ok ? 'ACCEPT' : 'REJECT (' + r.reason + ')'}`)
