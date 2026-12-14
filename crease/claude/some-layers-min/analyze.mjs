import { readFileSync, existsSync } from 'node:fs'
const comp = p => [...p].map(c => c === 'M' ? 'V' : 'M').join('')
const val = new Map()
for (let n = 1; n <= 20; n++) {
  const f = new URL(`./data/n${n}.json`, import.meta.url); if (!existsSync(f)) continue
  const rows = JSON.parse(readFileSync(f))
  for (const r of rows) { val.set(r.p, r.some); val.set(comp(r.p), r.some) }
  const dist = {}, gap = {}, lb = Math.ceil(Math.log2(n + 1))
  let lbgap = 0, h1max = 0, ooaN = 0, posN = 0, h1low = 0, maxratio = 0, rex = '', h1bad = 0, ooabad = 0, posbad = 0, allbad = 0, maxgap = 0, ex = '', nfull = 0, nlb = 0, h1ex = '', ooaex = '', posex = ''
  for (const r of rows) {
    dist[r.some] = (dist[r.some] || 0) + 2
    const g = r.all - r.some; gap[g] = (gap[g] || 0) + 2
    if (r.h1 < r.some) h1low++
    h1max = Math.max(h1max, r.h1 - r.some)
    if (r.some === lb && r.all !== lb) lbgap++
    if (r.oneOrAll !== undefined) ooaN++
    if (r.pos !== undefined) posN++
    if (r.all / r.some > maxratio) { maxratio = r.all / r.some; rex = `${r.p} ${r.all}/${r.some}` }
    if (g > maxgap) { maxgap = g; ex = r.p }
    if (r.h1 !== r.some) { h1bad++; if (!h1ex) h1ex = `${r.p} some=${r.some} h1=${r.h1}` }
    if (r.oneOrAll !== undefined && r.oneOrAll !== r.some) { ooabad++; if (!ooaex) ooaex = `${r.p} some=${r.some} oneOrAll=${r.oneOrAll}` }
    if (r.pos !== undefined && r.pos !== r.some) { posbad++; if (!posex) posex = `${r.p} some=${r.some} pos=${r.pos}` }
    if (r.some === n) nfull += 2
    if (r.some === lb) nlb += 2
  }
  console.log(`n=${n} dist(some)=${JSON.stringify(dist)} gap(all-some)=${JSON.stringify(gap)} maxgap@${ex} | need n: ${nfull} | =ceil(lg(n+1)): ${nlb} | h1!=some: ${h1bad} ${h1ex} | max h1-some: ${h1max} | oneOrAll!=some: ${ooaN ? ooabad : 'n/a'} ${ooaex} | pos!=some: ${posN ? posbad : 'n/a'} ${posex} | h1<some: ${h1low} | some=lb<all: ${lbgap} | max all/some: ${rex}`)
}
// monotonicity under contiguous sub-strips
let bad = 0, first = ''
for (const [p, v] of val) for (const q of [p.slice(1), p.slice(0, -1)]) if (q && val.get(q) > v) { bad++; if (!first) first = `${q}(${val.get(q)}) inside ${p}(${v})` }
console.log('substring monotonicity violations:', bad, first)
