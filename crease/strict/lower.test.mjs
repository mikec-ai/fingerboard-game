// Challenge the additive conclusion directly, without reconstructing
// the light-edge tree. A proposed relation has u and p known, so there
// are only two possible choices for the third old point.
import {test} from 'node:test'
import assert from 'node:assert/strict'
import {replay} from '../construction/verify.mjs'
import {auditTips} from '../transfer/tips.mjs'

function separated(distances){
  let next=1,total=0
  for(const d of distances.sort((a,b)=>a-b)){
    if(d>=next){total++;next=2*d}
  }
  return total
}

function challenge(n,X,b,r,L){
  const old=new Set(X),count=new Uint32Array(n)
  for(const c of X)for(const d of X)if(c>d)count[c-d]++
  let passed=0
  for(const p of X){
    const direct=[],mirror=[]
    for(const u of X){
      const t=b-2*u
      if(!t||u===p||Math.abs(t)>=n||count[Math.abs(t)]<r)continue
      if((p+t!==u&&old.has(p+t))||(p-t!==u&&old.has(p-t))){
        direct.push(Math.abs(p-u))
        mirror.push(Math.abs(p-(b-u)))
      }
    }
    if(direct.length>=L && 4*Math.max(separated(direct),separated(mirror))>=L)passed++
  }
  return passed
}

function bound(k,r,L){
  let total=0,v=1
  for(let j=1;j<=L;j++){v=v*(k-j+1)/j;total+=v}
  return r*total
}

function verify(n,phase,tests){
  const {word,trace}=replay(n,[phase],{trace:true,effective:true})
  const {contactTurns,word:stackWord}=auditTips(n,[phase])
  assert.equal(word,stackWord)
  const h=trace[0].sites[0]
  const X=trace.slice(1).flatMap(frame=>frame.sites.filter(x=>word[x-1]==='V'))
  const results=tests.map(([r,L])=>{
    const have=challenge(n,X,2*h,r,L), floor=X.length-bound(phase.length,r,L)
    assert.ok(have>=floor)
    return {r,L,floor,have}
  })
  return {size:X.length,results,contactTurns}
}

test('difference witnesses in strict and carried phases, both signs and moving sides',()=>{
  const n=2047,tests=[[1,1],[2,2],[3,3],[1,4],[9,2]]
  for(const mask of [0,143,2047]){
    let h=1024
    const phase=[]
    for(let i=0,d=512;d>=0.5;i++,d/=2){
      const left=Boolean(mask&(1<<i))
      phase.push({h,left,sense:mask&(1<<(10-i))?'M':'V'})
      h+=left?d:-d
    }
    const {size,results,contactTurns}=verify(n,phase,tests)
    assert.equal(size,1023)
    assert.equal(contactTurns,0)
    assert.ok(results.every(t=>t.floor>0))
    if(!mask)console.log('Direct additive tests',results)
  }
  // A repeated stop gap touches an old tip. The additive bound survives.
  const hinges=[1024,1536,1792,1920,1984,2016,2032,2036,2040]
  const carried=verify(n,hinges.map(h=>({h,left:true,sense:'M'})),[[1,1],[1,2],[2,2]])
  assert.ok(carried.contactTurns>0)
  assert.ok(carried.results.every(t=>t.floor>0))
})

test('abundant repeated differences alone cannot replace the axis condition',()=>{
  const X=Array.from({length:256},(_,i)=>4*i+4)
  // A 256-term progression supplies many disjoint pairs at difference 4.
  // But with b=1026 no such difference, or any other, equals b-2u.
  assert.equal(challenge(1030,X,1026,1,1),0)
  assert.ok(challenge(1030,X,1024,64,4)>200)
})

test('short Fibonacci carrier and a high enough rank to force two distinct scales',()=>{
  const F=[0,1]
  while(F.length<=16)F.push(F.at(-1)+F.at(-2))
  const gaps=[]
  for(let i=15;i>=7;i-=2)gaps.push(2*F[i],F[i+1])
  let t=1+gaps.reduce((s,v)=>s+v,0)
  const n=2*t-1
  const carrier=[t,...gaps.map(d=>t+=d)].map(h=>({h,left:true,sense:'M'}))
  const fib=verify(n,carrier,[[1,2],[2,2],[1,3]])
  assert.equal(fib.size,314)
  assert.equal(fib.contactTurns,0)
  assert.ok(fib.results.every(t=>t.floor>0))
  const big=verify(4095,Array.from({length:12},(_,i)=>({
    h:4096-2**(11-i),left:true,sense:'M'
  })),[[1,5]])
  assert.equal(big.results[0].floor,462)
  console.log('Carrier and two-scale checks',fib.results,big.results)
})
