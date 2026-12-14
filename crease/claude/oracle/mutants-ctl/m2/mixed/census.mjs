import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { assignments } from './assignments.ts'
import { baseline } from './baseline.ts'
import { linear } from './linear.ts'
import { possible, replay } from './oracle.mjs'

function* tuples(symbols, length) {
  if (!length) yield []
  else for (const first of symbols)
    for (const rest of tuples(symbols, length-1)) yield [first, ...rest]
}

// Independent oracle classification of every binary completion. Count each
// labeling once even when it admits several fold orders.
function compatible(full, query) {
  const i = query.indexOf('?')
  if (i < 0) return Number(full.has(query))
  return compatible(full,query.slice(0,i)+'M'+query.slice(i+1)) +
         compatible(full,query.slice(0,i)+'V'+query.slice(i+1))
}

// Reflected ternary Gray order visits every sign word with a single
// mark change between consecutive entries, stressing incremental counts.
function gray(n) {
  if (!n) return ['']
  const tails = gray(n-1)
  return [...tails.map(t => 'M'+t), ...tails.map(t => 'V'+t).reverse(), ...tails.map(t => '?'+t)]
}
const editsDigest = createHash('sha256')
let edits = 0
const countsDigest = createHash('sha256')
const digest = createHash('sha256')
let cases = 0, yes = 0
for (let n = 0; n <= 6; n++) {
  const lengths = n === 6 ? [1,2] : [1,2,3]
  const words = [...tuples('MV?', n)].map(s => s.join(''))
  const sequence = gray(n)
  const binary = [...tuples('MV', n)].map(s => s.join(''))
  for (const gaps of tuples(lengths, n+1)) {
    const full = new Set(binary.filter(signs => possible({gaps,signs})))
    const live = assignments(gaps)
    let prior = '?'.repeat(n)
    for (const s of sequence) {
      let changes = 0
      for (let i=0; i<n; i++) if (s[i] !== prior[i]) {
        live.set(i+1,s[i])
        changes++
      }
      if (s !== sequence[0]) {
        assert.equal(changes,1)
        edits++
      }
      prior = s
      const log = live.exponent()
      const count = log === null ? 0 : 2**log
      assert.equal(count, compatible(full,s))
      editsDigest.update(JSON.stringify([gaps,s,count])+'\n')
    }
    const editor = assignments(gaps)
    for (const signs of words) {
      for (let i=0; i<n; i++) editor.set(i+1,signs[i])
      const exp = editor.exponent()
      const count = exp === null ? 0 : 2**exp
      assert.equal(count,compatible(full,signs))
      const pins = editor.minimumPins()
      if (pins === null) assert.equal(count,0)
      else {
        assert.equal(pins.length,exp)
        const target = [...full].find(word => [...signs].every((ch,i) => ch === '?' || ch === word[i]))
        const fixed = [...signs]
        for (const i of pins) {
          assert.equal(fixed[i-1],'?')
          fixed[i-1] = target[i-1]
        }
        assert.equal(compatible(full,fixed.join('')),1)
      }
      countsDigest.update(JSON.stringify([gaps,signs,count])+'\n')
      const strip = { gaps, signs }
      const counts = { trials: 0, comparisons: 0 }
      const answer = linear(strip, counts)
      try {
        assert.deepEqual(answer, baseline(strip))
        assert.equal(answer.foldable, possible(strip))
        assert.equal(answer.foldable, count > 0)
        replay(strip, answer)
        assert.ok(counts.trials <= 2*n && counts.comparisons <= 4*n)
      } catch (cause) {
        throw new Error(JSON.stringify({strip, answer}), {cause})
      }
      cases++
      yes += answer.foldable
      digest.update(JSON.stringify([strip,answer])+'\n')
    }
  }
  console.log({n,cases,yes})
}
const summary = {cases,yes,no:cases-yes,sha256:digest.digest('hex')}
console.log(summary)
assert.deepEqual(summary, {
  cases: 292602, yes: 99603, no: 192999,
  sha256: '9768389ff1390dba2f62dcc2765d61704e94067270a64c493f3fb33fbce7d1ef'
})
assert.equal(countsDigest.digest('hex'), '4f40936d67965e08d1e8a91b1c570ec5a8fa8d795ca653029090a4f6eaac4f18')
assert.equal(edits,291382)
assert.equal(editsDigest.digest('hex'),'31f6caa208156da00dcefa67ac509445214ab2891250c05f5d0ea3b9bbeee5af')
console.log('All completion counts matched, including', edits, 'single-mark edits.')
