// Lead reviewer's independent check of Codex's Study 012 "full reset" candidate theorem.
// Written from Cardinal et al. (2011) section 1 (end-free, all-layers, all-unfold, last
// fold wins), without reusing Codex's check.mjs or forward.mjs. Differences in method:
// no recentring, no running-sum rule for the infinite ends (they are padded material and
// any bend there is rejected directly), and a shortest-path search over sign masks.
// Also tests the two lemmas (pairing, capacity) on every legal phase. node reset-check.mjs [maxN]
const maxN = Number(process.argv[2] ?? 13)
const pop = m => { let k = 0; for (; m; m &= m - 1) k++; return k }
function phasesOf(n) {
  const P = 2 * n + 6, len = n + 2 * P + 1, site = i => i + P // material index of site i (1..n)
  const out = []
  const start = Array.from({ length: len }, (_, j) => j - P)
  ;(function grow(x, turns, bentAll) {
    const hinges = new Set()
    for (let i = 1; i <= n; i++) if (x[site(i) - 1] !== x[site(i) + 1]) hinges.add(x[site(i)])
    for (const H of hinges) {
      let up = 0, down = 0, legal = true
      for (let j = 1; j < len - 1 && legal; j++) {
        if (x[j] !== H || x[j - 1] === x[j + 1]) continue // not here, or tangent (already bent)
        const i = j - P
        if (i < 1 || i > n) legal = false                  // would crease outside the n sites
        else if (x[j - 1] < H) up |= 1 << (i - 1); else down |= 1 << (i - 1)
      }
      // the padded ends must behave like rays: neither end may sit at or across the hinge side wrongly
      if (!legal || !(up | down)) continue
      const y = x.map(v => v > H ? 2 * H - v : v)
      const next = [...turns, { up, down }], bent = bentAll | up | down
      if (bentAll & (up | down)) throw Error('a mark was written twice in one phase')
      out.push({ turns: next, bent })
      grow(y, next, bent)
    }
  })(start, [], 0)
  return out
}
const w = i => { const s = Math.floor(Math.log2(i)); return (s + 1) / 2 ** s }
const Phi = L => { let t = 0; for (let i = 1; i <= L; i++) t += w(i); return t }
for (let n = 1; n <= maxN; n++) {
  const ph = phasesOf(n), full = 2 ** n - 1
  let worstPair = 0, capOK = true
  for (const { turns, bent } of ph) {
    let u = 0, d = 0
    for (const t of turns) { u += pop(t.up); d += pop(t.down) }
    worstPair = Math.max(worstPair, Math.abs(u - d))
    turns.forEach((t, i) => { if (pop(t.up | t.down) > 2 ** i) capOK = false })
    if (pop(bent) > 2 ** turns.length - 1) capOK = false
  }
  // Dijkstra over masks of currently correct (mountain) marks; a phase of k turns costs k.
  const dist = new Float64Array(full + 1).fill(Infinity); dist[0] = 0
  const buckets = [[0]]; let potentialOK = true
  for (let c = 0; c < buckets.length; c++) for (const m of buckets[c] ?? []) {
    if (dist[m] !== c) continue
    for (const { turns } of ph) {
      const k = turns.length
      for (let senses = 0; senses < 2 ** k; senses++) {
        let nm = m
        turns.forEach((t, i) => { const good = senses >> i & 1 ? t.up : t.down, bad = senses >> i & 1 ? t.down : t.up; nm = (nm | good) & ~bad })
        if (Phi(n - pop(m)) - Phi(n - pop(nm)) > k + 1e-9) potentialOK = false
        if (c + k < dist[nm]) { dist[nm] = c + k; (buckets[c + k] ??= []).push(nm) }
      }
    }
  }
  console.log(JSON.stringify({ n, optimum: dist[full], bound: Math.ceil(Phi(n) - 1e-9), phases: ph.length, maxImbalance: worstPair, capacityHolds: capOK, potentialDropAtMostK: potentialOK }))
}
