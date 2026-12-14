// Backward synthesis. Only the returned hinges use Number. Periods and
// virtual checkpoint representatives can be much larger than the strip.
import {gridBuilder} from './grid-program.mjs'
import {slots,slotCount} from './slots.mjs'

const mod = (x,m) => (x%m+m)%m
const floor = (x,m) => (x-mod(x,m))/m
const ceil = (x,m) => -floor(-x,m)
const pow = k => 1n<<BigInt(k)
const ascending = (a,b) => a<b?-1:a>b?1:0

// Connect arbitrary mandatory stops with legal stops on w/2 + w Z.
// A null result rejects a trial spacing BEFORE any program is returned.
// At the proved separation the incoming gap grows by <4w per segment.
export function interpolate(stops,w) {
  const path=[]
  let last=0n, gap=0n
  function take(x) {
    if (x<=last || x-last<gap) throw new Error('invalid interpolant')
    path.push(x)
    gap=x-last
    last=x
  }
  for(const t of stops) {
    if(t-last<gap) return null
    const a=last+gap+mod(w/2n-last-gap,w)
    if(a>=t || t-a < ceil(a-last,w)*w) { take(t); continue }
    take(a)
    const D=t-a, s=ceil(gap,w), q=D/(s*w)
    // q intervals left. Share the integer part equally, longer
    // gaps last. Put the fractional remainder onto the last one.
    const base=D/w/q, count=D/w%q
    for(let i=0n;i<q-1n;i++) take(last+(base+(i>=q-count?1n:0n))*w)
    take(t)
  }
  return path
}

function compile(n,m,K,R,trial,visit,goal) {
  const L=BigInt(2*K+1), M=L*R, N=BigInt(n)
  const {save,path,pack,finish}=gridBuilder(N,goal), active=[null,0]
  let S=pow(m), P=M*S, valid=true
  const normalize=x=>mod(x,P)
  const alias=(slot,e)=>normalize(BigInt(slot)*R*pow(m)+pow(e))
  // Every arm source c-d modulo P is already covered by the suffix.
  // All newer wrong writes are on those sources or the axes c mod P.
  function sweep(c,ds) {
    if(!ds.length)return
    c=normalize(c)
    const lo=ceil(P-c,P), hi=floor(N+1n-P-c,P)
    const edges=[-1n,0n,hi+1n].filter(k=>k<lo||k>hi).map(k=>c+k*P)
    for(const d of ds) {
      if(d<=0n || d>=P)throw new Error('bad address')
      // Only centers bordering the full cells can lose a desired arm.
      for(const base of edges)save(base+d)
    }
    if(hi<lo)return
    const stop=path(ds)
    for(const k of [lo,lo+1n]){
      if(k>hi)continue
      const q=(hi-k)/2n+1n
      let r=1n
      while(2n*r<=q) r*=2n
      for(const start of r===q?[k]:[k,k+2n*(q-r)]){
        pack(Number(c+(start+r-1n)*P),Number(r),Number(P),stop,ds.length)
      }
    }
  }
  function gain(c,x) {
    const d=normalize(c-x)
    if(d) sweep(c,[d])
  }
  // An arbitrary grid shift of a reflected checkpoint, preserving sign
  // of its perturbation by choosing which signed alias supplies x.
  function reflectTo(y,x) {
    if((x+y)%S) throw new Error('unavailable midpoint')
    const z=mod((x+y)/S*((M+1n)/2n),M)*S
    gain(z,x)
  }
  function pair(y) {gain(0n,y)}

  // Initial grid and slot 1. P>=n, so each class costs at most one site.
  save(S)
  const initial=alias(1,0)
  save(initial);save(P-initial)
  visit(m,{
    create(from,to,lo,hi) {
      if(!valid)return
      let x=alias(from,lo)
      for(let e=lo+1;e<=hi;e++){
        const y=alias(to,e)
        gain(x,2n*x-y) // 2x-y is on the known grid.
        x=y
      }
      pair(x)
      active.push(hi)
    },
    halve(slot,l) {
      if(!valid)return
      if(S!==pow(l)||active[slot]!==l-2)throw new Error('checkpoint mismatch')
      const c=P/4n, x=alias(slot,l-2)
      reflectTo(c,(c+x)%S===0n?x:-x)
      pair(c)
      // Every source is a grid point. The targets cover the missing
      // translate of the grid, so the new spacing is S/2.
      const ds=[]
      for(let d=c%S;d<P;d+=S)ds.push(d)
      sweep(c,ds)
      // Copy all retained signed slots by P/2 using ONE prepared path.
      const stops=[]
      for(let i=1;i<slot;i++){
        const z=alias(i,active[i])
        stops.push(normalize(c-z),normalize(c+z))
      }
      stops.sort(ascending)
      // Try a few short paths at tighter spacings. The guaranteed
      // construction needs one path even for arbitrarily many slots.
      let todo=stops
      for(let pass=0;todo.length && pass<(trial?4:1);pass++) {
        const path=interpolate(todo,S/2n)
        if(path){sweep(c,path);todo=[];break}
        if(!trial) break
        let last=0n,gap=0n
        const next=[],used=[]
        for(const d of todo) {
          if(d-last<gap)next.push(d)
          else {used.push(d);gap=d-last;last=d}
        }
        sweep(c,used)
        todo=next
      }
      if(todo.length){valid=false;return}
      S/=2n; P/=2n
    },
    drop(){active.pop()}
  })
  if(!valid)return null
  // At the last level ±c were ±M modulo 4M, hence M modulo 2M.
  // All even classes are known. Reflect the known odd to each other odd.
  for(let y=1n;y<P;y+=2n) reflectTo(y,M)
  return finish()
}

const standard={slotCount,slots}

// Explicitly request a replayable, indexed stream at every size.
export function gridProgram(n,goal={}) {
  return build(n,standard,goal)
}

export function grid(n,goal={}) {
  return scheduleGrid(n,standard,goal)
}

// Practical plans retain the historical mutable array interface. Beyond
// four million turns even a single fully expanded array can exhaust RAM.
export function scheduleGrid(n,traversal,goal={}) {
  const plan=build(n,traversal,goal)
  return plan.cost<=2**22 ? Array.from(plan) : plan
}

// The caller supplies a traversal respecting slots.mjs and its live bound.
function build(n,traversal,{wide=false,...goal}={}) {
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('invalid mark count')
  let m=2
  while(2**m<n)m++
  const K=traversal.slotCount(m)
  const limit=2n*(8n*BigInt(K)+4n)**2n+1n
  // Smaller spacings often admit the same paths. Only the final
  // successful plan is charged. wide=true forces the proof parameters.
  if(!wide) for(let r=1n;r<limit;r=2n*r+1n){
    const p=compile(n,m,K,r,true,traversal.slots,goal)
    if(p)return p
  }
  const p=compile(n,m,K,limit,false,traversal.slots,goal)
  if(!p)throw new Error('guaranteed spacing failed')
  return p
}
