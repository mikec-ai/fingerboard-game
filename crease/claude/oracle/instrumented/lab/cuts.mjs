import { limits } from './limits.mjs'
import { frontier, noOpening, opening } from './windows.mjs'

export function cutIndex(strip) {globalThis.__c.n++;
  const {left,right}=limits(strip)
  const n=strip.gaps.length
  return frontier(noOpening(opening(left,n,1),opening(right,n,-1)))
}
