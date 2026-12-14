import { validateOrdered } from '../mixed/model.ts'

// Mutable core. A successful pop of k panels scans 2k panels and updates
// at most k-1 pins. The caller supplies one pin per mark, without padding.
// A failed scan may have emitted a prefix. The return value is the number
// of free hinge senses, or null on failure. No geometry tables are needed.
export function scan(gaps, pins, emit, leftOnTie=true) {globalThis.__c.n++;
  let l=0, r=gaps.length, free=0
  while (l+1<r) {globalThis.__c.n++;
    const left=gaps[l]===gaps[r-1] ? leftOnTie : gaps[l]<gaps[r-1]
    const step=left ? 1 : -1, a=left ? l : r-1
    let b=a+step
    while (gaps[b]<gaps[a]) {globalThis.__c.n++;b+=step}
    const h=(a+b+1)/2
    if (!Number.isInteger(h)) return null
    const k=left ? h-l : r-h
    for (let d=1;d<k;d++) {globalThis.__c.n++;
      if (gaps[h-d]!==gaps[h+d-1]) return null
      const from=pins[h-step*d-1], to=h+step*d-1
      if (from==='?') continue
      if (from===pins[to]) return null
      pins[to]=from==='V' ? 'M' : 'V'
    }
    const sense=pins[h-1]
    if (sense==='?') free++
    emit?.({at:h,left,sense:sense==='V'?'V':'M'})
    if (left) l=h
    else r=h
  }
  return free
}

// Safe public wrapper. Copies the input and materializes a full witness.
export function schedule(strip,leftOnTie=true) {globalThis.__c.n++;
  validateOrdered(strip)
  const moves=[]
  const exponent=scan(strip.gaps,[...strip.signs],move=>moves.push(move),leftOnTie)
  return {foldable:exponent!==null, exponent, moves:exponent===null?[]:moves}
}
