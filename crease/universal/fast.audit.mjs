// Compile actual Lean programs and replay the wire output with two
// independent geometric oracles. Neither oracle calls the Lean code.
import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import {auditTips} from '../transfer/tips.mjs'
import {checkPattern} from '../transfer/periodic-audit.mjs'

const cases=[]
for(let i=2;i<128;++i){
  const w=i.toString(2).slice(1).replaceAll('0','M').replaceAll('1','V')
  for(const n of [0,1,2,7,31,127,503])cases.push([n,w])
}
for(const w of ['MMV','MMVV','VVMVMMV']){
  for(const j of [5,8,10,14,20,30,50]){
    const N=2**j
    for(const n of [N-1,N,N+1,Math.floor(5*N/7)])if(n<=2**50)cases.push([n,w])
  }
}

const output=execFileSync(process.env.LEAN??'lean',
  ['--run',fileURLToPath(new URL('./FastExport.lean',import.meta.url))],
  {input:cases.map(([n,w])=>n+' '+w+'\n').join(''),encoding:'utf8',maxBuffer:64*1024*1024})
const rows=output.trimEnd().split('\n')
assert.equal(rows.length,cases.length)
let accepted=0,dense=0
function unpack(s){
  const m=/^([LR])([MV])(-?\d+)$/.exec(s)
  assert.ok(m)
  const h=Number(m[3])
  assert.ok(Number.isSafeInteger(h))
  return {left:m[1]==='L',sense:m[2],h}
}
for(const [k,[n,w]] of cases.entries()){
  const goal=(w+w).split('')
  const mixed=[0,1].every(r=>new Set(goal.filter((_,i)=>i%2===r)).size===2)
  const row=rows[k]
  assert.equal(row!=='-',mixed)
  if(!mixed)continue
  accepted++
  const [price,body]=row.split(':')
  const plan=body?body.split('|').map(line=>line.split(' ').map(unpack)):[]
  const count=plan.reduce((sum,phase)=>sum+phase.length,0)
  assert.equal(count,Number(price))
  const a=Math.max(4,BigInt(n).toString(2).length)
  assert.ok(count*Math.floor(Math.log2(a))<=64*w.length*a*a)
  assert.deepEqual(checkPattern(n,plan,w,{strict:true}),{ok:true})
  if(n<=65535){
    dense++
    assert.equal(auditTips(n,plan,{strict:true,visibility:'swing'}).word,
      w.repeat(Math.ceil(n/w.length)).slice(0,n))
  }
  if(n===2**50-1)console.log('Lean mixed compiler',w,n,count)
}
console.log('Lean cases',cases.length,'accepted and checked',accepted,'also on ordered stacks',dense)
