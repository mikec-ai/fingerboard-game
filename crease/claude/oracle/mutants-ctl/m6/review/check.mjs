// The extracted Crease-source.zip needs only Node 24 for this study.
// Measurements are verified, never overwritten or repeated by the checks.
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import assert from 'node:assert/strict'
import { audit } from './ablation.mjs'
import { checkTables } from './paper-check.mjs'
import { project, shortestMixed } from './mixed.mjs'
import { schedule } from './scan.mjs'
import { optimum } from './oracle/vertex.mjs'
import { replay } from '../mixed/oracle.mjs'

const cwd=fileURLToPath(new URL('.',import.meta.url))
const run=(...args)=>execFileSync(process.execPath,args,{cwd,stdio:'inherit'})
const residual=h=>project(project('M????VM',h,false).signs,4,false).signs
for (const [h,expected] of [[7,2],[6,3]]) {
  const strip={gaps:[1,1,1,1],signs:residual(h)}
  assert.equal(optimum(strip),expected)
  assert.equal(shortestMixed(strip).turns,expected)
}
// Mutant cache deliberately forgets pin positions. The second lookup
// must be wrong. Otherwise the cheaper summary has not been challenged.
const cache=new Map()
function forget(s) {
  const key=[...s].sort().join('')
  if(!cache.has(key)) cache.set(key,optimum({gaps:[1,1,1,1],signs:s}))
  return cache.get(key)
}
assert.equal(forget(residual(7)),2)
assert.notEqual(forget(residual(6)),3)
for (const strip of [{signs:'M???V??',gaps:Array(8).fill(1)},
    {signs:'M???V',gaps:[1,2,2,1,1,2]},{signs:'???',gaps:[2,1,2,3]}]){
  const a=shortestMixed(strip), b=schedule(strip)
  assert.equal(a.turns,optimum(strip))
  assert.equal(Number.isFinite(a.turns),b.foldable)
  replay(strip,b)
  replay(strip,{...a,foldable:b.foldable})
}
console.log('Rejected pin-count cache. Right turns 7,4 versus 6,4 need 2 versus 3 more turns.')
if(!process.argv.includes('--quick')) {
  run('--test','scan.test.mjs','mixed.test.mjs')
  run('oracle/check.mjs','--mixed')
  run('explore/check.mjs')
  const report=audit()
  assert.deepEqual(report,JSON.parse(readFileSync(cwd+'ablation.json','utf8')))
  console.log('Distinct states solved over the 40 fixed diagnostic strips',report.totals)
  run('bench/check.mjs')
  run('workload/check.mjs')
  checkTables(report.totals)
}
