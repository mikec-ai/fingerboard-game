// Inverse column simulation of whole-side motions with carried tips.
// Each panel goes from material i to i+1. At the queried world hinge an
// incidence tag 2j means the panel ends at material j, and 2j+1 means
// it begins there. Two tags pair iff they identify opposite panels at j.
// These integer tags have no packing limit of 32 or 64 material cells.
function mate(a, b) {
  return b === (a % 2 === 0 ? a + 1 : a - 1)
}

// Reconstruct the entire stack on one open unit interval, top first.
// An infinite flat strip has one panel at ANY integer column. Inverting
// the stationary part preserves order, while inverting the moving part
// reverses both layer order and material orientation.
function column(phase, depth, at, onLeft, out, work) {
  work.push(depth, at, false)
  while (work.length) {
    const flipped = work.pop(), z = work.pop(), j = work.pop()
    if (j === 0) {
      const tag = 2 * z + (onLeft !== flipped ? 2 : 1)
      if (!Number.isSafeInteger(tag)) throw new RangeError('unsafe panel address')
      out.push(tag)
      continue
    }
    const { h, left, sense } = phase[j - 1]
    if (left === (z < h)) continue
    const mirror = h + (h - z - 1)
    if (!Number.isSafeInteger(mirror)) throw new RangeError('unsafe reflected column')
    // LIFO. A later reflection reverses the order of the two blocks.
    if ((sense === 'V') !== flipped) work.push(j - 1, z, flipped, j - 1, mirror, !flipped)
    else work.push(j - 1, mirror, !flipped, j - 1, z, flipped)
  }
}

function exposed(a, b, above) {
  let k = 0
  while (k < a.length && k < b.length &&
         mate(a[above ? k : a.length - 1 - k], b[above ? k : b.length - 1 - k])) k++
  return k
}

// Cancel complementary neighbors. A closed sequence reduces to empty
// exactly when its material joints are paired without interleaving.
function append(stack, row, from, to, increment) {
  for (let j = from; j !== to; j += increment) {
    if (stack.length && mate(stack[stack.length - 1], row[j])) stack.pop()
    else stack.push(row[j])
  }
}

/**
 * All-layer, strict exterior, full resets. The whole moving side swings
 * above (V) or below (M). visibility='either' requires one common face
 * exposing all fresh joints, 'swing' requires that particular face, and
 * 'whole' requires only a complete, noninterleaving whole-side motion.
 * strict rejects every coincident tip. Turn and phase are one-based.
 */
export function auditTips(n, phases, { strict = false, visibility = 'either' } = {}) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 0xffffffff) throw new RangeError('invalid mark count')
  if (!Array.isArray(phases) || typeof strict !== 'boolean' || !['either', 'swing', 'whole'].includes(visibility)) {
    throw new TypeError('invalid program')
  }
  const ink = new Uint8Array(n).fill(63)
  const L = [], R = [], stack = [], work = []
  let contacts = 0, contactTurns = 0, oppositeTurns = 0, buriedTurns = 0, cost = 0, crossings = 0
  let firstContact = null
  for (const [p, phase] of phases.entries()) {
    if (!Array.isArray(phase)) throw new TypeError('invalid phase')
    for (const [j, turn] of phase.entries()) {
      const { h, left, sense } = turn
      if (!Number.isSafeInteger(h) || typeof left !== 'boolean' ||
          !['M', 'V'].includes(sense) || 'layers' in turn) throw new TypeError('invalid whole-side turn')
      try {
        L.length = R.length = 0
        column(phase, j, h - 1, true, L, work)
        column(phase, j, h, false, R, work)
        // Walk the perimeter of a tiny disk around the hinge, L down
        // and R up. Reducing L alone leaves precisely the fresh joints:
        // an old pair enclosing a through strand would interleave it.
        append(stack, L, 0, L.length, 1)
        const k = stack.length, above = sense === 'V'
        if (!k) throw new RangeError('no fresh crossing')
        for (const tag of stack) {
          const site = Math.floor(tag / 2)
          if (site < 1 || site > n) throw new RangeError('exterior material ' + site)
          ink[site - 1] = (tag % 2 === 0) === above ? 86 : 77
        }
        append(stack, R, R.length - 1, -1, -1)
        if (stack.length) throw new RangeError('interleaved before turn')
        const tips = (L.length + R.length) / 2 - k
        if (tips) {
          if (strict) throw new RangeError('old tip contact')
          contacts += tips
          contactTurns++
          const top = exposed(L, R, true) === k, bottom = exposed(L, R, false) === k
          if (!top && !bottom) {
            buriedTurns++
            if (visibility !== 'whole') throw new RangeError('buried crossing')
          } else if (!(above ? top : bottom)) {
            oppositeTurns++
            if (visibility === 'swing') throw new RangeError('visible only opposite swing')
          }
          firstContact ??= { phase: p + 1, turn: j + 1, h, left, sense, tips, k, top, bottom }
        }
        // Check the actual landing order, including the two panels
        // of every old tip and both ends of each new bend.
        const move = left ? L : R, stay = left ? R : L
        if (above) append(stack, move, move.length - 1, -1, -1)
        append(stack, stay, 0, stay.length, 1)
        if (!above) append(stack, move, move.length - 1, -1, -1)
        if (stack.length) throw new RangeError('interleaved landing')
        crossings += k
        cost++
      } catch (e) {
        throw Object.assign(e, { phase: p + 1, turn: j + 1, h })
      }
    }
  }
  return { word: new TextDecoder().decode(ink), cost, crossings, contacts, contactTurns, oppositeTurns, buriedTurns, firstContact }
}
