// Independent all-layer witness checker. No search, recurrence or stack
// selector. Reconstruct the position of each original material joint in
// fixed world coordinates. Paid turns do not undo earlier bends.
// Infinite ends are the default. Finite paper occupies [0,n+1] initially.

const integer = Number.isSafeInteger

function violation(code, phase, turn, h, sites) {
  const reason = code === 'EXTERIOR'
    ? 'exterior material ' + sites.join(', ')
    : 'no fresh crossing'
  throw Object.assign(new RangeError(`phase ${phase}, turn ${turn} at ${h}: ${reason}`),
    { code, phase, turn, h, sites })
}

// Before any exterior bend, each outward ray is affine with slope ±1.
// At x=0 the ray goes through f(0), away from f(1). The only possible
// outer vertex on that side is at distance |h-f(0)| from material 0.
// Equality includes the guard itself. The argument repeats at n+1.
// BigInt keeps error locations exact even for very distant hinges.
function guard(x, n, h, phase, turn) {
  const end = n + 1
  const left = x[0] < x[1] ? h <= x[0] : h >= x[0]
  const right = x[end] > x[n] ? h >= x[end] : h <= x[end]
  if (!left && !right) return
  const distance = y => h >= y ? BigInt(h) - BigInt(y) : BigInt(y) - BigInt(h)
  const label = i => integer(Number(i)) ? Number(i) : String(i)
  const sites = []
  if (left) sites.push(label(-distance(x[0])))
  if (right) sites.push(label(BigInt(end) + distance(x[end])))
  violation('EXTERIOR', phase, turn, h, sites)
}

/**
 * n counts interior marks. Each phase is a list of {h, left, sense}.
 * 'left' moves world x<h. An increasing crossing writes the given
 * sense ('M' or 'V'). A reset restores all positions but retains ink.
 * The output word uses '?' for unwritten sites. Callers must compare it
 * to the requested target. An idle turn costs one unless effective=true,
 * in which case it is rejected. Trace frames use one-based phase and turn
 * numbers and contain the geometry before and the signs after each turn.
 * Time O((n+1) (1+cost) + phases.length), space O(n+1) without trace.
 */
export function replay(n, phases, { finite = false, trace = false, effective = false } = {}) {
  if (!integer(n) || n < 0 || n + 2 > 0xffffffff) throw new RangeError('invalid mark count')
  if (!Array.isArray(phases)) throw new TypeError('expected a list of phases')
  if ([finite, trace, effective].some(v => typeof v !== 'boolean')) {
    throw new TypeError('finite, trace and effective must be booleans')
  }
  const ink = new Array(n).fill('?')
  const x = new Float64Array(n + 2)
  const frames = []
  let cost = 0
  for (let p = 0; p < phases.length; p++) {
    const phase = phases[p]
    if (!Array.isArray(phase)) throw new TypeError(`invalid phase ${p + 1}`)
    if (!phase.length) continue
    for (let i = 0; i <= n + 1; i++) x[i] = i
    for (let j = 0; j < phase.length; j++) {
      const { h, left, sense } = phase[j] ?? {}
      if (phase[j] && 'layers' in Object(phase[j])) {
        throw new TypeError('all-layer replay cannot accept a layer selector')
      }
      if (!integer(h) || typeof left !== 'boolean' || (sense !== 'M' && sense !== 'V')) {
        throw new TypeError(`invalid phase ${p + 1}, turn ${j + 1}`)
      }
      if (!finite) guard(x, n, h, p + 1, j + 1)
      const frame = trace
        ? { phase: p + 1, turn: j + 1, h, left, sense, before: Array.from(x), sites: [] }
        : null
      let fresh = false
      const reversed = sense === 'M' ? 'V' : 'M'
      // Unit steps imply the joint is straight iff its two neighbors
      // have different positions. A tangent remains tangent forever
      // within the phase because both neighbors receive the same map.
      for (let i = 1; i <= n; i++) {
        if (x[i] !== h || x[i - 1] === x[i + 1]) continue
        ink[i - 1] = x[i - 1] < h ? sense : reversed
        fresh = true
        if (frame) frame.sites.push(i)
      }
      if (!fresh && effective) violation('IDLE', p + 1, j + 1, h, [])
      for (let i = 0; i <= n + 1; i++) {
        if (left ? x[i] < h : x[i] > h) {
          const reflected = 2 * h - x[i]
          if (!integer(reflected)) throw new RangeError('world coordinate exceeds safe integer range')
          x[i] = reflected
        }
      }
      if (frame) frames.push({ ...frame, word: ink.join('') })
      cost++
    }
  }
  const result = { word: ink.join(''), cost }
  if (trace) result.trace = frames
  return result
}
