import test from 'node:test'
import assert from 'node:assert/strict'
import { within, shortest } from './search.mjs'
import { optimum, verify } from '../review/oracle/vertex.mjs'
import { replay } from '../mixed/oracle.mjs'

function* cases(n,unit) {
  for(let g=0;g<(unit?1:3**n);g++){
    const gaps=Array.from(g.toString(3).padStart(n,'0'),x=>Number(x)+1)
    for(let i=0;i<3**(n-1);i++){
      const signs=n===1?'':Array.from(i.toString(3).padStart(n-1,'0'),x=>'?MV'[x]).join('')
      yield {gaps,signs}
    }
  }
}

test('budget cutoff, rollback and copied projection agree with the original vertices',()=>{
  for(const unit of [true,false]){
    let checked=0,yes=0,queries=0
    for(let n=1;n<=(unit?9:5);n++) for(const strip of cases(n,unit)){
      const expected=optimum(strip)
      checked++
      if(Number.isFinite(expected)) yes++
      for(const method of ['rollback','plain']){
        const answer=shortest(strip,{method})
        if(answer.turns!==expected) assert.fail(JSON.stringify({strip,method,expected,answer}))
        if(Number.isFinite(expected)){
          assert.equal(answer.moves.length,expected)
          verify(strip,answer.moves)
        }else assert.equal(answer.moves.length,0)
      }
      for(let k=0;k<=n;k++){
        const a=within(strip,k)
        if(a.found!==(expected<=k)) assert.fail(JSON.stringify({strip,k,expected,a}))
        if(a.found){ assert.ok(a.moves.length<=k);verify(strip,a.moves) }
        else assert.equal(a.moves.length,0)
        queries++
      }
    }
    assert.deepEqual([checked,yes],unit?[9841,9841]:[22143,10305])
    console.log({unit,checked,yes,queries})
  }
})

test('width alone cannot decide a mixed optimum or which side of a midpoint to fold',()=>{
  const cost=(signs,turns)=>assert.equal(shortest({signs,gaps:Array(signs.length+1).fill(1)}).turns,turns)
  cost('MM?',2);cost('M?M',3);cost('M????VM',4);cost('M???V??',4)
  const big=10n**40n
  for(const [gaps,left] of [[[1n,big,big,1n],true],[[2n,big,big,1n],false]]){
    const strip={gaps,signs:'M?V'}
    const plan=within(strip,2)
    assert.ok(plan.found)
    assert.equal(plan.moves[0].left,left)
  }
  const tiny={gaps:[1,2],signs:'M'}
  assert.ok(within(tiny,Number.MAX_SAFE_INTEGER).found)
  assert.throws(()=>within(tiny,-1))
  assert.throws(()=>within(tiny,1.5))
  assert.throws(()=>within(tiny,0,{method:'unknown'}))
  assert.throws(()=>shortest({gaps:[1n,1],signs:'V'}))
  assert.throws(()=>shortest({gaps:[1,0],signs:'M'}))
})

test('general fallback returns a replayable plan when a narrow deadline fails',()=>{
  const strip={gaps:Array(34).fill(1),signs:'M'.repeat(33)}
  const a=shortest(strip)
  assert.ok(a.stats.fallback)
  assert.equal(a.turns,33)
  replay(strip,{foldable:true,moves:a.moves})
  const depth=5000
  const deep=within({gaps:Array(depth).fill(1),signs:'M'.repeat(depth-1)},depth-1)
  assert.equal(deep.moves.length,depth-1)
})
