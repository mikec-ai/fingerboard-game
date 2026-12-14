// Replay all completed cases. No clocks, file rewrites or Git required.
import { createHash } from 'node:crypto'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { corpus, methods, samples } from './corpus.mjs'
import { frozen, inputs, reference, solve } from './protocol.mjs'
import { summary, table } from './table.mjs'
import { extended, extraSolve, scaleInputs } from './scale.mjs'

const read=name=>readFileSync(new URL(name,import.meta.url),'utf8').replaceAll('\r\n','\n')
function audit(source,resultFile,sha,cases,digest,planner) {
  const raw=read(source)
  assert.equal(createHash('sha256').update(raw).digest('hex'),sha)
  const archive=JSON.parse(raw)
  frozen()
  assert.equal(archive.inputs,digest)
  assert.equal(archive.rows.length,cases.length)
  let completed=0
  for(const [i,c] of cases.entries()) {
    const row=archive.rows[i]
    const meta=Object.fromEntries(Object.entries(row).filter(([k])=>!methods.includes(k)))
    assert.deepEqual(meta,reference(c))
    for(const method of methods) {
      const entry=row[method]
      if(entry.status==='timeout') {
        assert.deepEqual(entry,{status:'timeout'})
        continue
      }
      assert.equal(entry.status,'ok')
      assert.ok(Number.isInteger(entry.reps) && entry.reps>=1 && entry.reps<=256)
      assert.ok(Number.isInteger(entry.peakKiB) && entry.peakKiB>0)
      assert.equal(entry.ms.length,samples)
      assert.ok(entry.ms.every(ms=>Number.isFinite(ms)&&ms>0))
      // JSON stores Infinity as null. Handle it explicitly so an accidental
      // NaN would fail earlier than serialization.
      const solution=planner(c.strip,method)
      assert.equal(solution.turns,meta.turns ?? Infinity)
      assert.deepEqual(entry.result,JSON.parse(JSON.stringify(solution)))
      completed++
    }
  }
  assert.equal(read(resultFile),table(archive))
  console.log(source,completed,'of',cases.length*methods.length,'completed and verified')
  return archive.rows
}
const first=audit('measurements.json','results.md',
  '65ce3456e9b434cc181555e13bd69ddfba2894887d0478daaa895c5c2f0d49d9',corpus(),inputs,solve)
const next=audit('scale.json','scale.md',
  '4629510758f71b62ae5ecc88c014aabaf78480a72b473379977ba826f16bc73f',extended,scaleInputs,extraSolve)
for(const group of ['primary','distributed','extended']){
  const rows=group==='extended'?next:first
  assert.equal(rows.filter(r=>r.group===group && r.power).length,group==='primary'?6:0)
  console.log(group,summary(rows,group).geometricMean)
}
