// Run once from a quiet host. Each worker measures a single input/method.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { cpus } from 'node:os'
import { fileURLToPath } from 'node:url'
import { input } from './inputs.mjs'
import { names, rounds, frozen, inputs, source, solvers, solve, replay, summary } from './methods.mjs'

function worker(name,family,n,seed) {
  const word=input(family,n,seed)
  const warm=['iid','bursts','motif','blocks','halves','scar'].map(f=>input(f,127,0x12345678))
  for (let i=0;i<5;i++) for (const s of warm) solve(s,name)
  replay(word,solve(word,name))
  const samples=[]
  let info
  for (let i=0;i<rounds;i++) {
    const sample={}
    global.gc()
    const answer=solve(word,name,sample)
    samples.push(sample)
    const row=replay(word,answer)
    if (info) assert.deepEqual(row,info)
    info=row
  }
  return {...info,samples,summary:summary(samples),peakKiB:process.resourceUsage().maxRSS}
}

function run() {
  const rows=frozen().map(({family,n,seed},i)=>{
    const row={n,family,seed}
    const offset=i%names.length
    for (const name of names.slice(offset).concat(names.slice(0,offset))) {
      const raw=execFileSync(process.execPath,['--expose-gc',fileURLToPath(import.meta.url),
        'worker',name,family,String(n),String(seed)],{encoding:'utf8'})
      row[name]=JSON.parse(raw)
    }
    for (const name of names) {
      assert.equal(row[name].turns,row.quadratic.turns)
      assert.equal(row[name].proof,row.quadratic.proof)
    }
    console.error(n,family,seed,row.quadratic.proof ?? '-',...names.map(k=>row[k].summary.ms.median.toFixed(3)))
    return row
  })
  return {source,solvers,inputs,node:process.version,cpu:cpus()[0].model,
    platform:process.platform,arch:process.arch,rounds,rows}
}

if (process.argv[2]==='worker') {
  const [name,family,n,seed]=process.argv.slice(3)
  console.log(JSON.stringify(worker(name,family,Number(n),Number(seed))))
} else console.log(JSON.stringify(run(),null,2))
