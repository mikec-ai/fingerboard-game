// Fixed periodic sign targets on the infinite integer strip. Coordinates
// start at 1. Reset before each phase, only straight crossings are written.
import {centers} from '../construction/rays.mjs'
import {grid,scheduleGrid} from '../construction/grid.mjs'
import {slotCount,slots} from '../construction/slots.mjs'
import {packet} from './packet.mjs'

const mod=(x,d)=>(x%d+d)%d
function validate(n,motif) {
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('invalid mark count')
  if(typeof motif!=='string'||!/^[MV]+$/.test(motif))throw new TypeError('expected M/V motif')
}

// A doubled odd motif exposes the two material parities separately.
export function classify(motif) {
  validate(0,motif)
  const expanded=motif.length%2?motif+motif:motif
  const p=expanded.length
  const sign=x=>expanded[mod(x-1,p)]
  const pair=[{},{}]
  for(let x=1;x<=p;x++)pair[x%2][sign(x)]=x
  const constant=pair.map(row=>row.M&&row.V?null:row.M?'M':'V')
  return {p,sign,constant,mixed:constant.every(x=>x===null),partner:x=>pair[x%2][sign(x)==='M'?'V':'M']}
}

// Lift independently solved subsequences via h -> i + step*(h-1).
// A nonzero residue cannot hit the sublattice under such reflections.
export function byResidue(n,motif,{strict=true,planner}={}) {
  validate(n,motif)
  const solve=planner??(strict?packet:grid)
  const out=[], {p,sign}=classify(motif), step=p/2
  for(let i=1;i<=Math.min(step,n);i++){
    const count=1+Math.floor((n-i)/step)
    const plan=solve(count,{first:sign(i),pleat:sign(i)!==sign(i+step)})
    for(const phase of plan)out.push(phase.map(t=>({...t,h:i+step*(t.h-1)})))
  }
  return out
}

// Consecutive gaps sum to U, all positive integers, strictly increasing.
// Passing from k to k-1 jumps increases even the smallest jump.
export function section(U,k) {
  const r=U%k
  return Array.from({length:k},(_,i)=>Math.floor(U/k)-k+1+2*i+Number(i>=k-r))
}

function stops(d,p,P,Q) {
  const xs=[d]
  for(let k=Q;k>=2;k--)
    for(const g of section(P/p,k))xs.push(xs.at(-1)+g*p)
  return xs
}

// Two parity blocks of centers, each covered from both ends with
// dyadic subblocks. Every block starts from flat. For each active x,
// d is chosen small so that x and x-2d demand opposite signs.
function accelerate(n,motif,seed,{binary=false}={}) {
  validate(n,motif)
  const {mixed,p,sign,partner}=classify(motif)
  if(!mixed && !seed)throw new RangeError('both parities must request both signs')
  const a=Math.max(2,Math.ceil(Math.log2(Math.max(1,n))))
  let maxQ=2
  if(!binary)while(4*maxQ*maxQ<=a)maxQ*=2
  const saved=new Set(), phases=[]
  const save=x=>{if(1<=x&&x<=n)saved.add(x)}
  let active=new Set(Array.from({length:p},(_,i)=>i)), P=p
  // Live errors are a subset of active classes modulo P plus saved sites.
  while(4*P<=n){
    const Q=P/p>=2*maxQ**3?maxQ:2, W=Q*P
    if(2*W>n)break
    const next=new Set()
    for(const x of active){
      const backed=seed && (x-seed)%2===0
      if(backed && mod(x-seed,p)===0) continue
      const d=mod((x-(backed?seed:partner(x)))/2,p/2)
      if(d===0||(!backed && sign(x)===sign(x-2*d)))throw new Error('bad pair')
      const c=mod(x-d,W), end=Math.floor((n+1-W-c)/W)
      const addresses=Q===2?[d,d+P]:stops(d,p,P,Q)
      const sense=sign(x)
      next.add(c)
      for(const k of [-1,0,end+1])if(k<1||k>end)
        for(let j=0;j<Q;j++)save(c+k*W+d+j*P)
      for(const k of [1,2]){
        if(k>end)continue
        const count=Math.floor((end-k)/2)+1
        let r=1
        while(2*r<=count)r*=2
        for(const start of r===count?[k]:[k,k+2*(count-r)]){
          const prep=centers(c+(start+r-1)*W,r,W)
          const B=prep.at(-1).h
          phases.push([...prep,...addresses.map(t=>({h:B+t,left:true,sense}))])
        }
      }
    }
    active=next
    P=W
  }
  for(const x of active)for(let h=x||P;h<=n;h+=P)save(h)
  for(const h of saved)phases.push([{h,left:true,sense:sign(h)}])
  return phases
}

export function mixedPlan(n,motif,options) {
  return accelerate(n,motif,null,options)
}

const seven={
  slotCount:m=>slotCount(m,7),
  slots:(m,handlers)=>slots(m,handlers,7)
}

// The base schedule uses a halving preparation followed by nondecreasing
// gaps. Subdivide tied sections using extra addresses at 1 modulo p.
// The two fresh arms there demand opposite signs. Each mandatory address
// keeps its world sign. Split the setup only if the section is too short.
export function clearPhase(phase,r,p,extra) {
  const lift=t=>({...t,h:r+(t.h-1)*p})
  let pivot=0, last=0, tie=false
  for(let i=1;i<phase.length;i++){
    const gap=phase[i].h-phase[i-1].h
    if(gap<last)pivot=i-1
    if(gap===last)tie=true
    last=gap
  }
  if(!tie)return [phase.map(lift)]
  const prefix=phase.slice(0,pivot+1).map(lift)
  const suffix=phase.slice(pivot+1)
  const plan=prefix.slice()
  let previous=0,h=prefix.at(-1).h
  for(let i=0;i<suffix.length;i++){
    const k=2*suffix.length-i
    const target=lift(suffix[i])
    const g=(target.h-h)/p
    const jumps=section(g,k)
    for(let j=0;j<k;j++){
      const delta=p*jumps[j]+Number(j===0)-Number(j===k-1)
      if(delta<=previous)return suffix.map(t=>[...prefix,lift(t)])
      previous=delta
      h+=delta
      plan.push({h,left:true,sense:j===k-1?target.sense:extra})
    }
    if(h!==target.h)throw new Error('misplaced mandatory address')
  }
  return [plan]
}

// A change of sign on one parity provides a midpoint r on the
// constant parity. The r-class is written last and can absorb mistakes
// during the main accelerated program.
export function seedPlan(n,motif,{wide=false,binary=false}={}) {
  validate(n,motif)
  const {p,sign,constant}=classify(motif)
  if(constant.filter(x=>x===null).length!==1)throw new RangeError('expected one mixed parity')
  let r=1
  while(r<=p && sign(r-1)===sign(r+1))r++
  if(r>p)throw new Error('missing transition')
  const head=accelerate(n,motif,r,{binary})
  if(r>n)return head
  const N=Math.floor((n-r)/p)+1
  const seed=scheduleGrid(N,seven,{first:sign(r),wide})
  for(const phase of seed) {
    for(const part of clearPhase(phase,r,p,sign(r+1)))head.push(part)
  }
  return head
}

export function periodic(n,motif,options={}) {
  validate(n,motif)
  const {constant,mixed}=classify(motif)
  if(mixed)return mixedPlan(n,motif,options)
  if(constant.includes(null))return seedPlan(n,motif,options)
  const solve=options.planner??(options.strict===false?grid:packet)
  return solve(n,{first:constant[1],pleat:constant[0]!==constant[1]})
}
