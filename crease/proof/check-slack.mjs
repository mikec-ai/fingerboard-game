import assert from 'node:assert/strict'
import { optimum, verify } from '../review/oracle/vertex.mjs'
import { within } from '../slack/search.mjs'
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
  Slack: ['Slack.trace_iff','Slack.weighted_deficit','Slack.capacity','Slack.split_slack',
    'Slack.floor_half','Slack.prefix_bound','Slack.saturated','Slack.forced_suffix','Slack.forced_hinge',
    'Slack.decode_deficits','Slack.tight_inverse','Slack.unique_shape'],
  SlackBinary: ['Slack.ordinary_weight','Slack.recover_ordinary','Slack.ordinary_recover',
    'Slack.partition_shape'],
  SlackSearch: ['Slack.mem_band','Slack.flap_iff','Slack.branches','Slack.only_half',
    'Slack.tie_left','Slack.search_iff','Slack.budget_iff'],
  SlackMixed: ['Slack.search_congr','Slack.projection_iff','Slack.mixed_budget_iff'],
}, 'SlackFixtures')

// Independently generate each expected input, including all ternary
// labels. The two exhaustive universes overlap on 121 small unit strips.
function* words(alphabet,n) {
  if (!n) yield ''
  else for (const tail of words(alphabet,n-1)) for (const c of alphabet) yield c+tail
}
function* cases() {
  for (let n=1; n<=9; n++) {
    for (const word of words(n<=5?'123':'1',n))
      for (const signs of words('MV?',n-1)) yield [word,signs,n]
  }
  for (const n of [15,16]) for (const first of '12') for (const pin of '?M')
    yield [first+'1'.repeat(n-1),pin.repeat(n-1),5]
}

function checkHistory(strip,moves,budget) {
  verify(strip,moves)
  const {gaps}=strip
  let x=0, y=gaps.length, sum=0
  assert.ok(moves.length<=budget)
  for (const [i,{at,left}] of moves.entries()) {
    const n=y-x, v=left ? y-at : at-x
    assert.ok(v<n && n<=2*v && v<=2**(budget-i-1))
    assert.ok(2**(budget-i-1)-v<=Math.floor((2**(budget-i)-n)/2))
    if (2*v===n) assert.equal(left,gaps[x]<=gaps[y-1])
    if (2**budget-gaps.length<2**i) assert.equal(2*v,n)
    sum+=(2*v-n)*2**i
    if (left) x=at
    else y=at
  }
  assert.equal(y-x,1)
  assert.equal(sum,2**moves.length-gaps.length)
}

let strips=0, budgets=0, feasible=0
for (const [word,signs,last] of cases()) {
  const [g,s,answers]=lines[strips++].split(' ')
  assert.equal(g,word)
  assert.equal(s,signs)
  assert.equal(answers.length,last+1)
  const strip={gaps:Array.from(word,Number),signs}
  const best=optimum(strip)
  for (let k=0; k<=last; k++) {
    const ok=best<=k
    const label=word+' '+signs+' budget '+k
    assert.equal(answers[k],ok?'1':'0',label)
    for (const method of ['plain','rollback']) {
      const answer=within(strip,k,{method})
      assert.equal(answer.found,ok,label+' '+method)
      if (ok) checkHistory(strip,answer.moves,k)
    }
    budgets++
    feasible+=Number(ok)
  }
}
assert.equal(strips,lines.length)
assert.deepEqual({strips,budgets,feasible},{strips:31871,budgets:222966,feasible:81044})
console.log('Lean capacity and mixed budget checks', {strips,budgets,feasible})
