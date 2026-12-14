import { validateOrdered } from '../mixed/model.ts'
import { compile } from './dyadic.mjs'

// Compare matched panels outward. At the first unequal pair only the
// shorter moving panel can fit, then neither direction can go deeper.
// The next pair also needs opposite signs at the intervening marks.
function limits(strip) {
  validateOrdered(strip)
  const {signs,gaps}=strip
  if (signs.includes('?')) throw new TypeError('Shortest schedules require fully assigned signs')
  const n=gaps.length
  const left=new Int32Array(n+1), right=new Int32Array(n+1), radius=new Int32Array(n+1)
  for (let h=1; h<n; h++) {
    for (let k=1; h>=k && h+k<=n; k++) {
      if (k>1 && signs[h-k]===signs[h+k-2]) break
      const a=gaps[h-k], b=gaps[h+k-1]
      if (a<=b) left[h]=k
      if (b<=a) right[h]=k
      radius[h]=k
      if (a!==b) break
    }
  }
  return {left,right,radius}
}

export function shortestAssigned(strip) {
  return compile(strip.signs,limits(strip),false)
}

// Endpoints are panel boundaries in the original strip. Witnesses retain
// original mark indices. No copying, slicing or rescanning for each query.
export function shortestIndex(strip) {
  return compile(strip.signs,limits(strip),true)
}
