// Fast inner loop and a reproducible, dependency-free algorithm audit.
// Rollback on an error is unnecessary. No source or fixture is written.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { readdirSync, readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { parseArgs } from 'node:util'
import { dyadic } from './dyadic.mjs'
import { table } from './table.mjs'
import { sparse } from './sparse.mjs'
import { falsify } from './falsify.mjs'
import { families, quadratic, verify } from './quadratic.mjs'

const dir=fileURLToPath(new URL('.',import.meta.url))
const {values}=parseArgs({options:{quick:{type:'boolean'}}})
for (const solver of [sparse,dyadic]) {
  const result=falsify(solver)
  console.log(solver.name,result)
  assert.ok(result.ok,JSON.stringify(result))
}
if (values.quick) process.exit(0)
const tests=readdirSync(dir).filter(s=>s.endsWith('.test.mjs')).sort()
assert.ok(tests.length)
execFileSync(process.execPath,['--test',...tests],{cwd:dir,stdio:'inherit'})

// Recompute deterministic fields and verify the raw measurements. Fresh
// timing runs are separate. Runtime noise cannot fail a correct solver.
const raw=readFileSync(dir+'timings.json','utf8').replaceAll('\r\n','\n')
assert.equal(createHash('sha256').update(raw).digest('hex'),
  '44f2434c419d45d7231f3d4672a6e17d4bd2c615c27ce9bab528070e9c862253', 'Study 009 archive changed')
const archive=JSON.parse(raw)
assert.equal(readFileSync(dir+'table.tex','utf8').replaceAll('\r\n','\n'),table(archive),'Rebuild table.tex from the measurements')
const hash=createHash('sha256')
let rowIndex=0
for (const n of [512,4096,16384]) {
  for (const [family,input] of Object.entries(families(n))) {
    const row=archive.rows[rowIndex++]
    assert.equal(row.family,family)
    assert.equal(row.n,n)
    hash.update(JSON.stringify([n,family,input])+'\n')
    for (const name of ['quadratic','sparse','dyadic']) {
      const data=row[name]
      assert.equal(data.ms.length,5)
      assert.ok(data.ms.every(t=>t>0 && Number.isFinite(t)))
      assert.equal(data.median,data.ms.toSorted((a,b)=>a-b)[2])
      assert.ok(data.peakKiB>0)
      const answer=name==='quadratic' ? {moves:quadratic(input),states:(n+1)*(n+2)/2}
        : name==='sparse' ? sparse(input) : dyadic(input)
      verify(input,answer.moves)
      assert.equal(answer.moves.length,row.quadratic.turns)
      assert.equal(answer.moves.length,data.turns)
      assert.equal(answer.states ?? answer.wideStates+answer.bandStates,data.states)
      if (name==='sparse') {
        assert.equal(answer.threshold,data.threshold)
        assert.equal(answer.heavy,data.heavy)
      }
      if (name==='dyadic') assert.equal(answer.levels,data.levels)
    }
  }
}
assert.equal(archive.rows.length,rowIndex)
assert.equal(hash.digest('hex'),archive.inputs)
assert.equal(archive.inputs,'f569079011d13a52836700fb2c3f9269e2239ff74c6e4b48ff3cd535c3a156d9')
console.log('Verified 15 measured inputs, all costs, table sizes and 45 replayed witnesses.')
