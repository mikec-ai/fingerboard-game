import test from 'node:test'
import assert from 'node:assert/strict'
import { possible } from '../mixed/oracle.mjs'
import { baseline, adaptive } from './baseline.mjs'
import { families } from './bench.mjs'
import { mixedIndex } from './mixed.mjs'

test('sliding decisions, blockers and total agree with fresh vertex searches', () => {
  const cases = [...Object.values(families(8)),
    {gaps:[2,1,1,1,1,2],signs:'?M?M?'},
    {gaps:[2,1,2,1,1,2,3],signs:'MMMVMV'}]
  for (const strip of cases) {
    const {gaps,signs}=strip, n=gaps.length
    const index=baseline(strip), fast=adaptive(strip)
    const feasible=Array.from({length:n},(_,l)=>Array.from({length:n+1},(_,r)=>
      l<r && possible({gaps:gaps.slice(l,r),signs:signs.slice(l,r-1)})))
    let count=0n
    for (let l=0; l<n; l++) for (let r=l+1; r<=n; r++) {
      assert.equal(index.possible(l,r),feasible[l][r])
      if (feasible[l][r]) count++
      let expected=null
      search: for (let x=r-1; x>=l; x--) for (let y=x+1; y<=r; y++)
        if (!feasible[x][y]) {
          expected={l:x,r:y}
          break search
        }
      assert.deepEqual(index.blocker(l,r),expected)
      assert.deepEqual(fast.blocker(l,r),expected)
    }
    assert.equal(index.count,count)
    assert.equal(fast.count,count)
  }
})

test('recursive disagreement survives to the full strip and a single edit restores all cuts', () => {
  for (const n of [8,16,64,256]) {
    const {equal,nested,repaired,blocked,short}=families(n)
    for (const build of [baseline,adaptive,mixedIndex]) {
      assert.deepEqual(build(nested).blocker(),{l:0,r:n})
      assert.equal(build(nested).count,BigInt(n*(n+1)/2-1))
      assert.equal(build(repaired).count,BigInt(n*(n+1)/2))
      assert.deepEqual(build(blocked).blocker(),{l:n/4,r:3*n/4+1})
      assert.deepEqual(build(short).blocker(),{l:n-4,r:n-1})
    }
    assert.deepEqual(baseline(equal).stats,{calls:1,panels:n})
    assert.deepEqual(baseline(repaired).stats,{calls:1,panels:n})
    assert.deepEqual(baseline(nested).stats,{calls:n-1,panels:n*(n+1)/2+n-4})
    assert.ok(baseline(short).stats.panels<6*n)
  }
})

test('ordered widths and tiny inputs obey the same cut contract', () => {
  assert.equal(baseline({gaps:[1n],signs:''}).count,1n)
  const scale=1n<<100n
  const index=baseline({gaps:[2n*scale,scale,2n*scale],signs:'??'})
  assert.equal(index.count,5n)
  assert.deepEqual(index.blocker(),{l:0,r:3})
  assert.throws(()=>index.possible(1,1),RangeError)
  assert.throws(()=>baseline({gaps:[1n,1],signs:'?'}),RangeError)
  assert.throws(()=>baseline({gaps:[1,1],signs:'!'}),TypeError)
})
