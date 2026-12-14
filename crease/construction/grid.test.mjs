import assert from 'node:assert/strict'
import {test} from 'node:test'
import {grid,interpolate} from './grid.mjs'
import {replay} from './verify.mjs'
import {slotCount} from './slots.mjs'

test('complete grid programs on arbitrary lengths and four targets',()=>{
  const cases=[...Array.from({length:385},(_,i)=>i),411,552,740,945,1162]
  for(let j=10;j<=13;j++)cases.push(2**j-1,2**j,2**j+1)
  for(const n of cases) {
    for(const first of ['M','V'])for(const pleat of [false,true]){
      const plan=grid(n,{first,pleat})
      const target=(pleat?(first==='M'?'MV':'VM'):first+first).repeat(Math.ceil(n/2)).slice(0,n)
      assert.equal(replay(n,plan,{effective:true}).word,target)
    }
  }
  for(const n of [12345,16383,16384,16385,32767]){
    const plan=grid(n)
    assert.equal(replay(n,plan,{effective:true}).word,'M'.repeat(n))
    assert.equal(replay(n,plan,{effective:true,finite:true}).word,'M'.repeat(n))
  }
})
test('wide construction and integer limits',()=>{
  for(const n of [0,17,255,4095]){
    const plan=grid(n,{wide:true})
    assert.equal(replay(n,plan,{effective:true}).word,'M'.repeat(n))
  }
  for(const n of [-1,2.1,2**50+1,NaN])assert.throws(()=>grid(n),RangeError)
  for(let m=3;m<=50;m++) {
    const plan=grid(2**m)
    const K=slotCount(m), M=(2*K+1)*(2*(8*K+4)**2+1)
    // Each batch costs at most four setups, four copies of each
    // address and three singleton turns per address.
    const singleton=4*(m+1)+7
    const large=4*(m+1)+7*(2*M+2*K)
    const limit=3+(8*m+M)*singleton+5*m*large
    assert.ok(plan.reduce((a,p)=>a+p.length,0)<=limit)
    assert.ok(plan.every(p=>p.every(({h})=>Number.isSafeInteger(h)&&h>=1&&h<=2**m)))
  }
})
test('discrete interpolation, exact near boundaries and beyond 64-bit positions',()=>{
  assert.equal(interpolate([10n,11n],2n),null)
  for(const K of [1,2,5,11,15]) for(const e of [2n,12n,91n]){
    const w=1n<<e, R=2n*(8n*BigInt(K)+4n)**2n+1n
    const stops=Array.from({length:2*K},(_,i)=>R*w/2n+2n*BigInt(i)*R*w+BigInt(i%3-1)*w/4n)
    const path=interpolate(stops,w)
    let gap=0n, x=0n, i=0
    for(const y of path){
      assert.ok(y>x&&y-x>=gap)
      gap=y-x
      if(y===stops[i]){i++;assert.ok(gap<4n*BigInt(i)*w)}
      else assert.equal(y%w,w/2n)
      x=y
    }
    assert.equal(i,stops.length)
  }
})
