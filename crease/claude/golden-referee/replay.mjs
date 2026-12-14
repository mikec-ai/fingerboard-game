// Full material replay of Codex's emitted programs with the referee simulator.
// usage: node replay.mjs range LO HI [motifs]   |  node replay.mjs list n1,n2,... [motifs]
import {compile} from '/Users/collier/projects/fingerboard-game-codex/crease/strict/compile.mjs'
import {Line, run, matches} from './sim.mjs'
const [mode, a, b, c] = process.argv.slice(2)
let ns, motifs
if (mode === 'range') { ns = []; for (let n = +a; n <= +b; n++) ns.push(n); motifs = (c ?? 'M,MV,V,VM').split(',') }
else { ns = a.split(',').map(s => Number(eval(s))); motifs = (b ?? 'M,MV,V,VM').split(',') }
const line = new Line(1 << 16)
let ok = 0, fail = 0, totalTurns = 0, totalPhases = 0, multi = 0
const t0 = Date.now()
for (const n of ns) for (const motif of motifs) {
  let multiPhases = 0
  const res = run(n, compile(n, motif, {policy: 'order'}), {line, onPhase: (k, p) => { if (p.length > 1) multiPhases++ }})
  let verdict = res.ok ? (matches(n, res.ink, motif) ? `WRONG SIGN at ${matches(n, res.ink, motif)}` : 'ok') : res.reason
  if (verdict === 'ok') ok++; else { fail++; console.log(`FAIL n=${n} ${motif}: ${verdict}`) }
  totalTurns += res.turns ?? 0; totalPhases += res.phases ?? 0; if (multiPhases) multi++
  if (mode !== 'range') console.log(`n=${n} ${motif}: ${verdict}; turns=${res.turns} phases=${res.phases} carrierPhases=${multiPhases} maxBreakpoints=${res.maxTips} bends=${res.bends} t=${((Date.now() - t0) / 1000).toFixed(1)}s`)
}
console.log(`replay ${mode}: ${ok} ok, ${fail} failed, of ${ns.length * motifs.length} (n,motif) cases; ${multi} cases contain Fibonacci carrier phases; ${totalTurns} turns in ${totalPhases} phases; ${((Date.now() - t0) / 1000).toFixed(1)}s`)
process.exit(fail ? 1 : 0)
