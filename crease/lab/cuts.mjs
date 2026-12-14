import { limits } from './limits.mjs'

// For each boundary x find the nearest end of an interval with a
// possible opening from x. Sweeping outward only increases the distance
// to each candidate, so a failed reach test discards it permanently.
function opening(reach,n,dir) {
  const stop=dir===1 ? n : 0
  const result=new Int32Array(n+1), stack=new Int32Array(n)
  let size=0
  for (let x=stop-dir; x>=0 && x<=n; x-=dir) {
    if (x+dir!==stop) stack[size++]=x+dir
    while (size) {
      const h=stack[size-1]
      if ((h-x)*dir<=reach[h]) break
      size--
    }
    result[x]=size ? 2*stack[size-1]-x : stop+dir
  }
  return result
}

// Every impossible interval contains a piece with at least two panels
// and no admissible opening. Record a new piece only when it starts
// strictly later than all previous ones. This removes every nonminimal
// obstruction, including ties with the same left edge and a later end.
export function cutIndex(strip) {
  const {left,right}=limits(strip)
  const n=strip.gaps.length
  const A=opening(left,n,1), B=opening(right,n,-1)
  const start=new Int32Array(n+1).fill(-1), end=new Int32Array(n+1)
  const stack=new Int32Array(n)
  let size=0, count=1n
  for (let r=2; r<=n; r++) {
    stack[size++]=r-2
    while (size && A[stack[size-1]]<=r) size--
    const x=size ? stack[size-1] : -1
    if (x>B[r] && x>start[r-1]) {
      start[r]=x
      end[r]=r
    } else {
      start[r]=start[r-1]
      end[r]=end[r-1]
    }
    count+=BigInt(r-1-start[r])
  }
  function possible(l=0,r=n) {
    if (!Number.isInteger(l) || !Number.isInteger(r) || l<0 || l>=r || r>n)
      throw new RangeError('Expected original panel boundaries 0 ≤ l < r ≤ n')
    return l>start[r]
  }
  function blocker(l=0,r=n) {
    return possible(l,r) ? null : {l:start[r],r:end[r]}
  }
  return {possible,blocker,count}
}
