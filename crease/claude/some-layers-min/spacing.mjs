// Arbitrary spacing: random flat-foldable instances, exact optima under several models.
import { makeStrip, minFolds } from './sim.mjs'
let seed = 2024; const rnd = () => (seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff
let tot = 0, fold = 0, allInf = 0, ooaBad = 0, ooaEx = '', gap = 0, lt = 0, monoBad = 0, exInf = ''
const hist = {}
for (let t = 0; t < 4000; t++) {
  const n = 3 + Math.floor(rnd() * 7)
  const p = [...Array(n)].map(() => rnd() < .5 ? 'M' : 'V').join(''), L = [...Array(n + 1)].map(() => 1 + Math.floor(rnd() * 3))
  const s = makeStrip(p, L); tot++
  const a = minFolds(s).min; if (a === Infinity) continue
  fold++
  const al = minFolds(s, { model: 'all' }).min, oo = minFolds(s, { model: 'oneOrAll' }).min
  if (al === Infinity) { allInf++; if (!exInf && a < n) exInf = `${p} lengths ${L.join(',')}: some=${a}, n=${n}, all-layers impossible` } else if (al > a) gap++
  if (a < n) lt++
  if (oo !== a) { ooaBad++; if (!ooaEx) ooaEx = `${p} lengths ${L.join(',')}: some=${a} oneOrAll=${oo}` }
  hist[n - a] = (hist[n - a] || 0) + 1
  // sub-strip monotonicity: drop first panel+crease
  const s2 = makeStrip(p.slice(1), L.slice(1)); if (minFolds(s2).min > a) monoBad++
}
console.log(`random spaced instances: ${tot}, flat-foldable ${fold}; of those: not all-layers foldable ${allInf}; all-layers foldable but strictly worse ${gap}; some<n in ${lt}`)
console.log(`savings n-some histogram ${JSON.stringify(hist)}; example with all=inf and some<n: ${exInf}`)
console.log(`"l=1 or l=all" normal form fails on ${ooaBad} instances ${ooaEx}; sub-strip monotonicity violations ${monoBad}`)
