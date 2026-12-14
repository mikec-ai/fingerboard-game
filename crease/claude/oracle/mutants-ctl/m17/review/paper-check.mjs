// Keep the three results tables in sync with the audited archives.
// Recompute ranges and wins on unrounded medians. Ties have no winner.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { comparison } from './workload/protocol.mjs'

const read = name => readFileSync(new URL(name,import.meta.url),'utf8')
const number = n => n.toLocaleString('en-US')
const ms = (row,method) => row[method].summary.ms.median
const methods = ['threshold','multiscale']

export function checkTables(totals) {
  const tex = read('paper.tex')
  function expectRow(...fields) {
    const expected = fields.join(' & ') + '\\\\'
    assert.ok(tex.split('\n').includes(expected),'Missing or inconsistent paper row '+expected)
  }
  const cases = JSON.parse(read('bench/timings.json')).rows.filter(r=>!r.quadratic.proof)
  const wins = cases.filter(r=>['quadratic','multiscale'].every(m=>ms(r,'threshold')<ms(r,m)))
  assert.ok(tex.includes('threshold solver won '+wins.length+' of '+cases.length+','))
  for (const n of new Set(cases.map(r=>r.n))) {
    const group = cases.filter(r=>r.n===n)
    const results = methods.flatMap(m=>{
      const ratios = group.map(r=>ms(r,'quadratic')/ms(r,m))
      const range = [Math.min(...ratios),Math.max(...ratios)]
      return [ratios.filter(x=>x>1).length+'/'+group.length,range.map(x=>x.toFixed(2)).join('--')]
    })
    expectRow(number(n),...results)
  }

  const jobs = comparison(JSON.parse(read('workload/measurements.json')).rows)
  const labels = {nested:'Nested',punctured:'Partly blocked',scatter:'Random'}
  for (const [name,label] of Object.entries(labels)) {
    for (const range of ['local','wide']) {
      const results = ['decision','summary'].flatMap(task=>{
        const job = jobs.find(r=>r.name===name && r.range===range && r.objective===task)
        return [job.first===null?'---':number(job.first),job.ratios.at(-1).toFixed(2)]
      })
      expectRow(label,range==='local'?'Local':'Wide',...results)
    }
  }

  expectRow('Projected pins and width bound',number(totals.plain))
  expectRow('Normalize parity and drop singletons',number(totals.parity))
  expectRow('Compare same-end children',number(totals.containment))
  expectRow('Bound the two walk ranges',number(totals.walk))
  expectRow('Check binary capacity',number(totals.capacity))
  console.log('Study 011 verified the three paper tables against the archives.')
}
