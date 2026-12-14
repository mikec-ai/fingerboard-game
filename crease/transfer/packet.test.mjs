import assert from 'node:assert/strict'
import {test} from 'node:test'
import {replaySelective} from '../construction/selective.mjs'
import {auditGrid} from '../construction/grid.audit.mjs'
import {packet} from './packet.mjs'

function check(n,goal,stack=false) {
  const p=packet(n,goal)
  const {cost}=auditGrid(n,p,goal)
  assert.ok(cost<=n)
  // auditGrid permits equal address gaps. Check the stronger no-tip
  // hypothesis on its certified dyadic-prefix/convex-suffix transcripts.
  for(const phase of p) {
    for(let i=2;i<phase.length;i++) {
      assert.notEqual(phase[i].h-phase[i-1].h,phase[i-1].h-phase[i-2].h)
    }
  }
  if(stack) {
    const {word}=replaySelective(n,p)
    const {first,pleat}=goal
    const second=pleat ? (first==='M'?'V':'M') : first
    assert.equal(word,(first+second).repeat(Math.ceil(n/2)).slice(0,n))
  }
}

test('whole-side program clears the strict stack and both unbounded rays',()=>{
  for(let n=0;n<=128;n++) {
    for(const first of ['M','V']) for(const pleat of [false,true]) check(n,{first,pleat},true)
  }
  for(const n of [191,255,333,510,511,512,513,721,1023,1111,1905]) {
    check(n,{first:'M',pleat:false},true)
  }
})

test('both sides of powers, irregular lengths and symbolic coverage',()=>{
  for(let j=3;j<=50;j++) {
    for(const n of [2**j-1,2**j,2**j+1,Math.floor(5*2**j/7)]) {
      if(n>2**50) continue
      check(n,{first:j%2?'M':'V',pleat:n%3===0})
    }
  }
  for(const n of [-1,1.5,2**50+1]) assert.throws(()=>packet(n),RangeError)
  assert.throws(()=>packet(20,{first:'X'}),TypeError)
})
