// Build the offline experiment directly from independent, checked frames.
import {batches} from './batches.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {replay} from '../construction/verify.mjs'
import {readFileSync,writeFileSync} from 'node:fs'
import assert from 'node:assert/strict'

const original=batches(256)
let target='M'
for(let i=0;i<8;i++)target+=target.replace(/[MV]/g,x=>x==='M'?'V':'M')
const cases={}
for(const skip of [0,...original[0].map(t=>t.h)]){
  const ps=[original[0].filter(t=>t.h!==skip),...original.slice(1)]
  const a=auditTips(256,ps,{strict:true,visibility:'swing'})
  const b=replay(256,ps,{trace:true,effective:true})
  assert.equal(a.word,b.word)
  assert.equal(a.contacts,0)
  const wrong=[...a.word].filter((x,i)=>x!==target[i] && x!=='?').length
  const blank=[...a.word].filter(x=>x==='?').length
  if(skip) assert.ok(wrong+blank>0)
  else assert.equal(a.word,target)
  if([72,66,62].includes(skip))assert.equal(wrong+blank,16)
  assert.ok([...a.word].every((x,i)=>!(i%2)||x===target[i]))
  console.log({skip,turns:a.cost,wrong,blank})
  cases[skip]=b.trace.map(({phase,h,sense,sites,word})=>
    [phase,h,sense,sites,sites.map(j=>word[j-1]).join('')])
}
if(process.argv[2]){
  const html=readFileSync(new URL('./trace.html',import.meta.url),'utf8')
  writeFileSync(process.argv[2],html.replace('/*DATA*/null',JSON.stringify({cases,target})))
}
