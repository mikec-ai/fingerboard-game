// General-unfold model: nodes (folded state, mask of correct creases).
// A fold costs 1.  An unfold costs 0 and goes from s to any state t from which
// s is reachable by simple folds (we add the one-fold predecessors; longer
// unfolds are compositions).  Signs survive unfolding.  This is a lower bound
// for the reverse-unfold model, which in turn is at most the all-unfold value.
import {makeSim} from './sim.mjs'
export function generalUnfold(n, mode, rays, target) {
  const s = makeSim(n, {rays})
  const start = s.keyOf(s.flat())
  const index = new Map([[start, 0]]), keys = [start]
  const eTo = [], eM = [], eV = [], eStart = [0]
  for (let a = 0; a < keys.length; a++) {
    for (const f of s.folds(keys[a], mode)) {
      let id = index.get(f.key)
      if (id === undefined) { id = keys.length; index.set(f.key, id); keys.push(f.key) }
      eTo.push(id); eM.push(f.M); eV.push(f.V)
    }
    eStart.push(eTo.length)
  }
  const S = keys.length, N = 1 << n, full = N - 1, odd = 0x55555555 & full
  // reverse adjacency (predecessors)
  const pc = new Int32Array(S + 1)
  for (const t of eTo) pc[t + 1]++
  for (let i = 0; i < S; i++) pc[i + 1] += pc[i]
  const pred = new Int32Array(eTo.length), fill = pc.slice()
  for (let a = 0; a < S; a++) for (let e = eStart[a]; e < eStart[a + 1]; e++) pred[fill[eTo[e]]++] = a
  const dist = new Uint8Array(S * N).fill(255)
  let frontier = [0]; dist[0] = 0
  for (let c = 0; c < 250; c++) {
    // zero-cost closure
    const stack = frontier.slice(), level = []
    while (stack.length) {
      const v = stack.pop(); level.push(v)
      const st = Math.floor(v / N), m = v % N
      if (m === full) return {cost: c, states: S}
      for (let e = pc[st]; e < pc[st + 1]; e++) { const w = pred[e] * N + m; if (dist[w] > c) { dist[w] = c; stack.push(w) } }
    }
    const next = []
    for (const v of level) {
      const st = Math.floor(v / N), m = v % N
      for (let e = eStart[st]; e < eStart[st + 1]; e++) {
        const M = eM[e], V = eV[e]
        const nm = target === 'uniform' ? (m | M) & ~V : (m & ~(M | V)) | (M & odd) | (V & ~odd & full)
        const w = eTo[e] * N + nm
        if (dist[w] === 255) { dist[w] = c + 1; next.push(w) }
      }
    }
    frontier = next
  }
}
if (import.meta.url === `file://${process.argv[1]}`) {
  const [mode, raysS, target, n0, n1] = process.argv.slice(2)
  for (let n = +n0; n <= +n1; n++) { const t = Date.now(); const r = generalUnfold(n, mode, raysS === 'rays', target); console.log(JSON.stringify({model: 'general-unfold', mode, ends: raysS, target, n, opt: r.cost, states: r.states, ms: Date.now() - t})) }
}
