import { fits, radii } from './linear.ts'
import { validateShape, type Answer, type Move, type OrderedStrip } from './model.ts'

// Widths are used only for equality and order, never summed. Positive
// ranks preserving all ties work too. Computing ranks is the caller's cost.
// The bound counts comparisons, not the bit cost of comparing big integers.
export function ordinal(strip: OrderedStrip): Answer {
  validateShape(strip)
  const { gaps, signs } = strip
  // A mixed 1 and 1n would fail the strict equality test in radii().
  const kind = typeof gaps[0]
  for (const g of gaps) {
    if (typeof g !== kind || (typeof g !== 'bigint' && !Number.isSafeInteger(g)) || g <= 0)
      throw new RangeError('Expected positive widths, all safe integers or all bigints')
  }

  const radius = radii(gaps)
  const marks = ['?', ...signs]
  const moves: Move[] = []
  let lo = 0, hi = gaps.length

  // Either end's first plausible hinge preserves every feasible full
  // labeling. After the left sweep, shortening the right end cannot
  // repair a failed left test. See the Study 008 restriction argument.
  for (const step of [1, -1]) {
    const left = step === 1
    for (let h = left ? lo+1 : hi-1; lo < h && h < hi; h += step) {
      const k = left ? h-lo : hi-h
      if (!fits(gaps, radius, h, left, k, hi-lo-k)) continue
      for (let d = 1; d < k; d++) {
        const from = marks[h-step*d], to = h+step*d
        if (from === '?') continue
        if (marks[to] === from) return { foldable: false, moves }
        marks[to] = from === 'M' ? 'V' : 'M'
      }
      moves.push({ at: h, left, sense: marks[h] === 'V' ? 'V' : 'M' })
      if (left) lo = h
      else hi = h
    }
  }
  return { foldable: hi-lo === 1, moves }
}
