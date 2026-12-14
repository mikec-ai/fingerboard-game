// Lead reviewer's carried-rule replay (same semantics as grid-replay.mjs / Reset.lean: an old
// tip on a hinge is allowed and not rewritten) of programs emitted by
// crease/claude/fold-compress/foldlib.py universal(). Programs are read from a JSON dump:
// [{n, name, G, w:[±1], prog:[[ [H, sense], ... ], ...]}]; every turn moves the LEFT side.
// Shares no code with foldlib.replay. Usage: node universal-replay.mjs progs.json
import { readFileSync } from 'node:fs'
const cases = JSON.parse(readFileSync(process.argv[2], 'utf8'))
let ok = 0
for (const { n, name, G, w, prog } of cases) {
  const ink = new Int8Array(n + 2), p = new Float64Array(n + 2)
  let cost = 0, tips = 0, singles = 0, longest = 0
  for (const phase of prog) {
    longest = Math.max(longest, phase.length)
    if (phase.length === 1) { const [H, s] = phase[0]; if (H < 1 || H > n) throw Error('exterior single'); ink[H] = s; cost++; singles++; continue }
    for (let j = 0; j <= n + 1; j++) p[j] = j
    for (const [H, s] of phase) {
      if ((H - p[0]) * (p[0] - p[1]) >= 0) throw Error(`exterior crease, left ray (${name} n=${n})`)
      if ((H - p[n + 1]) * (p[n + 1] - p[n]) >= 0) throw Error(`exterior crease, right ray (${name} n=${n})`)
      let fresh = 0
      for (let j = 1; j <= n; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) { tips++; continue }
        ink[j] = p[j - 1] < p[j] ? s : -s; fresh++
      }
      if (!fresh) throw Error('turn creases nothing')
      for (let j = 0; j <= n + 1; j++) if (p[j] < H) p[j] = 2 * H - p[j]
      cost++
    }
  }
  for (let j = 1; j <= n; j++) if (ink[j] !== w[j - 1]) throw Error(`site ${j} wrong (${name} n=${n} G=${G})`)
  ok++
  console.log(`${name.padEnd(8)} n=${String(n).padStart(6)} G=${G}: legal and exact; turns=${cost} (${(cost / n).toFixed(3)} n; ${(cost * Math.log2(n) / n).toFixed(1)} n/lg n), singles=${singles}, longest phase=${longest}, tip contacts=${tips}`)
}
console.log(`${ok} of ${cases.length} programs legal and exact under the carried rule`)
