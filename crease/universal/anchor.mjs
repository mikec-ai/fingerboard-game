// One live residue class, regardless of how long the repeating word is.
// All programs are forward lists of fixed-world turns separated by resets.
import {centers} from '../construction/rays.mjs'
import {classify,section} from '../transfer/periodic.mjs'
import {packet} from '../transfer/packet.mjs'

const mod=(x,m)=>(x%m+m)%m
export const cost=plan=>plan.reduce((s,row)=>s+row.length,0)
const turn=(h,sense)=>({h,left:true,sense})

// Each entry describes one radius. Requested arms must be covered,
// auxiliary arms must be harmless. Pay for clipped requests at the end.
function cover(n,c,W,arms,parities,sign){
  const D=arms.at(-1).d
  const plan=[], save=new Set()
  for(let j=0;j<parities;j++){
    const origin=c+j*W, step=2*W
    const lo=Math.ceil((1+D-origin)/step), hi=Math.floor((n-D-origin)/step)
    for(const i of [lo-1,hi+1])for(const {d,side} of arms){
      for(const dir of side===0?[1,-1]:side?[side]:[]){
        const y=origin+i*step+dir*d
        if(y>=1&&y<=n)save.add(y)
      }
    }
    if(lo>hi)continue
    let q=1
    while(2*q<=hi-lo+1)q*=2
    for(const i of new Set([lo,hi+1-q])){
      const prep=centers(origin+(2*i+q-1)*W,q,W)
      const B=prep.at(-1).h
      plan.push([...prep,...arms.map(({d})=>turn(B+d,sign(c+d)))])
    }
  }
  return {plan,save,price:cost(plan)+save.size}
}

// Partition would suffice. Overlaps here are safe. Row i covers
// [2i(i-1),2i(i+1)) and differences within a column strictly increase.
export function chains(k){
  const N=Math.ceil(Math.sqrt(k))
  const out=[]
  for(let v=0;v<4*N;v++){
    const path=[]
    for(let i=1;;i++){
      const d=2*i*(i-1)+Math.floor(i*v/N)
      if(d>k)break
      if(d>0)path.push(d)
    }
    if(path.length)out.push(path)
  }
  return out
}

function setup(n,r,p,sign,append){
  // Work backwards. The suffix first owns r, then [r-1,r+1].
  const back=[cover(n,r,p,[{d:1,side:0}],2,sign)]
  for(let known=3;known<p;){
    const k=Math.min(known-1,p-known)
    const pieces=chains(k)
    const paths=pieces.length<k?pieces:Array.from({length:k},(_,i)=>[i+1])
    for(const path of paths)back.push(cover(n,r+known-2,p,path.map(d=>({d,side:1})),2,sign))
    known+=k
  }
  for(const item of back.reverse())append(item)
}

// Split a segment into almost equal, strictly growing jumps. All
// intermediate stops must lie in residue d0. Return null on a failed trial.
function split(u,v,d0,p,k){
  if(k===1)return [v]
  const start=u+mod(d0-u,p), end=v-mod(v-d0,p)
  if(end-start<k*k*p)return null
  const out=[]
  let x=start
  for(const step of section((end-start)/p,k)){
    x+=step*p
    out.push(x)
  }
  out[k-1]=v
  return out
}

// One list spaced 2W apart. Both arms help cover the old class.
// Work backwards to minimize local subdivision counts. The proof
// policy uses predetermined counts and an explicit spacing condition.
export function bridge(P,Q,p,d0,guaranteed=false){
  const d=d0+p*Math.round((P/4-d0)/p)
  if(d<=0||2*d>=P)return null
  const required=[]
  for(let i=0;i<Q;i++)required.push({d:i*P+d,side:1},{d:(i+1)*P-d,side:-1})
  let bound=Infinity
  const parts=[]
  for(let i=required.length-1;i>=0;i--){
    const v=required[i].d, u=i?required[i-1].d:0
    let k=guaranteed?(i===0?4*Q+2:2*Q+1-i):1
    for(;;k++){
      const path=split(u,v,d0,p,k)
      if(!path)return null
      if(v-(path.at(-2)??u)>=bound){
        if(guaranteed)return null
        continue
      }
      bound=path[0]-u
      parts.push(path.map((d,j)=>j<k-1?{d}:required[i]))
      break
    }
  }
  return {d,arms:parts.reverse().flat()}
}

function accelerated(n,r,p,sign,append,proof){
  const a=Math.max(2,Math.ceil(Math.log2(n)))
  let radix=2
  while(2*radix*Math.log2(a)<=Math.sqrt(a))radix*=2
  let x=r,P=p
  while(4*P<=n){
    let d0=1
    while(d0<p&&sign(x-2*d0)===sign(x))d0++
    if(d0===p)throw new Error('missing opposite partner')
    const candidates=[]
    function offer(Q,{d,arms},lists){
      const W=Q*P, c=mod(x-d,W), batch=cover(n,c,W,arms,lists,sign)
      candidates.push({c,W,batch,rate:batch.price/Math.log2(Q)})
    }
    if(!proof||P/p<4096*radix**3)
      offer(2,{d:d0,arms:[{d:d0,side:1},{d:d0+P,side:1}]},2)
    if(proof){
      if(!candidates.length)offer(radix,bridge(P,radix,p,d0,true),1)
    }else{
      for(let Q=2;Q<=8&&Q*P<=n;Q*=2){
        const row=bridge(P,Q,p,d0)
        if(row)offer(Q,row,1)
      }
    }
    const {c,W,batch,rate}=candidates.sort((a,b)=>a.rate-b.rate)[0]
    if(rate>=Math.ceil(n/P))break
    append(batch)
    P=W
    x=c
  }
  return {x,P}
}

export function anchor(n,motif,{proof=false}={}){
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('invalid mark count')
  const {mixed,constant,sign}=classify(motif)
  if(!constant.includes(null))return packet(n,{first:sign(1),pleat:sign(2)!==sign(1)})
  if(n===0)return []
  const p=motif.length
  let r=1
  while(sign(r-1)===sign(r+1))r++
  const out=[], fixes=new Set()
  function append({plan,save}){
    for(const phase of plan)out.push(phase)
    for(const t of save)fixes.add(t)
  }
  setup(n,r,p,sign,append)
  if(mixed){
    const {x,P}=accelerated(n,r,p,sign,append,proof)
    for(let i=x||P;i<=n;i+=P)fixes.add(i)
  }else if(r<=n){
    const sub=packet(1+Math.floor((n-r)/p),{first:sign(r)})
    for(const phase of sub)out.push(phase.map(t=>({...t,h:r+p*(t.h-1)})))
  }
  for(const i of fixes)out.push([turn(i,sign(i))])
  return out
}
