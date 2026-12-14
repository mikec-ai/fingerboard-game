// Frozen experiment. No adaptation to observed speeds. All timed calls
// validate inputs, build their own index (if any) and emit a full answer.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { cpus } from 'node:os'
import { performance } from 'node:perf_hooks'
import { baseline } from './baseline.ts'
import { linear } from './linear.ts'
import { replay } from './oracle.mjs'

function instance(family, size) {
  const n = family === 'center' ? size-1 : size
  const gaps = Array(n+1).fill(1)
  if (family !== 'uniform') gaps[0] = gaps[n] = 2
  return {gaps, signs: 'M'+'?'.repeat(n-2)+'V'}
}

function measure(fn, strip, repeats) {
  let checksum = 0
  const start = performance.now()
  for (let i=0; i<repeats; i++) {
    const result = fn(strip)
    checksum += result.moves.length + Number(result.foldable)
  }
  return { ms: (performance.now() - start) / repeats, checksum }
}
function stats(raw) {
  const t = [...raw].sort((a,b) => a-b)
  return { min:t[0], median:t[4], max:t[8], raw }
}

const hash = createHash('sha256')
const rows = []
for (const family of ['blocked','center','uniform']) {
  for (const fn of [baseline,linear])
    measure(fn, instance(family,128), 120)
  for (const size of [512,1024,2048,4096,8192]) {
    const strip = instance(family, size)
    hash.update(JSON.stringify(strip)+'\n')
    const n = strip.signs.length
    const repeats = family === 'uniform' ? 32 : Math.max(1, 4096/size)
    const group = [[],[]]
    for (let round = 0; round < 9; round++) {
      const order = round%2 ? [1,0] : [0,1]
      const checks = order.map(i => {
        const {ms,checksum} = measure(i ? linear : baseline, strip, repeats)
        group[i].push(ms)
        return checksum
      })
      assert.equal(checks[0],checks[1])
    }
    const direct = {trials:0, comparisons:0}, indexed = {...direct}
    const answer = linear(strip, indexed)
    assert.deepEqual(answer, baseline(strip, direct))
    assert.equal(answer.foldable, family !== 'blocked')
    assert.equal(direct.trials, indexed.trials)
    assert.ok(indexed.comparisons <= 4*n)
    if (family === 'blocked') assert.equal(direct.comparisons, (n/2)*(n/2+1))
    // Check all positive witnesses outside the timing measurement.
    replay(strip, answer)
    rows.push({family, n, repeats, foldable:answer.foldable, moves:answer.moves.length,
      direct:{...direct, ...stats(group[0])}, indexed:{...indexed,...stats(group[1])}})
  }
}
console.log(JSON.stringify({
  node:process.version, cpu:cpus()[0].model, unit:'ms per call',
  sha256:hash.digest('hex'), rows,
},null,2))
