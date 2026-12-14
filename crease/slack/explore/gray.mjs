// Unit-panel Gray-code experiment. For x in [0, 2^k), G(x) is its
// binary reflected Gray label. Every walk edge changes one coordinate.
const gray = x => x ^ (x >>> 1)
const top = x => 31 - Math.clz32(x)

// Ignore the top bits of G(x), then invert the remaining q-bit Gray code.
// The inverse rank rises across the first half and falls across the second.
function rank(x, q) {
  const period = 2 ** (q + 1), j = x % period
  return Math.min(j, period - 1 - j)
}

// An edge on coordinate q crosses the middle of the (q+1)-bit order.
// Its lower rank must be maximal among occupied positions. Disabling this
// check gives the deliberately weaker parity-only test used in check.mjs.
export function inspect(positions, strict = true) {
  const parity = [], edges = []
  for (let j = 1; j < positions.length; j++) {
    const a = positions[j-1], b = positions[j]
    const mask = gray(a) ^ gray(b)
    if (a >= b || (mask & (mask-1))) return null
    const q = top(mask)
    if (parity[q] !== undefined && parity[q] !== (j & 1)) return null
    parity[q] = j & 1
    if (strict && positions.some(x => rank(x,q) > rank(a,q))) return null
    edges.push({q, bit:Number(!!(gray(b) & mask))})
  }
  return edges
}

// Decide whether the width bound is achievable. Pins are pairs
// [1-based mark, 'M' or 'V']. All other marks are mandatory but free.
// Only N in [1,2^30] and slack D=2^ceil(log2 N)-N <= 3 are supported.
// A null answer certifies that the width bound fails. It does not give
// the optimum at a larger turn count.
export function atWidth(n, pins = []) {
  if (!Number.isSafeInteger(n) || n < 1 || n > 2**30)
    throw new RangeError('Expected 1 through 2^30 unit panels')
  const k = Math.ceil(Math.log2(n)), d = 2**k - n
  if (d > 3) throw new RangeError('Expected at most three missing panels')
  if (!Array.isArray(pins) || pins.some(p =>
    !Array.isArray(p) || p.length !== 2 || !Number.isInteger(p[0]) ||
    p[0] < 1 || p[0] >= n || (p[1] !== 'M' && p[1] !== 'V')))
    throw new TypeError('Expected an array of [mark, M/V] pairs')

  // The only possible interior deletion is a pair straddling the middle.
  // All other missing labels are outside the selected path.
  for (let gap = 0; gap <= Math.min(2,d); gap += 2) {
    const half = 2**(k-1)
    offset: for (let start = 0; start <= d-gap; start++) {
      function position(i) {
        const x = start + i
        return x + (x >= half-1 ? gap : 0)
      }
      // Phase q determines which direction of bit q is a valley.
      const phase = []
      for (const [j, sense] of pins) {
        const a = gray(position(j-1)), b = gray(position(j))
        const q = top(a ^ b), want = ((b >>> q) & 1) ^ Number(sense === 'V')
        if (phase[q] !== undefined && phase[q] !== want) continue offset
        phase[q] = want
      }

      // Highest differing rank bit gives the current split. Translate
      // the split back to an original hinge, accounting for any gap.
      let l = 0, r = n
      const moves = []
      while (r-l > 1) {
        const u = position(l), v = position(r-1), q = top(u ^ v)
        const size = 2**q, split = (Math.floor(u / size)+1) * size
        const missing = split < half ? 0 : split === half ? gap/2 : gap
        const at = split - start - missing
        if (at <= l || at >= r) throw Error('Invalid Gray split')
        const left = at-l <= r-at
        const valley = ((gray(position(at)) >>> q) & 1) ^ (phase[q] ?? 0)
        moves.push({at, left, sense:valley ? 'V' : 'M'})
        if (left) l = at
        else r = at
      }
      if (moves.length !== k) throw Error('Unexpected route length')
      return {start, gap, moves}
    }
  }
  return null
}
