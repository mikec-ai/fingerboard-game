import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import test from 'node:test'
import { replay } from '../mixed/oracle.mjs'
import { minimumAssigned } from './assigned-oracle.mjs'
import { shortestAssigned, shortestIndex } from './assigned.mjs'

function audit(strip) {
  const optimum = minimumAssigned(strip)
  const answer = shortestAssigned(strip)
  try {
    if (optimum === Infinity) assert.equal(answer, null)
    else {
      assert.equal(answer.moves.length, optimum)
      replay(strip, {foldable:true, moves:answer.moves})
    }
  } catch (cause) {
    throw new Error(JSON.stringify({strip, answer, optimum:String(optimum)}), {cause})
  }
  return optimum
}

test('ties, overhangs, blocked hinges and delayed conflicts survive reflection', () => {
  for (const [gaps, signs, expected] of [
    [[7], '', 0],
    [[2,1,1,2], 'MMV', 2],      // exact midpoint, either flap may move
    [[2,1,1,3], 'MVV', 2],      // end lands inside a panel
    [[3,1,1,5,5], 'MMVM', 3],
    [[2,1,2], 'MV', Infinity],  // no possible first hinge
    [[2,1,1,2], 'MVM', Infinity],
    [[1,2,2,1,1,2], 'MMVMV', Infinity],
    [[1,2,2,1,1,2], 'MMMMV', 4],
  ]) {
    assert.equal(audit({gaps,signs}),expected)
    assert.equal(audit({gaps:gaps.toReversed(),signs:[...signs].reverse().join('')}),expected)
  }
})

test('unequal outer panels break an equal panel-count tie in the required direction', () => {
  const strip = {gaps:[3,1,1,2], signs:'VVM'}
  const {moves} = shortestAssigned(strip)
  assert.equal(moves[0].at,2)
  assert.equal(moves[0].left,false)
  assert.throws(() => replay(strip, {
    foldable:true, moves:moves.with(0,{...moves[0],left:true}),
  }), /longer/)
})

test('the exhaustive reference rejects partial assignments and unsafe lengths', () => {
  for (const strip of [
    {gaps:[1,2], signs:'?'}, {gaps:[1], signs:'M'}, {gaps:[1,0], signs:'M'},
    {gaps:[Number.MAX_SAFE_INTEGER,1], signs:'V'},
    {gaps:Array(14).fill(1), signs:'M'.repeat(13)},
  ]) assert.throws(() => minimumAssigned(strip),RangeError)
})

test('all assigned strips through six marks with gaps 1–3 match independent shortest paths', () => {
  const counts = Array(7).fill(0)
  let impossible = 0, trims = 0
  let previous = new Map()
  const digest = createHash('sha256')
  for (let n=0; n<=6; n++) {
    const here = new Map()
    const words = Array.from({length:2**n}, (_,i) =>
      n === 0 ? '' : i.toString(2).padStart(n,'0').replaceAll('0','M').replaceAll('1','V'))
    for (let i=0; i<3**(n+1); i++) {
      const gaps = Array.from(i.toString(3).padStart(n+1,'0'), d => Number(d)+1)
      for (const signs of words) {
        const cost = audit({gaps,signs})
        if (cost === Infinity) impossible++
        else counts[cost]++
        // A complete route restricts to either one-panel trim. Reuse
        // the shorter census results as both optima are already known.
        if (n && cost !== Infinity) {
          assert.ok(previous.get(gaps.slice(1).join('') + signs.slice(1)) <= cost)
          assert.ok(previous.get(gaps.slice(0,-1).join('') + signs.slice(0,-1)) <= cost)
          trims += 2
        }
        if (n < 6) here.set(gaps.join('') + signs, cost)
        digest.update(String(cost)+'\n')
      }
    }
    previous = here
  }
  assert.equal(trims,64444)
  assert.deepEqual(counts,[3,18,196,3072,12712,13000,3224])
  assert.equal(impossible,135736)
  assert.equal(digest.digest('hex'),'0ccacdbb5f90c2a528adeff1256270d17e5ed6bf103ce8753d29e9c4d08d7345')
})

// Construct guaranteed positives by undoing turns. Each step grows a
// reflected flap, with a possibly shorter outermost panel. This generator
// never supplies a candidate cost or moves to the exhaustive checker.
function planted(n, draw) {
  let gaps = [53], signs = ''
  while (signs.length < n) {
    if (draw(2)) {
      gaps.reverse()
      signs = [...signs].reverse().join('')
    }
    const k = 1 + draw(Math.min(gaps.length,n-signs.length))
    const flap = gaps.slice(0,k).reverse()
    flap[0] = 1+draw(flap[0])
    const reflected = [...signs.slice(0,k-1)].reverse().map(c => c === 'M' ? 'V' : 'M').join('')
    gaps = [...flap,...gaps]
    signs = reflected + 'MV'[draw(2)] + signs
  }
  return {gaps,signs}
}

test('longer uneven words and impossible parents with solvable cores', () => {
  let state = 88129
  const draw = n => (state = state*16807 % 2147483647) % n
  for (let n=8; n<=12; n++) {
    for (let t=0; t<24; t++) {
      const random = {
        gaps: Array.from({length:n+1}, () => 1+draw(4)),
        signs: Array.from({length:n}, () => 'MV'[draw(2)]).join(''),
      }
      audit(random)
      assert.ok(Number.isFinite(audit(planted(n,draw))))

      // The oversized endpoints exclude every off-center turn. Distinct
      // inner boundary widths 1 and 2 exclude the only remaining center.
      const core = planted(n-4,draw)
      const blocked = {gaps:[71,1,...core.gaps,2,71], signs:'MM'+core.signs+'VV'}
      assert.equal(audit(blocked),Infinity)
      const index = shortestIndex(blocked)
      assert.equal(index.cost(),Infinity)
      assert.equal(index.plan(),null)
      const opt = minimumAssigned(core)
      const end = n-1
      assert.equal(index.cost(2,end),opt)
      const {moves} = index.plan(2,end)
      assert.equal(moves.length,opt)
      replay(core,{foldable:true, moves:moves.map(m => ({...m,at:m.at-2}))})
    }
  }
})
