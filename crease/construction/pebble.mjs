// Uniform and alternating marks on an infinite line. O(m² log m)
// paid turns, m=ceil(log₂ n). Only the generated program is large.
// Use a reverse-mode checkpoint schedule to visit powers
// of two in reverse, when creating the next larger power is cheap.
import {centers} from './rays.mjs'
import {retarget} from './sweep.mjs'

// A custom split may choose any interior exponent. This changes cost,
// never the known-residue invariant, clipping rules, or moving side.
export function pebble(n, goal={}, split=(lo,hi)=>Math.floor((lo+hi)/2)) {
  if(typeof split!=='function')throw new TypeError('expected a split function')
  if (!Number.isSafeInteger(n) || n<0 || n>2**50) throw new RangeError('invalid mark count')
  const backward = [], saved = new Set()
  let m=2, P=4
  while (P<n) { P*=2; m++ }
  // To start the backward induction, the final cleanup can correct
  // 0 and ±1 mod P. P≥n so there are at most three such marks.
  for (const h of [1,P-1,P]) if (h<=n) saved.add(h)

  // Given a suffix correcting residues c and x mod P, prepend turns
  // to correct y=2c−x. Separate the centers c+kP into two grids of
  // pitch 2P, so all their preparation bends are at c mod P.
  function gain(c, x) {
    const y = 2*c-x, d = Math.abs(c-x)
    let a = Math.ceil((1-y)/P), b = Math.floor((n-y)/P)
    // Clip by BOTH arms. Among wanted y+kP, at most two have their
    // partner outside [1,n] since 0<d<P and the arms are 2d apart.
    while (a<=b && c+a*P-d<1) saved.add(y+(a++)*P)
    while (a<=b && c+b*P+d>n) saved.add(y+(b--)*P)
    for (const k of [a,a+1]) {
      if (k>b) continue
      const q = Math.floor((b-k)/2)+1
      // Cover the q centers from both ends by power-of-two blocks.
      // The overlap writes identical signs. Within either block no
      // prior folded tip ever coincides with a later world hinge.
      let r=1
      while (2*r<=q) r*=2
      for (const start of q===r ? [k] : [k,k+2*(q-r)]) {
        const phase = centers(c+(start+r-1)*P,r,P)
        phase.push({h:phase.at(-1).h+d, left:true, sense:y>c ? 'M' : 'V'})
        backward.push(phase)
      }
    }
  }

  // Entry: P=2^(hi+1), with residues 0, ±2^lo and ±each checkpoint
  // already correctable. Exit: P=2^(lo+1) with the lower checkpoints
  // still available. Everything outside the induction set is optional.
  function visit(lo, hi, cache) {
    if (hi-lo===1) {
      // Reflect lower residues in P/4 to obtain their P/2 translates.
      // At P=4 the discarded ±1 also supply all odd residues.
      const c = P/4
      gain(c,0)
      for (const x of cache) { gain(c,x); gain(c,-x) }
      P/=2
      return
    }
    const mid = split(lo,hi)
    if (!Number.isInteger(mid)||mid<=lo||mid>=hi)throw new RangeError('invalid split')
    for (let x=2**lo; x<2**mid; x*=2) {
      gain(x,0)
      gain(-x,0)
    }
    visit(mid,hi,[...cache,2**lo])
    visit(lo,mid,cache)
  }
  visit(0,m-1,[])
  const plan = backward.reverse()
  for (const h of saved) plan.push([{h,left:true,sense:'M'}])
  return retarget(plan,goal)
}
