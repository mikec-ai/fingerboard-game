import assert from 'node:assert/strict'
import {test} from 'node:test'
import {upper,price,chooseUpper} from './upper.mjs'
import {packet} from '../transfer/packet.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {foldWrites} from '../transfer/strides-fold.mjs'
import {auditWrites} from '../transfer/strides.mjs'

function check(n,phases,{first='M',pleat=false}={}){
  const z=first==='M'?1:-1
  const writes=foldWrites(phases,{strict:true})
  assert.deepEqual(auditWrites(n,writes,pleat?[z,-z]:z),{ok:true})
}
test('small strict stacks and parity coupling with either terminal choice',()=>{
  for(let n=0;n<=144;n++)for(const flip of [false,true]){
    const goal={first:n%2?'V':'M',pleat:n%4<2}
    const p=upper(n,{...goal,flip,ratios:[.5]})
    const a=auditTips(n,p.phases,{strict:true})
    assert.equal(a.contacts,0)
    assert.equal(a.cost,p.cost)
    check(n,p.phases,goal)
  }
  const n=511
  assert.ok(upper(n,{flip:true}).switched>0)
  assert.equal(upper(n,{flip:false}).switched,0)
  for(const couple of [true,false])check(n,upper(n,{couple}).phases)
  assert.throws(()=>upper(-1))
  assert.throws(()=>upper(2**50+1))
})
test('frozen suite, nearby and irregular lengths, both signs and pleats',()=>{
  const rows=[]
  for(const j of [5,8,10,14,20,30,50]){
    for(const n of new Set([2**j-1,2**j,Math.min(2**50,2**j+1),Math.floor(5*2**j/7)])){
      const control=price(packet(n))
      const p=upper(n)
      assert.equal(price(chooseUpper(n)),Math.min(control,p.cost))
      for(const first of ['M','V'])for(const pleat of [false,true]){
        const goal={first,pleat}
        check(n,upper(n,goal).phases,goal)
      }
      rows.push([n,control,p.cost,Math.min(control,p.cost)])
    }
  }
  console.log('n,Packet,proposed,portfolio\n'+rows.join('\n'))
})
