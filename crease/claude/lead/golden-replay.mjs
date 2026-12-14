// Lead reviewer's replay of Codex's Study 017 programs (compile(n, motif, {policy:'order'}))
// under the STRICT whole-side rule: each phase starts flat; a turn reflects one whole world
// side about an integer hinge H; every straight material point at H is creased and must be
// one of the sites 1..n (both infinite rays are tested exactly); a point at H whose two
// neighbours coincide (an old tip) is an ERROR here, unlike grid-replay.mjs; last sign wins.
// Shares no code with Codex's verifiers. Dense: O(n) per turn.
// Usage: node golden-replay.mjs <codex crease/strict dir> [maxDense=3000] [big n ...]
import { pathToFileURL } from 'node:url'
import { resolve } from 'node:path'
const dir = resolve(process.argv[2])
const { compile } = await import(pathToFileURL(dir + '/compile.mjs').href)

function replay(n, phases, target, { mutate } = {}) {   // target(j) -> true for M
  const ink = new Int8Array(n + 2)
  const p = new Float64Array(n + 2)
  let cost = 0, nph = 0, maxPhase = 0, k = 0
  for (let phase of phases) {
    if (mutate) phase = mutate(phase, k)
    k++
    if (!phase || !phase.length) continue
    nph++; maxPhase = Math.max(maxPhase, phase.length)
    for (let j = 0; j <= n + 1; j++) p[j] = j
    for (const { h: H, left, sense } of phase) {
      if (!Number.isInteger(H)) throw Error('non-integer hinge')
      if ((H - p[0]) * (p[0] - p[1]) >= 0) throw Error(`exterior crease on the left ray, n=${n}`)
      if ((H - p[n + 1]) * (p[n + 1] - p[n]) >= 0) throw Error(`exterior crease on the right ray, n=${n}`)
      let fresh = 0
      for (let j = 1; j <= n; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) throw Error(`old tip ${j} on hinge ${H}, n=${n}`)
        const rising = p[j - 1] < p[j]
        ink[j] = (sense === 'M') === rising ? 1 : -1; fresh++
      }
      if (!fresh) throw Error('turn creases nothing')
      for (let j = 0; j <= n + 1; j++) if (left ? p[j] < H : p[j] > H) p[j] = 2 * H - p[j]
      cost++
    }
  }
  for (let j = 1; j <= n; j++) if (ink[j] !== (target(j) ? 1 : -1)) throw Error(`site ${j} wrong at n=${n}`)
  return { cost, nph, maxPhase }
}
const motifs = ['M', 'V', 'MV', 'VM']
const tgt = m => j => m[(j - 1) % m.length] === 'M'
const maxDense = +(process.argv[3] ?? 3000)
let runs = 0
for (let n = 0; n <= maxDense; n++) for (const m of (n < 900 && n % 7 ? ['M'] : motifs)) {
  replay(n, compile(n, m, { policy: 'order' }), tgt(m)); runs++
}
console.log(`n = 0..${maxDense}: ${runs} programs legal, strict and correct`)

// Non-uniform motifs through the residue-class lift (one monochromatic parity or none mixed)
let lifted = 0
for (const m of ['MMMV', 'MMV', 'MVV', 'MMVM', 'MVMMMV']) for (const n of [1, 5, 37, 500, 2047, 5000, 9001]) {
  try { replay(n, compile(n, m, { policy: 'order' }), tgt(m)); lifted++ }
  catch (e) { console.log(`motif ${m} n=${n}: ${e.message}`) }
}
console.log(`lifted/other motifs accepted: ${lifted} of 35`)

// Mutation controls on a size where Fibonacci stages run. The proof program is highly
// redundant (most single planted errors are repaired by later phases), so report rejection
// counts over random single mutations rather than expecting each one to fail.
const N = 2500, base = [...compile(N, 'M', { policy: 'order' })]
const verdict = phases => { try { replay(N, phases, tgt('M')); return 'ok' } catch (e) { return /tip/.test(e.message) ? 'tip' : /exterior/.test(e.message) ? 'exterior' : 'wrong' } }
let seed = 12345; const rnd = k => (seed = (seed * 1103515245 + 12345) % 2147483648) % k
const flip = t => ({ ...t, sense: t.sense === 'M' ? 'V' : 'M' })
const kinds = {
  'shift last hinge +1': ph => ph.map((t, i) => i === ph.length - 1 ? { ...t, h: t.h + 1 } : t),
  'shift first hinge +1': ph => ph.map((t, i) => i === 0 ? { ...t, h: t.h + 1 } : t),
  'shift 2nd hinge to 3rd-1': ph => ph.length > 2 ? ph.map((t, i) => i === 1 ? { ...t, h: ph[2].h - 1 } : t) : ph,
  'flip last sense': ph => ph.map((t, i) => i === ph.length - 1 ? flip(t) : t),
  'flip first sense': ph => ph.map((t, i) => i === 0 ? flip(t) : t),
  'drop phase': () => null,
}
let rejected = 0
for (const [name, f] of Object.entries(kinds)) for (const sel of ['long', 'single']) {
  const res = {}
  for (let trial = 0; trial < 40; trial++) {
    let k; do k = rnd(base.length); while ((base[k].length > 1) !== (sel === 'long'))
    const r = verdict(base.map((p, i) => i === k ? f(p) : p)); res[r] = (res[r] || 0) + 1
    if (r !== 'ok') rejected++
  }
  console.log(`  ${name.padEnd(26)} ${sel.padEnd(7)} ${JSON.stringify(res)}`)
}
console.log(`mutations at n=${N}: ${rejected} of 480 single planted errors rejected; reversed phase order: ${verdict([...base].reverse())}`)

for (const n of process.argv.slice(4).map(Number)) {
  const t0 = Date.now()
  const r = replay(n, compile(n, 'M', { policy: 'order' }), tgt('M'))
  const a = Math.log2(n + 1)
  console.log(`n=${n}: OK turns=${r.cost} phases=${r.nph} longest=${r.maxPhase} turns/lg^2=${(r.cost / a / a).toFixed(1)} (${((Date.now() - t0) / 1000).toFixed(0)}s)`)
}
