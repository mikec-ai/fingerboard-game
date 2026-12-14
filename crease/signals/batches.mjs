// Compile an arbitrary Thue–Morse prefix on a blank infinite strip.
// Each array starts flat. Last writes survive complete resets.
import {oddPath} from './cross-batch.mjs'

export function sense(h) {
  let parity = 0
  for (let z=h-1; z; z=Math.floor(z/2)) parity ^= z%2
  return parity ? 'V' : 'M'
}

export function batches(n) {
  return compileBlocks(n, oddPath)
}

export function compileBlocks(n, pathFor) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 2**50) throw new RangeError('invalid mark count')
  const phases = []
  const write = h => ({h,left:false,sense:sense(h)})
  let b=0
  // Tile by aligned powers of two. The very last block may be one short.
  for (let p=50; p>=0 && b<n; p--) {
    const width=2**p
    if (b+width-1>n) continue
    for (let s=0; s<p; s++) {
      const d=2**s, k=p-s
      if (k===1) {
        phases.push([write(b+d)])
        continue
      }
      // An odd exponent splits the odd writes into two square powers.
      // Continue with a single doubled lattice on the whole block.
      const m=Math.floor(k/2)
      const path=pathFor(m)
      for (let j=0; j<1+k%2; j++) {
        const offset=b+j*d*4**m
        phases.push(path.map(h=>write(offset+d*h)))
      }
    }
    if (b+width<=n) phases.push([write(b+width)])
    b+=width
  }
  return phases
}
