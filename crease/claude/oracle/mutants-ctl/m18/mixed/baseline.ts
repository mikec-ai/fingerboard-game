import { validate, type Answer, type Move, type Strip } from './model.ts'

// Optional, caller-owned counters. Comparisons count only comparisons of gap
// lengths, including the final inequality. Counters accumulate across calls.
export type Metrics = { trials: number, comparisons: number }

// Akitaya et al., Complexity of Simple Folding of Mixed Orthogonal Crease
// Patterns, §3, Theorem 3.2 and its quadratic-time footnote. Plausibility
// ignores signs. A conflict at the nearest plausible hinge proves failure.
export function baseline(strip: Strip, metrics?: Metrics): Answer {
  validate(strip)
  const { gaps } = strip
  const x = [0]
  for (const gap of gaps) x.push(x[x.length - 1] + gap)
  const signs = ['?', ...strip.signs] // indexed by original boundary
  const moves: Move[] = []
  let lo = 0, hi = gaps.length
  let l = 1, r = hi - 1

  // Each side tests each hinge at most once. A failed gap comparison stays
  // failed while that end is fixed and nearer. A turn at the opposite end
  // can change which end is nearer, so the two cursors may cross.
  candidate: while (hi - lo > 1) {
    const dl = l < hi ? x[l] - x[lo] : Infinity
    const dr = r > lo ? x[hi] - x[r] : Infinity
    const half = (x[hi] - x[lo]) / 2
    const left = dl <= dr
    if (left ? dl > half : dr >= half) return { foldable: false, moves }
    if (metrics) metrics.trials++
    const at = left ? l++ : r--
    const count = left ? at - lo : hi - at
    if (count > at - lo || count > hi - at) continue

    // Interior positions must pair exactly. The moving edge may fall
    // inside a gap, or coincide with a hinge or the other paper edge.
    for (let d = 1; d < count; d++) {
      if (metrics) metrics.comparisons++
      if (gaps[at-d] !== gaps[at+d-1]) continue candidate
    }
    if (metrics) metrics.comparisons++
    const a = gaps[at-count], b = gaps[at+count-1]
    if (left ? a > b : b > a) continue

    for (let d = 1; d < count; d++) {
      const offset = left ? d : -d
      const from = signs[at-offset]
      if (from === '?') continue
      if (from === signs[at+offset]) return { foldable: false, moves }
      signs[at+offset] = from === 'M' ? 'V' : 'M'
    }
    moves.push({ at, left, sense: signs[at] === 'V' ? 'V' : 'M' })
    if (left) lo = at
    else hi = at
  }
  return { foldable: true, moves }
}
