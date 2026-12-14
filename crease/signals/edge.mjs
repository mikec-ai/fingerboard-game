// Direct coordinate replay for a second, guard-sensitive audit. At a power
// of four the endpoint is touched only by the last singleton. Delete it
// and require the old endpoint to be a legal exterior guard instead.
import assert from 'node:assert/strict'
import {challenger} from './challenger.mjs'
import {replay} from '../construction/verify.mjs'
import {auditTips} from '../transfer/tips.mjs'

let target='M'
while(target.length<=65536)target+=target.replace(/[MV]/g,x=>x==='M'?'V':'M')
function verify(n,program){
  const vertices=replay(n,program,{effective:true})
  const ordered=auditTips(n,program,{strict:true,visibility:'swing'})
  assert.equal(vertices.word,target.slice(0,n))
  assert.equal(ordered.word,vertices.word)
  assert.equal(ordered.contacts,0)
  assert.equal(ordered.cost,vertices.cost)
  return ordered.cost
}
for(let n=1;n<=256;n++)verify(n,challenger(n))
for(let m=1;m<=8;m++){
  const n=4**m,plan=challenger(n)
  const full=verify(n,plan)
  assert.equal(full,(2*m-1)*2**m+2)
  assert.equal(plan.length,2**(m+1)-1)
  const last=plan.pop()
  assert.equal(last.length,1)
  assert.equal(last[0].h,n)
  const clipped=verify(n-1,plan)
  assert.equal(clipped,full-1)
  const ordinary=verify(n-1,challenger(n-1))
  assert.throws(()=>replay(n-1,[...plan,last]),e=>e.code==='EXTERIOR')
  console.log({n,full,ordinary,clipped})
}
assert.equal(verify(65537,challenger(65537)),3843)
