import {test} from 'node:test'
import assert from 'node:assert/strict'
import {compile} from './compile.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {auditWindows} from './window-audit.mjs'

test('same interface for every periodic class, both policies',()=>{
  for(const policy of ['order','practical']){
    for(let b=2;b<128;b++){
      const w=b.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
      for(const n of [0,1,27,114]){
        const p=[...compile(n,w,{policy})]
        assert.equal(auditTips(n,p,{strict:true}).word,w.repeat(n).slice(0,n))
      }
    }
    for(const w of ['V','MV','VM','MMV','MMVV','MMMV','VMVVVM','VVVM']){
      const n=5001
      const p=[...compile(n,w,{policy})]
      assert.equal(auditTips(n,p,{strict:true,visibility:'swing'}).word,w.repeat(n).slice(0,n))
    }
  }
  assert.throws(()=>[...compile(3,'')])
  assert.throws(()=>[...compile(0,'M',{policy:'bad'})])
  assert.throws(()=>[...compile(-1,'V')])
})

test('project all actual world turns of a one-mixed motif back onto each progression',()=>{
  const w='MMMV',n=2**31+1
  const p=w.length, ps=Array.from(w,()=>[])
  for(const row of compile(n,w)){
    const k=(row[0].h-1)%p
    assert.ok(row.every(t=>(t.h-1)%p===k))
    ps[k].push(row.map(t=>({...t,h:1+(t.h-1-k)/p})))
  }
  for(const [k,sub] of ps.entries()){
    const a=auditWindows(Math.ceil((n-k)/p),sub,{first:w[k]})
    assert.ok(a.stages>20)
  }
})
