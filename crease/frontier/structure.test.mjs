import assert from 'node:assert/strict'
import test from 'node:test'
import { mixedIndex, visible } from './mixed.mjs'
import { rangeArgMin } from './rmq.mjs'

test('strict visibility emits all and only nonadjacent visible pairs in containment order',()=>{
  for (let n=1; n<=8; n++) {
    for (let i=0; i<3**n; i++) {
      const gaps=Array.from(i.toString(3).padStart(n,'0'),c=>Number(c)+1)
      const seen=[], expected=[]
      visible(gaps,(s,t)=>seen.push([s,t]))
      for (let t=3; t<=n; t++)
        for (let s=t-3; s>=0; s--)
          if (Math.max(...gaps.slice(s+1,t-1))<Math.min(gaps[s],gaps[t-1])) expected.push([s,t])
      assert.deepEqual(seen,expected)
      assert.ok(seen.length<=Math.max(0,n-2))
    }
  }
})

test('minimum gap positions are exact through full, partial, tied and sign-bit blocks',()=>{
  for (const n of [1,31,32,33,63,64,65,96,129,511,1025]) {
    for (const seq of [i=>i,i=>n-i,()=>1,i=>(i*9131%127)%8]) {
      const values=Int32Array.from({length:n},(_,i)=>seq(i))
      const argmin=rangeArgMin(values)
      for (let l=0; l<n; l++) {
        let best=Infinity
        for (let r=l+1; r<=n; r++) {
          best=Math.min(best,values[r-1])
          const i=argmin(l,r)
          if (i<l || i>=r || values[i]!==best) throw Error('Wrong minimum at '+[n,l,r,i])
        }
      }
    }
  }
})

test('one million panels, one center, half a trillion sections and no recursive traversal',()=>{
  const n=1_000_000, k=n/2
  const gaps=Array.from({length:n},(_,i)=>i<k ? k-i : i-k+1)
  const a=mixedIndex({gaps,signs:'?'.repeat(n-1)},{counts:true})
  assert.equal(a.count,500_000_500_000n)
  assert.deepEqual(a.stats,{windows:k-1,pairs:124_999_750_000,joins:k-1})
  assert.equal(a.exponent(),k)
  for (let l=0; l<k; l+=131) {
    const r=k+(l*619%k)+1
    assert.equal(a.exponent(l,r),Math.max(k-l,r-k))
  }
  assert.equal(a.exponent(k,n),k-1)
})

test('the index snapshots exact gap order and rejects malformed inputs and empty cuts',()=>{
  const gaps=[2n**500n,1n,1n,2n**517n], signs='???', prices=[[1,0],[0,1],[0,1]]
  const a=mixedIndex({gaps,signs},{prices})
  gaps[1]=9n
  prices[0][1]=123n
  assert.deepEqual(a.optimum(),{cost:0n,exponent:0})
  assert.equal(a.exponent(),2)
  for (const method of [a.possible,a.blocker,a.exponent,a.optimum])
    for (const bounds of [[0,0],[1,0],[0,5],[-1,4],[0,1.1],[0,NaN]])
      assert.throws(()=>method(...bounds))
  for (const bad of [[],[0],[1n,1],[1.1],[2**60],[-1n]])
    assert.throws(()=>mixedIndex({gaps:bad,signs:'?'.repeat(Math.max(0,bad.length-1))}))
  for (const bad of ['V ','','?','MMM?','mvv']) assert.throws(()=>mixedIndex({gaps,signs:bad}))
  for (const bad of [null,[],[[0,1]],[[0,1],[null,1],[0,1]],[[0,1],[2**60,0],[0,0]]])
    assert.throws(()=>mixedIndex({gaps,signs},{prices:bad}))
})
