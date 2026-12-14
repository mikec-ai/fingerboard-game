import test from 'node:test'
import assert from 'node:assert/strict'
import { repair } from './repair.ts'
import { possible } from './oracle.mjs'
import { patternsOfLength } from '../patterns.mjs'

// Choose a full label first, then price it. No partition assumptions.
function winners(words, prices) {
  let minimum = Infinity
  const labels = []
  for (const word of words) {
    let total = 0
    for (let i=0; i<word.length; i++)
      total += prices[i][word[i] === 'M' ? 0 : 1] ?? Infinity
    if (!Number.isFinite(total) || total > minimum) continue
    if (total < minimum) labels.length = 0
    minimum = total
    labels.push(word)
  }
  return {minimum, labels}
}

test('dynamic sign correction agrees with unrestricted vertex enumeration', () => {
  const rates = [[0,0], [0,1], [2,0], [0,null], [null,0]]
  const counts = {strips:0, queries:0, edits:0, geometry:0, pins:0, tied:0, unique:0}
  function check(gaps) {
    counts.strips++
    const n = gaps.length-1
    const words = (n ? [...patternsOfLength(n)] : ['']).filter(signs => possible({gaps,signs}))
    const r = repair(gaps)
    const prices = Array(n).fill(rates[0])
    function inspect() {
      counts.queries++
      const {minimum,labels} = winners(words, prices)
      if (!labels.length) {
        assert.equal(r.optimum(), null)
        assert.equal(r.target(), null)
        if (n) assert.equal(r.at(1), null)
        const cause = r.conflict()
        if (!words.length) {
          counts.geometry++
          assert.equal(cause.kind,'geometry')
        } else {
          counts.pins++
          assert.equal(cause.kind,'pins')
          const [a,b] = cause.marks.map(i=>i-1)
          const allowed = (w,i) => prices[i][w[i] === 'V' ? 1 : 0] !== null
          assert.ok(words.some(w => allowed(w,a)))
          assert.ok(words.some(w => allowed(w,b)))
          assert.ok(!words.some(w => allowed(w,a) && allowed(w,b)))
        }
        return
      }
      if (labels.length > 1) counts.tied++
      else counts.unique++
      const {cost,exponent} = r.optimum()
      assert.equal(BigInt(minimum), cost)
      assert.equal(2**exponent, labels.length)
      assert.ok(labels.includes(r.target()))
      assert.equal(r.conflict(), null)
      for (let i=0; i<n; i++) {
        const fixed = labels.every(w => w[i] === labels[0][i])
        assert.equal(r.at(i+1), fixed ? labels[0][i] : '?')
      }
    }

    // Reflected Gray traversal. After initialization, exactly one edit
    // separates consecutive queries, including the ends of nested loops.
    function walk(i, reversed) {
      if (i===n) return inspect()
      for (let j=0; j<rates.length; j++) {
        const next = rates[reversed ? rates.length-1-j : j]
        if (prices[i] !== next) {
          counts.edits++
          prices[i] = next
          r.set(i+1, ...next)
        }
        walk(i+1, reversed !== Boolean(j%2))
      }
    }
    walk(0,false)
  }
  for (let n=0; n<=5; n++) {
    const size = n===5 ? 2 : 3
    for (let i=0; i<size**(n+1); i++)
      check(Array.from(i.toString(size).padStart(n+1,'0'), d => Number(d)+1))
  }
  check([3,1,1,2,2,1,1,3])
  assert.deepEqual(counts, {
    strips:428, queries:440848, edits:440420, geometry:181375,
    pins:32990, tied:121564, unique:104919,
  })
})
