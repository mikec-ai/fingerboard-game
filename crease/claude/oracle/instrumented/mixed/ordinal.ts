import { fits, radii } from './linear.ts'
import { validateOrdered,                                           } from './model.ts'

// Widths are used only for equality and order, never summed. Positive
// ranks preserving all ties work too. Computing ranks is the caller's cost.
// The bound counts comparisons, not the bit cost of comparing big integers.
export function ordinal(strip              )         {globalThis.__c.n++;
  validateOrdered(strip)
  const { gaps, signs } = strip
  const radius = radii(gaps)
  const marks = ['?', ...signs]
  const moves         = []
  let lo = 0, hi = gaps.length

  // Either end's first plausible hinge preserves every feasible full
  // labeling. After the left sweep, shortening the right end cannot
  // repair a failed left test. See the Study 008 restriction argument.
  for (const step of [1, -1]) {globalThis.__c.n++;
    const left = step === 1
    for (let h = left ? lo+1 : hi-1; lo < h && h < hi; h += step) {globalThis.__c.n++;
      const k = left ? h-lo : hi-h
      if (!fits(gaps, radius, h, left, k, hi-lo-k)) continue
      for (let d = 1; d < k; d++) {globalThis.__c.n++;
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
