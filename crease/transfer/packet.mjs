// Study 015. All layers, no previous tip at a hinge, complete resets.
// One representative per retained power. Regenerate missing negatives
// together, then exploit the two opposite axes to pack twice as tightly.
import {centers} from '../construction/rays.mjs'
import {retarget} from '../construction/sweep.mjs'

const turns = phases => phases.reduce((sum,phase)=>sum+phase.length,0)

// All residues below are relative to origin modulo P. An axis c and each
// x are already solved by the suffix. Prepend the gain 2c-x. "paired"
// requires c+P/2 to be solved too, allowing cells of half the usual size.
function prepare(n, origin, P, c, sources, paired, saved) {
  const pitch = paired ? P/2 : P
  const step = paired ? 1 : 2
  const axis = origin+c
  const targets = sources.map(x=>origin+2*c-x)
  const distances = sources.map(x=>Math.abs(c-x))
  let gap=0, d=0
  for (const next of distances) {
    if (next>=pitch || next-d<=gap) throw new Error('invalid no-contact sweep')
    gap=next-d
    d=next
  }

  // Clip by the extreme arms. Any intended gain outside these complete
  // blocks but inside the material receives a final individual repair.
  const first = Math.ceil((1+d-axis)/P)
  const last = Math.floor((n-d-axis)/P)
  const sites = [], phases = []
  for (const y of targets) {
    const lo=Math.ceil((1-y)/P), hi=Math.floor((n-y)/P)
    for (let i=lo; i<first && i<=hi; ++i) sites.push(y+i*P)
    for (let i=hi; i>last && i>=first && i>=lo; --i) sites.push(y+i*P)
  }

  function block(start, length, fresh) {
    const phase = centers(axis+start*P+(length-1)*pitch,length,pitch)
    if (phase.length+sources.length >= fresh*sources.length) {
      // Only enumerate the fresh tail if it is no dearer than the block.
      for (let j=length-fresh; j<length; ++j) {
        for (const y of targets) sites.push(y+(start+j*step)*P)
      }
      return
    }
    const B = phase.at(-1).h
    distances.forEach((a,j)=>{
      phase.push({h:B+a,left:true,sense:c>sources[j]?'M':'V'})
    })
    phases.push(phase)
  }

  for (let i=first; i<first+step && i<=last; ++i) {
    const q = Math.floor((last-i)/step)+1
    let r=1
    while (2*r<=q) r*=2
    block(i,r,r)
    if (r===q) continue
    // Smallest dyadic block covering the remainder. Overlap is harmless.
    let tail=1
    while (tail<q-r) tail*=2
    block(i+(q-tail)*step,tail,q-r)
  }
  return {phases,sites,cost:turns(phases)+sites.filter(h=>!saved.has(h)).length}
}

// On 2^k-1 equally spaced sites, a dyadic phase leaves wrong exactly
// the indices 2^j*(1+4i), j<k-1, numbered from 1. Each such progression
// has power-of-two length. Recurse on those sparse lists independently.
// The same helper accepts arbitrary lengths by joining dyadic chunks.
function chunks(n, visit) {
  let width=2, prev=2, fib=3
  while(width*2<=n+1) {
    width*=2
    const next=fib+prev
    prev=fib
    fib=next
  }
  let offset=0
  while(width>=2) {
    while(n-offset>=width-1) {
      visit(offset,width,fib-2)
      offset+=width-1
    }
    width/=2
    const next=fib-prev
    fib=prev
    prev=next
  }
}

function repair(phases,start,n,stride=1) {
  chunks(n,(offset,width)=>{
    const base=start+(offset-1)*stride
    const phase=[]
    for(let d=width/2; d>=1; d/=2) {
      phase.push({h:base+(width-d)*stride,left:true,sense:'M'})
    }
    phases.push(phase)
    for(let t=1; t<width/2; t*=2) {
      repair(phases,base+t*stride,width/(4*t),4*t*stride)
    }
  })
}

export function packet(n, goal={}) {
  if (!Number.isSafeInteger(n) || n<0 || n>2**50) throw new RangeError('invalid mark count')
  let m=2, P=4
  while (P<n) { P*=2; ++m }
  // The alternating binary expansion of one third leaves room on both
  // sides of the origin at every scale, especially on dyadic lengths.
  const origin = Math.floor(P/3)
  const saved = new Set([origin,origin+1].filter(h=>h<=n))
  const backward = []

  function gain(c, sources, paired=false) {
    let best = prepare(n,origin,P,c,sources,paired,saved)
    if (paired && sources.length===1) {
      // Either axis gives the same target modulo P. The shorter program
      // can depend on which end of the strip clips an arm.
      const alternate = c+Math.sign(sources[0]-c)*P/2
      const other = prepare(n,origin,P,alternate,sources,true,saved)
      if (other.cost<best.cost) best=other
    }
    backward.push(...best.phases)
    for (const h of best.sites) saved.add(h)
  }

  // Entry: P=2^(hi+1), with 0, 2^lo and the smaller checkpoints known.
  // Exit: P=2^(lo+1), with 0 and the smaller checkpoints still known.
  function visit(lo,hi,cache) {
    if (hi-lo===1) {
      const c=P/4
      const isolated=cache.filter(x=>!cache.includes(x/2))
      // Use strictly increasing gaps. Omitting powers with a
      // retained predecessor keeps 1,2 out of the same address path.
      if (c===2) gain(0,[2])
      else gain(0,[...isolated,c])
      // Both c and -c are now known. Reflect 0, gaining P/2.
      gain(c,[0],true)
      if (c===2) gain(0,[1],true)
      for (const x of cache) {
        // Gain P/2+x from -x or from the already translated x/2.
        if (cache.includes(x/2)) gain(x/2+P/2,[P/2],true)
        else gain(c,[-x],true)
      }
      P/=2
      return
    }
    const mid=lo+Math.max(1,Math.floor(2*(hi-lo)/5))
    for (let x=2**lo; x<2**mid; x*=2) gain(x,[0])
    visit(mid,hi,[...cache,2**lo])
    visit(lo,mid,cache)
  }

  visit(0,m-1,[])
  // The final c=1 step supplies both odd classes modulo 4.
  const phases=backward.reverse()
  for (const h of saved) phases.push([{h,left:true,sense:'M'}])
  // Compare the whole-strip base case symbolically. Do not instantiate
  // a long alternative just to count it.
  let fallback=0
  chunks(n,(_,__,cost)=>fallback+=cost)
  if(fallback<turns(phases)) {
    phases.length=0
    repair(phases,1,n)
  }
  return retarget(phases,goal)
}
