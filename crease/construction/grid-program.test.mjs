import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {test} from 'node:test'
import {grid,gridProgram} from './grid.mjs'
import {gridBuilder} from './grid-program.mjs'
import {auditGrid} from './grid.audit.mjs'
import {auditGridStream} from './grid-stream-audit.mjs'
import {replay} from './verify.mjs'

test('legacy JSON order, same inputs and targets as bd1ab9f',()=>{
  // Frozen using the original module from bd1ab9f. Hash the emitted
  // arrays, including order, physical coordinates, and every sign.
  const h=createHash('sha256')
  for(const first of ['M','V'])for(const pleat of [false,true])
    for(const n of [0,2,115,116,117,1023,65535,2**20-1,2**30,2**44,2**50-1,2**50]){
      const p=grid(n,{first,pleat})
      assert.ok(Array.isArray(p))
      h.update(JSON.stringify(p))
    }
  for(const n of [31,255,4095,16383,2**17-1])h.update(JSON.stringify(grid(n,{wide:true})))
  assert.equal(h.digest('hex'),'8e007068c03e74a990a3c2a8e9d1387c3db399322c93ceaae7ee307869606225')
})

test('compact streams replay both ways, phase mutation is local',()=>{
  for(const first of ['M','V'])for(const pleat of [false,true])
    for(const n of [0,1,2,57,116,511,512,1025,9876,16384]){
      const opts={first,pleat}
      const p=gridProgram(n,opts)
      const a=Array.from(p)
      assert.equal(p.length,a.length)
      assert.equal(p.cost,p.reduce((t,b)=>t+b.length,0))
      assert.deepEqual(p.at(-1),a.at(-1))
      assert.deepEqual(Array.from(p.backwards()),a.toReversed())
      assert.equal(p.at(a.length),undefined)
      const proof=auditGridStream(n,p.backwards(),opts)
      const prior=auditGrid(n,a,opts)
      assert.equal(proof.cost,prior.cost)
      assert.equal(proof.writes,prior.writes)
      if(p.length){
        p.at(0)[0].h=0
        assert.deepEqual(p.at(0),a[0])
      }
    }
})

test('deduplication preserves first encounter even at page and word boundaries',()=>{
  const builder=gridBuilder(2n**50n,{})
  const a=[0n,-1n,2n**50n+1n]
  for(let k=0n;k<=50n;k++)for(const i of [1n,3n,63n,65n,8191n,8193n,2n**32n+1n])
    a.push(i<<k,(i<<k)-1n)
  for(let i=1n;i<20000n;i++)a.push((i*4294967291n)%(2n**50n))
  for(const x of [...a,...a.toReversed()])builder.save(x)
  const expected=[...new Set(a.filter(x=>1n<=x&&x<=2n**50n).map(Number))]
  const p=builder.finish()
  assert.equal(p.singles,expected.length)
  assert.deepEqual(Array.from(p,phase=>phase[0].h),expected)
})

test('streaming certificate rejects broken domains and uncovered marks',()=>{
  const fold=h=>({h,left:true,sense:'M'})
  const attempt=(n,lists)=>auditGridStream(n,lists.map(a=>a.map(fold)).reverse())
  assert.throws(()=>attempt(5,[[2,4]]),/exterior/)
  assert.throws(()=>attempt(8,[[1,2,1]]),/order/)
  assert.throws(()=>attempt(30,[[13,18,21,22]]),/non-dyadic/)
  assert.throws(()=>attempt(20,[[10,14,16,18]]),/cell/)
  assert.throws(()=>attempt(3,[[2,3]]),/uncovered/)
  assert.throws(()=>attempt(3,[[1],[3]]),/missing/)
  const p=gridProgram(8191)
  const a=Array.from(p.backwards())
  a[0][0].sense='V'
  assert.throws(()=>auditGridStream(8191,a),/sense/)
  assert.throws(()=>auditGridStream(8191,a.slice(p.singles)),/uncovered|missing/)
})

test('every accepted small mutation agrees with direct material replay',()=>{
  let seen=0, rejected=0, accepted=0
  for(const n of [7,31,58,116,300]){
    const reverse=Array.from(gridProgram(n).backwards())
    for(let i=0;i<reverse.length;i++){
      const p=reverse[i]
      for(const j of new Set([0,p.length-1]))for(const delta of [-1,1]){
        p[j].h+=delta
        seen++
        let proof
        try{proof=auditGridStream(n,reverse)}catch(err){
          // Some otherwise legal plans leave this restricted proof format.
          assert.equal(err.constructor,Error)
          rejected++
        }
        if(proof){
          const x=replay(n,reverse.toReversed(),{effective:true,trace:true})
          assert.equal(x.word,'M'.repeat(n))
          assert.equal(String(x.trace.reduce((a,t)=>a+t.sites.length,0)),proof.writes)
          accepted++
        }
        p[j].h-=delta
      }
    }
  }
  assert.ok(accepted>0&&rejected>accepted&&seen===accepted+rejected)
  console.log('mutation verdicts',{seen,rejected,accepted})
})
