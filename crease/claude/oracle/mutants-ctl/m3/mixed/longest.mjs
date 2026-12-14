// Study 008. Exhaust complete histories without using planner or forest rules.
// Each sign word is an integer with V=1 and mark 1 in the low bit. Small n only.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { linear } from './linear.ts'
import { possible } from './oracle.mjs'

function* routes(x) {
  const hinges = new Set()
  for (let i=1; i<x.length-1; i++)
    if ((x[i]-x[i-1])*(x[i+1]-x[i]) > 0) hinges.add(x[i])
  if (!hinges.size) {
    yield {groups: [], words: [0]}
    return
  }

  candidate: for (const h of hinges) {
    let forward = 0, backward = 0
    for (let i=1; i<x.length; i++) {
      if ((x[i]-h)*(x[i-1]-h) < 0) continue candidate // splits a panel
      if (x[i] !== h || i === x.length-1) continue
      if (x[i-1] < h && h < x[i+1]) forward |= 1 << (i-1)
      if (x[i-1] > h && h > x[i+1]) backward |= 1 << (i-1)
    }
    // Reflect left. The opposite side mirrors every remaining coordinate.
    for (const tail of routes(x.map(p => Math.abs(p-h)))) {
      yield {
        groups: [forward | backward, ...tail.groups],
        words: tail.words.flatMap(w => [w | forward, w | backward]),
      }
    }
  }
}

const digest = createHash('sha256')
const totals = {strips:0, feasible:0, routes:0, longest:0, differentLengths:0,
  inputs:0, words:0, forcingQueries:0}
const bits = mask => mask.toString(2).replaceAll('0','').length
const ascending = (a,b) => a-b

function check(gaps) {
  const n = gaps.length-1
  const x = [0]
  for (const gap of gaps) x.push(x.at(-1)+gap)
  const histories = [...routes(x)]
  const words = new Set(histories.flatMap(r => r.words))
  const c = Math.max(0, ...histories.map(r => r.groups.length))
  totals.strips++
  totals.routes += histories.length
  totals.words += words.size

  function compare(signs, feasible) {
    const answer = linear({gaps, signs})
    assert.equal(answer.foldable, feasible)
    if (feasible) assert.equal(answer.moves.length, c)
  }
  compare('?'.repeat(n), words.size > 0)
  for (let w=0; w<2**n; w++) {
    const signs = Array.from({length:n}, (_,i) => w & (1<<i) ? 'V' : 'M').join('')
    assert.equal(possible({gaps,signs}), words.has(w))
    compare(signs, words.has(w))
    totals.inputs++
  }
  if (!words.size) return
  totals.feasible++
  assert.equal(words.size, 2**c)
  const partition = histories.find(r => r.groups.length === c).groups.toSorted(ascending)
  if (histories.some(r => r.groups.length < c)) totals.differentLengths++
  for (const r of histories) {
    assert.equal(new Set(r.words).size, 2**r.groups.length)
    if (r.groups.length === c) {
      totals.longest++
      assert.deepEqual(new Set(r.words), words)
      assert.deepEqual(r.groups.toSorted(ascending), partition)
    }
  }

  // Count matching words for every combination of revealed signs.
  const ways = partition.reduce((p,g) => p*bits(g), 1)
  const minimumSets = Array(2**n).fill(0)
  for (let mask=0; mask<2**n; mask++) {
    const freq = Array(2**n).fill(0)
    for (const w of words) freq[w & mask]++
    const hitsAll = partition.every(g => g & mask)
    for (const w of words) {
      const unique = freq[w & mask] === 1
      assert.equal(unique, hitsAll)
      if (unique && bits(mask) === c) minimumSets[w]++
      totals.forcingQueries++
    }
  }
  for (const w of words) assert.equal(minimumSets[w], ways)
  // Preserve the original Python probe's tuple/list formatting.
  const list = [...words].sort(ascending).join(', ')
  digest.update(`(${gaps.join(', ')}) ${histories.length} [${list}] ${c} ${ways}\n`)
}

for (let n=1; n<=6; n++) {
  for (let i=0; i<3**(n+1); i++)
    check(Array.from(i.toString(3).padStart(n+1,'0'), d => Number(d)+1))
}
const sha256 = digest.digest('hex')
assert.deepEqual(totals, {strips:3276, feasible:973, routes:18870, longest:9754,
  differentLengths:732, inputs:167958, words:32222, forcingQueries:1756068})
assert.equal(sha256, '886dc1a04af5ad500d909f02ae91794b48bf769f0d4639423216e004e0cc09f8')
console.log({ ...totals, sha256 })
