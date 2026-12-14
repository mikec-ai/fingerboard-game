// Proposition C (crimp-then-all-layers upper bound) replayed fold by fold in the simulator.
import { makeStrip, initialState, apply, isFull, folds, key } from './sim.mjs'
import { allMoves, crimpAll } from './heur.mjs'
import { family, dragon } from './ratio.mjs'
const comp = ch => (ch === 'M' ? 'V' : 'M')
// returns number of simulator folds used, or -1 if some fold was rejected
export function replayH1(p) {
  const s = makeStrip(p); let st = initialState(s)
  let cur = p, stacks = [...p].map((_, i) => [i + 1]), used = 0
  const doFold = S => { for (const sense of [1, -1]) { const nx = apply(s, st, S, sense); if (nx) { st = nx; used++; return true } } return false }
  while (cur.length) {
    const target = crimpAll(cur); let moved = false
    const n = cur.length
    for (let c = 0; c < n && !moved; c++) {
      const k = Math.min(c, n - 1 - c); let ok = true
      for (let d = 1; d <= k; d++) if (cur[c - d] !== comp(cur[c + d])) { ok = false; break }
      if (!ok) continue
      const keepLeft = c >= n - 1 - c
      const nxt = keepLeft ? cur.slice(0, c) : cur.slice(c + 1)
      if (1 + crimpAll(nxt) !== target) continue
      if (!doFold(stacks[c])) return -1
      for (let d = 1; d <= k; d++) { const [keep, gone] = keepLeft ? [c - d, c + d] : [c + d, c - d]; stacks[keep] = stacks[keep].concat(stacks[gone]) }
      stacks = keepLeft ? stacks.slice(0, c) : stacks.slice(c + 1); cur = nxt; moved = true
    }
    for (let i = 0; i + 1 < n && !moved; i++) if (cur[i] !== cur[i + 1]) {
      const nxt = cur.slice(0, i) + cur.slice(i + 2)
      if (2 + crimpAll(nxt) !== target) continue
      if (!doFold(stacks[i]) || !doFold(stacks[i + 1])) return -1
      stacks.splice(i, 2); cur = nxt; moved = true
    }
    if (!moved) return -1
  }
  return isFull(st) ? used : -1
}
if (process.argv[1].endsWith('replay.mjs')) {
  let bad = 0, cnt = 0
  for (let n = 1; n <= 11; n++) for (let m = 0; m < (1 << n); m++) { const p = [...Array(n)].map((_, i) => (m >> i) & 1 ? 'V' : 'M').join(''); cnt++; if (replayH1(p) !== crimpAll(p)) bad++ }
  console.log(`crimp+all-layers strategy replayed in the simulator for all ${cnt} unit patterns n<=11: rejected or wrong length ${bad}`)
  for (const [k, j] of [[4, 1], [5, 2]]) { const { q } = family(k, j); const u = replayH1(q); console.log(`family(k=${k}, j=${j}) N=${q.length}: replayed valid sequence of ${u} folds (bound k+sum L = ${k + 4 * j * (j + 1)}), ceil(lg(N+1))=${Math.ceil(Math.log2(q.length + 1))}`) }
  // single crimp inserted in D_5
  { const D = dragon(5); const q = D.slice(0, 11) + 'VM' + D.slice(11); console.log(`D_5 with one crimp (N=${q.length}): replayed ${replayH1(q)} folds`) }
  // dead ends: reachable states (unit spacing) from which the folding cannot be completed
  for (let n = 3; n <= 7; n++) { let dead = 0, tot = 0, ex = ''
    for (let m = 0; m < (1 << n); m++) { const p = [...Array(n)].map((_, i) => (m >> i) & 1 ? 'V' : 'M').join(''); const s = makeStrip(p)
      const info = new Map(); const order = []
      const stack = [initialState(s)]
      while (stack.length) { const st = stack.pop(), k = key(st); if (info.has(k)) continue; const nx = folds(s, st).map(f => f.next); info.set(k, { st, nx: nx.map(y => key(y)), good: isFull(st) }); order.push(k); for (const y of nx) stack.push(y) }
      let ch = true; while (ch) { ch = false; for (const k of order) { const v = info.get(k); if (!v.good && v.nx.some(y => info.get(y).good)) { v.good = true; ch = true } } }
      for (const k of order) { tot++; if (!info.get(k).good) { dead++; if (!ex) ex = `${p} after folding creases {${[...info.get(k).st.F].map((b, i) => b ? i : 0).filter(Boolean)}}` } } }
    console.log(`n=${n}: reachable states ${tot}, dead ends ${dead} ${ex}`) }
}
