// Mutation controls: the referee simulator must reject broken programs.
// Each mutant is replayed in full; verdict = legal+strict+exact target, or the first failure.
import {compile} from '/Users/collier/projects/fingerboard-game-codex/crease/strict/compile.mjs'
import {Line, run, matches} from './sim.mjs'
let seed = 987654321
const rnd = k => { seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0; return Math.floor(seed / 2 ** 32 * k) }
const line = new Line(1 << 14)
const verdict = (n, motif, phases) => {
  const r = run(n, phases, {line})
  if (!r.ok) return r.reason.startsWith('old tip') ? 'tip-contact' : r.reason.startsWith('exterior') ? 'exterior' : 'malformed'
  return matches(n, r.ink, motif) ? 'wrong-sign' : 'ACCEPTED'
}
const clone = ps => ps.map(p => p.map(t => ({...t})))
const flip = s => s === 'M' ? 'V' : 'M'
const kinds = {
  'shift one gap by +1 (all later hinges of that phase move)': (ps, c) => { const p = ps[c[rnd(c.length)]], k = 1 + rnd(p.length - 1); for (let j = k; j < p.length; j++) p[j].h += 1 },
  'shift one gap by -2': (ps, c) => { const p = ps[c[rnd(c.length)]], k = 1 + rnd(p.length - 1); for (let j = k; j < p.length; j++) p[j].h -= 2 },
  'final short gap +1 (the Golden.html experiment)': (ps, c) => { ps[c[rnd(c.length)]].at(-1).h += 1 },
  'translate a whole carrier phase by +1': (ps, c) => { for (const t of ps[c[rnd(c.length)]]) t.h += 1 },
  'drop one carrier phase': (ps, c) => { ps.splice(c[rnd(c.length)], 1) },
  'drop one single-fold phase': (ps, c, s) => { ps.splice(s[rnd(s.length)], 1) },
  'flip the sense of a final short turn': (ps, c) => { const t = ps[c[rnd(c.length)]].at(-1); t.sense = flip(t.sense) },
  'flip the sense of a single-fold phase': (ps, c, s) => { const t = ps[s[rnd(s.length)]][0]; t.sense = flip(t.sense) },
  'flip the sense of one setup turn (theory: harmless)': (ps, c) => { const p = ps[c[rnd(c.length)]], t = p[rnd(p.length - 1)]; t.sense = flip(t.sense) },
  'move one carrier phase to the very end': (ps, c) => { const [p] = ps.splice(c[rnd(c.length)], 1); ps.push(p) },
  'make one turn move the right side instead': (ps, c) => { const p = ps[c[rnd(c.length)]]; p[rnd(p.length)].left = false },
  'swap the two gaps of the last pair': (ps, c) => { const full = c.filter((k, j) => j % 2 === 1); const p = ps[full[rnd(full.length)]], L = p.length; const a = p[L - 3].h - p[L - 4].h, b = p[L - 2].h - p[L - 3].h; p[L - 3].h = p[L - 4].h + b },
}
const table = {}
for (const [n, motif] of [[1023, 'M'], [2500, 'MV'], [16387, 'M'], [70000, 'V']]) {
  const base = [...compile(n, motif, {policy: 'order'})]
  if (verdict(n, motif, base) !== 'ACCEPTED') throw new Error('baseline rejected')
  const carriers = [], singles = []
  base.forEach((p, k) => (p.length > 1 ? carriers : singles).push(k))
  for (const [name, f] of Object.entries(kinds)) {
    const row = table[name] ??= {}
    for (let it = 0; it < (n > 20000 ? 12 : 40); it++) {
      const ps = clone(base); f(ps, carriers, singles)
      const v = verdict(n, motif, ps); row[v] = (row[v] ?? 0) + 1
    }
  }
}
let total = 0, rejected = 0
for (const [name, row] of Object.entries(table)) {
  const all = Object.values(row).reduce((a, b) => a + b, 0), acc = row.ACCEPTED ?? 0
  total += all; rejected += all - acc
  console.log(`${name}: ${all - acc}/${all} rejected  ${JSON.stringify(row)}`)
}
console.log(`mutation controls: ${rejected} of ${total} mutants rejected (n=1023 M, 2500 MV, 16387 M, 70000 V; baselines accepted)`)
