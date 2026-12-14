// Strict infinite strip, all layers, complete resets. Construct uniform
// mountains. Every entry is a fixed world coordinate. Because we always
// move the left side, a subsequent local hinge offset h is added to the
// preceding world hinge. The new local map is y -> |y-h|.

const mountain = h => ({h, left: true, sense: 'M'})

// Starting flat at c, produce the distance to the q points
// c-(q-1)P, c-(q-3)P, ..., c+(q-1)P, including on the infinite tails.
// For q>1 take the largest power r<q. On the right half of the line
// the remaining map is a perfect r-point construction at c+(q-r)P.
// Its rightmost point agrees with our rightmost point and the grid
// starts at or before c+P. It contains every grid point needed on the
// right half. Reflect to obtain the left half.
export function centers(c, q, P) {
  const turns = [mountain(c)]
  let r = 1
  while (2*r < q) r *= 2
  while (q > 1) {
    c += (q-r)*P
    turns.push(mountain(c))
    q = r
    r /= 2
  }
  return turns
}

/**
 * n interior marks, 1..n. Costs O(log^3 n) paid turns.
 * No optimality claim. The generator never allocates the strip.
 */
export function rays(n) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 2**50) throw new RangeError('invalid mark count')
  const phases = []
  const saved = new Set()
  const offsets = [0]
  const defer = x => { if (x >= 1 && x <= n) saved.add(x) }

  // At the start of the first round the even sites are live, as are
  // the untouched odd sites, which will enter the next stencil. After
  // that all possible errors lie in offsets around multiples of P, or
  // have already been saved for individual repair after every round.
  let P = 2
  for (; 4*P <= n; P *= 2) {
    const q = Math.floor(n/(2*P))-1
    const b = P/2
    const prep = centers(b+(q+1)*P, q, P)
    for (const a of offsets) {
      // At distance d from b+2iP, i=1..q, the right arm receives
      // M at (2i+1)P+a, and the left arm V at 2iP-a.
      // 0<d<P keeps both crossings inside their own cells.
      const d = b+a
      phases.push([...prep, mountain(prep.at(-1).h+d)])
      defer(P+a)
      defer((2*q+3)*P+a)
    }
    // Every prefix hinge is b mod P and every multiple of 2P
    // keeps its offsets. Nothing else can still need repair.
    offsets.push(-b,b)
  }

  // At most four remaining periods. For n<8 the odd stencil may
  // never have been introduced, so mark all sites directly.
  if (P === 2) {
    for (let i = 1; i <= n; i++) defer(i)
  } else {
    for (let c = 0; c <= n+P; c += P) for (const a of offsets) defer(c+a)
  }
  for (const h of saved) phases.push([mountain(h)])
  return phases
}
