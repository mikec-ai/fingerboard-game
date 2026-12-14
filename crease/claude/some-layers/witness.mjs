// Witness for the general-unfold optimum (small n): prints the walk.
import {makeSim} from './sim.mjs'
const n = +process.argv[2] || 6, mode = process.argv[3] || 'some'
const s = makeSim(n), start = s.keyOf(s.flat())
const index = new Map([[start, 0]]), keys = [start], E = []
for (let a = 0; a < keys.length; a++) { E[a] = []
  for (const f of s.folds(keys[a], mode)) { let id = index.get(f.key); if (id === undefined) { id = keys.length; index.set(f.key, id); keys.push(f.key) } E[a].push([id, f]) } }
const P = keys.map(() => []); E.forEach((L, a) => L.forEach(([t]) => P[t].push(a)))
const N = 1 << n, full = N - 1, dist = new Map([[0, 0]]), par = new Map()
let fr = [0]
const bits = x => '{' + Array.from({length: n}, (_, i) => x >> i & 1 ? i + 1 : '').filter(Boolean).join(',') + '}'
const show = id => keys[id].split('|').filter(x => x).join('|')
outer: for (let c = 0; ; c++) {
  const st = fr.slice(), lv = []
  while (st.length) { const v = st.pop(); lv.push(v); const a = Math.floor(v / N), m = v % N
    if (m === full) { const out = []; for (let x = v; x; x = par.get(x)[0]) out.unshift(par.get(x)[1]); console.log(`n=${n} general-unfold optimum ${c}`); console.log(out.join('\n')); break outer }
    for (const b of P[a]) { const w = b * N + m; if (!dist.has(w)) { dist.set(w, c); par.set(w, [v, `  unfold (free) to ${show(b)}`]); st.push(w) } } }
  const nx = []
  for (const v of lv) { const a = Math.floor(v / N), m = v % N
    for (const [t, f] of E[a]) { const nm = (m | f.M) & ~f.V, w = t * N + nm
      if (!dist.has(w)) { dist.set(w, c + 1); par.set(w, [v, `fold at world ${f.p}, ${f.sd > 0 ? 'right' : 'left'} side ${f.top ? 'over' : 'under'}, ${f.j} layer(s): M${bits(f.M)} V${bits(f.V)} -> correct ${bits(nm)}   state ${show(t)}`]); nx.push(w) } } }
  fr = nx
}
