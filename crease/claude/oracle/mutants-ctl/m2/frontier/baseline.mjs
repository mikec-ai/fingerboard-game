import { ordinal } from '../mixed/ordinal.ts'
import { frontier } from '../lab/windows.mjs'

// Recompute the Study 008 decision from original pins on each slice.
// Both references include materializing each slice and one full test.
// A successful whole-strip test settles every interval.
function build(strip,search) {
  const whole=ordinal(strip).foldable
  const {gaps,signs}=strip, n=gaps.length
  const start=new Int32Array(n+1).fill(-1), stats={calls:1,panels:n}
  function probe(l,r) {
    if (l===0 && r===n) return whole
    if (r-l<3) return true
    stats.calls++
    stats.panels+=r-l
    return ordinal({gaps:gaps.slice(l,r),signs:signs.slice(l,r-1)}).foldable
  }
  if (!whole) search(n,probe,start)
  return {...frontier(start),stats}
}

// The first feasible start never decreases as r grows. At most 2n
// probes. This takes quadratic work if many long prefixes succeed.
function slide(n,probe,start) {
  let l=0
  for (let r=3; r<=n; r++) {
    while (!probe(l,r)) l++
    start[r]=l-1
  }
}

// Stronger adaptive challenger. Try both trims first. Otherwise locate
// successive minimal failures by doubling, then two binary searches.
// Once [s,t] fails minimally, every later minimal failure starts after s.
function gallop(n,probe,start) {
  if (probe(0,n-1) && probe(1,n)) { start[n]=0; return }
  let l=0
  search: while (l+2<n) {
    let a=l+2, b=l+3
    while (probe(l,b)) {
      if (b===n) break search
      a=b
      b=Math.min(n,l+2*(b-l))
    }
    while (a+1<b) {
      const m=(a+b)>>>1
      if (probe(l,m)) a=m
      else b=m
    }
    let s=l, u=b-2
    while (s+1<u) {
      const m=(s+u)>>>1
      if (probe(m,b)) u=m
      else s=m
    }
    start[b]=s
    l=s+1
  }
  for (let i=1; i<=n; i++) start[i]=Math.max(start[i],start[i-1])
}

export const baseline=strip=>build(strip,slide)
export const adaptive=strip=>build(strip,gallop)
