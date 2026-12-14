import { execFileSync } from 'node:child_process'
import { readFileSync, readdirSync } from 'node:fs'
import { createHash } from 'node:crypto'
import { fileURLToPath } from 'node:url'
import assert from 'node:assert/strict'
import { audit } from './bench.mjs'
import { challenge, localOnly } from './challenge.mjs'
import { table } from './table.mjs'

const dir=fileURLToPath(new URL('.',import.meta.url))
const quick=challenge()
assert.deepEqual(quick,{ok:true,seed:1293083,trials:192,queries:3126},JSON.stringify(quick,(_,x)=>typeof x==='bigint'?x.toString():x))
const trap=challenge(localOnly)
assert.equal(trap.kind,'possible')
assert.deepEqual(trap.strip.gaps,[3,1,1,2,2,1,1,3])
assert.equal(trap.strip.signs,'M???V??')
console.log('Mixed cuts',quick,'Rejected the local-only shortcut on',trap.strip.signs)
if (process.argv.includes('--quick')) process.exit(0)

const tests=readdirSync(dir).filter(f=>f.endsWith('.test.mjs')).sort()
for (const name of ['baseline','oracle','prices','structure']) assert.ok(tests.includes(name+'.test.mjs'))
execFileSync(process.execPath,['--test','--test-timeout=180000',...tests],{cwd:dir,stdio:'inherit'})
const read=name=>readFileSync(dir+name,'utf8').replaceAll('\r\n','\n')
const raw=read('timings.json')
assert.equal(createHash('sha256').update(raw).digest('hex'),
  'a6ea5f4fb6c3a1605dccb5948275907fa5eb1d055e0635c6a103297e88e7f8c9','Archived measurements changed')
const archive=JSON.parse(raw)
assert.equal(archive.inputs,'44d49cba37801fee4641d7542ec2a0a2453e9367fd50f3f6ca05bd86c63ca53f')
audit(archive)
assert.equal(read('table.tex'),table(archive),'Rebuild table.tex from the archived timings')
console.log('Verified all 18 signed frontiers, 54 median timings and the manuscript table.')
