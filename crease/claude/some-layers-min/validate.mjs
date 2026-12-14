// Validation of the simulator against the paper's lemmas.  Deterministic.
import { makeStrip, minFolds, folds, key, initialState, isFull, flatFoldable, apply } from './sim.mjs'
import { minimum } from '../../oracle.mjs'
let seed = 12345
const rnd = () => (seed = (seed * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff
const pats = n => [...Array(1 << n)].map((_, m) => [...Array(n)].map((_, i) => (m >> i) & 1 ? 'V' : 'M').join(''))
let fail = 0
const check = (c, msg) => { if (!c) { fail++; console.log('FAIL', msg) } }

// 1. prefix enumeration == subset enumeration on every reachable state
function reachCompare(strip) {
  const seen = new Set(); let stack = [initialState(strip)]; let cnt = 0
  while (stack.length) {
    const st = stack.pop(); const k = key(st); if (seen.has(k)) continue; seen.add(k)
    const a = folds(strip, st).map(f => f.S + '|' + f.sense + '|' + key(f.next)).sort()
    const b = folds(strip, st, { enumerate: 'subset' }).map(f => f.S + '|' + f.sense + '|' + key(f.next)).sort()
    // prefix enumeration may list an all-layers fold twice (never: senses differ)
    if (a.join(';') !== b.join(';')) return -1
    cnt++
    for (const f of folds(strip, st)) stack.push(f.next)
  }
  return cnt
}
{ let states = 0, bad = 0
  for (let n = 1; n <= 7; n++) for (const p of pats(n)) { const r = reachCompare(makeStrip(p)); if (r < 0) bad++; else states += r }
  for (let t = 0; t < 300; t++) { const n = 3 + Math.floor(rnd() * 4)
    const p = pats(n)[Math.floor(rnd() * (1 << n))], L = [...Array(n + 1)].map(() => 1 + Math.floor(rnd() * 4))
    const r = reachCompare(makeStrip(p, L)); if (r < 0) bad++; else states += r }
  check(bad === 0, 'prefix vs subset'); console.log(`1. "top/bottom l layers" == "arbitrary subset + collision rule": ${states} reachable states compared, mismatches ${bad}`) }

// 2. flat-foldable <=> some-layers foldable <=> one-layer foldable (Cor 3.6), random spacing
{ let yes = 0, no = 0, bad = 0
  for (let t = 0; t < 1500; t++) { const n = 2 + Math.floor(rnd() * 6)
    const p = pats(n)[Math.floor(rnd() * (1 << n))], L = [...Array(n + 1)].map(() => 1 + Math.floor(rnd() * 3))
    const s = makeStrip(p, L); const ff = flatFoldable(s)
    const a = minFolds(s).min, o = minFolds(s, { model: 'one' }).min
    if (ff !== (a < Infinity) || ff !== (o < Infinity) || (ff && o !== n)) { bad++; console.log('  mismatch', p, L, ff, a, o) }
    ff ? yes++ : no++ }
  check(bad === 0, 'Cor 3.6'); console.log(`2. Corollary 3.6 on 1500 random spaced patterns (n<=7, lengths 1..3): foldable ${yes}, not ${no}, mismatches ${bad}`) }

// 3. the crimp / end-fold algorithm (Thm 3.5) replayed as one-layer simple folds
function crimpAlgo(p, L) {
  const s = makeStrip(p, L); let st = initialState(s)
  let cr = [...Array(p.length)].map((_, i) => i + 1), len = L.slice()   // remaining creases, reduced lengths
  const fold1 = c => { for (const sense of [1, -1]) { const nx = apply(s, st, [c], sense, { model: 'one' }); if (nx) { st = nx; return true } } return false }
  while (cr.length) {
    const m = cr.length
    let done = false
    if (len[0] <= len[1]) { if (!fold1(cr[0])) return 'invalid'; cr.shift(); len.shift(); done = true }
    else if (len[m - 1] >= len[m]) { if (!fold1(cr[m - 1])) return 'invalid'; cr.pop(); len.pop(); done = true }
    else for (let i = 0; i + 1 < m; i++) if (p[cr[i] - 1] !== p[cr[i + 1] - 1] && len[i] >= len[i + 1] && len[i + 1] <= len[i + 2]) {
      if (!fold1(cr[i]) || !fold1(cr[i + 1])) return 'invalid'
      len.splice(i, 3, len[i] - len[i + 1] + len[i + 2]); cr.splice(i, 2); done = true; break }
    if (!done) return 'stuck'
  }
  return 'ok'
}
{ let ok = 0, stuck = 0, bad = 0
  for (let t = 0; t < 3000; t++) { const n = 2 + Math.floor(rnd() * 6)
    const p = pats(n)[Math.floor(rnd() * (1 << n))], L = [...Array(n + 1)].map(() => 1 + Math.floor(rnd() * 3))
    const r = crimpAlgo(p, L), ff = flatFoldable(makeStrip(p, L))
    if (r === 'invalid' || (r === 'ok') !== ff) { bad++; console.log('  mismatch', p, L, r, ff) }
    r === 'ok' ? ok++ : stuck++ }
  check(bad === 0, 'Thm 3.5'); console.log(`3. Theorem 3.5: crimps and end folds replayed as l=1 folds on 3000 random patterns: completed ${ok}, stuck (and not flat-foldable) ${stuck}, mismatches ${bad}`) }

// 4. all-layers restriction of the simulator == independent oracle (unit spacing)
{ let bad = 0, cnt = 0
  for (let n = 1; n <= 9; n++) for (const p of pats(n)) { cnt++; if (minFolds(makeStrip(p), { model: 'all' }).min !== minimum(p)) bad++ }
  check(bad === 0, 'all-layers oracle'); console.log(`4. simulator restricted to all-layers folds vs crease/oracle.mjs minimum(), all ${cnt} unit patterns n<=9: mismatches ${bad}`) }

// 5. strict hook rule vs lenient rule
{ let diff = 0, cnt = 0, ex = ''
  for (let n = 1; n <= 9; n++) for (const p of pats(n)) { cnt++; const a = minFolds(makeStrip(p)).min, b = minFolds(makeStrip(p), { strict: true }).min; if (a !== b) { diff++; if (!ex) ex = `${p}: lenient ${a}, strict ${b}` } }
  console.log(`5. lenient vs strict treatment of old folds lying exactly on the fold point, unit n<=9: ${diff} of ${cnt} patterns differ ${ex && '(first: ' + ex + ')'}`) }
console.log(fail ? `FAILURES: ${fail}` : 'validate: all checks passed')
