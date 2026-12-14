import test from 'node:test'
import assert from 'node:assert/strict'
import { tightProgram } from './register.mjs'
import { tightShapes } from './count.mjs'
import { within } from './search.mjs'
import { optimum, verify } from '../review/oracle/vertex.mjs'
import { replay } from '../mixed/oracle.mjs'

// Construct hard positives from ordinary reverse reflections. No power
// word, missing positions, mask, residue table or search import here.
function* witnesses(n,k,seed) {
  if(n===1){ yield ''; return }
  for(let h=n-1;h>0;h--){
    const m=Math.max(h,n-h)
    if(m>2**(k-1)) continue
    for(const child of witnesses(m,k-1,seed)){
      const left=h<=n-h, take=n-m-1
      const flap=left?child.slice(0,take):child.slice(child.length-take)
      const rc=[...flap].reverse().map(s=>s==='M'?'V':'M').join('')
      const hinge=(seed&2**(k-1))?'V':'M'
      yield left ? rc+hinge+child : child+hinge+rc
    }
  }
}

test('registered signs compare with independent vertex costs and exact witnesses',()=>{
  let count=0
  for(let n=1;n<=9;n++) for(let v=0;v<3**(n-1);v++){
    const signs=n===1?'':Array.from(v.toString(3).padStart(n-1,'0'),c=>'?MV'[c]).join('')
    for(const edge of [1,2,3]){
      const gaps=Array(n).fill(3)
      gaps[0]=edge;gaps[n-1]=4-edge
      const strip={signs,gaps}
      const a=tightProgram(strip)
      assert.equal(a.found,optimum(strip)<=Math.ceil(Math.log2(n)))
      if(a.found) verify(strip,a.moves)
      count++
    }
  }
  assert.equal(count,29523)
})

test('all tight shapes at 244–256 panels with planted words, erasures and mutations',()=>{
  let total=0,yes=0,words=0
  function check(strip,requirePass){
    const a=tightProgram(strip), b=within(strip,8)
    assert.equal(a.stats.mode,'registered')
    if(requirePass) assert.ok(a.found)
    assert.equal(a.found,b.found)
    if(a.found){
      assert.equal(a.moves.length,8)
      replay(strip,{foldable:true,moves:a.moves})
      yes++
    }
    total++
  }
  for(let n=244;n<=256;n++){
    let shapes=0
    for(const signs of witnesses(n,8,181)){
      shapes++;words++
      const gaps=Array(n).fill(3)
      check({gaps,signs},true)
      const i=(shapes*1103)%(n-1)
      const mutant=signs.slice(0,i)+(signs[i]==='V'?'M':'V')+signs.slice(i+1)
      check({gaps,signs:mutant},false)
      const partial=[...signs].map((s,j)=>(j*13+i)%17<3?s:'?').join('')
      check({gaps,signs:partial},true)
      gaps[0]=1+shapes%3;gaps[n-1]=3-shapes%3
      check({gaps,signs:partial},false)
    }
    assert.equal(BigInt(shapes),tightShapes(n))
  }
  console.log({words,total,yes})
})

test('million-panel experiment checks all 60 shapes after one summary pass',()=>{
  const k=20,n=2**k-10,gaps=Array(n).fill(1)
  const signs='?'.repeat(12345)+'M'.repeat(40)+'?'.repeat(n-1-12385)
  const a=tightProgram({gaps,signs})
  assert.equal(a.found,false)
  assert.equal(a.stats.shapes,60)
  assert.equal(a.stats.blocks,16)
  assert.equal(a.stats.shifts,11)
  assert.equal(within({gaps,signs},k).found,false)
  // An independent positive with the same N. Recover the full word by
  // undoing each turn of a chosen path, then replay on original vertices.
  const word=witnesses(n,k,912573).next().value
  const b=tightProgram({gaps,signs:word})
  assert.ok(b.found)
  replay({gaps,signs:word},{foldable:true,moves:b.moves})
  console.log('Million-panel negative and positive, shapes checked',a.stats.shapes,b.stats.shapes)
})
