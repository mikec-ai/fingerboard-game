import assert from 'node:assert/strict'
import { sizes, methods, fingerprint, digest } from './corpus.mjs'
import { answers } from './methods.mjs'

export const inputs = 'df857e2f4ec5aebf546867ffc52dd98c1249623ba4fb63c73df75adfa3da2a3d'
export function frozen() { assert.equal(fingerprint(),inputs,'Protocol or input data changed') }

export function batch(job,objective,method,q) {
  const read = answers(job,objective,method,q)
  if (!q) return read // construction only, retain a query closure
  const {cuts} = job
  let checksum = 0
  for (let i=0;i<q;i++) {
    const [l,r] = cuts[i], value = read(l,r)
    // All prices in these fixtures sum to at most 10,230.
    const term = objective==='decision' ? Number(value) :
      value ? 1+value.free+1024*value.exponent+1048576*Number(value.cost) : 0
    checksum = (Math.imul(checksum,31)+term) | 0
  }
  return checksum
}

// Verify every answer. A cheap rolling checksum is for the timed loop only.
export function verify(job,objective) {
  const {cuts,strip} = job
  const all = method=>{
    const f = answers(job,objective,method,cuts.length)
    return cuts.map(([l,r])=>f(l,r))
  }
  const results = all('fresh')
  for (const method of methods[objective].slice(1))
    assert.deepEqual(all(method),results)
  const hash = digest(results.map(v=>typeof v==='object' && v ?
    [v.free,v.cost.toString(),v.exponent] : v))
  const prefixes = sizes.map(q=>{
    const totalWidth = cuts.slice(0,q).reduce((acc,[l,r])=>acc+r-l,0)
    const successes = results.slice(0,q).filter(Boolean).length
    const checksum = batch(job,objective,'index',q)
    return {q,totalWidth,successes,checksum}
  })
  return {name:job.name,range:job.range,objective,panels:strip.gaps.length,hash,prefixes}
}

export function spread(times) {
  const t = times.toSorted((a,b)=>a-b)
  return [t[1],t[3],t[5]]
}
export function comparison(rows) {
  return rows.map(row=>{
    const best = row.samples.map(measurements=>{
      const index = spread(measurements.index)[1]
      const fresh = spread(measurements.fresh)[1]
      const ref = measurements.guard ? Math.min(fresh,spread(measurements.guard)[1]) : fresh
      return ref/index
    })
    const first = best.findIndex((_,i)=>best.slice(i).every(r=>r>1))
    return {name:row.name,range:row.range,objective:row.objective,
      buildMs:spread(row.build)[1],first:sizes[first] ?? null,ratios:best}
  })
}
