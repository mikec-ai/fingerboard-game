import assert from 'node:assert/strict'
import {test} from 'node:test'
import {pebble} from './pebble.mjs'
import {replay} from './verify.mjs'

function check(n, full=true) {
  for (const first of ['M','V']) for (const pleat of [false,true]) {
    const plan=pebble(n,{first,pleat})
    const pair=pleat ? (first==='M'?'MV':'VM') : first+first
    const result=replay(n,plan,{effective:true})
    assert.equal(result.word,pair.repeat(Math.ceil(n/2)).slice(0,n))
    if (!full) return
    assert.deepEqual(replay(n,plan,{finite:true,effective:true}),result)
  }
}

test('backward reflection construction with strict ends and clipped grids',()=>{
  for(let n=0;n<=512;n++) check(n)
  for(let j=10;j<=14;j++) for (const a of [-1,0,1]) check(2**j+a,a===-1)
  for (const n of [721,1111,1905,2937,6378,12473,32767]) check(n,false)
})

test('recursive checkpoint bound without expanding large strips',()=>{
  for(let j=2;j<=50;j++) for(const a of [-1,0,1]){
    const n=2**j+a
    if(n>2**50) continue
    const m=a>0?j+1:j
    const L=m-1, D=Math.ceil(Math.log2(L))
    // At most L signed doublings per depth. At most 1+2D
    // translations at each leaf. Up to four dyadic grids and two repairs per gain.
    const gains=L*(1+3*D)
    const plan=pebble(n)
    assert.ok(plan.length<=3+6*gains)
    assert.ok(plan.reduce((s,p)=>s+p.length,0)<=3+(4*(m+2)+2)*gains)
    assert.ok(plan.every(p=>p.every(t=>Number.isSafeInteger(t.h)&&t.h>=1&&t.h<=n)))
    // Each positive local increment exceeds the sum of all following
    // increments. In particular no old tip can reach a later hinge.
    for (const p of plan) for (let i=1; i<p.length; i++) {
      assert.ok(p[i].h-p[i-1].h > p.at(-1).h-p[i].h)
    }
  }
  for(const n of [-1,1.2,2**50+1,NaN]) assert.throws(()=>pebble(n),RangeError)
  assert.throws(()=>pebble(42,{first:'?'}),TypeError)
})
