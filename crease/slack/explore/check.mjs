// Independent finite challenge. No solver imports outside this directory.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { inspect, atWidth } from './gray.mjs'

const range = n => Array.from({length:n}, (_,i) => i)

// Enumerate full sign words via all physical vertex-chain histories.
// Reflecting the other side mirrors the chain and swaps available senses.
function histories(n, budget) {
  const output = new Set()
  function visit(x, remaining, mask) {
    const w = Math.max(...x)
    if (w === 1) { output.add(mask); return }
    if (w > 2**remaining) return
    for (let h = 1; h < w; h++) {
      let a = 0, b = 0
      for (let j = 1; j < n; j++) {
        if (x[j] !== h || x[j-1] === x[j+1]) continue
        if (x[j-1] < h) a |= 1 << (j-1)
        else b |= 1 << (j-1)
      }
      if (!(a|b)) continue
      const child = x.map(v => Math.abs(v-h))
      visit(child, remaining-1, mask|a)
      visit(child, remaining-1, mask|b)
    }
  }
  visit(range(n+1), budget, 0)
  return output
}

function replay(n, pins, result) {
  const x = range(n+1)
  const signs = new Map(pins)
  let total = 0
  for (const {at, left, sense} of result.moves) {
    const lo = Math.min(...x), hi = Math.max(...x)
    assert.ok(lo < at && at < hi)
    assert.ok(left ? at-lo <= hi-at : hi-at <= at-lo)
    let bends = 0
    for (let j = 1; j < n; j++) {
      if (x[j] !== at || x[j-1] === x[j+1]) continue
      if (signs.has(j)) assert.equal(x[j-1] < at, signs.get(j) === sense)
      bends++
    }
    assert.ok(bends)
    total += bends
    for (let j = 0; j <= n; j++) {
      if (left ? x[j] < at : x[j] > at) x[j] = 2*at - x[j]
    }
  }
  assert.equal(total, n-1)
  assert.equal(result.moves.length, Math.ceil(Math.log2(n)))
}

const stats = {subsets:0, parityPaths:0, strictPaths:0, memberships:0,
  wrongParityOnly:0, decisions:0, replayed:0}
const hash = createHash('sha256')
const wordBits = s => [...s].reduce((a,c,j) => a | (Number(c === 'V') << j), 0)
for (let k = 0; k <= 4; k++) {
  const size = 2**k
  const positions = range(size)
  const strict = range(size+1).map(() => new Set())
  const loose = range(size+1).map(() => new Set())
  for (let mask = 1; mask < 2**size; mask++) {
    const path = positions.filter(i => mask & (1<<i))
    const n = path.length
    stats.subsets++
    const edges = inspect(path, false)
    if (!edges) continue
    stats.parityPaths++
    const precise = inspect(path)
    if (precise) stats.strictPaths++
    for (let phase = 0; phase < size; phase++) {
      const word = edges.reduce((w,{q,bit},i) =>
        w | ((bit ^ ((phase >>> q) & 1)) << i), 0)
      loose[n].add(word)
      if (precise) strict[n].add(word)
    }
  }
  for (let n = 1; n <= size; n++) {
    const words = histories(n,k)
    assert.deepEqual(strict[n], words)
    if (size-n <= 3) assert.deepEqual(loose[n], words)
    if (k === 4 && n === 12) {
      const miss = wordBits('MMVMMVVMMVV')
      assert.ok(loose[n].has(miss) && !words.has(miss))
      assert.ok(histories(n,k+1).has(miss))
    }
    stats.memberships += 2**(n-1)
    stats.wrongParityOnly += loose[n].size - words.size
    if (Math.ceil(Math.log2(n)) !== k || size-n > 3) continue
    const expected = [...words]
    const radix = n <= 8 ? 3 : 2
    for (let s = 0; s < radix**(n-1); s++) {
      let pinned = 0, valleys = 0, w = s
      const pins = []
      for (let j = 1; j < n; j++) {
        const digit = w % radix
        w = Math.floor(w / radix)
        if (digit === 2) continue
        pinned |= 1 << (j-1)
        valleys |= digit << (j-1)
        pins.push([j,'MV'[digit]])
      }
      const answer = atWidth(n,pins)
      assert.equal(!!answer, expected.some(y => (y & pinned) === valleys))
      stats.decisions++
      if (answer) {
        replay(n, pins, answer)
        stats.replayed++
      }
      hash.update(Uint8Array.of(answer ? 1 : 0))
    }
  }
}
assert.throws(() => atWidth(12), RangeError)
assert.throws(() => atWidth(5, [[0,'M']]), TypeError)
assert.equal(atWidth(4, [[1,'M'],[3,'M']]), null)
for (let k = 5; k <= 30; k++) for (let d = 0; d <= 3; d++) {
  const n = 2**k - d
  const result = atWidth(n, [[1,'V']])
  assert.equal(result.moves.length, k)
  if (k <= 12) replay(n, [[1,'V']], result)
}
console.log({...stats,sha256:hash.digest('hex')})

// Endpoint omission alone cannot capture an internal pair. A chord
// deletion of four panels is the first false positive of the parity test.
const shortcut = [...range(10),14,15]
assert.ok(inspect(shortcut, false))
assert.equal(inspect(shortcut), null)
// Requiring only a fixed skip per coordinate also misses a bad path.
// Its three edges change distinct coordinates, but the first crossing
// on bit 1 has lower rank 0 and a later vertex reaches lower rank 1.
assert.ok(inspect([0,3,4,5], false))
assert.equal(inspect([0,3,4,5]), null)
assert.equal(stats.memberships, 65809)
assert.equal(stats.wrongParityOnly, 56)
assert.equal(stats.decisions, 64720)
assert.equal(stats.replayed, 1684)
