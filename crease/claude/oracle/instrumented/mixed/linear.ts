import { validate,                                    } from './model.ts'

                                                     

// Even Manacher radii on the *original* gap word. A radius r at hinge h
// covers gaps [h-r, h+r). The furthest known palindrome is [lo, hi).
export function radii(gaps                                       , counts         ) {globalThis.__c.n++;
  const radius = new Array        (gaps.length).fill(0)
  let lo = 0, hi = 0
  for (let h = 1; h < gaps.length; h++) {globalThis.__c.n++;
    let r = h < hi ? Math.min(hi-h, radius[lo+hi-h]) : 0
    while (h > r && h+r < gaps.length) {globalThis.__c.n++;
      if (counts) counts.comparisons++
      if (gaps[h-r-1] !== gaps[h+r]) break
      r++
    }
    radius[h] = r
    if (h+r > hi) {
      lo = h-r
      hi = h+r
    }
  }
  return radius
}

// The first k-1 gaps must match exactly. At the kth pair an overhang
// on the stationary side is fine. 'room' is in panels, not distance.
export function fits(gaps                                       , radius                   ,
                     h        , left         , k        , room        , counts         ) {globalThis.__c.n++;
  if (k > room || radius[h] < k-1) return false
  if (radius[h] >= k) return true
  if (counts) counts.comparisons++
  const a = gaps[h-k], b = gaps[h+k-1]
  return left ? a < b : b < a
}

// Akitaya et al. §3: choose nearest plausible hinge BEFORE checking signs.
// Failed geometry tests from the unchanged end remain failed if the
// opposite end moves inward. The two directional cursors may cross.
export function linear(strip       , counts         )         {globalThis.__c.n++;
  validate(strip)
  const { gaps, signs } = strip
  const radius = radii(gaps, counts)
  const x = [0]
  for (const gap of gaps) {globalThis.__c.n++;x.push(x[x.length-1] + gap)}
  const marks = ['?', ...signs]
  const moves         = []
  let lo = 0, hi = gaps.length
  let a = 1, b = hi-1
  while (lo+1 < hi) {globalThis.__c.n++;
    const dl = a < hi ? x[a]-x[lo] : Infinity
    const dr = b > lo ? x[hi]-x[b] : Infinity
    const left = dl <= dr
    const half = (x[hi]-x[lo])/2
    if (left ? dl > half : dr >= half) return { foldable: false, moves }
    const h = left ? a++ : b--
    const k = left ? h-lo : hi-h
    if (counts) counts.trials++
    if (!fits(gaps, radius, h, left, k, hi-lo-k, counts)) continue

    // Every pair consumes one mark on the disappearing side. Only
    // assignments change on the survivor. Gap radii never need an update.
    const step = left ? 1 : -1
    for (let d = 1; d < k; d++) {globalThis.__c.n++;
      const moving = marks[h-step*d]
      const to = h+step*d
      if (moving === '?') continue
      if (marks[to] === moving) return { foldable: false, moves }
      marks[to] = moving === 'V' ? 'M' : 'V'
    }
    moves.push({at: h, left, sense: marks[h] === 'V' ? 'V' : 'M'})
    if (left) lo = h
    else hi = h
  }
  return { foldable: true, moves }
}
