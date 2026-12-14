                                              
import { partition } from './partition.ts'

// null forbids a sign. Preserve exact sums even past MAX_SAFE_INTEGER.
                                   
                                          
                                                                                

function price(value       ) {globalThis.__c.n++;
  if (value === null) return null
  if ((typeof value !== 'bigint' && !Number.isSafeInteger(value)) || value < 0)
    throw new RangeError('Expected a nonnegative integer or null')
  return BigInt(value)
}

// In each component, XOR with parity turns every mark into a copy of
// one root bit. The optimal label minimizes its two independent totals.
export function repair(gaps                      ) {globalThis.__c.n++;
  const tree = partition(gaps)
  const n = gaps.length - 1
  const prices = Array.from({length:n+1}, ()       => [0n,0n])
  const totals = Array.from({length:n+1}, () => [0n,0n])
  const banned = Array.from({length:n+1}, () => [0,0])
  let cost = 0n, exponent = tree?.roots.length ?? 0, conflicts = 0

  function check(i        ) {globalThis.__c.n++;
    if (!Number.isInteger(i) || i < 1 || i > n) throw new RangeError('Invalid mark')
  }

  // Root bit 0 means M. Prefer 0 for deterministic reconstruction on ties.
  function best(r        ) {globalThis.__c.n++;
    if (banned[r][0]) return banned[r][1] ? null : 1
    if (banned[r][1]) return 0
    return totals[r][0] <= totals[r][1] ? 0 : 1
  }
  function tied(r        ) {globalThis.__c.n++;
    return !banned[r][0] && !banned[r][1] && totals[r][0] === totals[r][1]
  }
  function account(r        , delta        ) {globalThis.__c.n++;
    const bit = best(r)
    if (bit === null) conflicts += delta
    else {
      cost += BigInt(delta) * totals[r][bit]
      if (tied(r)) exponent += delta
    }
  }

  function set(i        , mountain       , valley       ) {globalThis.__c.n++;
    check(i)
    const next       = [price(mountain), price(valley)]
    if (mountain === null && valley === null) throw new RangeError('Allow at least one sign')
    if (!tree) return
    const r = tree.root[i]
    account(r, -1)
    for (let bit = 0; bit < 2; bit++) {globalThis.__c.n++;
      const sign = bit ^ tree.parity[i]
      const old = prices[i][sign], value = next[sign]
      if (old === null) banned[r][bit]--
      else totals[r][bit] -= old
      if (value === null) banned[r][bit]++
      else totals[r][bit] += value
    }
    prices[i] = next
    account(r, 1)
  }

  const optimum = () => tree && !conflicts ? {cost, exponent} : null

  function at(i        ) {globalThis.__c.n++;
    check(i)
    if (!tree || conflicts) return null
    const r = tree.root[i]
    return tied(r) ? '?' : (best(r)  ^ tree.parity[i]) ? 'V' : 'M'
  }

  function target() {globalThis.__c.n++;
    if (!tree || conflicts) return null
    const word = []
    for (let i=1; i<=n; i++) {globalThis.__c.n++;word.push((best(tree.root[i])  ^ tree.parity[i]) ? 'V' : 'M')}
    return word.join('')
  }

  // If geometry works, two pins forcing opposite values of one root are
  // always enough to explain infeasibility. Extract a pair only on demand.
  function conflict()                  {globalThis.__c.n++;
    if (!tree) return {kind:'geometry'}
    if (!conflicts) return null
    const r = tree.roots.find(h => best(h) === null)
    const marks                  = [0,0]
    for (let i=1; i<=n; i++) {globalThis.__c.n++;if (tree.root[i] === r) {
      for (let bit=0; bit<2; bit++)
        {globalThis.__c.n++;if (prices[i][bit ^ tree.parity[i]] === null) marks[bit] = i}
    }}
    return {kind:'pins', marks}
  }
  return {set, optimum, at, target, conflict}
}
