// Study 015. No-contact outer sweeps with a stationary grid. Refine
// that grid only once per chunk, carrying two representatives across the
// radix-3 part, then solving the same problem on a smaller quotient.
import {centers} from '../construction/rays.mjs'
import {retarget} from '../construction/sweep.mjs'
import {slots,slotCount} from '../construction/slots.mjs'

const mod = (x,m)=>(x%m+m)%m
const floor = (x,m)=>(x-mod(x,m))/m
const pow = e=>1n<<BigInt(e)
const order = (x,y)=>x<y?-1:x>y?1:0

// Required stops need not be multiples of S. Every inserted stop is.
// Distribute the excess over consecutive increasing integral gaps,
// putting the larger gaps and the fractional remainder at the end.
export function packetPath(stops,S) {
  const path=[]
  let last=0n,gap=0n
  function take(t) {
    if(t-last<=gap) throw new Error('non-increasing address gap')
    gap=t-last
    last=t
    path.push(t)
  }
  for(const t of stops) {
    if(t-last<=gap) return null
    const a=((last+gap)/S+1n)*S
    if(t-a<=a-last) { take(t); continue }
    take(a)
    const s=gap/S+1n, D=(t-a)/S
    let q=0n
    while((q+1n)*(2n*s+q)/2n<=D) ++q
    if(q) {
      const extra=D-q*(2n*s+q-1n)/2n
      for(let i=0n; i<q-1n; ++i) {
        const step=s+i+extra/q+(i>=q-extra%q ? 1n : 0n)
        take(last+step*S)
      }
    }
    take(t)
  }
  return path
}

// Known at entry: the old S-grid and 0, ±u mod Q, where
// Q=4·3^a·S and S=2^b·u. The outer period remains unchanged.
function carry(Q,S,u,gain) {
  // The old grid already supplies EVERY ternary axis. Only ±u
  // need the remaining lifts. 2(±Q/3) = ∓Q/3 mod Q.
  while(Q>4n*S) {
    const c=Q/3n
    for(const axis of [c,-c]) {
      gain(Q,axis,u)
      gain(Q,axis,-u)
    }
    Q/=3n
  }
  // ±S are also old grid sites, so halve once to 2S directly.
  gain(Q,S,u)
  gain(Q,S,-u)
}

// Base of the refinement recursion, S=4u and ±u known mod 8u.
function finish(u,gain) {
  const Q=8n*u, c=2n*u
  gain(Q,u,0n)
  gain(Q,-u,0n)
  gain(Q,c,u)
  gain(Q,c,-u)
}

const depth=12
function schedule(m,widths) {
  const b=widths[0]??Math.max(2,Math.floor(Math.log2(m)/12))
  if (!Number.isInteger(b) || b<2 || b>m || b>2 && b===m) {
    throw new RangeError('expected a decreasing sequence of chunk widths ending in 2')
  }
  const C=Math.ceil(m/b), K=BigInt(slotCount(C+1,depth))
  let L=1n, cap=1n
  while(L<2n*K+1n) L*=3n
  while(cap<pow(26)*K**5n*pow(b)) cap*=3n
  const child=b===2 ? null : schedule(b,widths.slice(1))
  if(b===2 && widths.length>1) throw new RangeError('unexpected widths after 2')
  const limit=child && child.limit>cap ? child.limit : cap
  return {b,C,L,cap,limit,child}
}

function compile(n,root,trial) {
  const N=BigInt(n)
  const saved=new Set(), backward=[]
  const save=h=>{if(1n<=h && h<=N) saved.add(Number(h))}
  function sweep(period,c,ds) {
    c=mod(c,period)
    // Full cells, including both arms. Mark the clipped edge targets
    // individually. Every block uses a power of two centers.
    const lo=1n, hi=floor(N+1n-period-c,period)
    for(const d of ds) {
      if(d<=0n || d>=period) throw new Error('invalid address')
      for(const i of [-1n,0n,hi+1n]) if(i<lo || i>hi) save(c+i*period+d)
    }
    for(const i of [lo,lo+1n]) {
      if(i>hi)continue
      const q=(hi-i)/2n+1n
      let r=1n
      while(2n*r<=q) r*=2n
      for(const k of r===q?[i]:[i,i+2n*(q-r)]) {
        const t=centers(Number(c+(k+r-1n)*period),Number(r),Number(period))
        const end=t.at(-1).h
        for(const d of ds) t.push({h:end+Number(d),left:true,sense:'M'})
        backward.push(t)
      }
    }
  }
  function gain(period,c,x) {
    const d=mod(c-x,period)
    if(d) sweep(period,c,[d])
  }

  let ok=true
  function solve({b,C,L,cap,child},unit,initial=false) {
    const M=b*C, R=trial<cap?trial:cap
    let S=pow(M)*unit, P=4n*L*R*pow(b)*S
    const active=[null,0]
    const tag=i=>BigInt(i)*R*pow(M+1)*unit
    const alias=(i,e)=>tag(i)+pow(e)*unit
    if(initial) {
      save(S)
      save(mod(alias(1,0),P))
      save(mod(-alias(1,0),P))
    }
    slots(C+1,{
      create(from,to,lo,hi) {
        if(!ok)return
        let x=alias(from,b*lo)
        for(let e=b*lo+1; e<=b*hi; ++e) {
          const y=alias(to,e)
          gain(P,x,2n*x-y)
          x=y
        }
        gain(P,0n,x)
        active.push(b*hi)
      },
      halve(top,level) {
        if(!ok)return
        const u=S/pow(b)
        if(u!==unit*pow(active[top]) || active[top]!==b*(level-2)) throw new Error('wrong active slot')
        for(let h=0;h<b;h++) {
          const c=P/4n, stops=[]
          for(let i=1;i<=top;i++) {
            const x=alias(i,active[i])
            stops.push(mod(c-x,P),mod(c+x,P))
          }
          stops.sort(order)
          if(P>N) {
            // At most one occurrence of each target. No path is required.
            for(const d of stops)save(mod(c+d,P))
          } else {
            const path=packetPath(stops,S)
            if(!path){ok=false;return}
            sweep(P,c,path)
          }
          P/=2n
        }
        gain(P,-tag(top)/2n,-alias(top,active[top]))
        gain(P,0n,u)
        carry(P,S,u,gain)
        // The old S-grid and ±u mod 2S supply every initial condition
        // of the smaller call. Its period is independent of this P.
        if(child) solve(child,u)
        else finish(u,gain)
        S=u
      },
      drop(){active.pop()}
    },depth)
  }
  solve(root,1n,true)
  if(!ok)return null
  const phases=backward.reverse()
  for(const h of saved) phases.push([{h,left:true,sense:'M'}])
  return phases
}

export function chunks(n,{wide=false,chunkBits=[],...goal}={}) {
  if(!Number.isSafeInteger(n)||n<0||n>2**50) throw new RangeError('invalid mark count')
  let m=2
  while(2**m<n) ++m
  // Optional smaller-scale tests can force e.g. [8,4,2] to exercise
  // multiple recursive calls on material still small enough to replay.
  const widths=Array.isArray(chunkBits)?chunkBits:[chunkBits]
  if(widths.some(b=>!Number.isInteger(b)||b<2||b>12)) throw new RangeError('invalid test width')
  const root=schedule(m,widths)
  for(let R=1n; ;R*=3n) {
    if(wide && R<root.limit)continue
    const plan=compile(n,root,R)
    if(plan)return retarget(plan,goal)
    if(R>=root.limit) throw new Error('guaranteed spacing failed')
  }
}
