// Exact last-writer coverage for a chain of strides. No file, geometry,
// planner, platform or display dependencies. All addresses are BigInt.

function integer(x) {
  if (typeof x === 'bigint') return x
  if (!Number.isSafeInteger(x)) throw new TypeError('expected BigInt or safe integer')
  return BigInt(x)
}

function scalar(x) {
  if (typeof x !== 'string' && typeof x !== 'bigint' &&
      typeof x !== 'boolean' && !Number.isFinite(x)) throw new TypeError('invalid value')
  return x
}

function gcd(a, b) {
  while (b) [a, b] = [b, a % b]
  return a
}

// Each row holds disjoint closed intervals of one residue, ordered by
// address. Its step is implicit. Locate the first interval ending at x
// or later, both for insertion and for projecting onto a sparser query.
function locate(row, x) {
  let lo = 0, hi = row.length
  while (lo < hi) {
    const i = Math.floor((lo + hi) / 2)
    if (row[i].end < x) lo = i + 1
    else hi = i
  }
  return lo
}

function cover({ step, rows }, start, end) {
  const key = start % step
  const row = rows.get(key)
  if (!row) return rows.set(key, [{ start, end }])
  const i = locate(row, start - step)
  let j = i
  while (j < row.length && row[j].start <= end + step) {
    if (row[j].start < start) start = row[j].start
    if (row[j].end > end) end = row[j].end
    j++
  }
  row.splice(i, j - i, { start, end })
}

// Subtract a denser progression of the matching residue. Every queried
// point between its endpoints belongs to it, by divisibility of steps.
function subtract(gaps, row, step) {
  const next = []
  for (let [x, y] of gaps) {
    for (let i = locate(row, x); i < row.length && x <= y && row[i].start <= y; i++) {
      const { start, end } = row[i]
      if (end < x) continue
      if (x < start) next.push([x, x + (start - 1n - x) / step * step])
      x += ((end - x) / step + 1n) * step
    }
    if (x <= y) next.push([x, y])
  }
  return next
}

// Return the least uncovered address or the given bound, whichever is
// smaller. Subtract all coarser rows on entry, then split surviving gaps
// by the NEXT ACTUAL step. Skipped scales need no storage or recursion.
// Residue order is not address order, so compare all viable children.
function gap(levels, k, a, b, bound) {
  // Each suspended iterator holds only the next sibling to consider.
  // Steps can differ by huge ratios and there may be thousands of them.
  function* visit(j, x, y) {
    if (x >= bound) return
    const step = levels[j].step
    let gaps = [[x, y]]
    for (let i = j; i >= (j === k ? 0 : j); i--) {
      const { rows, step: d } = levels[i]
      const row = rows.get(x % d)
      if (row) gaps = subtract(gaps, row, step)
      if (!gaps.length) return
    }
    if (j + 1 === levels.length) {
      if (gaps[0][0] < bound) bound = gaps[0][0]
      return
    }
    const next = levels[j + 1].step
    for (const [lo, hi] of gaps) {
      for (let z = lo; z <= hi && z < lo + next && z < bound; z += step) {
        yield visit(j + 1, z, z + (hi - z) / next * next)
      }
    }
  }
  const stack = [visit(k, a, b)]
  while (stack.length) {
    const child = stack[stack.length - 1].next()
    if (child.done) stack.pop()
    else stack.push(child.value)
  }
  return bound
}

/**
 * Audit ordered {start, step, count, value} records on [0,n).
 * Integer fields accept BigInt or safe Number. Step and count are positive.
 * Target is a scalar or a nonempty periodic array. Values compare with ===.
 * After taking lcm with the target period, nonsingleton strides below n
 * must form a divisibility chain. Singletons may always use arbitrary steps.
 * Returns {ok:true} or the smallest signed failing BigInt index, its last
 * writer (zero-based), actual and expected. Null marks absence. Touching
 * a stray address always fails, even if a later write changes its value.
 */
export function auditWrites(n, writes, target = 1) {
  n = integer(n)
  if (n < 0n || !Array.isArray(writes)) throw new TypeError('invalid schedule')
  const goal = Array.isArray(target) ? target : [target]
  if (!goal.length) throw new TypeError('empty target period')
  for (const x of goal) scalar(x)
  const period = BigInt(goal.length)
  const expected = x => goal[Number(x % period)]
  let stray = null
  const scales = new Set([period])
  const records = []
  for (const w of writes) {
    const start = integer(w.start), step = integer(w.step), count = integer(w.count)
    if (step < 1n || count < 1n) throw new RangeError('nonpositive step or count')
    const end = start + (count - 1n) * step
    if (start < 0n || end >= n) {
      const x = start < 0n || start >= n ? start : end - (end - n) / step * step
      if (stray === null || x < stray) stray = x
    }
    // Partition by target phase. This makes each run uniformly right
    // or wrong. Its step is lcm(step, period), preserving divisibility.
    const span = step * (period / gcd(step, period))
    if (count > 1n && span < n) scales.add(span)
    records.push({ start, step, end, span, value: scalar(w.value) })
  }

  function witness(index, outside) {
    const want = outside ? null : expected(index)
    for (let writer = records.length - 1; writer >= 0; writer--) {
      const w = records[writer]
      if (index >= w.start && index <= w.end && (index - w.start) % w.step === 0n) {
        return { ok: false, index, reason: outside ? 'stray' : 'wrong',
          expected: want, actual: w.value, writer }
      }
    }
    return { ok: false, index, reason: 'missing', expected: want, actual: null, writer: null }
  }

  const steps = [...scales].sort((a, b) => a === b ? 0 : a < b ? -1 : 1)
  for (let j = 1; j < steps.length; j++) {
    if (steps[j] % steps[j - 1]) throw new RangeError('strides do not form a divisibility chain')
  }
  if (stray !== null && stray < 0n) return witness(stray, true)
  // The next multiple >= n stores one site per residue, even when the
  // supplied addresses have thousands of bits.
  const last = steps[steps.length - 1]
  const cap = last >= n ? last : (n + last - 1n) / last * last
  if (cap !== last) steps.push(cap)
  const levels = steps.map(step => ({ step, rows: new Map() }))
  const rank = new Map(levels.map(({ step }, i) => [step, i]))
  let best = n
  for (let i = records.length - 1; i >= 0 && best > 0n; i--) {
    const { start, step, end, span, value } = records[i]
    const limit = end < best ? end : best - 1n
    for (let x = start; x <= limit && x < start + span; x += step) {
      const y = x + (limit - x) / span * span
      const k = rank.get(x === y ? cap : span)
      if (value !== expected(x)) best = gap(levels, k, x, y, best)
      cover(levels[k], x, y)
    }
  }
  // Everything earlier than best must also have been written at least once.
  for (let x = 0n; x < period && x < best; x++) {
    best = gap(levels, 0, x, x + (best - 1n - x) / period * period, best)
  }
  if (best < n) return witness(best, false)
  return stray === null ? { ok: true } : witness(stray, true)
}
