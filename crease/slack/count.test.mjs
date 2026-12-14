import test from 'node:test'
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { tightShapes, partitionTable } from './count.mjs'

// Count by trying the physical hinges rather than forming partitions.
test('binary overpartitions predict complete free shapes at every tight budget',()=>{
  const max=2048, p=partitionTable(2*max), digest=createHash('sha256')
  let last=Array(max+1).fill(0n)
  last[1]=1n
  for(let k=0;k<=11;k++){
    const next=[0n,1n]
    for(let n=2;n<=max;n++){
      let total=0n
      for(let h=1;h<n;h++) total+=last[Math.max(h,n-h)]
      next.push(total)
    }
    if(k>0) last=next
    for(let n=1;n<=2**k;n++){
      const d=2**k-n
      assert.ok(last[n]<=p[2*d])
      if(n<=2**(k-1)) continue
      digest.update([n,k,d,last[n]].join(',')+'\n')
      assert.equal(last[n],p[2*d])
    }
  }
  assert.equal(digest.digest('hex'),'fa4057b72b77b5001c3492415719a5b57d72dc07207b2e939164a0fcf647be95')
  assert.equal(tightShapes(31),2n)
  assert.equal(tightShapes(62),4n)
  assert.equal(tightShapes(1025),314039061414n)
  assert.throws(()=>tightShapes(0))
})
