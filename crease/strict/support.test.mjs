import test from 'node:test'
import assert from 'node:assert/strict'
import {support,expose,concentrate,sites} from './support.mjs'
import {packet} from '../transfer/packet.mjs'
import {chunks} from '../transfer/packet-chunks.mjs'
import {auditTips} from '../transfer/tips.mjs'

function naive(n,points,k,U){
  let best=0
  for(let p=Math.ceil((n+1)/(k*U));p<=n+1;p++){
    const bins=Array(p).fill(0)
    for(const x of points)bins[x%p]++
    const hits=bins.sort((x,y)=>y-x).slice(0,k).reduce((s,x)=>s+x,0)
    best=Math.max(best,hits)
  }
  return points.size-best
}

test('every suffix against ordered stacks and exhaustive periods, including non-dyadic optima',()=>{
  let oddWins=0
  for(const make of [packet,chunks])for(const n of [1,2,5,9,15,24,31,46,63,96,127]){
    const plan=make(n)
    const {steps,levels}=support(n,plan,{details:true})
    const observed=new Set()
    for(const step of steps){
      const phase=plan[step.phase-1],last=auditTips(n,[phase],{strict:true}).word
      const writes=new Map(step.writes.map(r=>[r.lo,r.value]))
      const before=observed.size
      for(let x=1;x<=n;x++){
        const v=last[x-1]
        assert.equal(writes.get(x),v==='?'?undefined:v==='M'?1:-1)
        if(v!=='?')observed.add(x)
      }
      assert.equal(step.count,observed.size)
      assert.equal(step.gain,observed.size-before)
      const level=levels.find(l=>l.count===step.count&&l.phase===step.phase)
      if(level)assert.deepEqual(sites(level.rows),[...observed].sort((a,b)=>a-b))
      const U=2**Math.floor(Math.log2(step.count))
      for(const k of [1,2,3]){
        const first=levels.find(l=>l.U===U)
        const fit=concentrate(n,first,k)
        const exceptions=naive(n,observed,k,U)
        assert.ok(fit.exceptions<=exceptions)
        if(level){
          assert.equal(fit.exceptions,exceptions)
          if(fit.period&(fit.period-1))oddWins++
        }
      }
    }
  }
  assert.ok(oddWins>0)
})

test('dyadic compressed support matches direct inverse traversal, all four targets',()=>{
  for(const n of [1,3,16,31,63,255,1023,4095,9000,16383,16384,19999]){
    const direct=support(n,packet(n))
    for(const first of ['M','V'])for(const pleat of [false,true]){
      const opts={first,pleat,compact:true}
      const trial=support(n,packet(n,opts),opts)
      const expand=({rows,...r})=>({...r,sites:sites(rows)})
      assert.deepEqual(trial.levels.map(expand),direct.levels.map(expand))
    }
  }
})

test('both directions, errors, and explicit refusal outside supported shapes',()=>{
  const t=(h,sense='M',left=true)=>({h,left,sense})
  const right=[t(3,'M',false),t(1,'V',false)]
  assert.deepEqual(expose(right).map(x=>x.lo),[3,1,5])
  assert.throws(()=>support(5,[right],{compact:true}),/left hinge/)
  assert.throws(()=>support(5,[[t(2),t(3),t(4)]]),/old tip/)
  assert.throws(()=>support(3,[[t(1),t(2)]]),/exterior/)
  assert.throws(()=>support(2,[[t(1)]]),/missing/)
  assert.throws(()=>support(1,[[t(1,'V')]]),/wrong/)
  assert.throws(()=>support(3,[[t(2),t(1)]]),/empty fold/)
  assert.throws(()=>support(2**21,[]),/compact/)
  assert.throws(()=>concentrate(3,support(3,packet(3)).levels[0],1,{limit:0}),/budget/)
})

test('first crossing measurement at 2^50-1, including a dispersed pair of scales',()=>{
  const n=2**50-1
  const {levels,cost}=support(n,packet(n),{compact:true})
  assert.equal(cost,11287)
  const mid=levels.slice(17,34)
  const count=[1,2,4,8].map(k=>mid.filter(l=>concentrate(n,l,k).exceptions*50<=l.U).length)
  assert.deepEqual(count,[0,0,5,15])
  assert.deepEqual([22,23,24].map(i=>concentrate(n,levels[i],8).exceptions),[262162,262162,18])
})
