// Search for words maximising the lab dyadic solver's counted work, to probe the O(N) slots
// per level and <=8 heavy centres claims. usage: node adversary.mjs <N=256> <iters=4000> <seed=11>
const fresh = () => ({ words: 0, levelSlots: [], reach: 0, lift: 0, seg: 0, maxRollback: 0, states: 0, heavyIter: 0, maxHeavy: 0, jumpCalls: 0, rows: 0, expire: 0 })
globalThis.C = fresh()
const { dyadic } = await import('./inst_dyadic.mjs')
const { families, flip, theta } = await import('./families.mjs')
const { rng, words } = await import('./ref.mjs')
const [N, iters, seed] = [256, 4000, 11].map((d, i) => +(process.argv[2 + i] ?? d))
const score = s => { Object.assign(globalThis.C, fresh()); dyadic(s); const C = globalThis.C
  return { work: C.states + C.heavyIter + C.lift + C.seg, maxLvl: Math.max(...C.levelSlots) / (s.length + 1), maxHeavy: C.maxHeavy, slots: C.levelSlots.reduce((a, b) => a + b, 0) } }
// exhaustive maxima for short words
let ex = { maxLvl: 0, maxHeavy: 0 }
for (let n = 3; n <= 15; n++) for (const s of words(n)) { const r = score(s); if (r.maxLvl > ex.maxLvl) { ex.maxLvl = r.maxLvl; ex.argLvl = s } if (r.maxHeavy > ex.maxHeavy) { ex.maxHeavy = r.maxHeavy; ex.argHeavy = s } }
console.log(JSON.stringify({ exhaustiveThrough: 15, ...ex }))
const r = rng(seed), n = N - 1
let best = null
for (const start of ['fibhinge', 'paperfold', 'genfold', 'random', 'nestedBlocks']) {
  let s = families[start](n), cur = score(s)
  for (let i = 0; i < iters; i++) {
    let t = s; const kind = r()
    if (kind < .5) t = flip(t, Math.floor(r() * n))
    else if (kind < .8) { const c = 1 + Math.floor(r() * (n - 1)), k = Math.floor(r() * Math.min(c, n - c)); // plant an anti-palindrome
      const a = [...t]; for (let j = 1; j <= k; j++) a[c - 1 + j] = a[c - 1 - j] === 'M' ? 'V' : 'M'; t = a.join('') }
    else { const p = 2 + Math.floor(r() * 40), a = Math.floor(r() * (n - p)); t = (t.slice(0, a + p) + t.slice(a, n)).slice(0, n) } // local repetition
    const sc = score(t)
    if (sc.work >= cur.work) { s = t; cur = sc }
  }
  const lg = Math.log2(N)
  console.log(JSON.stringify({ start, N, iters, startWork: +(score(families[start](n)).work / (N * lg * lg)).toFixed(2), finalWorkPerNlog2: +(cur.work / (N * lg * lg)).toFixed(2), maxLevelSlotsPerN: +cur.maxLvl.toFixed(2), maxHeavy: cur.maxHeavy }))
  if (!best || cur.work > best.work) best = { ...cur, s }
}
console.log(JSON.stringify({ worstWord: best.s }))
