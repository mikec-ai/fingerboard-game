import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { linear } from '../mixed/linear.ts'
import { ordinal } from '../mixed/ordinal.ts'
import { possible, replay } from '../mixed/oracle.mjs'
import { fixtures } from './check-modules.mjs'

const lines = fixtures({
  Model: [],
  Hereditary: ['Mixed.hereditary'],
  Extreme: ['Mixed.forced'],
  Pick: ['Mixed.hasMark_iff','Mixed.picked','Mixed.absent'],
  Reduction: ['Mixed.reduce'],
  Decision: ['Mixed.decision_iff'],
  Schedule: ['Mixed.universal'],
  Coarsening: ['Block.included_iff','Block.peak_le'],
  Peak: ['Mixed.script_included','Mixed.minimum_peak','Mixed.covered_le'],
  Trim: ['Mixed.reflect_history','Mixed.trim','Mixed.deeper'],
}, 'DecisionFixtures')

function* words(alphabet, length) {
  if (!length) yield ''
  else for (const ch of alphabet)
    for (const rest of words(alphabet, length-1)) yield ch+rest
}

const digest = createHash('sha256')
let cases = 0, yes = 0, differences = 0, row = 0
for (let n = 0; n <= 6; n++) {
  const labels = [...words('MV?',n)]
  for (const widths of words(n === 6 ? '12' : '123',n+1)) {
    const [key,script,bits] = lines[row++].split(' ')
    assert.equal(key,widths)
    assert.equal(bits.length,labels.length)
    const gaps = Array.from(widths, Number)
    const plan = ordinal({gaps,signs:'?'.repeat(n)})
    assert.equal(script,plan.foldable ? plan.moves.map(m => m.at).join('') : 'X')
    for (const [i,signs] of labels.entries()) {
      const strip = { gaps, signs }
      const answer = ordinal(strip)
      const physical = linear(strip)
      try {
        const expected = possible(strip)
        assert.equal(bits[i],expected ? '1' : '0')
        assert.equal(answer.foldable,expected)
        assert.equal(physical.foldable,expected)
        replay(strip,answer)
        replay(strip,physical)
        if (expected) {
          assert.equal(answer.moves.length,physical.moves.length)
          assert.equal(script,answer.moves.map(m => m.at).join(''))
        }
      } catch (cause) {
        throw new Error(JSON.stringify({strip,answer,physical,lean:bits[i]}), {cause})
      }
      cases++
      yes += answer.foldable
      differences += JSON.stringify(answer) !== JSON.stringify(physical)
      digest.update(JSON.stringify([strip,answer])+'\n')
    }
  }
}
assert.equal(row,lines.length)
const summary = {cases,yes,no:cases-yes,differences,sha256:digest.digest('hex')}
console.log(summary)
assert.deepEqual(summary, {
  cases:292602, yes:99603, no:192999, differences:89811,
  sha256:'d20fc80fccca34bb208f7079045eec716d7780e129023b299fddfe58be5730d5',
})
