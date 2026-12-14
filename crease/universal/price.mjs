// Carried tips, complete resets. Compile backward around a moving center.
// Descriptors hold arithmetic runs of addresses. No material array, Set
// of edge repairs, or expanded sequence of long sweeps is needed to count.
import {centers} from '../construction/rays.mjs'
const mod=(x,y)=>(x%y+y)%y
const floor=(x,y)=>(x-mod(x,y))/y
const ceil=(x,y)=>-floor(-x,y)
const two=e=>1n<<BigInt(e)
const order=(x,y)=>x<y?-1:x>y?1:0
const near=(x,P)=>mod(x+P/2n,P)-P/2n
const abs=x=>x<0n?-x:x
const arm=x=>({d:abs(x),right:x>0n})

// A sweep run starts at distance d with the specified right-arm request.
// Only the dense grid alternates. Other repeated jumps are harmless fillers.
function run(d,right=true,step=0n,count=1n,alternate=false){
  return {d,right,step,count,alternate}
}
function targets(arms){
  return arms.map(({d,right})=>({first:right?d:-d,step:0n,count:1n}))
}

// Between mandatory stops only use a fixed lattice shift + w Z. This is
// Grid's interpolation with a positive first jump, generalized to shift 0.
// Arithmetic runs permit counting without allocating any filler addresses.
export function pricePath(requests,w,shift){
  const path=[]
  let last=0n,g=0n
  function take(d,right=true,step=0n,count=1n){
    if(!count)return
    const gap=d-last
    if(gap<g||gap<=0n||count>1n&&step<gap) throw new Error('invalid interpolant')
    path.push(run(d,right,step,count))
    g=count===1n?gap:step
    last=d+(count-1n)*step
  }
  for(const {d,right} of requests){
    if(d<=last||d-last<g)return null
    const start=last+(g||1n)
    const h=start+mod(shift-start,w)
    const s=ceil(h-last,w)
    const D=d-h
    if(D>=s*w){
      take(h)
      const q=D/(s*w), base=D/w/q, r=D/w%q
      const n=q-r-(r?0n:1n)
      take(last+base*w,true,base*w,n)
      if(r)take(last+(base+1n)*w,true,(base+1n)*w,r-1n)
    }
    take(d,right)
  }
  return path
}

// Intervals of powers are traversed from high to low. Both endpoints
// of the next child are already on the stack before its first descent.
function subdivision(a,b,handlers){
  function visit(lo,hi,consumed){
    if(!consumed)handlers.halve(hi-1)
    if(hi-lo===1)return
    const width=Math.ceil((hi-lo)/b), count=Math.ceil((hi-lo)/width)
    handlers.start?.()
    for(let i=lo+1;i<hi-1;i++){
      const r=(i-lo)%width
      handlers.double(i,r===0||r===width-1)
    }
    for(let i=count-1;i>=0;i--){
      const start=lo+i*width
      visit(start,Math.min(hi,start+width),i===count-1)
    }
  }
  visit(0,a-1,false)
}

export function priceShape(a){
  if(!Number.isInteger(a)||a<2)throw new RangeError('exponent')
  let b=1
  while(b**4<a-1)b++
  // Bound the actual peak including both endpoints for each child.
  let K=a===2?1:2, live=K, moved=0, weighted=0,l=a
  subdivision(a,b,{
    halve(e){l=e+2;live--},
    double(e,keep){
      moved++
      weighted+=a-l
      if(keep)K=Math.max(K,++live)
    }
  })
  if(live||K>2+8*b)throw new Error('bad peak')
  const L=12n*BigInt(K)+1n
  const wide=2n*(8n*BigInt(K)+4n)**2n+1n
  return {a,b,K,L,wide,moved,weighted}
}

