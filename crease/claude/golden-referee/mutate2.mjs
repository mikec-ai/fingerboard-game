// Coarser mutation controls + redundancy measurement explaining mutate.mjs.
import {compile} from '/Users/collier/projects/fingerboard-game-codex/crease/strict/compile.mjs'
import {Line, run, matches} from './sim.mjs'
const F = [0, 1]; while (F.length < 90) F.push(F.at(-1) + F.at(-2))
const stageOf = new Map(); for (let k = 2; k < 80; k++) stageOf.set(F[k], k + 8)
const line = new Line(1 << 14)
const verdict = (n, motif, phases) => {
  const r = run(n, phases, {line})
  if (!r.ok) return r.reason.replace(/ at .*| on hinge.*/, '')
  const x = matches(n, r.ink, motif); return x ? 'wrong-sign' : 'ACCEPTED'
}
for (const [n, motif] of [[1023, 'M'], [5000, 'MV'], [16387, 'M'], [131073, 'V'], [1048575, 'M']]) {
  const base = [...compile(n, motif, {policy: 'order'})]
  const st = base.map(p => p.length > 1 ? stageOf.get(p.at(-1).h - p.at(-2).h) : 0)
  const stages = [...new Set(st.filter(Boolean))]
  const maxLen = s => Math.max(...base.filter((p, k) => st[k] === s).map(p => p.length))
  const out = {stage: {}, endA: {}, endB: {}, center: {}, edge: {}}
  const add = (o, v) => { o[v] = (o[v] ?? 0) + 1 }
  for (const s of stages) {
    const L = maxLen(s)
    add(out.stage, verdict(n, motif, base.filter((p, k) => st[k] !== s)))
    add(out.endA, verdict(n, motif, base.filter((p, k) => !(st[k] === s && p.length === L - 1))))
    add(out.endB, verdict(n, motif, base.filter((p, k) => !(st[k] === s && p.length === L))))
    // drop both endings of every 7th center in the stage
    const hs = [...new Set(base.filter((p, k) => st[k] === s).map(p => p[0].h))]
    for (let q = 0; q < Math.min(hs.length, 6); q++) { const H = hs[Math.floor(q * hs.length / 6)]; add(out.center, verdict(n, motif, base.filter((p, k) => !(st[k] === s && p[0].h === H)))) }
  }
  // drop every single-fold phase at a given site (all its repeats)
  const singles = [...new Set(base.filter(p => p.length === 1).map(p => p[0].h))]
  for (let q = 0; q < 30; q++) { const x = singles[Math.floor(q * singles.length / 30)]; add(out.edge, verdict(n, motif, base.filter(p => !(p.length === 1 && p[0].h === x)))) }
  console.log(`n=${n} ${motif}: drop a whole stage ${JSON.stringify(out.stage)}; drop every first-of-pair ending of a stage ${JSON.stringify(out.endA)}; drop every full ending of a stage ${JSON.stringify(out.endB)}; drop both endings of one center ${JSON.stringify(out.center)}; drop all single folds at one site ${JSON.stringify(out.edge)}`)
}
