// Reverse-unfold model, exact: a node is (the list of folds currently in
// force, mask of correct creases).  Rewinding to any prefix is free.
import {makeSim} from './sim.mjs'
export function reverseUnfold(n, mode, rays, target, want = false) {
  const s = makeSim(n, {rays})
  const start = s.keyOf(s.flat())
  const index = new Map([[start, 0]]), keys = [start], foldsOf = []
  const getFolds = id => {
    if (foldsOf[id]) return foldsOf[id]
    const L = s.folds(keys[id], mode).map(f => {
      let t = index.get(f.key)
      if (t === undefined) { t = keys.length; index.set(f.key, t); keys.push(f.key) }
      return [t, f.M, f.V, f]
    })
    return foldsOf[id] = L
  }
  const N = 1 << n, full = N - 1, odd = 0x55555555 & full
  const seen = new Map()
  let frontier = [{path: [0], mask: 0, hist: want ? [] : null}]
  seen.set('0;0', 0)
  for (let c = 0; c < 60; c++) {
    const level = []
    for (const nd of frontier) {
      if (nd.mask === full) return {cost: c, hist: nd.hist, nodes: seen.size}
      for (let L = nd.path.length; L >= 1; L--) {
        const p = nd.path.slice(0, L), k = p.join(',') + ';' + nd.mask
        if (L < nd.path.length) { if (seen.has(k)) continue; seen.set(k, c) }
        level.push({path: p, mask: nd.mask, hist: want && L < nd.path.length ? nd.hist.concat([`rewind to depth ${L - 1}`]) : nd.hist})
      }
    }
    const next = []
    for (const nd of level) {
      const cur = nd.path[nd.path.length - 1]
      for (const [t, M, V, f] of getFolds(cur)) {
        const m = nd.mask
        const nm = target === 'uniform' ? (m | M) & ~V : (m & ~(M | V)) | (M & odd) | (V & ~odd & full)
        const p = nd.path.concat([t]), k = p.join(',') + ';' + nm
        if (seen.has(k)) continue
        seen.set(k, c + 1)
        next.push({path: p, mask: nm, hist: want ? nd.hist.concat([`fold p=${f.p} side=${f.sd > 0 ? 'R' : 'L'} ${f.top ? 'over' : 'under'} layers=${f.j} writes M:${bits(M, n)} V:${bits(V, n)} -> correct ${bits(nm, n)}`]) : null})
      }
    }
    frontier = next
  }
}
const bits = (x, n) => '{' + Array.from({length: n}, (_, i) => x >> i & 1 ? i + 1 : '').filter(Boolean).join(',') + '}'
if (import.meta.url === `file://${process.argv[1]}`) {
  const [mode, raysS, target, n0, n1, w] = process.argv.slice(2)
  for (let n = +n0; n <= +n1; n++) { const t = Date.now(); const r = reverseUnfold(n, mode, raysS === 'rays', target, !!w); console.log(JSON.stringify({model: 'reverse-unfold', mode, ends: raysS, target, n, opt: r.cost, nodes: r.nodes, ms: Date.now() - t})); if (w) console.log(r.hist.join('\n')) }
}
