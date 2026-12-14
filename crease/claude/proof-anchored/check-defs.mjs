// Transliteration of the Lean definitions in Anchored.lean / Radius.lean / Count.lean,
// checked against the independent geometric breadth-first search crease/oracle.mjs
// (`minimum`). This tests the DEFINITIONS (F, hL, hR, Q, run, rad, anchoredCount) against the
// physical model, and re-tests each proved statement by brute force.
//   node check-defs.mjs [maxMarks=12]
// Evidence kind: exhaustive check over every unit word with 1..maxMarks marks.
import { minimum } from '../../oracle.mjs'
const max = +(process.argv[2] ?? 12)

// oracle optimum of every word, by length (the oracle caches one graph per length)
const oracle = new Map([['', 0]])
for (let n = 1; n <= max; n++) for (let w = 0; w < 1 << n; w++) {
  let p = ''; for (let i = 0; i < n; i++) p += (w >> i) & 1 ? 'M' : 'V'
  oracle.set(p, minimum(p))
}

const cnt = { words: 0, intervals: 0, oracleIntervals: 0, lemma5: 0, critical: 0, maxRatio: 0 }
const fail = (what, s, ...a) => { throw Error(`${what} FAILS on ${s} ${a.join(' ')}`) }
for (let n = 1; n <= max; n++) for (let w = 0; w < 1 << n; w++) {
  const N = n + 1
  let word = ''; for (let i = 0; i < n; i++) word += (w >> i) & 1 ? 'M' : 'V'
  const s = i => word[i - 1] === 'M'            // sign of mark i, 1 <= i <= n (m i = true there)
  // Model.lean `Valid` with every interior point marked
  const Valid = (l, r, h) => {
    if (!(l < h && h < r)) return false
    for (let x = l + 1; x < h; x++) { const y = 2 * h - x; if (y < r && s(x) === s(y)) return false }
    return true
  }
  // F = least length of a History: free choice of valid hinge, either side on a tie
  const Fm = new Map()
  const F = (l, r) => {
    if (r <= l + 1) return 0                     // History.done: no mark strictly inside
    const key = l * 64 + r; if (Fm.has(key)) return Fm.get(key)
    let best = Infinity
    for (let h = l + 1; h < r; h++) if (Valid(l, r, h)) {
      if (2 * h <= l + r) best = Math.min(best, 1 + F(h, r))   // left = true
      if (l + r <= 2 * h) best = Math.min(best, 1 + F(l, h))   // left = false
    }
    Fm.set(key, best); return best
  }
  const LeftHinge = (l, r, h) => Valid(l, r, h) && 2 * h <= l + r
  const RightHinge = (l, r, h) => Valid(l, r, h) && l + r <= 2 * h
  const hL = (l, r) => { for (let h = r; h >= 0; h--) if (LeftHinge(l, r, h)) return h; return l }
  const hR = (l, r) => { for (let h = 0; h <= r; h++) if (RightHinge(l, r, h)) return h; return r }
  const Qfuel = (k, l, r) => {
    if (k === 0) return 0
    const y = hR(l, r)
    if (y - l === 1) return 1
    if (y - (r - y) < hL(l, y)) return 1 + F(l, y)
    return 1 + Qfuel(k - 1, l, y)
  }
  const Q = (l, r) => Qfuel(r - l, l, r)
  const run = (l, r, j) => j === 0 ? r : hR(l, run(l, r, j - 1))
  const Critical = (l, x, y) => y - l === 1 || y - (x - y) < hL(l, y)
  const Clear = (h, k) => { for (let j = 1; j < k; j++) if (s(h - j) === s(h + j)) return false; return true }
  const rad = h => { let best = 0; for (let k = 0; k <= h && k <= N - h; k++) if (Clear(h, k)) best = k; return best }

  // F against the oracle on the whole word and on every sub-interval
  if (F(0, N) !== oracle.get(word)) fail('F = oracle', word)
  let radSum = 0, anchored = 0
  for (let h = 0; h < N; h++) radSum += rad(h)
  const lg = 31 - Math.clz32(N)
  if (radSum > 2 * N * (lg + 3)) fail('radius_sum', word)
  for (let t = 1; t <= N; t++) for (let a = 0; a + t <= N + 1; a++) {
    let c = 0; for (let h = a; h < a + t; h++) if (rad(h) >= t) c++
    if (c > 2) fail('window', word, t, a)
  }
  for (let r = 0; r <= N; r++) for (let l = 0; l < r; l++) if (r - l < 4 * rad(r)) anchored++
  if (anchored > 8 * N * (lg + 3)) fail('anchored_count', word)
  cnt.maxRatio = Math.max(cnt.maxRatio, anchored / (N * (lg + 1)))

  for (let l = 0; l <= N; l++) for (let r = l + 1; r <= N; r++) {
    if (F(l, r) !== oracle.get(word.slice(l, r - 1))) fail('F = oracle (interval)', word, l, r)
    cnt.oracleIntervals++
    for (let h = l + 1; h < r; h++)              // valid_iff
      if (Valid(l, r, h) !== (Math.min(h - l, r - h) <= rad(h))) fail('valid_iff', word, l, r, h)
    if (r < l + 2) continue
    cnt.intervals++
    const x = hL(l, r), y = hR(l, r)
    if (!LeftHinge(l, r, x) || !RightHinge(l, r, y)) fail('hinge spec', word, l, r)
    if (F(l, r) !== 1 + Math.min(F(x, r), F(l, y))) fail('two_choice', word, l, r)
    const q = Q(l, r)
    const qeq = y - l === 1 ? 1 : y - (r - y) < hL(l, y) ? 1 + F(l, y) : 1 + Q(l, y)
    if (q !== qeq) fail('Q_eq', word, l, r)
    if (!(F(l, r) <= q && F(l, r) === Math.min(1 + F(x, r), q))) fail('theoremA', word, l, r)
    if (y - l !== 1 && y - (r - y) < hL(l, y)) {
      cnt.lemma5++
      if (!(y - l < 2 * rad(y))) fail('lemma5', word, l, r)
    }
    // unrolled / anchored_recurrence: first critical landing on the forced run
    let k = 0; while (!Critical(l, run(l, r, k), run(l, r, k + 1))) k++
    const land = run(l, r, k + 1)
    if (q !== k + 1 + F(l, land)) fail('unrolled value', word, l, r)
    if (!(l < land && land < r && land - l < 2 * rad(land))) fail('anchored landing', word, l, r)
    for (let j = 0; j <= k; j++) {
      const v = j + 1 + F(l, run(l, r, j + 1))
      if (!(F(l, r) <= v && v <= q)) fail('sandwich', word, l, r, j)
    }
    if (F(l, r) !== Math.min(1 + F(x, r), k + 1 + F(l, land))) fail('anchored_recurrence', word, l, r)
    cnt.critical++
  }
  cnt.words++
}
console.log(JSON.stringify({ maxMarks: max, ...cnt,
  result: 'Lean definitions agree with oracle.mjs minimum on every interval of every word; all proved statements hold' }))
