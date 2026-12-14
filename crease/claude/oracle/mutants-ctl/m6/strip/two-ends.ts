import { MODEL, assertPattern, type Move, type Program } from './program.ts'
import { mirrorLimits, turn } from './interval.ts'

// Unrestricted A1 only. For each end the deepest legal turn leaves a
// substrip of every shallower alternative's child. See research/related-work.md.
export function twoEnds(pattern: string): Program {
  assertPattern(pattern)
  const end = pattern.length + 1
  const limit = mirrorLimits(pattern)
  const left = new Uint16Array(end + 1)
  const right = new Uint16Array(end + 1)
  const cost = Array.from(left, () => new Uint16Array(end + 1))
  const hinge = Array.from(left, () => new Uint16Array(end + 1))

  for (let width = 2; width <= end; width++) {
    for (let lo = 0, hi = width; hi <= end; lo++, hi++) {
      // Previous winners for [lo,hi-1] and [lo+1,hi] remain viable.
      // A new candidate appears only at an even width's midpoint.
      const mid = lo + width / 2
      if (width % 2 === 0 && limit[mid] >= width / 2) {
        left[lo] = right[hi] = mid
      }
      const a = left[lo], b = right[hi]
      const takeLeft = cost[a][hi] <= cost[lo][b] + 1
      cost[lo][hi] = 1 + (takeLeft ? cost[a][hi] : cost[lo][b])
      hinge[lo][hi] = takeLeft ? a : b
    }
  }

  const moves: Move[] = []
  for (let lo = 0, hi = end; hi - lo > 1;) {
    const move = turn(pattern, lo, hi, hinge[lo][hi])
    moves.push(move)
    if (move.left) lo = move.at
    else hi = move.at
  }
  return { model: MODEL, pattern, moves }
}
