// Alternating signs on an infinite strip, SELECTIVE layers, full resets.
// Every turn without 'layers' is a whole-side turn. 'layers' means the
// indicated number of successive layers from the exposed face (V above,
// M below). The only selective motion finishes a unit crimp.
import {centers} from './rays.mjs'

const other = s => s === 'M' ? 'V' : 'M'

function crimpPhase(prefix, q, b, starts, requested) {
  const turns = [...prefix]
  // In the untouched part the arm at distance y from any center has
  // world coordinate x = origin + dir*y. A crimp reverses this tail.
  let origin = prefix.at(-1).h
  let dir = 1
  for (const a of starts) {
    const h = origin + dir*(b+a)
    const sense = dir === 1 ? requested(h) : other(requested(h))
    // Swing the entire processed side over the untouched side.
    turns.push({h,left:dir===1,sense})
    // The untouched arms are now the exposed 2q layers on the other
    // face. Swing their outward portions away on that face.
    const next = h+dir
    turns.push({h:next,left:dir===-1,sense:other(sense),layers:2*q})
    origin = 2*next-origin
    dir = -dir
  }
  return turns
}

/**
 * Strict infinite strip, n interior sites. Each phase starts flat.
 * Positions are world coordinates. Only the alternating target is
 * supported. Interchanging the senses mirrors the exposed faces.
 * See Superbee crease/014/pleat for the stack argument and bounds.
 */
export function pleat(n, first='M') {
  if (!Number.isSafeInteger(n) || n<0 || n>2**50) throw new RangeError('invalid mark count')
  if (first !== 'M' && first !== 'V') throw new RangeError('invalid leading sign')
  const phases = []
  const saved = new Set()
  const defer = i => { if (i>=1 && i<=n) saved.add(i) }
  const requested = h => h%2 ? first : other(first)
  const single = h => ({h,left:true,sense:requested(h)})
  const offsets = new Set([0])
  const starts = []

  let P = 2
  for (; 4*P<=n; P*=2) {
    const b = P/2
    const q = Math.floor(n/(2*P))-1
    // Two dyadic blocks keep setup folds away from earlier tips. On
    // the first block the left arm is the one to repair. On the last
    // block it is the right arm. Both write the same target in overlap.
    let r = 1
    while (2*r<=q) r*=2
    // Once [-2,-1] exists, [-1,0] is redundant with it and [0,1].
    // The remaining sorted starts have no three consecutive integers.
    const ordered = starts.filter(a=>a!==-1 || P===4).sort((a,b)=>a-b)
    for (const mirrored of [true,false]) {
      const z = b + (mirrored ? 1 : 2*(q-r+1))*P
      const prefix = centers(z+(r-1)*P,r,P)
      const target = mirrored ? h=>other(requested(h)) : requested
      if (P === 2) {
        const h = prefix.at(-1).h+1
        phases.push([...prefix, {h,left:true,sense:target(h)}])
      } else {
        // Distinct pair starts within a phase are at least three apart.
        // This keeps earlier folded pairs strictly clear of the next hinge.
        for (const color of [1,0]) {
          const row = ordered.filter((_,i) => i%2===color)
          if (row.length) phases.push(crimpPhase(prefix,r,b,row,target))
        }
      }
    }
    for (const a of offsets) defer((2*q+3)*P+a)
    // Every packing crease lies at ±b mod 2P. Add a one-step partner
    // toward zero. Keep the old symmetric offset pairs as well.
    starts.push(-b,b-1)
    for (const a of [-b,1-b,b-1,b]) offsets.add(a)
  }
  if (P===2) {
    for (let i=1; i<=n; ++i) defer(i)
  } else {
    for (let c=0; c<=n+P; c+=P) for (const a of offsets) defer(c+a)
  }
  for (const h of saved) phases.push([single(h)])
  return phases
}
