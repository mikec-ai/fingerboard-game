// A sufficient test for exposed, one-sided rigid motions on the infinite
// strip. Panels i join material i to i+1. Columns z span world (z,z+1).
// Stacks are top first. Tokens -1 and n+1 denote the entire exterior rays.
// Their colors equal the adjacent core panels, since they may never bend.

function flat(n) {
  const x = Array.from({ length: n + 2 }, (_, i) => i)
  const cols = Array.from({ length: n + 3 }, (_, i) => [i - 1])
  return { x, lo: 0, hi: n + 1, cols }
}

// Beyond the core's span every column carries the same ordered ray tokens.
// Straight, uninterrupted rays cannot exchange order on a shared interval.
// Store one representative column on each unbounded side, including empties.
function stack({ lo, hi, cols }, z) {
  return cols[Math.min(hi, Math.max(lo - 1, z)) - lo + 1]
}

function reject(code, detail) {
  throw Object.assign(new RangeError(detail), { code })
}

// Read the material joint incident to each panel at h. Keep old bends as
// blockers when checking a selective packet. A ray reaching the hinge can
// also meet a core panel at its endpoint, which is a forbidden joint.
function incident(state, h, left) {
  const { x } = state
  const end = x.length - 1
  return stack(state, left ? h - 1 : h).map(i => {
    if (i === -1) return -Math.abs(h - x[0])
    if (i === end) return end + Math.abs(h - x[end])
    const j = x[i] === h ? i : i + 1
    return j > 0 && j < end && x[j - 1] === x[j + 1] ? null : j
  })
}

function select(state, { h, sense, layers }) {
  if (h < state.lo || h > state.hi) reject('OUTSIDE', 'no interior joint at hinge')
  function fromFace(left) {
    const row = incident(state, h, left)
    if (layers === undefined) {
      if (row.includes(null)) reject('BLOCKED', 'old bend coincides with whole-side hinge')
      return row
    }
    if (layers > row.length) reject('DEPTH', 'too few layers at hinge')
    if (sense === 'M') row.reverse()
    const selected = row.slice(0, layers)
    if (selected.includes(null)) reject('BLOCKED', 'old bend blocks the selected face')
    return selected
  }
  const a = fromFace(true)
  const b = fromFace(false)
  if (a.length !== b.length || a.some((i, j) => i !== b[j])) {
    reject('BLOCKED', 'packet is not exposed on both sides')
  }
  if (!a.length) reject('IDLE', 'no fresh crossing')
  const sites = new Set()
  for (const i of a) {
    if (i < 1 || i >= state.x.length - 1) reject('EXTERIOR', 'exterior material ' + i)
    sites.add(i)
  }
  return sites
}

// Both panels at each new crease have fixed, opposite motion colors.
// Between creases propagate the same color along material, including
// around earlier bends. A contradiction forbids a rigid rotation.
function colors(x, { h, left }, sites) {
  const n = x.length - 2
  const moving = new Uint8Array(n + 1)
  let first = 1
  while (!sites.has(first)) first++
  moving[0] = Number((x[first - 1] < h) === left)
  for (let i = 1; i <= n; i++) {
    const selected = sites.has(i)
    if (selected && Boolean(moving[i - 1]) !== ((x[i - 1] < h) === left)) {
      reject('COLOR', 'contradictory motion between selected joints')
    }
    moving[i] = moving[i - 1] ^ Number(selected)
  }
  return panel => moving[panel < 0 ? 0 : panel > n ? n : panel]
}

function rotate(state, { h, left, sense }, moving) {
  const above = sense === 'V'
  // Require the moving color to lie entirely on the designated world
  // side and to be outermost at every column. At intermediate angles
  // it then occupies the open half-plane, clear of stationary paper.
  for (let z = state.lo - 1; z <= state.hi; z++) {
    const row = stack(state, z)
    let stationary = false
    for (let j = 0; j < row.length; j++) {
      const i = row[above ? j : row.length - 1 - j]
      if (!moving(i)) stationary = true
      else if ((z < h) !== left) reject('SIDE', 'moving packet straddles hinge')
      else if (stationary) reject('TRAPPED', 'moving panel hidden by stationary paper')
    }
  }
  // At a joint where colors differ both maps fix h.
  let lo = h, hi = h
  const x = state.x.map((v, i) => {
    const w = moving(i) ? h + (h - v) : v
    if (!Number.isSafeInteger(w)) throw new RangeError('unsafe world coordinate')
    lo = Math.min(lo, w)
    hi = Math.max(hi, w)
    return w
  })
  const cols = []
  for (let z = lo - 1; z <= hi; z++) {
    const stay = stack(state, z).filter(i => !moving(i))
    const arrive = stack(state, h + (h - z) - 1).filter(moving).reverse()
    cols.push(above ? arrive.concat(stay) : stay.concat(arrive))
  }
  return { x, lo, hi, cols }
}

/**
 * Strict infinite strip, effective turns only. A turn moves the side
 * named by left (true for x<h), above for V and below for M. Optional
 * layers selects that many outermost through layers on the given face.
 * A whole-side hinge must be clear of all previous fold tips.
 * Resets restore all positions and stacks but keep last-write signs.
 * This conservative checker need not recognize arbitrary legal folds.
 */
export function replaySelective(n, phases, { trace = false, finite = false } = {}) {
  if (finite !== false) throw new TypeError('selective replay requires infinite ends')
  if (!Number.isSafeInteger(n) || n < 0 || n + 3 > 0xffffffff) throw new RangeError('invalid mark count')
  if (!Array.isArray(phases) || typeof trace !== 'boolean') throw new TypeError('invalid program')
  const ink = Array(n).fill('?')
  const frames = []
  let cost = 0
  for (const [p, phase] of phases.entries()) {
    if (!Array.isArray(phase)) throw new TypeError('invalid phase')
    if (!phase.length) continue
    let state = flat(n)
    for (const [j, turn] of phase.entries()) {
      const { h, left, sense, layers } = turn ?? {}
      if (!Number.isSafeInteger(h) || typeof left !== 'boolean' || !['M', 'V'].includes(sense)
          || ('layers' in turn && (!Number.isSafeInteger(layers) || layers < 1))) {
        throw new TypeError('invalid turn')
      }
      const { x } = state
      const phaseNo = p + 1, turnNo = j + 1
      let sites
      try {
        sites = select(state, turn)
        state = rotate(state, turn, colors(x, turn, sites))
      } catch (e) {
        e.message = 'phase ' + phaseNo + ', turn ' + turnNo + ' at ' + h + ': ' + e.message
        throw Object.assign(e, { phase: phaseNo, turn: turnNo, h })
      }
      for (const i of sites) ink[i - 1] = x[i - 1] < h ? sense : sense === 'M' ? 'V' : 'M'
      cost++
      if (trace) frames.push({
        phase: phaseNo, turn: turnNo, h, left, sense, before: x,
        sites: [...sites].sort((a, b) => a - b), word: ink.join(''),
      })
    }
  }
  const result = { word: ink.join(''), cost }
  if (trace) result.trace = frames
  return result
}
