// Run from repository root with Node 24, using a quiet host.
// node crease/review/workload/run.mjs > /tmp/fresh-workload.json
import { execFileSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'
import { cpus } from 'node:os'
import assert from 'node:assert/strict'
import { corpus, methods, sizes, repetitions, rounds } from './corpus.mjs'
import { batch, inputs, frozen, verify } from './protocol.mjs'

function sample(job,objective,method,q,reps,expected) {
  global.gc()
  let got
  const start = performance.now()
  for (let i=0;i<reps;i++) got=batch(job,objective,method,q)
  const elapsed=(performance.now()-start)/reps
  if (q) assert.equal(got,expected)
  else assert.equal(typeof got,'function')
  return elapsed
}

function measure(job,objective) {
  const names = methods[objective]
  const meta = verify(job,objective)
  for (let i=0;i<8;i++) for (const name of names) batch(job,objective,name,64)
  const build = [], samples = sizes.map(()=>Object.fromEntries(names.map(m=>[m,[]])))
  for (let round=0;round<rounds;round++) {
    build.push(sample(job,objective,'index',0,16))
    for (let j=0;j<sizes.length;j++) {
      const i=(j+round)%sizes.length
      for (let k=0;k<names.length;k++) {
        const name=names[(k+round+i)%names.length]
        const t=sample(job,objective,name,sizes[i],repetitions[i],meta.prefixes[i].checksum)
        samples[i][name].push(t)
      }
    }
  }
  return {...meta,build,samples,peakKiB:process.resourceUsage().maxRSS}
}

frozen()
if (process.argv[2]==='measure') {
  console.log(JSON.stringify(measure(corpus()[Number(process.argv[3])],process.argv[4])))
} else {
  const rows=[]
  for (let i=0;i<corpus().length;i++) for (const objective of Object.keys(methods)) {
    const text=execFileSync(process.execPath,['--expose-gc',fileURLToPath(import.meta.url),
      'measure',String(i),objective],{encoding:'utf8'})
    const row=JSON.parse(text)
    console.error(row.name,row.range,objective,'done')
    rows.push(row)
  }
  console.log(JSON.stringify({inputs,node:process.version,cpu:cpus()[0].model,
    platform:process.platform,rows}))
}
