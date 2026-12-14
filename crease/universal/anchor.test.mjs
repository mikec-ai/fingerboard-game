import {test} from 'node:test'
import assert from 'node:assert/strict'
import {anchor,bridge,chains,cost} from './anchor.mjs'
import {checkPattern} from '../transfer/periodic-audit.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {classify} from '../transfer/periodic.mjs'

test('all motifs to length eight, including asymmetric edges',()=>{
  for(let bits=2;bits<512;bits++){
    const w=bits.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
    for(const n of [0,1,2,4,7,11,23,32,48,113,255]){
      const ps=anchor(n,w)
      assert.equal(auditTips(n,ps,{strict:true,visibility:'swing'}).word,w.repeat(n).slice(0,n))
      assert.deepEqual(checkPattern(n,ps,w),{ok:true})
    }
  }
  for(const [n,w] of [[-1,'M'],[1,''],[0,'A'],[Infinity,'M'],[2**50+1,'VM']])
    assert.throws(()=>anchor(n,w))
})

test('path cover starts at zero, reaches every integer, uses linear total space',()=>{
  for(const k of [...Array.from({length:300},(_,i)=>1+i),500,10001,99999]){
    const rows=chains(k),seen=new Set()
    assert.ok(rows.length<=4*Math.ceil(Math.sqrt(k)))
    let total=0
    for(const row of rows){
      let u=0,g=0
      for(const d of row){
        assert.ok(d-u>g&&d<=k)
        g=d-u; u=d; total++; seen.add(d)
      }
    }
    assert.equal(seen.size,k)
    assert.ok(total<=8*k)
  }
})

test('large-spacing two-arm bridge covers the old class without contacts',()=>{
  for(const Q of [2,3,4,8,16,32,64])for(const p of [3,4,7,32])for(const d0 of [1,p-1]){
    for(const mult of [4096*Q**3,4096*Q**3+3]){
      const P=p*mult, W=P*Q
      const {d,arms}=bridge(P,Q,p,d0,true)
      let u=0,g=0
      const hits=new Set()
      for(const a of arms){
        assert.ok(a.d-u>g&&a.d<W)
        g=a.d-u; u=a.d
        if(a.side){
          const x=(2*W+a.side*a.d-d)%(2*W)
          assert.equal(x%P,0)
          hits.add(x)
        }else assert.equal(a.d%p,d0)
      }
      assert.equal(hits.size,2*Q)
    }
  }
})

test('both policies across huge lengths, odd periods and adjacent powers',()=>{
  for(const w of ['MMV','MMVV','VVMM','VVMVMMV','MMMV','MVMMVM','MV'.repeat(100)+'MMVV','V'.repeat(225)+'M']){
    for(const proof of (classify(w).mixed?[false,true]:[false])){
      for(const n of [1023,8193,65535,2**24,2**31+1,Math.floor(5*2**48/7),2**50-1,2**50]){
        const ps=anchor(n,w,{proof})
        assert.deepEqual(checkPattern(n,ps,w),{ok:true})
        if(n<=8193)assert.equal(auditTips(n,ps,{strict:true}).word,w.repeat(n).slice(0,n))
      }
    }
  }
})

test('a damaged final sign is detected',()=>{
  const plan=anchor(4095,'MMVV')
  assert.ok(cost(plan)>0)
  const last=plan.at(-1).at(-1)
  last.sense=last.sense==='M'?'V':'M'
  assert.equal(checkPattern(4095,plan,'MMVV').ok,false)
})
