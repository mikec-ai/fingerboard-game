// Exact optimum in the all-unfold model: shortest path over masks of correct
// creases, where one move is a whole phase (flat -> folded -> flat).
import {makeSim, pop} from './sim.mjs'
export function triples(n, mode, rays, target) {
  const s = makeSim(n, {rays}), r = s.phases(mode)
  const odd = 0x55555555 & ((1 << n) - 1), full = (1 << n) - 1
  const best = new Map()
  const stat = {states: r.keys.length, sur: [], cap: [], surP: []}
  for (let i = 1; i < r.keys.length; i++) {
    const M = r.MM[i], V = r.VV[i], d = r.depth[i]
    const A = target === 'uniform' ? M : (M & odd) | (V & ~odd & full)
    const B = (M | V) & ~A
    const key = A * 65536 + B
    if (!best.has(key) || best.get(key) > d) best.set(key, d)
    stat.sur[d] = Math.max(stat.sur[d] ?? -99, pop(A) - pop(B), 0)
    stat.cap[d] = Math.max(stat.cap[d] ?? 0, pop(M | V))
  }
  const T = []
  for (const [key, d] of best) { const A = Math.floor(key / 65536), B = key % 65536; if (A) T.push([d, A, B]) }
  T.sort((x, y) => x[0] - y[0])
  return {T, stat}
}
export function solve(n, T) {
  const full = (1 << n) - 1, N = 1 << n
  const dist = new Uint8Array(N).fill(255), from = new Int32Array(N).fill(-1), via = new Int32Array(N).fill(-1)
  dist[0] = 0
  const P = T.length, K = new Uint8Array(P), A = new Int32Array(P), B = new Int32Array(P)
  T.forEach((t, i) => { K[i] = t[0]; A[i] = t[1]; B[i] = ~t[2] })
  for (let c = 0; c < 255; c++) {
    if (dist[full] <= c) break
    const lim = dist[full]
    for (let m = 0; m < N; m++) if (dist[m] === c) {
      for (let i = 0; i < P; i++) {
        const nc = c + K[i]
        if (nc >= lim && nc >= dist[full]) break
        const nm = (m | A[i]) & B[i]
        if (dist[nm] > nc) { dist[nm] = nc; from[nm] = m; via[nm] = i }
      }
    }
  }
  const plan = []
  for (let m = full; m; m = from[m]) plan.unshift(T[via[m]])
  return {cost: dist[full], plan}
}
if (import.meta.url === `file://${process.argv[1]}`) {
  const [mode, raysS, target, n0, n1] = process.argv.slice(2)
  for (let n = +n0; n <= +n1; n++) {
    const t = Date.now()
    const {T, stat} = triples(n, mode, raysS === 'rays', target)
    const r = solve(n, T)
    console.log(JSON.stringify({mode, ends: raysS, target, n, opt: r.cost, states: stat.states, triples: T.length,
      maxSurplusByDepth: stat.sur.slice(1), maxWrittenByDepth: stat.cap.slice(1), plan: r.plan, ms: Date.now() - t}))
  }
}
