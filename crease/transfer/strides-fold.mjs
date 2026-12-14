// Translate fixed-world, left-moving all-layer phases to signed writes.
// This adapter checks transcript shape. auditWrites checks both infinite
// ends (stray sites) and the ordered final signs. No planner state enters.
function hinges(phase, strict) {
  const h = [], gaps = []
  let pivot = 0
  for (const turn of phase) {
    if (turn.left !== true || !['M', 'V'].includes(turn.sense) || 'layers' in turn ||
        !(typeof turn.h === 'bigint' || Number.isSafeInteger(turn.h))) {
      throw new TypeError('expected an integer all-layer left hinge')
    }
    const i = h.length
    h.push(BigInt(turn.h))
    if (!i) continue
    gaps[i] = h[i] - h[i - 1]
    if (gaps[i] <= 0n) throw new RangeError('hinges must increase')
    if (i > 1 && gaps[i] < gaps[i - 1]) pivot = i - 1
    if (strict && gaps[i] === gaps[i - 1]) throw new RangeError('old tip contact')
  }
  for (let i = 2; i <= pivot; i++) {
    if (gaps[i - 1] !== 2n * gaps[i]) throw new RangeError('setup gaps must halve')
  }
  if (pivot && h.at(-1) - h[pivot] >= gaps[pivot]) throw new RangeError('address outside cell')
  return { h, pivot }
}

/**
 * Each phase restores the flat strip without erasing previous signs.
 * Material i gets zero-based index i-1. M maps to +1 and V to -1.
 * strict rejects a convex address path with equal successive gaps.
 */
export function foldWrites(phases, { strict = false } = {}) {
  if (!Array.isArray(phases) || typeof strict !== 'boolean') throw new TypeError('invalid program')
  const writes = []
  for (const phase of phases) {
    if (!Array.isArray(phase)) throw new TypeError('invalid phase')
    const { h, pivot } = hinges(phase, strict)
    if (!h.length) continue
    const sign = i => phase[i].sense === 'M' ? 1 : -1
    let first = h[0] - 1n, count = 1n, step = 1n
    writes.push({ start: first, count, step, value: sign(0) })
    for (let i = 1; i < h.length; i++) {
      // A setup turn splits every center in two. The first address
      // beyond setup and the rest of the convex path each hit just
      // the two arms of every center. A reflected predecessor of any
      // earlier address is below the preceding hinge or tangent there.
      const d = h[i] - h[Math.min(i - 1, pivot)]
      writes.push({ start: first - d, count, step, value: -sign(i) })
      writes.push({ start: first + d, count, step, value: sign(i) })
      if (i <= pivot) {
        first -= d
        count *= 2n
        step = 2n * d
      }
    }
  }
  return writes
}
