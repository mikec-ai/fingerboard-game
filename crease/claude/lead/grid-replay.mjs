// Lead reviewer's replay of Codex's Study 014 "Grid" transcripts under the rule set of
// crease/claude/proof-reset/Reset.lean (the model in which the m(m+1)/2 lower bound is
// machine-checked). Written from that Lean definition; shares no code with Codex's
// verify.mjs or grid.audit.mjs. Each phase starts flat; a turn reflects one whole world
// side about an integer hinge H; every STRAIGHT material point at H is creased and must
// be one of the sites 1..n (both infinite rays are tested exactly); a point at H whose
// neighbours are on the same side (an old tip) is not written; last sign wins.
// Usage: node grid-replay.mjs <path to Codex's crease/construction directory>
import { pathToFileURL } from 'node:url'
import { resolve } from 'node:path'
const dir = resolve(process.argv[2])
const { grid } = await import(pathToFileURL(dir + '/grid.mjs').href)
const w = i => { const s = Math.floor(Math.log2(i)); return (s + 1) / 2 ** s }
const Phi = L => { let t = 0; for (let i = 1; i <= L; i++) t += w(i); return t }

function replay(n, phases, target) {             // target(j) -> true for M
  const ink = new Int8Array(n + 2)               // 0 blank, 1 M, -1 V
  const p = new Float64Array(n + 2)
  let cost = 0, tangent = 0, tangentTurns = 0, writes = 0, maxPhase = 0
  for (const phase of phases) {
    if (!phase.length) continue
    maxPhase = Math.max(maxPhase, phase.length)
    for (let j = 0; j <= n + 1; j++) p[j] = j
    let M = 0, V = 0
    for (const { h: H, left, sense } of phase) {
      if (!Number.isInteger(H)) throw Error('non-integer hinge')
      // rays: material j<0 continues from p[0] away from p[1]; j>n+1 from p[n+1] away from p[n]
      if ((H - p[0]) * (p[0] - p[1]) >= 0) throw Error(`exterior crease on the left ray, n=${n}`)
      if ((H - p[n + 1]) * (p[n + 1] - p[n]) >= 0) throw Error(`exterior crease on the right ray, n=${n}`)
      let fresh = 0, tips = 0
      for (let j = 1; j <= n; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) { tips++; continue }        // old tip touching the hinge
        const rising = p[j - 1] < p[j]
        const s = (sense === 'M') === rising ? 1 : -1
        ink[j] = s; fresh++; s === 1 ? M++ : V++
      }
      if (!fresh) throw Error('turn creases nothing')
      writes += fresh; tangent += tips; if (tips) tangentTurns++
      for (let j = 0; j <= n + 1; j++) if (left ? p[j] < H : p[j] > H) p[j] = 2 * H - p[j]
      cost++
    }
    if (Math.abs(M - V) > 1) throw Error('pairing lemma violated: a bug in this checker or in the Lean reading')
  }
  for (let j = 1; j <= n; j++) if (ink[j] !== (target(j) ? 1 : -1)) throw Error(`site ${j} wrong at n=${n}`)
  return { cost, tangent, tangentTurns, writes, maxPhase }
}
const targets = {
  uniformM: [{}, j => true], uniformV: [{ first: 'V' }, j => false],
  pleatM: [{ first: 'M', pleat: true }, j => j % 2 === 1], pleatV: [{ first: 'V', pleat: true }, j => j % 2 === 0],
}
let runs = 0, minSlack = Infinity
for (let n = 1; n <= 600; n++) for (const [name, [goal, t]] of Object.entries(targets)) {
  const r = replay(n, grid(n, goal), t); runs++
  minSlack = Math.min(minSlack, r.cost - Math.ceil(Phi(n) - 1e-9))
}
console.log(`every n = 1..600, four targets: ${runs} transcripts legal and correct; least (cost - lower bound) = ${minSlack}`)
const rows = []
for (const n of [1023, 1024, 3000, 4095, 4096, 10000, 16383, 32768, 65535, 100000, 131071, 262144, 524287, 1048576]) {
  for (const [name, [goal, t]] of Object.entries(n <= 4096 ? targets : { uniformM: targets.uniformM, pleatV: targets.pleatV })) {
    const r = replay(n, grid(n, goal), t)
    if (name === 'uniformM') rows.push({ n, cost: r.cost, lower: Math.ceil(Phi(n) - 1e-9), perLg2: +(r.cost / Math.log2(n + 1) ** 2).toFixed(2), longestPhase: r.maxPhase, tipTouches: r.tangent, turnsWithTip: r.tangentTurns })
  }
}
console.table(rows)
for (const n of [15, 63, 255, 1023, 4095]) {
  const r = replay(n, grid(n, { wide: true }), j => true)
  console.log(`wide (proof parameters) n=${n}: legal and correct, cost ${r.cost}, tip touches ${r.tangent}`)
}
