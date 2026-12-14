// Refresh only the embedded plan data. No external code is loaded by the page.
import { readFileSync, writeFileSync } from 'node:fs'
import { replay } from '../verify.mjs'

const file = new URL('index.html', import.meta.url)
const original = readFileSync(file, 'utf8')
const block=/<script id="plans" type="application\/json">(.*?)<\/script>/s
if(!block.test(original))throw Error('Missing plans')
const input = process.argv[2]
const plans = input ? JSON.parse(readFileSync(input, 'utf8')) :
  JSON.parse(original.match(block)[1]).filter(p=>!['Rays','Sweep'].includes(p.label)).map(({steps,...rest})=>({
    ...rest, phases:steps.map(phase=>phase.map(([h,left,sense])=>({h,left:Boolean(left),sense})))
  }))
if(!input){
  const { rays }=await import('../rays.mjs')
  const { sweep }=await import('../sweep.mjs')
  for(const n of [31,255]){
    plans.push({n,phases:sweep(n),label:'Sweep'},{n,phases:rays(n),label:'Rays'})
  }
}
const data = plans.map(({n,phases,finite=false,label=''})=>{
  if(!Number.isSafeInteger(n)||n<1||n>255||!phases.every(p=>p.length))throw Error('Unsupported dimensions')
  if(!/^[a-zA-Z0-9 .·-]{0,24}$/.test(label))throw Error('Unexpected label')
  const {word}=replay(n,phases,{finite,effective:true})
  if(word!=='M'.repeat(n))throw Error('Unsolved plan')
  return {n,finite,label,steps:phases.map(p=>p.map(t=>[t.h,+t.left,t.sense]))}
})
if(!data.some(p=>p.n===15&&!p.finite))throw Error('A strict 15-site plan is required')
writeFileSync(file,original.replace(block,'<script id="plans" type="application/json">'+JSON.stringify(data)+'</script>'))
