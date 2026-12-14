// K caps the number of *new* bends at one hinge, not the entire stack height.
// Both searches keep the longer side stationary, moving the left on ties.
// Turning the other side mirrors the result and preserves all future costs.
import assert from 'node:assert/strict'
import { minimum } from '../oracle.mjs'

// Concrete search. Cache geometry across patterns of a given length. Leave
// original vertices distinct, including those coincident in the folded strip.
function chains(n) {
  const cache = new Map()
  function visit(x) {
    const key = x.join(',')
    if (cache.has(key)) return cache.get(key)
    const lo = Math.min(...x), hi = Math.max(...x)
    const state = {lo, hi, moves: []}
    cache.set(key, state)
    for (let at = lo+1; at < hi; at++) {
      const bends = []
      for (let i = 1; i <= n; i++) {
        if (x[i] === at && x[i-1] !== x[i+1])
          bends.push({index: i-1, forward: x[i-1] < at})
      }
      const left = at-lo <= hi-at
      const next = visit(x.map(p => (left ? p < at : p > at) ? 2*at-p : p))
      state.moves.push({at, bends, next})
    }
    return state
  }
  return visit(Array.from({length:n+2}, (_,i) => i))
}

function possible(pattern, {bends}) {
  const sense = b => (pattern[b.index] === 'M') === b.forward
  return bends.every(b => sense(b) === sense(bends[0]))
}

function vertexCosts(pattern) {
  const n = pattern.length
  const memo = new Map()
  function costs(state) {
    if (memo.has(state)) return memo.get(state)
    const result = Array(n+1).fill(state.hi-state.lo === 1 ? 0 : Infinity)
    for (const move of state.moves) {
      if (!possible(pattern, move)) continue
      const tail = costs(move.next)
      for (let k = move.bends.length; k <= n; k++)
        result[k] = Math.min(result[k], 1 + tail[k])
    }
    memo.set(state, result)
    return result
  }
  return costs
}

// Reduced search. Each signed integer is an unmade hinge's multiplicity
// (+ mountain, - valley). Reflected marks invert, then merge by addition.
function loadMinimum(pattern, cap) {
  const memo = new Map()
  function cost(loads) {
    if (!loads.length) return 0
    const key = loads.join(',')
    if (memo.has(key)) return memo.get(key)
    let best = Infinity
    hinge: for (let i = 0; i < loads.length; i++) {
      // A straight hinge's load can only grow until we bend it.
      // Reject a merge immediately if its future load would exceed K.
      const before = i, after = loads.length-1-i
      const left = before <= after
      const next = left ? loads.slice(i+1) : loads.slice(0,i)
      for (let j = 0; j < Math.min(before, after); j++) {
        const from = left ? i-1-j : i+1+j
        const to = left ? j : i-1-j
        if (next[to]*loads[from] > 0) continue hinge
        next[to] -= loads[from]
        if (Math.abs(next[to]) > cap) continue hinge
      }
      best = Math.min(best, 1 + cost(next))
    }
    memo.set(key, best)
    return best
  }
  return cost(Array.from(pattern, c => c === 'M' ? 1 : -1))
}

// Compare prefixes of the same depth. Both must admit some uncapped
// completion, so an already incompatible assignment cannot explain a gap.
function findWitness(pattern, root, costs) {
  for (let cap = 1; cap < pattern.length; cap++) {
    const seen = new Map()
    function visit(state, hinges, loads) {
      const {lo, hi} = state
      const depth = hinges.length
      const key = [lo,hi,depth].join(',')
      const cost = costs(state)[cap]
      const history = {hinges, loads, remaining: Number.isFinite(cost) ? cost : null}
      const prev = seen.get(key)
      if (prev && prev.remaining !== history.remaining)
        return {pattern, cap, interval:[lo,hi], depth, histories:[prev, history]}
      seen.set(key, history)
      for (const move of state.moves) {
        if (move.bends.length > cap || !possible(pattern, move)) continue
        if (!Number.isFinite(costs(move.next)[pattern.length])) continue
        const found = visit(move.next, [...hinges, move.at], [...loads, move.bends.length])
        if (found) return found
      }
    }
    const result = visit(root, [], [])
    if (result) return result
  }
}

export function measureCapacity() {
  const maxBends = 10
  let patterns = 0, cases = 0, disagreements = 0, witness, firstDoubling, firstMismatch
  for (let n = 1; n <= maxBends; n++) {
    const root = chains(n)
    for (let i = 0; i < 2**n; i++) {
      const pattern = i.toString(2).padStart(n,'0').replaceAll('0','M').replaceAll('1','V')
      const costs = vertexCosts(pattern)
      const concrete = costs(root)
      assert.equal(concrete[1], n, pattern)
      assert.equal(concrete[n], minimum(pattern), pattern)
      for (let cap = 1; cap <= n; cap++) {
        const reduced = loadMinimum(pattern, cap)
        if (concrete[cap] !== reduced) {
          disagreements++
          firstMismatch ??= `${pattern} K=${cap}, chain ${concrete[cap]}, loads ${reduced}`
        }
        assert.ok(concrete[cap] <= concrete[cap-1], pattern)
        if (!firstDoubling && 2*cap <= n && concrete[cap] > concrete[2*cap])
          firstDoubling = {pattern, cap, before: concrete[cap], after: concrete[2*cap]}
        cases++
      }
      witness ??= findWitness(pattern, root, costs)
      patterns++
    }
  }
  assert.equal(disagreements, 0, firstMismatch)
  return {maxBends, patterns, cases, disagreements, witness, firstDoubling}
}

if (import.meta.main) console.log(JSON.stringify(measureCapacity(), null, 2))
