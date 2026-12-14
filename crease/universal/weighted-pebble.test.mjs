import {test} from 'node:test'
import assert from 'node:assert/strict'
import {pebble} from '../construction/pebble.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {checkPattern} from '../transfer/periodic-audit.mjs'
import {optimal,price,weightedPebble} from './weighted-pebble.mjs'

const cost=phases=>phases.reduce((s,p)=>s+p.length,0)

// Generate every tree independently. Read the true price from its turns.
function* trees(lo,hi) {
  if(hi-lo===1){yield [];return}
  for(let k=lo+1;k<hi;k++)for(const left of trees(lo,k))for(const right of trees(k,hi)){
    yield [[lo,hi,k],...left,...right]
  }
}

test('every small exponent tree including its clipped singleton charges',()=>{
  let tried=0
  for(let m=2;m<=9;m++){
    let best=Infinity
    for(const tree of trees(0,m-1)){
      const split=(i,j)=>tree.find(([a,b])=>a===i&&b===j)[2]
      const n=2**m-1, actual=pebble(n,{},split)
      assert.equal(auditTips(n,actual,{strict:true}).word,'M'.repeat(n))
      assert.equal(cost(actual),price(m,split))
      best=Math.min(best,cost(actual))
      tried++
    }
    assert.equal(optimal(m).cost,best)
  }
  assert.equal(tried,626)
})

test('unchanged default and both extreme splits, matched weighted optimum',()=>{
  const half=(i,j)=>Math.floor((i+j)/2)
  for(let m=2;m<=50;m++){
    const n=2**m-1
    const expected=price(m,half)
    assert.equal(cost(pebble(n)),expected)
    for(const split of [(i,j)=>i+1,(i,j)=>j-1]){
      assert.equal(cost(pebble(n,{},split)),price(m,split))
    }
    assert.ok(cost(weightedPebble(m))<=expected)
  }
  assert.equal(optimal(50).cost,30568)
  assert.equal(cost(pebble(2**50-1)),31338)
  for(const first of ['M','V'])for(const pleat of [false,true]){
    const target=pleat?(first==='M'?'MV':'VM'):first
    const witness=weightedPebble(50,{first,pleat})
    assert.deepEqual(checkPattern(2**50-1,witness,target),{ok:true})
  }
  for(const split of [null,{},(i,j)=>i,(i,j)=>j,()=>1.5,()=>NaN]){
    assert.throws(()=>pebble(127,{},split))
  }
  for(const m of [1,51,-1,NaN,3.1])assert.throws(()=>weightedPebble(m))
})
