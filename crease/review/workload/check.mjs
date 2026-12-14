// Offline checks never overwrite measurements and do not rerun timers.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { vertexMasks } from '../../lab/vertex-masks.mjs'
import { repair } from '../../mixed/repair.ts'
import { corpus, sizes, methods, rounds } from './corpus.mjs'
import { answers, freshSummary } from './methods.mjs'
import { verify, frozen, inputs, comparison } from './protocol.mjs'
import { table } from './table.mjs'
import { valleys } from './valleys.mjs'

function read(name) {
  return readFileSync(new URL(name,import.meta.url),'utf8').replaceAll('\r\n','\n')
}
const raw = read('measurements.json')
assert.equal(createHash('sha256').update(raw).digest('hex'),'cfbba582adbeb953801d4c0f3fdf3a0989029f239d6377b2f5c1e3e434bc3a16')
const archive = JSON.parse(raw)
frozen()
assert.equal(archive.inputs,inputs)
const jobs = corpus()
assert.equal(archive.rows.length,jobs.length*Object.keys(methods).length)
function sample(values) {
  assert.equal(values.length,rounds)
  assert.ok(values.every(v=>Number.isFinite(v) && v>0))
}
let row = 0
for (const job of jobs) {
  assert.equal(new Set(job.cuts.map(([l,r])=>l+','+r)).size,sizes.at(-1))
  for (const objective of Object.keys(methods)) {
    const {build,samples,peakKiB,...actual} = archive.rows[row++]
    assert.deepEqual(actual,verify(job,objective))
    assert.ok(Number.isSafeInteger(peakKiB) && peakKiB>0)
    sample(build)
    assert.equal(samples.length,sizes.length)
    for (const entry of samples) {
      assert.deepEqual(Object.keys(entry),methods[objective])
      for (const times of Object.values(entry)) sample(times)
    }
  }
}
assert.equal(read('results.md'),table(archive))
const mask = Array.from({length:9},(_,n)=>n ? vertexMasks(n) : null)
let checked = 0
for (const job of jobs) {
  const {strip,prices} = job
  for (const [l,r] of job.cuts) {
    const expected = freshSummary(job,l,r)
    const gaps = strip.gaps.slice(l,r)
    // Compare the one-shot accounting to the existing mutable price editor.
    const edit = repair(gaps)
    for (let i=l;i<r-1;i++)
      edit.set(i-l+1,strip.signs[i]==='V' ? null : prices[i][0],
        strip.signs[i]==='M' ? null : prices[i][1])
    assert.deepEqual(edit.optimum(),expected && {cost:expected.cost,exponent:expected.exponent})
    // Independently enumerate legal sign words from original vertices.
    if (r-l>8) continue
    let count=0, cost=null, tied=0
    const words = mask[r-l](gaps)
    word: for (let w=0;w<words.length;w++) {
      if (!words[w]) continue
      let sum=0n
      for (let i=l;i<r-1;i++) {
        const bit = (w>>(i-l))&1
        if (strip.signs[i]!=='?' && strip.signs[i]!=='VM'[bit]) continue word
        sum += BigInt(prices[i][1-bit])
      }
      count++
      if (cost===null || sum<cost) { cost=sum; tied=0 }
      if (sum===cost) tied++
    }
    assert.deepEqual(expected,!count ? null : {free:Math.log2(count),cost,exponent:Math.log2(tied)})
    checked++
  }
}
assert.ok(checked>1000)
console.log('Workload archive verified',jobs.length*sizes.at(-1),'priced cuts,',checked,'by vertex search.')
console.log('First sustained wins in tested prefixes',comparison(archive.rows).map(r=>r.first))

// Untimed audit after seeing the random-width failures. A strict valley
// must obstruct all sign words. Three equal widths are a negative control.
for (let a=1;a<=8;a++) for (let b=1;b<=8;b++) for (let c=1;c<=8;c++) {
  const words=mask[3]([a,b,c])
  assert.ok(words.every(v=>v===(b>=Math.min(a,c))))
}
const coverage=jobs.map(job=>valleys(job,answers(job,'summary','index',job.cuts.length)))
assert.deepEqual(coverage.map(v=>v.rejected),[0,0,0,0,823,1024])
assert.deepEqual(coverage.map(v=>v.triples),[7457,525407,7457,525407,2605,3230])
assert.equal(coverage.at(-1).longest,15)
console.log('Post hoc strict-valley rejections',coverage.map(v=>v.rejected))
