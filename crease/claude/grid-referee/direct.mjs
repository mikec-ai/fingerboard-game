// Direct simulation of Reset.lean on an explicit strip: material 0..n+1 stored, both rays exact.
// Lean's Legal: every Crossing is a site 1..n.  A ray stays straight as long as no crease was
// ever made on it or at its base, which legality guarantees; so the ray from 0 occupies exactly
// the world positions strictly beyond p[0] on the side away from p[1] (same at n+1).
export function direct(n, phases, { first = 'M', pleat = false } = {}) {
  const wantM = j => pleat ? ((first === 'M') === (j % 2 === 1)) : first === 'M'
  const ink = new Int8Array(n + 2), p = new Float64Array(n + 2)
  let cost = 0, tips = 0, tipTurns = 0
  for (const ph of phases) {
    for (let j = 0; j <= n + 1; j++) p[j] = j
    for (const { h: H, left, sense } of ph) {
      cost++
      if (!Number.isInteger(H)) return { ok: false, reason: 'illegal: non-integer hinge' }
      // crossing on a ray or at its base (0 or n+1)
      if (p[0] === H || (H - p[0]) * (p[0] - p[1]) > 0) return { ok: false, reason: 'illegal: left ray' }
      if (p[n + 1] === H || (H - p[n + 1]) * (p[n + 1] - p[n]) > 0) return { ok: false, reason: 'illegal: right ray' }
      let t = 0
      for (let j = 1; j <= n; j++) if (p[j] === H) {
        if (p[j - 1] === p[j + 1]) { t++; continue }
        ink[j] = ((sense === 'M') === (p[j - 1] < p[j])) ? 1 : -1
      }
      tips += t; if (t) tipTurns++
      for (let j = 0; j <= n + 1; j++) if (left ? p[j] < H : p[j] > H) p[j] = 2 * H - p[j]
    }
  }
  for (let j = 1; j <= n; j++) if (ink[j] !== (wantM(j) ? 1 : -1)) return { ok: false, reason: `site ${j} ${ink[j] ? 'wrong' : 'blank'}` }
  return { ok: true, cost, tips, tipTurns }
}
