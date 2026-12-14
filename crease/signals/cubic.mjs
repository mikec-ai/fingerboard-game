// Restart the binary tiling on each doubled lattice. The exposed endpoint
// can be different on every lattice. Even local marks wait for the next pass.
import {sense} from './batches.mjs'
import {oddPath} from './cross-batch.mjs'
import {linearOddPath} from './cubic-cross.mjs'

export const bestOdd = m => m<8 ? oddPath(m) : linearOddPath(m)

export function cubic(n) {
  return compileLattices(n, bestOdd)
}

export function compileLattices(n, pathFor) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 2**50) throw new RangeError('invalid mark count')
  const phases = []
  for (let d=1; d<=n; d*=2) {
    const count=Math.floor(n/d)
    let remaining=count+count%2, base=0
    while (remaining) {
      const p=remaining.toString(2).length-1, m=Math.floor(p/2)
      const path=m===0 ? [1] : pathFor(m)
      const width=m===0 ? 2 : 4**m
      for (let j=0; j<2**p/width; j++) {
        phases.push(path.map(x=>{
          const h=base+d*x
          return {h,left:false,sense:sense(h)}
        }))
        base+=d*width
      }
      remaining-=2**p
    }
  }
  return phases
}
