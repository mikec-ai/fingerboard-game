// Deterministic word families over {M,V}. n = number of marks.
import { rng } from './ref.mjs'
const comp = c => c === 'M' ? 'V' : 'M'
const theta = u => [...u].reverse().map(comp).join('')
const bits = (n, f) => { let s = ''; for (let i = 1; i <= n; i++) s += f(i) ? 'V' : 'M'; return s }
const flip = (s, i) => s.slice(0, i) + comp(s[i]) + s.slice(i + 1)
export const families = {
  random: (n, seed = 1) => { const r = rng(seed); return bits(n, () => r() < .5) },
  equal: n => 'M'.repeat(n),
  alternating: n => bits(n, i => i & 1),
  period4: n => bits(n, i => (i >> 1) & 1),                      // MMVV..: every radius is 2
  paperfold: n => bits(n, i => ((i / (i & -i)) & 3) === 3),      // regular paperfolding
  paperflipMid: n => flip(families.paperfold(n), n >> 1),         // one flipped sign in the middle
  paperflipThird: n => flip(families.paperfold(n), Math.floor(n / 3)),
  paperNoise: (n, seed = 7) => { let s = families.paperfold(n); const r = rng(seed); for (let k = 0; k < Math.log2(n); k++) s = flip(s, Math.floor(r() * n)); return s },
  genfold: (n, seed = 3) => { // general paperfolding: u -> u c theta(u), random centres c
    const r = rng(seed); let u = ''
    while (u.length < n) u = u + (r() < .5 ? 'M' : 'V') + theta(u)
    return u.slice(0, n) },
  toeplitzShift: n => families.paperfold(n + 5).slice(5),          // paperfolding off-centre
  fibword: n => { let a = 'M', b = 'MV'; while (b.length < n) [a, b] = [b, b + a]; return b.slice(0, n) },
  thuemorse: n => bits(n, i => { let x = i, c = 0; while (x) { c ^= x & 1; x >>= 1 } return c }),
  fibhinge: n => { // lab's "fibonacci" family re-derived: anti-palindromic closure at Fibonacci hinges
    const s = [...'MMVVV']; let a = 2, b = 3
    while (s.length < n) { const h = a + b; for (let j = s.length + 1; j < 2 * h && j <= n; j++) s.push(comp(s[2 * h - j - 1])); a = b; b = h }
    return s.join('').slice(0, n) },
  // period 2q word  c0 x c1 theta(x) ...: a centre of radius exactly q every q marks.
  blockSqrt: (n, seed = 5) => block(n, Math.ceil(Math.sqrt(n + 1)) + 1, seed),
  blockQuart: (n, seed = 5) => block(n, Math.ceil((n + 1) ** .25) + 1, seed),
  // every dyadic scale at once: concatenate blocks(q) for q = 2,4,8,.. each of length ~ n/log n
  multiBlock: (n, seed = 5) => { const L = Math.ceil(Math.log2(n)); let s = ''; for (let q = 2, k = 0; s.length < n; q = q * 2 > n / L ? 2 : q * 2, k++) s += block(Math.ceil(n / L), q + 1, seed + k); return s.slice(0, n) },
  // nested: paperfolding-like closure but with period doubling perturbation at each scale
  nestedBlocks: (n, seed = 9) => { const r = rng(seed); let u = 'M'; while (u.length < n) { const c = r() < .5 ? 'M' : 'V', v = u + c + theta(u); u = v + (r() < .5 ? 'M' : 'V') + v } return u.slice(0, n) },
}
function block(n, q, seed) {
  const r = rng(seed); let x = ''
  for (let i = 0; i < q - 1; i++) x += r() < .5 ? 'M' : 'V'
  const unit = 'M' + x + 'V' + theta(x); let s = ''
  while (s.length < n) s += unit
  return s.slice(0, n)
}
export { block, theta, flip }
