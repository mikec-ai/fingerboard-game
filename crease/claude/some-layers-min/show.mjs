import { makeStrip, minFolds, geometry, initialState, apply } from './sim.mjs'
export function show(p, model='oneOrAll', L) {
  const s = makeStrip(p, L); const r = minFolds(s, { model })
  console.log(p, model, 'min', r.min)
  let st = initialState(s)
  for (const f of r.seq) {
    const g = geometry(s, st.F)
    const thr = []; for (let c=1;c<=s.n;c++) if(!st.F[c] && g.cx[c]===f.x) thr.push(c)
    let pass=0; for (let q=0;q<s.P;q++) if (g.lo[q]<f.x && f.x<g.hi[q]) pass++
    st = apply(s, st, f.S, f.sense)
    const g2 = geometry(s, st.F)
    console.log(`  x=${f.x} fold ${JSON.stringify(f.S)} ${f.sense>0?'up':'dn'}  straight creases at x: ${JSON.stringify(thr)} uncreased-through: ${pass}  -> crease coords ${g2.cx.slice(1,-1).map((x,i)=>st.F[i+1]?`(${x})`:x).join(' ')}`)
  }
}
if (process.argv[2]) show(process.argv[2], process.argv[3] ?? 'oneOrAll')
