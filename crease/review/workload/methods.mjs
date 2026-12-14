// Build answers from the existing single-strip algorithms or from the
// all-cut index. Slice boundaries always discard both exposed marks.
import { ordinal } from '../../mixed/ordinal.ts'
import { partition } from '../../mixed/partition.ts'
import { mixedIndex } from '../../frontier/mixed.mjs'

// Both count exponents and the exact optimum in one fresh pass over
// the parity classes. Never allocate a price editor just for one query.
export function freshSummary({strip,prices},l,r) {
  const groups = partition(strip.gaps.slice(l,r))
  if (!groups) return null
  const n = r-l
  const pin = new Uint8Array(n)
  const a = new Array(n).fill(0n), b = new Array(n).fill(0n)
  for (let i=1;i<n;i++) {
    const j = l+i-1
    const h = groups.root[i], p = groups.parity[i]
    const label = strip.signs[j]
    if (label!=='?') {
      const required = 1+(p ^ Number(label==='V'))
      if (pin[h] && pin[h]!==required) return null
      pin[h] = required
    }
    a[h] += BigInt(prices[j][p])
    b[h] += BigInt(prices[j][1-p])
  }
  let free = 0, cost = 0n, exponent = 0
  for (const h of groups.roots) {
    if (!pin[h]) {
      free++
      if (a[h]===b[h]) exponent++
    }
    cost += pin[h]===1 || (!pin[h] && a[h]<=b[h]) ? a[h] : b[h]
  }
  return {free,cost,exponent}
}

export function answers(job,objective,method,q) {
  const {strip,cuts,prices} = job
  const {gaps,signs} = strip
  if (method==='index') {
    const index = mixedIndex(strip,objective==='decision' ? {} : {prices})
    if (objective==='decision') return index.possible
    return (l,r)=>{
      const price = index.optimum(l,r)
      if (!price) return null
      return {free:index.exponent(l,r),cost:price.cost,exponent:price.exponent}
    }
  }
  if (method==='guard') {
    let width = 0
    for (let i=0;i<q && width<gaps.length;i++) width += cuts[i][1]-cuts[i][0]
    if (width>=gaps.length && ordinal(strip).foldable) return ()=>true
  }
  if (objective==='summary') return (l,r)=>freshSummary(job,l,r)
  return (l,r)=>ordinal({gaps:gaps.slice(l,r),signs:signs.slice(l,r-1)}).foldable
}
