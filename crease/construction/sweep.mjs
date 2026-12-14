// Prescribe a set of possible errors, without storing the strip. Coordinates
// of targets in a round are distances x to each center, in increasing order.
import {centers} from './rays.mjs'

export function advance(P, D) {
  const next = [P/2], targets = []
  if (P === 2) targets.push({x:1, sense:'V'})
  D.forEach((d,i) => {
    const sign = i%2 === 0 ? 1 : -1
    next.push(P/2-sign*d)
    const sense = sign === 1 ? 'V' : 'M'
    targets.push({x:d, sense}, {x:P-d, sense})
  })
  return {next:next.sort((a,b)=>a-b), targets:targets.sort((a,b)=>a.x-b.x)}
}

// The proof uses these paths directly. A duplicated stop is harmless
// in a different phase, because the sense depends only on the address.
export function quadratic(P, targets) {
  if (P === 2) return [targets]
  const r = targets.length/2
  let K = 1
  for (let h=1; 2*K+h<=r; h++) K *= 2
  const N = 2*K, L = Math.ceil(Math.sqrt(N))
  const bins = Array.from({length:N},()=>[])
  for (const t of targets) bins[Math.floor(t.x/(P/N))].push(t)
  if (bins.some(b=>b.length===0 || b.length>3)) throw new Error('unbalanced bins')
  const paths = []
  for (let v=0; v<4*L; v++) {
    const row = []
    for (let i=1; ; i++) {
      const b = 2*i*(i-1)+Math.floor(i*v/L)
      if (b>=N) break
      row.push(bins[b])
    }
    const count = Math.max(0,...row.map(b=>b.length))
    for (let a=0; a<count; a++) paths.push(row.map(b=>b[a] ?? b[0]))
  }
  return paths
}

// Practical alternative for short stencils. Each pass takes the first
// available next stop. A path can never be empty when targets remain.
export function greedy(P, targets) {
  const paths = []
  while (targets.length) {
    const path = [], unused = []
    let last = 0, gap = 0
    for (const t of targets) {
      if (t.x-last<gap) unused.push(t)
      else {
        path.push(t)
        gap = t.x-last
        last = t.x
      }
    }
    paths.push(path)
    targets = unused
  }
  return paths
}

export function batched(P, targets, setup) {
  const a = quadratic(P, targets), b = greedy(P, targets)
  const cost = paths => paths.reduce((sum,p)=>sum+setup+p.length,0)
  return cost(a) < cost(b) ? a : b
}

// Switch the requested signs by a parity mask on world coordinates.
// Integer reflections preserve material parity through any history.
export function retarget(phases, {first='M', pleat=false}={}) {
  if (!['M','V'].includes(first) || typeof pleat !== 'boolean') throw new TypeError('invalid target')
  return phases.map(phase=>phase.map(({h,left,sense})=>({
    h,left,sense:(first==='V') !== (pleat && h%2===0) ? (sense==='M'?'V':'M') : sense
  })))
}

export function sweep(n, {cover=batched, ...goal}={}) {
  if (!Number.isSafeInteger(n) || n<0 || n>2**50) throw new RangeError('invalid mark count')
  const phases = [], saved = new Set()
  const defer = x => { if (x>=1 && x<=n) saved.add(x) }
  let D = [], P = 2, o = 0
  for (; 4*P<=n; o+=P/2, P*=2) {
    // Exactly the cells with both endpoints in [0,n+1].
    const q = Math.floor((n+1-P-o)/(2*P))
    const prefix = centers(o+(q+1)*P, q, P)
    const B = prefix.at(-1).h
    const {next, targets} = advance(P, D)
    for (const path of cover(P, targets, prefix.length)) {
      phases.push([...prefix, ...path.map(t=>({h:B+t.x,left:true,sense:t.sense}))])
    }
    for (const k of [0,q+1]) {
      const c = o+2*P*k
      for (const {x} of targets) { defer(c-x); defer(c+x) }
    }
    D = next
  }
  if (P===2) {
    for (let i=1; i<=n; i++) defer(i)
  } else {
    for (let c=o; c<n+P; c+=P) {
      defer(c)
      for (const d of D) { defer(c-d); defer(c+d) }
    }
  }
  for (const h of saved) phases.push([{h,left:true,sense:'M'}])
  return retarget(phases, goal)
}
