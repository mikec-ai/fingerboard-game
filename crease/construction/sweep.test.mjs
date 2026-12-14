import assert from 'node:assert/strict'
import {test} from 'node:test'
import {advance, batched, quadratic, sweep, retarget} from './sweep.mjs'
import {replay} from './verify.mjs'

function exercise(n, cover, all=true) {
  const base = sweep(n,{cover})
  for (const first of ['M','V']) for (const pleat of [false,true]) {
    const plan = retarget(base,{first,pleat})
    const repeat = pleat ? (first==='M'?'MV':'VM') : first+first
    const target = repeat.repeat(Math.ceil(n/2)).slice(0,n)
    const result = replay(n,plan,{effective:true})
    assert.equal(result.word,target)
    if (!all) return
    assert.deepEqual(replay(n,plan,{effective:true,finite:true}),result)
  }
}

test('uniform and both pleat directions, cut or infinite material',()=>{
  for(let n=0;n<=512;n++) exercise(n,batched)
  for(let j=10;j<=14;j++) for(const a of [-1,0,1]) exercise(2**j+a,batched,a===-1)
  assert.deepEqual(sweep(1023,{first:'V',pleat:true}),retarget(sweep(1023),{first:'V',pleat:true}))
  for(const n of [-1,2.1,2**50+1,NaN]) assert.throws(()=>sweep(n),RangeError)
  assert.throws(()=>sweep(8,{first:'?'}),TypeError)
})

test('force the asymptotic construction even when heuristics win',()=>{
  for(let n=0;n<=256;n++) exercise(n,quadratic,false)
  for(const n of [511,1024,2049,4095,8191,16383]) exercise(n,quadratic,false)
})

test('convex paths include every address, including the first gap from zero',()=>{
  let D=[]
  for(let j=1;j<=50;j++){
    const P=2**j
    const {next,targets}=advance(P,D)
    const L=Math.ceil(Math.sqrt(2*j))
    assert.equal(new Set(next).size,j)
    assert.ok(next.every((d,i)=>Number.isSafeInteger(d)&&d>0&&d<P&&(!i||d>next[i-1])))
    for(const paths of [quadratic(P,targets),batched(P,targets,50-j)]) {
      assert.deepEqual(new Set(paths.flat()),new Set(targets))
      for (const path of paths) {
        let prev=0, gap=0
        for(const {x} of path) {
          assert.ok(x>prev && x-prev>=gap && x<P)
          gap=x-prev
          prev=x
        }
      }
    }
    const proofPaths=quadratic(P,targets)
    assert.ok(proofPaths.length<=12*L)
    assert.ok(proofPaths.every(p=>p.length<=L))
    D=next
  }
})

test('cost envelope and exact integer hinges without expanding large strips',()=>{
  for(let j=3;j<=50;j++)for(const a of [-1,0,1]){
    const n=2**j+a
    if(n>2**50)continue
    const m=a===-1?j-1:j
    let limit=6*(2*m+1)
    for(let i=1;i<=m-2;i++){
      const L=Math.ceil(Math.sqrt(2*i))
      limit+=12*L*(m-i+1+L)+8*i
    }
    const plan=sweep(n)
    assert.ok(plan.reduce((a,p)=>a+p.length,0)<=limit)
    assert.ok(plan.every(p=>p.every(t=>Number.isSafeInteger(t.h)&&t.h>=1&&t.h<=n)))
  }
})
