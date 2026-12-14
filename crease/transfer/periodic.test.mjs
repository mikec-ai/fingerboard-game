import test from 'node:test'
import assert from 'node:assert/strict'
import {auditTips} from './tips.mjs'
import {periodic,byResidue,clearPhase,classify,section,mixedPlan,seedPlan} from './periodic.mjs'
import {checkPattern} from './periodic-audit.mjs'
import {envelope} from './envelope.mjs'
import {grid} from '../construction/grid.mjs'
import {pebble} from '../construction/pebble.mjs'

test('all short motifs under the no-contact stack rule',()=>{
  for(let bits=2;bits<256;bits++){
    const w=bits.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
    for(const n of [0,1,2,3,4,7,14,32,57,113,190,512]){
      const plan=periodic(n,w)
      const goal=w.repeat(Math.ceil(n/w.length)).slice(0,n)
      assert.equal(auditTips(n,plan,{strict:true}).word,goal)
      assert.deepEqual(checkPattern(n,plan,w),{ok:true})
      if(n===113)assert.equal(auditTips(n,byResidue(n,w),{strict:true}).word,goal)
    }
  }
})
test('both accelerated cases and independent residue lifting at scale',()=>{
  for(const w of ['MMVV','MMV','VMMVVM','MMMV','MMVM','VMMM']){
    for(const n of [1023,16383,65537]){
      assert.equal(auditTips(n,periodic(n,w),{strict:true}).word,w.repeat(n).slice(0,n))
    }
    for(const n of [2**25-1,Math.floor(5*2**40/7),2**50]){
      assert.deepEqual(checkPattern(n,periodic(n,w),w),{ok:true})
      if(n===2**50)assert.deepEqual(checkPattern(n,byResidue(n,w),w),{ok:true})
    }
  }
})
test('interpolated mandatory arms and short-section fallback',()=>{
  for(const U of [2,8192]){
    const phase=[0,1,2,3].map(i=>({h:1+U*(3+i),left:true,sense:'M'}))
    const plans=clearPhase(phase,1,4,'V')
    assert.equal(plans.length,U===2?3:1)
    const n=24*U+1
    const {word}=auditTips(n,plans,{strict:true})
    for(let i=0;i<n;i++)if(word[i]!=='?'){
      if(i%4===0)assert.equal(word[i],i<12*U?'V':'M')
      else {assert.ok(i%2===1);assert.equal(word[i],i%4===1?'V':'M')}
    }
    for(let i=0;i<=6;i++)assert.notEqual(word[i*4*U],'?')
  }
  for(let h=2;h<=32;h++)for(let r=0;r<h;r++){
    const U=2*h**3+r, jumps=section(U,h)
    assert.equal(jumps.reduce((x,y)=>x+y),U)
    assert.ok(jumps.every((x,i)=>x>(jumps[i-1]??0)))
    assert.ok(jumps.at(-1)<section(U,h-1)[0])
  }
})
test('classification treats an odd period as two copies',()=>{
  assert.equal(classify('MMV').mixed,true)
  assert.deepEqual(classify('MMMV').constant,[null,'M'])
  assert.deepEqual(classify('MV').constant,['V','M'])
  assert.throws(()=>mixedPlan(10,'MMMV'))
  assert.throws(()=>seedPlan(10,'MV'))
  for(const bad of ['',null,'?','v'])assert.throws(()=>classify(bad))
  assert.throws(()=>periodic(2**50+1,'M'))
})
test('explicit ceilings and exact fifth roots at the jumps',()=>{
  for(const q of [1n,2n,3n,5n,791n,2n**33n]){
    assert.equal(envelope(q**5n+1n).K,5n*q-4n)
    assert.equal(envelope(q**5n+2n).K,5n*q+1n)
  }
  for(let a=2n;a<1000n;a++){
    const {wide,adaptive,pebble:base,hybrid,K,J}=envelope(a)
    assert.equal(wide,3n+(8n*a+J)*(4n*a+11n)+(a-1n)*(8n*(a+1n)+7n*(3n*J+2n*K)))
    assert.equal(adaptive-wide,12n*(a*a-1n))
    assert.ok(hybrid<=269n*a*a)
    if(a<=16n){
      const n=2**Number(a)-1, cost=plan=>BigInt(plan.reduce((s,p)=>s+p.length,0))
      assert.ok(cost(grid(n,{wide:true}))<=wide)
      assert.ok(cost(pebble(n))<=base)
    }
  }
})
