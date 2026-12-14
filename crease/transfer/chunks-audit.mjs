// A long check. Partition the strip by residue to limit peak memory.
// Every input progression stays in the same chronological position.
import assert from 'node:assert/strict'
import {chunks} from './packet-chunks.mjs'
import {foldWrites} from './strides-fold.mjs'
import {auditWrites} from './strides.mjs'

const n=2**50-1, plan=chunks(n)
const writes=foldWrites(plan,{strict:true})
const split=27n
let period=1n
for(const w of writes){
  assert.ok(w.start>=0n && w.start+(w.count-1n)*w.step<BigInt(n))
  if(w.count===1n)continue
  let odd=w.step
  while(odd%2n===0n)odd/=2n
  assert.ok(odd%period===0n || period%odd===0n)
  if(odd>period)period=odd
}
const cycles=new Map()
function offset(step){
  const d=step%split
  if(!cycles.has(d)){
    const first=new Map()
    let i=0n
    while(!first.has(i*d%split)){first.set(i*d%split,i);i++}
    cycles.set(d,{first,cycle:i})
  }
  return cycles.get(d)
}
const target=Array(Number(period>split?period/split:1n)).fill(1)
let total=0n
for(let r=0n;r<split;r++){
  const slice=[]
  for(const w of writes){
    const {first,cycle}=offset(w.step)
    const i=first.get((r+split-w.start%split)%split)
    if(i===undefined || i>=w.count)continue
    const count=1n+(w.count-1n-i)/cycle
    total+=count
    slice.push({start:(w.start+i*w.step-r)/split,count,step:w.step*cycle/split,value:w.value})
  }
  assert.deepEqual(auditWrites((BigInt(n)+split-1n-r)/split,slice,target),{ok:true})
  console.log('verified residue',Number(r),'of',Number(split))
}
assert.equal(total,writes.reduce((s,w)=>s+w.count,0n))
console.log(n,plan.reduce((s,p)=>s+p.length,0),writes.length,total,'including last writes passed')
