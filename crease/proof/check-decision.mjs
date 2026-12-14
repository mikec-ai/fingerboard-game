import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { linear } from '../mixed/linear.ts'
import { ordinal } from '../mixed/ordinal.ts'
import { possible, replay } from '../mixed/oracle.mjs'
import { limits } from '../lab/limits.mjs'
import { mixedIndex } from '../frontier/mixed.mjs'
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
  Light: ['Light.delay_right','Light.delay_left','Light.delay_crossing','Light.normalization'],
  Ordinal: ['Ordinal.paired_indices','Ordinal.left_iff','Ordinal.right_iff','Ordinal.plan_iff',
    'Ordinal.restricts','Ordinal.normalized','Ordinal.matched_iff','Ordinal.left_gaps',
    'Ordinal.right_gaps','Ordinal.density'],
  Directed: ['Ordinal.extent_iff','Ordinal.directed_iff','Ordinal.left_limit','Ordinal.right_limit'],
  Frontier: ['Mixed.feasible_sub','Mixed.active_iff','Mixed.opening_iff','Mixed.sections_iff',
    'Mixed.frontier_iff','Mixed.frontier_mono','Mixed.proper_trim','Mixed.canonical'],
  Visibility: ['Mixed.visible_center','Mixed.visible_local','Mixed.visible_nested','Mixed.visibility_iff'],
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
const summary = {cases,yes,no:cases-yes,differences,sha256:digest.digest('hex')}
console.log(summary)
assert.deepEqual(summary, {
  cases:292602, yes:99603, no:192999, differences:89811,
  sha256:'d20fc80fccca34bb208f7079045eec716d7780e129023b299fddfe58be5730d5',
})

// The Lean rows use physical positions internally and report cut indices.
// Query every substrip independently with the vertex recursion. On failure
// compare the canonical blocker to the index, then replay both trims.
const sections = new Set()
let queries = 0, blocked = 0
while (lines[row]?.startsWith('cuts ')) {
  const line = lines[row++]
  const [tag,widths,signs,...answers] = line.split(' ')
  assert.equal(tag,'cuts')
  const gaps = Array.from(widths,Number)
  const index = mixedIndex({gaps,signs})
  sections.add(widths+'/'+signs)
  assert.equal(answers.length,gaps.length)
  const check = (l,r) => possible({gaps:gaps.slice(l,r), signs:signs.slice(l,r-1)})
  for (let r=1; r<=gaps.length; r++) {
    const [edge,pair] = answers[r-1].split('/')
    const [a,b] = pair.split(',').map(Number)
    for (let l=0; l<r; l++) {
      const ok = check(l,r)
      assert.equal(ok,l >= Number(edge),line)
      assert.equal(index.possible(l,r),ok,line)
      assert.deepEqual(index.blocker(l,r),ok ? null : {l:a,r:b},line)
      if (!ok) {
        assert.ok(!check(a,b) && check(a+1,b) && check(a,b-1),line)
        blocked++
      }
      queries++
    }
  }
}
assert.equal(sections.size,2464)
assert.equal(queries,23556)
assert.equal(blocked,1701)
console.log('Lean frontier and blocker checks', {strips:sections.size,queries,blocked})

// Compare every hinge with the verified table of all passing lengths.
// Include equal-count turns where only the right side fits physically.
let strips = 0, hinges = 0
for (const line of lines.slice(row)) {
  const [tag,widths,signs,...pairs] = line.split(' ')
  assert.equal(tag,'limits')
  const gaps = Array.from(widths,Number)
  const {left,right,radius} = limits({gaps,signs})
  assert.equal(pairs.length,gaps.length-1)
  for (let h=1; h<gaps.length; h++) {
    const [l,r] = pairs[h-1].split(',').map(Number)
    assert.deepEqual([left[h],right[h],radius[h]],[l,r,Math.max(l,r)],line)
    hinges++
  }
  strips++
}
assert.equal(strips,4670)
assert.equal(hinges,18095)
console.log('Lean directional limit checks', {strips,hinges})
