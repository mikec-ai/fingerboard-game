import { partition } from './partition.ts'
                                              

// Count distinct sign completions. An exponent avoids materializing 2^n.
export function assignments(gaps                      ) {globalThis.__c.n++;
  const n = gaps.length - 1
  const groups = partition(gaps)
  const signs = Array        (n+1).fill('?')
  const pins = [Array        (n+1).fill(0), Array        (n+1).fill(0)]
  let free = groups?.roots.length ?? 0
  let conflicts = 0
  function adjust(i        , sign        , delta        ) {globalThis.__c.n++;
    if (sign === '?') return
    const root = groups .root[i]
    const vote = Number(sign === 'V') ^ groups .parity[i]
    const count = pins[vote][root] += delta
    // Only the first or last pin of this color changes the root's status.
    if (count !== (delta === 1 ? 1 : 0)) return
    if (pins[1-vote][root]) conflicts += delta
    else free -= delta
  }
  function set(i        , sign        ) {globalThis.__c.n++;
    if (!Number.isInteger(i) || i < 1 || i > n || !['M','V','?'].includes(sign))
      throw new RangeError('Expected an original hinge index and M, V or ?')
    if (!groups || signs[i] === sign) return
    adjust(i, signs[i], -1)
    adjust(i, sign, 1)
    signs[i] = sign
  }
  const exponent = () => groups && !conflicts ? free : null
  // For a feasible target extending the current pins, revealing these
  // additional marks suffices and is minimal. Listing roots costs O(n).
  function minimumPins()                  {globalThis.__c.n++;
    if (exponent() === null) return null
    return groups .roots.filter(h => !pins[0][h] && !pins[1][h])
  }
  return { set, exponent, minimumPins }
}
