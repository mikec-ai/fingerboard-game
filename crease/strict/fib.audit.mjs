// Check actual Lean hinges and all final signs, including blank sites.
import {execFileSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
import {replay} from '../construction/verify.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {geometry,expand} from './golden.mjs'

const output=execFileSync(process.env.LEAN??'lean',
  ['--run',fileURLToPath(new URL('./FibExport.lean',import.meta.url))],
  {encoding:'utf8',maxBuffer:16*1024*1024})
const cases=new Set()
let symbols=0
for(const line of output.trim().split('\n')){
  const [is,ms,ns,word,...hinges]=line.split(' ')
  const n=Number(ns),i=Number(is),m=Number(ms)
  const p=hinges.map(tag=>({h:Number(tag.slice(2)),left:tag[0]==='L',sense:tag[1]}))
  assert.equal(word.length,n)
  assert.equal(replay(n,[p],{effective:true}).word,word)
  assert.equal(auditTips(n,[p],{strict:true,visibility:'swing'}).word,word)
  const {offsets,d}=geometry(2**30,i)
  const t=p.length-2, sense=p.at(-1).sense
  assert.ok(t===2*m+1||t===2*m+2)
  // The standalone copies use tight guards, before reference padding.
  const start=offsets.length-1-2*(m+1)
  const relative=offsets.slice(start).map(x=>x-offsets[start])
  assert.equal(2*(relative.at(-1)+d)+1,n)
  assert.deepEqual(expand({h:(n+1)/2,offsets:relative,t,d,sense}),p)
  cases.add([i,m,t,sense].join(':'))
  symbols+=n
}
assert.equal(cases.size,48)
console.log('Lean Fibonacci phases',cases.size,'signed or blank sites',symbols)
