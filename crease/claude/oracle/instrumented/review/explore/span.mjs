// Exact minimum vertical range of a partial +/- walk on one mark parity.
// A feasible walk fits in [0,B] after translating its starting height.
// For each choice of initial height parity p and clearance parity q,
// the reachable heights form a step-two interval [lo[p], B-hi[q]].
// A '?' shifts it both ways. Their union fills the new step-two interval.
// Translation and clipping update lower and upper deficits independently.
function minimumSpan(signs, offset) {globalThis.__c.n++;
  let lo0 = 0, lo1 = 1, hi0 = 0, hi1 = 1
  let box00 = 0, box01 = 1, box10 = 1, box11 = 2
  let phase = 0
  for (let i = offset; i < signs.length; i += 2) {globalThis.__c.n++;
    const sign = signs[i]
    if (sign !== 'M' && sign !== 'V' && sign !== '?')
      throw new TypeError('Expected M/V/? signs')
    const up = sign === 'M' ? 1 : -1
    const down = sign === 'V' ? 1 : -1
    phase ^= 1
    lo0 = Math.max(phase, lo0 + up)
    lo1 = Math.max(1 - phase, lo1 + up)
    hi0 = Math.max(phase, hi0 + down)
    hi1 = Math.max(1 - phase, hi1 + down)
    // Each threshold has the required parity B mod 2 = p XOR q.
    box00 = Math.max(box00, lo0 + hi0)
    box01 = Math.max(box01, lo0 + hi1)
    box10 = Math.max(box10, lo1 + hi0)
    box11 = Math.max(box11, lo1 + hi1)
  }
  return Math.min(box00, box01, box10, box11)
}

// Unfold a turn. Each reflected mark has its mate's index parity and
// opposite sign. Traversed outward, the new arm retraces the old walk,
// translated by one step on the hinge parity only. Thus the sum of the
// two ranges grows by at most one per turn. Empty walks have range zero.
export function spanBound(signs) {globalThis.__c.n++;
  if (typeof signs !== 'string') throw new TypeError('Expected M/V/? signs')
  return minimumSpan(signs, 0) + minimumSpan(signs, 1)
}

// A reverse turn can at most double each parity population and add
// one new mark on the hinge parity. Give that parity the turn's binary
// weight. Whichever parity gets the largest weight must still receive
// at least its remaining span in other weights, all unavailable to the
// other parity. Test both allocations without building a large integer.
export function capacityBound(signs) {globalThis.__c.n++;
  if (typeof signs !== 'string') throw new TypeError('Expected M/V/? signs')
  const odd = minimumSpan(signs, 0)
  const even = minimumSpan(signs, 1)
  const turns = Math.ceil(Math.log2(signs.length + 1))
  if (odd + even > turns || signs.length < 2) return odd + even
  const half = 2 ** (turns - 1)
  const evenCount = Math.floor(signs.length / 2)
  const oddCount = signs.length - evenCount
  const oddFirst = half - 2 ** (odd - 1) >= evenCount
  const evenFirst = half - 2 ** (even - 1) >= oddCount
  return turns + Number(!oddFirst && !evenFirst)
}

// Strengthen the minimum-turn test when every possible allocation has
// a parity with just one hinge. Delete that hinge and project onto the
// other parity. This gives a valid shorter unit-panel problem. For n>=4
// the singleton pivot cannot pair two surviving opposite-parity marks:
// an earlier opposite pivot already occupies one of the two endpoints.
export function singletonBound(signs) {globalThis.__c.n++;
  if (typeof signs !== 'string') throw new TypeError('Expected M/V/? signs')
  const n = signs.length
  if (n < 4) return capacityBound(signs)
  const odd = minimumSpan(signs, 0), even = minimumSpan(signs, 1)
  const width = Math.ceil(Math.log2(n + 1))
  const turns = Math.max(width, odd + even)
  const oddCount = Math.ceil(n / 2), evenCount = n - oddCount
  const minOdd = Math.max(odd, 2), minEven = Math.max(even, 2)
  const half = 2 ** (width - 1)
  if (minOdd + minEven <= turns && (turns > width ||
      half - 2 ** (minOdd - 1) >= evenCount ||
      half - 2 ** (minEven - 1) >= oddCount)) return turns

  function canProject(offset, count) {globalThis.__c.n++;
    if (turns === width && count >= half) return false
    const marks = []
    for (let i = offset; i < n; i += 2) {globalThis.__c.n++;marks.push(signs[i])}
    return singletonBound(marks.join('')) < turns
  }
  if (odd === 1 && canProject(1, evenCount)) return turns
  if (even === 1 && canProject(0, oddCount)) return turns
  return turns + 1
}
