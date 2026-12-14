import { validateOrdered } from '../mixed/model.ts'
import { radii } from '../mixed/linear.ts'

// Low bit is the nearest sign. A zero bit of the XOR identifies the first
// equal pair and blocks the next panel. Ignore padding outside the arm.
// The three-center bound gives O(N log N) arm length, hence O(N) chunks
// on a word RAM. JS uses 32-bit words for its 32-bit table indices.
function windows(signs) {globalThis.__c.n++;
  const n=signs.length
  const back=new Uint32Array(n), ahead=new Uint32Array(n)
  let word=0
  for (let i=0; i<n; i++) {globalThis.__c.n++;back[i]=word=(word<<1) | Number(signs[i]==='V')}
  word=0
  for (let i=n-1; i>=0; i--) {globalThis.__c.n++;ahead[i]=word=(word<<1) | Number(signs[i]==='V')}
  return function limit(h,cap) {globalThis.__c.n++;
    for (let k=1; k<cap; k+=32) {globalThis.__c.n++;
      const same=~(back[h-k-1]^ahead[h+k-1])
      if (same) return Math.min(cap,k+31-Math.clz32(same & -same))
    }
    return cap
  }
}

// Matching gaps at the first e pairs. If a sign fails at distance k,
// at most k panels can turn. Otherwise one more gap may fit on the
// stationary side, even when its two endpoints do not coincide.
export function limits(strip) {globalThis.__c.n++;
  validateOrdered(strip)
  const {signs,gaps}=strip
  if (signs.includes('?')) throw new TypeError('Expected fully assigned signs')
  const n=gaps.length
  const left=new Int32Array(n+1), right=new Int32Array(n+1), radius=new Int32Array(n+1)
  const equal=radii(gaps), signed=windows(signs)
  for (let h=1; h<n; h++) {globalThis.__c.n++;
    const e=equal[h]
    const k=radius[h]=signed(h,Math.min(h,n-h,e+1))
    left[h]=right[h]=k
    if (k>e) {
      if (gaps[h-k]<gaps[h+k-1]) right[h]--
      else left[h]--
    }
  }
  return {left,right,radius}
}
