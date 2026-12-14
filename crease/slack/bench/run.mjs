import { spawnSync } from 'node:child_process'
import assert from 'node:assert/strict'
import { cpus } from 'node:os'
import { fileURLToPath } from 'node:url'
import { corpus, methods, samples, timeoutMs as originalTimeout, heapMiB } from './corpus.mjs'
import { inputs, frozen, solve as originalSolve, reference } from './protocol.mjs'

import { extended, extraSolve, scaleInputs, scaleTimeout } from './scale.mjs'

const followup=process.argv.includes('--scale')
const timeoutMs=followup?scaleTimeout:originalTimeout
const solve=followup?extraSolve:originalSolve

function time(cases,i,method) {
  const {strip}=cases[i]
  for(let pass=0;pass<12;pass++) {
    for(const c of warmup)
      if(c.group==='control' && c.strip.gaps.length<=8) solve(c.strip,method)
  }
  global.gc()
  const t=performance.now()
  const expected=solve(strip,method)
  const reps=Math.min(256,Math.max(1,Math.ceil(15/(performance.now()-t))))
  const ms=[]
  for(let round=0;round<samples;round++) {
    global.gc()
    let last
    const start=performance.now()
    for(let j=0;j<reps;j++) last=solve(strip,method)
    ms.push((performance.now()-start)/reps)
    assert.deepEqual(last,expected)
  }
  return {status:'ok',reps,ms,peakKiB:process.resourceUsage().maxRSS,result:expected}
}

function run(i,method) {
  const child=spawnSync(process.execPath,['--expose-gc','--max-old-space-size='+heapMiB,
    fileURLToPath(import.meta.url),'worker',String(i),method,...(followup?['--scale']:[])],
    {encoding:'utf8',timeout:timeoutMs,killSignal:'SIGKILL'})
  if(child.error?.code==='ETIMEDOUT') return {status:'timeout'}
  if(child.error || child.status!==0)
    throw Error(child.stderr || String(child.error ?? child.signal))
  return JSON.parse(child.stdout)
}

frozen()
const warmup=corpus()
const cases=followup?extended:warmup
if(process.argv[2]==='worker') {
  console.log(JSON.stringify(time(cases,Number(process.argv[3]),process.argv[4])))
} else {
  const meta=cases.map(reference)
  const rows=[]
  for(const [i,c] of cases.entries()) {
    const row={...meta[i]}
    for(let j=0;j<methods.length;j++) {
      const method=methods[(i+j)%methods.length]
      const result=run(i,method)
      if(result.status==='ok') assert.equal(result.result.turns,row.turns,c.id+' '+method)
      row[method]=result
    }
    rows.push(row)
    console.error(c.id,...methods.map(m=>row[m].status))
  }
  console.log(JSON.stringify({inputs:followup?scaleInputs:inputs,node:process.version,platform:process.platform,cpu:cpus()[0].model,rows}))
}
