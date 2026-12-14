import test from 'node:test'
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { shortestMixed, canonical, project } from './mixed.mjs'
import { schedule } from './scan.mjs'
import { optimum } from './oracle/vertex.mjs'
import { replay } from '../mixed/oracle.mjs'
import { capacityBound, spanBound } from './explore/span.mjs'

function check(strip,options) {
  const expected=optimum(strip), a=shortestMixed(strip,options)
  const valid=isFinite(expected)
  if(a.turns!==expected) assert.fail(JSON.stringify({strip,options,expected,a}))
  if(capacityBound(strip.signs)>expected || spanBound(strip.signs)>expected)
    assert.fail('Invalid lower bound for '+JSON.stringify(strip))
  const witness={foldable:valid,moves:a.moves}
  replay(strip,witness)
  if(valid) assert.equal(a.turns,a.moves.length)
  else assert.deepEqual(a.moves,[])
  return a
}
const plain={bound:'width', quotient:false,dominance:false}
function* words(n){
  for(let i=0;i<3**n;i++) {
    let s=''
    for(let k=i;s.length<n;k=Math.floor(k/3)) s+='?MV'[k%3]
    yield s
  }
}

test('the same interval, depth and pin totals can have different futures',()=>{
  const signs='M????VM'
  const paths=[7,6].map(h=>project(project(signs,h,false).signs,4,false).signs)
  assert.deepEqual(paths,['MM?','M?M'])
  for(let i=0;i<2;i++){
    const strip={gaps:[1,1,1,1],signs:paths[i]}
    assert.equal(check(strip).turns,i+2)
  }
  for (const [s,cost] of [['M???M??',3],['M???V??',4]]) {
    const strip={gaps:Array(8).fill(1),signs:s}
    const a=check(strip)
    assert.equal(a.turns,cost)
    assert.equal(schedule(strip).exponent,5)
    assert.equal(capacityBound(s),cost)
  }
})

test('every short mixed word agrees with unrestricted original vertices and replays',()=>{
  for(const uniform of [true,false]){
    let checked=0, feasible=0, tight=0, tightSpan=0, tightWidth=0
    const digest=createHash('sha256')
    for(let n=1;n<=(uniform?9:5);n++){
      for(let g=0;g<(uniform?1:3**n);g++){
        const gaps=Array.from(g.toString(3).padStart(n,'0'),c=>Number(c)+1)
        for(const signs of words(n-1)){
          const strip={gaps,signs}, a=check(strip)
          check(strip,plain)
          digest.update(Uint8Array.of(Number.isFinite(a.turns)?a.turns:255))
          checked++
          if(!Number.isFinite(a.turns)) continue
          feasible++
          const width=Math.ceil(Math.log2(n))
          if(a.turns===width) tightWidth++
          if(a.turns===Math.max(width,spanBound(signs))) tightSpan++
          if(a.turns===capacityBound(signs)) tight++
        }
      }
    }
    assert.equal(checked,uniform?9841:22143)
    assert.deepEqual([feasible,tightWidth,tightSpan,tight],uniform ?
      [9841,6813,8817,9417] : [10305,7277,7897,7897])
    assert.equal(digest.digest('hex'),uniform ?
      'e6524fd8de14e83f9b3ae992876b4fcc56fd29b01d3d9ef4007068c5b88fb15f' :
      '5d46547d4a6fba3d5ac49c678e261cbd463f9c8fe10e696704bff65517c133f2')
    console.log({uniform,checked,feasible,tightWidth,tightSpan,tight})
  }
})

test('parity relabeling, one-pin removal and comparisons are safe for exact gaps',()=>{
  assert.equal(canonical('M??V?'), '?????')
  assert.equal(canonical('V?M?V??'), 'M?V?M??')
  const gaps=[3,1,1,2,2,1,1,3], signs='M???M??', z=2n**256n
  const result=check({gaps,signs})
  assert.deepEqual(shortestMixed({gaps:gaps.map(x=>z+BigInt(x)),signs}),result)
  assert.throws(()=>shortestMixed({gaps,signs:'M'}))
  assert.throws(()=>shortestMixed({gaps,signs},{bound:'unknown'}))
  const original={gaps:Array(8).fill(1),signs:'M????VM'}
  const plan=check(original)
  assert.ok(plan.moves.length)
})
