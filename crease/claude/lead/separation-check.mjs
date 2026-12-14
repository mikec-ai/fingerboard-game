// Lead reviewer's check of Codex's separating family W(n) (crease/signals/HARD.md at 3ccd7d9):
// "folds in O(log^4 n) strict turns, yet every window of length L ~ log2 n is distinct, so any
// straight-line grammar needs >= (n-L+1)/(L-1) concatenations".
// The fold program is rebuilt here from the published recipe (prime-residue fields, one halving
// phase per arithmetic progression of sites) and replayed with the lead's own strict simulator
// (same rules as golden-replay.mjs). The word is whatever ink the replay leaves; nothing is
// imported from Codex's code. Usage: node separation-check.mjs [n ...]
function layout(n) {
  let product = 1n, fields = [], p = 1
  for (;;) {
    p++; let prime = true
    for (let d = 2; d * d <= p; d++) if (p % d === 0) { prime = false; break }
    if (!prime) continue
    product *= BigInt(p)
    const r = (p - 1).toString(2).length * (p > 1 ? 1 : 0) || 0
    const k = p === 2 ? 1 : (p - 1).toString(2).length
    fields.push([p, k])
    const width = k + 5 + fields.reduce((s, f) => s + f[1] + 2, 0)
    if (BigInt(width) * product >= BigInt(n)) return { fields, r: k, width }
  }
}
function program(n) {
  const { fields, r, width: w } = layout(n)
  const rows = Math.floor(n / w), phases = []
  let col = 0
  const batch = (period, size, code) => {
    for (let y = 0; y < period && y <= rows; y++) {
      const bits = code(y)
      for (let i = 0; i < size; i++) {
        let a = y * w + col + i + 1
        const stride = period * w
        let remain = Math.max(0, Math.ceil((rows - y) / period))
        while (remain > 0) {
          let width = 2
          while (2 * width - 1 <= remain) width *= 2
          const phase = []
          for (let h = width / 2; h >= 1; h /= 2) phase.push({ h: a + (h - 1) * stride, left: false, sense: bits[i] })
          phases.push(phase)
          a += (width - 1) * stride; remain -= width - 1
        }
        if (a <= n) phases.push([{ h: a, left: false, sense: bits[i] }])
      }
    }
    col += size
  }
  batch(1, r + 5, () => 'M' + 'V'.repeat(r + 3) + 'M')
  for (const [p, k] of fields) batch(p, k + 2, y => 'MV' + y.toString(2).padStart(k, '0').replaceAll('0', 'M').replaceAll('1', 'V'))
  return { phases, r, w, L: w + r + 5 }
}
function replay(n, phases) {           // strict; returns ink, cost, total writes
  const ink = new Int8Array(n + 2), p = new Float64Array(n + 2)
  let cost = 0, writes = 0, rewrites = 0
  for (const phase of phases) {
    // only material between lo and hi can move differently from the rays in this phase;
    // simulate the whole strip anyway for independence, but skip quickly when single
    if (phase.length === 1) {
      const H = phase[0].h
      if (H < 1 || H > n) throw Error('exterior single')
      if (ink[H]) rewrites++
      ink[H] = phase[0].sense === 'M' ? 1 : -1; cost++; writes++; continue
    }
    for (let j = 0; j <= n + 1; j++) p[j] = j
    for (const { h: H, left, sense } of phase) {
      if ((H - p[0]) * (p[0] - p[1]) >= 0) throw Error(`exterior crease on the left ray`)
      if ((H - p[n + 1]) * (p[n + 1] - p[n]) >= 0) throw Error(`exterior crease on the right ray`)
      let fresh = 0
      for (let j = 1; j <= n; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) throw Error(`old tip ${j} on hinge ${H}`)
        if (ink[j]) rewrites++
        ink[j] = (sense === 'M') === (p[j - 1] < p[j]) ? 1 : -1; fresh++
      }
      if (!fresh) throw Error('turn creases nothing')
      writes += fresh
      for (let j = 0; j <= n + 1; j++) if (left ? p[j] < H : p[j] > H) p[j] = 2 * H - p[j]
      cost++
    }
  }
  return { ink, cost, writes, rewrites }
}
function distinctWindows(ink, n, L) {  // exact: sort suffix starts by their length-L window
  if (L > n) return 0
  const idx = new Int32Array(n - L + 1).map((_, i) => i + 1)
  const cmp = (a, b) => { for (let t = 0; t < L; t++) { const d = ink[a + t] - ink[b + t]; if (d) return d } return 0 }
  idx.sort(cmp)
  let distinct = 1
  for (let i = 1; i < idx.length; i++) if (cmp(idx[i - 1], idx[i])) distinct++
  return distinct
}
const sizes = process.argv.slice(2).map(Number)
for (const n of sizes.length ? sizes : [200, 1000, 5000, 20000, 65536, 262144]) {
  const t0 = Date.now()
  const { phases, L, w } = program(n)
  const { ink, cost, writes, rewrites } = replay(n, phases)
  let blank = 0; for (let j = 1; j <= n; j++) if (!ink[j]) blank++
  if (blank) throw Error(`n=${n}: ${blank} sites never written`)
  const d = distinctWindows(ink, n, L), dShort = distinctWindows(ink, n, L - 1)
  const lg = Math.log2(n)
  console.log(`n=${n}: strict replay OK, turns=${cost} (${(cost / lg ** 4).toFixed(3)} x lg^4, ${(cost / n).toFixed(4)} x n), writes=${writes}, rewrites=${rewrites}, row width=${w}, L=${L} (${(L / lg).toFixed(2)} x lg n), distinct L-windows=${d} of ${n - L + 1}${d === n - L + 1 ? ' ALL DISTINCT' : ' REPEATS'}, grammar concatenations >= ${Math.ceil((n - L + 1) / (L - 1))}, turns/grammar bound=${(cost / Math.ceil((n - L + 1) / (L - 1))).toFixed(3)} (${((Date.now() - t0) / 1000).toFixed(0)}s)`)
}
