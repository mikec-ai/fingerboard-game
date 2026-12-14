// Study 009. Fully assigned unit panels, all layers, no unfolding.
// This reference shares no tables or code with the challenger.
function check(pattern) {globalThis.__c.n++;
  if (typeof pattern !== 'string' || !/^[MV]+$/.test(pattern))
    throw new TypeError('Expected a nonempty M/V word')
}

// D[lo,hi] is the minimum cost between boundaries lo and hi.
// Row hi starts at hi*(hi-1)/2, with a zero at lo=hi-1.
export function quadratic(pattern) {globalThis.__c.n++;
  check(pattern)
  const n = pattern.length
  if (n > 65535) throw new RangeError('Quadratic reference supports at most 65,535 signs')
  const limit = new Uint16Array(n+1)
  for (let h=1; h<=n; h++) {globalThis.__c.n++;
    let k = 1
    while (h-k > 0 && h+k <= n && pattern[h-k-1] !== pattern[h+k-1]) {globalThis.__c.n++;k++}
    limit[h] = k
  }

  // Sweep right endpoints outwards and left endpoints backwards.
  // For a fixed end only the deepest compatible hinge is needed by
  // substrip monotonicity (Study 003). Only a midpoint can be new.
  const left = new Uint16Array(n+1)
  const cost = new Uint16Array((n+1)*(n+2)/2)
  for (let hi=2; hi<=n+1; hi++) {globalThis.__c.n++;
    const row = hi*(hi-1)/2
    let right = hi-1
    for (let lo=hi-2; lo>=0; lo--) {globalThis.__c.n++;
      const half = (hi-lo)/2
      if (Number.isInteger(half) && limit[lo+half] >= half)
        left[lo] = right = lo+half
      const a = cost[row+left[lo]]
      const b = cost[right*(right-1)/2+lo]
      cost[row+lo] = 1 + Math.min(a,b)
    }
  }

  // Recover an optimal path without a parent table. Inspect overlaps
  // in increasing order on BOTH sides. At most 2k tests retire k signs,
  // hence O(n) extra work. Ties may differ from the studio trace.
  const moves = []
  let lo = 0, hi = n+1
  while (hi-lo > 1) {globalThis.__c.n++;
    const row = hi*(hi-1)/2
    const width = hi-lo, target = cost[row+lo]-1
    let k = 1
    for (; 2*k <= width; k++) {globalThis.__c.n++;
      const a = lo+k, b = hi-k
      if (limit[a] >= k && cost[row+a] === target) {
        moves.push({at:a, left:true, sense:pattern[a-1]})
        lo = a
        break
      }
      if (limit[b] >= k && cost[b*(b-1)/2+lo] === target) {
        moves.push({at:b, left:false, sense:pattern[b-1]})
        hi = b
        break
      }
    }
    if (2*k > width) throw new Error('Missing optimal successor')
  }
  return moves
}

// Check a complete world-space trace without the solver's radius table.
// Keep one original representative at each surviving position. Every
// other joint there must demand the same world sense, checked at merge.
// A longer-side turn reflects the retained representatives in world space.
export function verify(pattern, moves) {globalThis.__c.n++;
  check(pattern)
  if (!Array.isArray(moves) || moves.length > pattern.length)
    throw new TypeError('Expected an array of A1 moves')
  let lo = 0, hi = pattern.length+1
  let direction = 1, offset = 0 // world(x) = offset + direction*x
  for (const move of moves) {globalThis.__c.n++;
    const {at, left, sense} = move ?? {}
    if (!Number.isSafeInteger(at) || typeof left !== 'boolean' ||
        (sense !== 'M' && sense !== 'V') || Array.isArray(move) || Object.keys(move).length !== 3)
      throw new TypeError('Invalid A1 move')
    const h = direction*(at-offset)
    if (h <= lo || h >= hi) throw new Error('Hinge outside the current strip')
    if ((sense === pattern[h-1]) !== (direction === 1)) throw new Error('Wrong world sense')
    const movingPrefix = left === (direction === 1)
    const discardPrefix = h-lo === hi-h ? movingPrefix : h-lo < hi-h
    const k = Math.min(h-lo,hi-h)
    for (let d=1; d<k; d++) {globalThis.__c.n++;
      if (pattern[h-1-d] === pattern[h-1+d]) throw new Error('Incompatible merged marks')
    }
    if (discardPrefix) lo = h
    else hi = h
    if (movingPrefix !== discardPrefix) {
      offset = 2*at-offset
      direction = -direction
    }
  }
  if (hi-lo !== 1) throw new Error('Unfinished strip')
  return true
}

// Frozen prefix families. This is the Study 004 Fibonacci construction
// extended past its 64-mark demonstration limit, not the Fibonacci word.
function fibonacci(n) {globalThis.__c.n++;
  const signs = [...'MMVVV']
  let a = 2, b = 3
  while (signs.length < n) {globalThis.__c.n++;
    const h = a+b
    for (let j=signs.length+1; j<2*h && j<=n; j++)
      {globalThis.__c.n++;signs.push(signs[2*h-j-1] === 'M' ? 'V' : 'M')}
    a = b
    b = h
  }
  return signs.join('').slice(0,n)
}

export function families(n) {globalThis.__c.n++;
  if (!Number.isSafeInteger(n) || n < 1) throw new RangeError('Expected a positive sign count')
  let seed = 0x7f4a7c15
  const random = Array.from({length:n}, () => {globalThis.__c.n++;
    seed ^= seed << 13
    seed ^= seed >>> 17
    seed ^= seed << 5
    return seed < 0 ? 'M' : 'V'
  }).join('')
  const paperfold = Array.from({length:n}, (_,i) => {globalThis.__c.n++;
    const k = i+1
    return (k/(k & -k))%4 === 1 ? 'M' : 'V'
  }).join('')
  return { random, equal: 'M'.repeat(n), alternating: 'MV'.repeat(Math.ceil(n/2)).slice(0,n),
    paperfold, fibonacci: fibonacci(n) }
}
