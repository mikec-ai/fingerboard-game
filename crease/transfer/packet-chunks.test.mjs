import assert from 'node:assert/strict'
import {test} from 'node:test'
import {chunks,packetPath} from './packet-chunks.mjs'
import {auditTips} from './tips.mjs'
import {checkPattern} from './periodic-audit.mjs'
import {foldWrites} from './strides-fold.mjs'

test('integer fillers connect off-grid addresses with strictly increasing gaps',()=>{
  assert.equal(packetPath([2n,4n],1n),null)
  // At K=1, b=2 the first guaranteed R is 3^18. Exercise real
  // interpolation at this spacing even when most cells would be clipped.
  const R=3n**18n
  for (const [S,stops] of [
    [4n,[4n*R-1n,6n*R+1n]],
    [8n,[11n,46n,257n,520n]],
    [5n,[1n,3n,8n,25n]],
  ]) {
    const path=packetPath(stops,S)
    if(S===4n)assert.equal(path.length,34090)
    let last=0n, gap=0n, next=0
    for(const t of path) {
      assert.ok(t-last>gap)
      gap=t-last
      last=t
      if(t===stops[next])next++
      else assert.equal(t%S,0n)
    }
    assert.equal(next,stops.length)
  }
})

test('stationary grid and ternary/binary carries pass independent stack replay',()=>{
  for(let n=0;n<=128;n++) {
    for(const first of ['M','V']) for(const pleat of [false,true]) {
      const plan=chunks(n,{first,pleat})
      const {word}=auditTips(n,plan,{strict:true,visibility:'swing'})
      const second=pleat ? (first==='M'?'V':'M') : first
      assert.equal(word,(first+second).repeat(Math.ceil(n/2)).slice(0,n))
    }
  }
  for(const n of [255,256,257,711,1023,1931,4096,8191,16383,65535,2**18-1]) {
    const p=chunks(n)
    const {word,contacts,crossings}=auditTips(n,p,{strict:true,visibility:'swing'})
    assert.equal(contacts,0)
    assert.equal(word,'M'.repeat(n))
    const writes=foldWrites(p,{strict:true})
    assert.equal(writes.reduce((s,w)=>s+w.count,0n),BigInt(crossings))
  }
  for (const chunkBits of [3,4,5,7,12,[8,4,2],[9,5,3,2]]) {
    const n=2**15+1
    const p=chunks(n,{chunkBits,first:'V'})
    assert.equal(auditTips(n,p,{strict:true}).word,'V'.repeat(n))
  }
  for(const chunkBits of [[8,4,2],[9,5,3,2]]){
    const n=2**18-1
    const stats=auditTips(n,chunks(n,{chunkBits}),{strict:true,visibility:'swing'})
    assert.equal(stats.word,'M'.repeat(n))
    if(chunkBits[0]===8)assert.deepEqual([stats.cost,stats.crossings],[6304,1211312])
  }
  const n=2**17-1
  assert.equal(auditTips(n,chunks(n,{wide:true}),{strict:true}).word,'M'.repeat(n))
})

test('odd-period audit and large transcript shape and exterior checks',()=>{
  for (const n of [511,2047,8191,32767]) {
    assert.deepEqual(checkPattern(n,chunks(n,{pleat:true}),'MV',{strict:true}),{ok:true})
  }
  for (const n of [2**30-1,2**50-1]) {
    const p=chunks(n)
    const writes=foldWrites(p,{strict:true})
    for(const w of writes) {
      assert.ok(w.start>=0n && w.start+(w.count-1n)*w.step<BigInt(n))
    }
    console.log('Chunk transcript shape',n,p.reduce((s,q)=>s+q.length,0),writes.length)
  }
  for(const n of [-1,1.5,2**50+1]) assert.throws(()=>chunks(n),RangeError)
})
