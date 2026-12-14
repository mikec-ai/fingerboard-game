// Study 015. Challenge the periodic lower bound using only the independent
// material simulator. This file assumes no planner or contact policy.
import assert from 'node:assert/strict'
import {test} from 'node:test'
import {replay} from '../construction/verify.mjs'

// Count binary words of length < k with at most r-1 light edges.
// The hockey-stick identity gives sum_{i=1}^r binom(k,i).
function windowBound(k, r) {
  let count = 0, term = 1
  for (let i = 1; i <= Math.min(r, k); i++) {
    term = term * (k - i + 1) / i
    count += term
  }
  return count
}

// The leftmost target letter is at site 1. Wrong writes are endpoints,
// even when they occurred later than all the bends between them.
function challenge(word, times, period, mask, k) {
  const r = period % 2 === 0 ? period / 2 : period
  const bound = windowBound(k, r)
  const marked = x => word[x - 1] !== '?'
  function tree(lo, hi, depth, light) {
    let x = 0
    for (let i = lo + 1; i < hi; i++) {
      if (!marked(i)) continue
      if (!x || times[i] < times[x]) x = i
    }
    if (!x) return 0
    assert.ok(depth < k && light < r)
    const left = x - lo <= hi - x
    for (let i = lo + 1; i < hi; i++) {
      if (!marked(i) || i === x) continue
      assert.ok(times[i] > times[x])
      if ((i < x) !== left) continue
      const z = 2 * x - i
      assert.ok(lo < z && z < hi)
      assert.equal(times[i], times[z])
      assert.notEqual(word[i - 1], word[z - 1])
      assert.ok((i - x) % r !== 0)
    }
    return 1 + tree(lo, x, depth + 1, light + Number(left))
             + tree(x, hi, depth + 1, light + Number(!left))
  }

  let bad = 0, good = 0, end = 0, largest = 0
  for (let i = 1; i <= word.length + 1; i++) {
    if (i <= word.length) {
      if (!marked(i)) continue
      if (word[i - 1] === (mask & (1 << ((i - 1) % period)) ? 'M' : 'V')) {
        good++
        continue
      }
      bad++
    }
    const size = tree(end, i, 0, 0)
    assert.ok(size <= bound)
    largest = Math.max(size, largest)
    end = i
  }
  assert.ok(good <= (bad + 1) * bound)
  assert.ok(good + bad < 2 ** k)
  return largest === bound
}

function inspect(n, turns, stats) {
  const {word, trace} = replay(n, [turns], {finite: true, trace: true, effective: true})
  const times = Array(n + 2).fill(-1)
  let tip = false, exterior = false
  for (const {before, sites, turn, h} of trace) {
    // An outward continuation points away from the next interior vertex.
    // Up to the first exterior hit each continuation is still straight.
    if ((h - before[0]) * (before[1] - before[0]) <= 0 ||
        (h - before[n + 1]) * (before[n] - before[n + 1]) <= 0) exterior = true
    for (let i = 1; i <= n; i++) {
      if (times[i] >= 0 && before[i] === h) tip = true
    }
    for (const x of sites) {
      assert.equal(times[x], -1)
      times[x] = turn
    }
  }
  if (!exterior) {
    assert.equal(replay(n, [turns]).word, word)
    stats.infinite++
    if (!tip) stats.clear++
  }
  stats.finite++
  for (let p = 1; p <= 6; p++) {
    for (let bits = 0; bits < 2 ** p; bits++) {
      if (challenge(word, times, p, bits, turns.length)) stats.tight++
      stats.patterns++
    }
  }
}

test('wrong-site cuts, equal timestamps in mirrored arms, and the light-edge bound', () => {
  const stats = {finite: 0, infinite: 0, clear: 0, patterns: 0, tight: 0}
  // In a fixed world frame, moving the opposite half gives a global
  // reflection of the resulting positions. Both signs are tried at each
  // hinge. Alternate the side convention to exercise both orientations.
  function extend(n, lo, hi, turns) {
    if (turns.length >= 4) return
    for (let h = lo + 1; h < hi; h++) {
      const left = (h + turns.length) % 2 === 0
      const width = Math.max(h - lo, hi - h)
      for (const sense of ['M','V']) {
        const next = [...turns, {h, left, sense}]
        inspect(n, next, stats)
        extend(n, left ? h : h - width, left ? h + width : h, next)
      }
    }
  }
  for (let n = 1; n <= 8; n++) extend(n, 0, n + 1, [])
  assert.ok(stats.finite > stats.infinite && stats.infinite > stats.clear && stats.clear > 0)
  assert.ok(stats.tight > 0)
  console.log('Periodic split-tree checks', stats)
})

test('contact and terminal cuts are different hypotheses', () => {
  const phase = [3,4,5].map(h => ({h,left:true,sense:'M'}))
  const {trace} = replay(5, [phase], {trace: true})
  assert.equal(trace[2].before[3], trace[2].h)
  assert.ok(!trace[2].sites.includes(3))
  const clean = [4,5,7].map(h => ({h,left:true,sense:'M'}))
  const {trace: other} = replay(7, [clean], {trace: true})
  assert.ok(other[0].sites.concat(other[1].sites).every(i => other[2].before[i] !== 7))
  const edge = [1,2].map(h => ({h,left:true,sense:'M'}))
  assert.equal(replay(2, [edge], {finite:true}).word,'MM')
  assert.throws(() => replay(2, [edge]), e => e.code === 'EXTERIOR')
})

test('a mixed residue target can beat the one-surplus rule even without tip contact', () => {
  const phase = [{h:2,left:true,sense:'M'},{h:3,left:true,sense:'V'}]
  const {word,trace} = replay(3,[phase],{trace:true})
  assert.equal(word,'MMV')  // prefix of MMVV
  assert.notEqual(trace[1].before[2],3)
  assert.equal(windowBound(2,2),word.length)
  assert.ok(word.length > phase.length)
})

test('squared logarithmic potential under the two numerical inequalities', () => {
  // For fixed M,k,r the largest admissible L maximizes the potential drop.
  // Probe the boundary of each inequality and both sides of L+1=2^(2k).
  for (let k=1; k<=23; k++) for (let r=1; r<=8; r++) {
    const factor = 1 + windowBound(k,r)
    assert.ok(factor <= (k + 1) ** r)
    const capacity = 2 ** k - 1
    const crossing = Math.floor(capacity / (factor - 1))
    for (const base of [0,1,crossing,2 ** k,2 ** (2*k) - 1 - capacity,2 ** (2*k)]) {
      for (let m=Math.max(0,base-1); m<=base+1; m++) {
        const l = Math.min(m + capacity, factor * (m + 1) - 1)
        const drop = Math.log2(l+1)**2 - Math.log2(m+1)**2
        assert.ok(drop <= 4 * r * k * Math.log2(k+1))
      }
    }
  }
})
