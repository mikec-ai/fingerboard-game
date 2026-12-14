// Independent vertex-chain checker for mixed, uneven, all-layer strips.
// No reduced-strip representation, planner rules or future mirror test.
function coordinates({ gaps, signs }) {
  if (typeof signs !== 'string' || /[^MV?]/.test(signs) ||
      !Array.isArray(gaps) || gaps.length !== signs.length + 1) {
    throw new TypeError('Expected M/V/? signs and one more gap than signs')
  }
  const x = [0]
  for (const gap of gaps) {
    const next = x.at(-1) + gap
    if (!Number.isSafeInteger(gap) || gap <= 0 || !Number.isSafeInteger(next))
      throw new RangeError('Expected positive integer gaps with safe total length')
    x.push(next)
  }
  return x
}

// Neighbor distances can differ. A bent joint has both neighbors on
// the same side, and remains bent because panels may never split.
function straight(x, i) {
  return (x[i-1] < x[i]) !== (x[i+1] < x[i])
}

// Return the required world sense, '?' when either works, null for
// an unavailable hinge. Only check bends made on this particular move.
function required(x, signs, h) {
  let sense = null
  for (let i = 1; i < x.length; i++) {
    if ((x[i-1] < h && h < x[i]) || (x[i] < h && h < x[i-1])) return null
    if (i === x.length-1 || x[i] !== h || !straight(x, i)) continue
    sense ??= '?'
    const sign = signs[i-1]
    if (sign === '?') continue
    const world = x[i-1] < h ? sign : sign === 'V' ? 'M' : 'V'
    if (sense !== '?' && sense !== world) return null
    sense = world
  }
  return sense
}

// Exponential reference for small inputs. Every move leaves fewer straight
// joints. Reflecting the opposite side would mirror the whole resulting
// chain, with the same legal continuations after inverting world senses.
export function possible(strip) {
  const dead = new Set()
  function visit(x) {
    const key = x.join(',')
    if (dead.has(key)) return false
    const hinges = new Set()
    for (let i = 1; i < x.length-1; i++) {
      if (straight(x, i)) hinges.add(x[i])
    }
    if (!hinges.size) return true
    for (const h of hinges) {
      // After a turn, no assignment at a bent joint can matter again.
      // Translate the hinge to zero and reflect the left side.
      if (required(x, strip.signs, h) && visit(x.map(v => Math.abs(v - h)))) return true
    }
    dead.add(key)
    return false
  }
  return visit(coordinates(strip))
}

// True answers require a complete witness. For a negative answer this
// checks only its move prefix. Use possible(strip) to audit the decision.
export function replay(strip, answer) {
  const original = coordinates(strip)
  if (typeof answer?.foldable !== 'boolean' || !Array.isArray(answer.moves))
    throw new TypeError('Expected a foldability decision and moves')
  let x = original
  for (const move of answer.moves) {
    const {at, left, sense} = move ?? {}
    if (!Number.isInteger(at) || at < 1 || at > strip.signs.length ||
        typeof left !== 'boolean' || (sense !== 'M' && sense !== 'V'))
      throw new TypeError('Invalid hinge index, side or turn sense')

    const h = original[at]
    const need = required(x, strip.signs, h)
    if (!need) throw new Error('Hinge unavailable or conflicting bends')
    if (need !== '?' && need !== sense) throw new Error('Wrong bend sense')

    let lo = h, hi = h
    for (const v of x) {
      if (v < lo) lo = v
      if (v > hi) hi = v
    }
    if (left ? h-lo > hi-h : hi-h > h-lo)
      throw new Error('The longer side must stay fixed')
    x = x.map(v => (left ? v < h : v > h) ? h + (h - v) : v)
  }
  if (answer.foldable) {
    for (let i = 1; i < x.length-1; i++) {
      if (straight(x, i)) throw new Error('Unfinished strip')
    }
  }
  return true
}