function compile(n,shape,R,plain=false){
  const {a,b,K,L}=shape
  const N=BigInt(n), J=plain?1n:L*R, unit=plain?0n:R*two(a)
  const phases=[]
  let price=0n,singles=0n,stems=0,paired=0,halves=0
  function correct(first,step=0n,count=1n){
    if(count<=0n)return
    if(step<0n){first+=step*(count-1n);step=-step}
    const lo=step?ceil(1n-first,step):0n,hi=step?floor(N-first,step):0n
    const begin=lo<0n?0n:lo,end=hi>=count?count-1n:hi
    if(first>N||first+step*(count-1n)<1n||end<begin)return
    phases.push({first,step,count:end-begin+1n,offset:begin})
    singles+=end-begin+1n
    price+=end-begin+1n
  }
  function batch(c,pitch,path,needed){
    if(!path.length)return
    const last=path.at(-1),D=last.d+(last.count-1n)*last.step
    const Q=2n*pitch
    if(D>=pitch)throw new Error('address beyond cell')
    c=mod(c,Q)
    const lo=ceil(1n+D-c,Q),hi=floor(N-D-c,Q)
    for(const k of lo-1n===hi+1n?[lo-1n]:[lo-1n,hi+1n]){
      for(const {first,step,count} of needed)correct(c+k*Q+first,step,count)
    }
    if(lo>hi)return
    const q=Number(hi-lo+1n)
    const start=Number(c+(lo+hi)*pitch)
    const prep=centers(start,q,Number(pitch))
    phases.push({prep,path})
    stems++
    price+=BigInt(prep.length)+path.reduce((s,t)=>s+t.count,0n)
  }
  function unpaired(c,P,path,needed){
    batch(c,P,path,needed)
    batch(c+P,P,path,needed)
  }

  // At a retained exponent e the tag is rank*unit. The rank list
  // increases with e and never exceeds 6K. Carry a single sign only.
  const live=[{rank:0n,e:0}]
  if(a>2)live.push({rank:1n,e:a-2})
  const value=r=>r.rank*unit+two(r.e)
  let S=two(a),P=J*S
  correct(S)
  for(const row of live)correct(mod(value(row),P))
  let current
  function halve(e){
    const top=live.pop()
    if(!top||top.e!==e)throw new Error('wrong endpoint')
    S=two(e+2);P=J*S
    const x=mod(value(top),P)
    const G=mod(x+(J%4n===1n?-P/4n:P/4n),P)
    if(G%S)throw new Error('axis missed the grid')
    const first=[...live,top].map(r=>arm(plain?-value(r):mod(G-value(r),P))).sort((u,v)=>order(u.d,v.d))
    const path=pricePath(first,S,0n)
    if(!path)throw retry
    unpaired(G,P,path,targets(first))

    // Reflect grid sources at the two paired axes x,x+P/2. In one
    // preparation the right and left targets alternate with distance.
    const grid=[run(S/4n,true,S/2n,J,true)]
    batch(x,P/2n,grid,[{first:S/4n,step:S,count:(J+1n)/2n},
                       {first:-3n*S/4n,step:-S,count:(J-1n)/2n}])
    const second=live.map(r=>arm(near(value(r)+P/2n-x,P))).sort((u,v)=>order(u.d,v.d))
    if(plain){
      for(const target of second)batch(x,P/2n,[run(target.d,target.right)],targets([target]))
    }else{
      const carry=pricePath(second,S/2n,S/4n)
      if(!carry)throw retry
      batch(x,P/2n,carry,targets(second))
    }
    current=live.at(-1)
    halves++
    if(e===0){
      // Every even class and one odd class modulo H=2J are known.
      const H=P/2n
      let count=1n
      while(count<J){
        const q=count<J-count?count:J-count
        const axis=x+2n*count-1n
        const needs=[{first:1n,step:2n,count:q}]
        unpaired(axis,H,[run(1n,true,2n,q)],needs)
        count+=q
      }
    }
  }
  function double(e,keep){
    if(!current||current.e+1!==e)throw new Error('missing start')
    let rank=current.rank
    if(keep){
      let j=1n
      while(j<=6n&&7n*abs(near(j*unit,P))>P)j++
      if(j>6n)throw new Error('Dirichlet step missing')
      rank+=j
    }
    if(rank>6n*BigInt(K))throw new Error('rank overflow')
    const next={e,rank}
    const x=value(current), y=value(next)
    const d=near(y-x,P)
    if(d===0n||6n*abs(d)>P)throw new Error('missed small gap')
    const pair=[arm(d),arm(near(d+P/2n,P))]
    batch(x,P/2n,pair.map(u=>run(u.d,u.right)),targets(pair))
    current=next
    if(keep)live.push(next)
    paired++
  }
  const retry={}
  try{subdivision(a,b,{halve,double,start(){current=live.at(-1)}})}catch(e){if(e===retry)return null;throw e}
  if(live.length||halves!==a-1)throw new Error('incomplete descent')
  return {phases,price,singles,stems,paired,J}
}

// Compile a compact plan. Its iterator streams individual turns and a
// null after every phase. Use .arrays() only on small outputs.
export function priceProgram(n,{wide=false,adaptive=true,first='M',pleat=false}={}){
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('mark count')
  if(!['M','V'].includes(first)||typeof pleat!=='boolean')throw new TypeError('goal')
  let a=2
  while(2**a<n)a++
  const shape=priceShape(a)
  let result,R=wide?shape.wide:1n
  for(;;){
    result=compile(n,shape,R)
    if(result)break
    if(R===shape.wide)throw new Error('guaranteed spacing failed')
    R=R*2n+1n
    if(R>shape.wide)R=shape.wide
  }
  // A narrow untagged variant avoids the large finite-scale constants.
  // It repeats carry setups, so keep it only when explicitly cheaper.
  if(!wide&&adaptive){
    const plain=compile(n,shape,1n,true)
    if(plain.price<result.price){result=plain;R=1n}
  }
  const {phases,price,singles,stems,paired,J}=result
  function turn(h,right){
    return {h,left:true,sense:(first==='V')!==(pleat&&h%2===0)?(right?'V':'M'):(right?'M':'V')}
  }
  function* stream(){
    for(let k=phases.length-1;k>=0;k--){
      const ph=phases[k]
      if(ph.prep){
        for(const t of ph.prep)yield turn(t.h,true)
        const B=ph.prep.at(-1).h
        for(const {d,right,step,count,alternate} of ph.path){
          for(let i=0n;i<count;i++)yield turn(B+Number(d+i*step),right!==(alternate&&i%2n===1n))
        }
        yield null
      }else{
        for(let i=0n;i<ph.count;i++){
          yield turn(Number(ph.first+(ph.offset+i)*ph.step),true)
          yield null
        }
      }
    }
  }
  function arrays(cap=1000000){
    if(price>BigInt(cap))throw new RangeError('use the turn iterator or set a materialization budget')
    const out=[]
    let phase=[]
    for(const t of stream()){
      if(!t){out.push(phase);phase=[]}
      else phase.push(t)
    }
    return out
  }
  return {price,singles,stems,paired,J,R,shape,arrays,[Symbol.iterator]:stream}
}
