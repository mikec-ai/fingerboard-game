// Thue–Morse prefixes on the infinite integer strip, with complete free resets.
// Run node crease/signals/diagonal.mjs to check coverage and replay world turns.
import assert from 'node:assert/strict'
import {packet} from '../transfer/packet.mjs'
import {auditTips} from '../transfer/tips.mjs'

// In the B by B square, i = a*B + b has digit parity equal to that of
// z = a XOR b. Fix z, then vary a on its longest constant run of z bits.
// Coordinates are zero-based here and one-based in the emitted pieces.
export function* diagonal(n) {
  if (!Number.isSafeInteger(n) || n < 1 || n > 2**50) throw new RangeError('invalid mark count')
  if (n === 1) {
    yield {start:1, stride:1, length:1, first:'M'}
    return
  }
  let B = 2
  while (B*B < n) B *= 2
  for (let z = 0; z < B; z++) {
    let unit = 1, size = 1, parity = 0
    for (let bit = 1; bit < B;) {
      const low = bit
      do {
        if (z & bit) parity ^= 1
        bit *= 2
      } while (bit < B && !!(z & bit) === !!(z & low))
      if (bit/low > size) { // strict improvement preserves the lowest tie
        size = bit/low
        unit = low
      }
    }
    // The corresponding bits in b either copy a or count down from size-1.
    const stride = unit * (z & unit ? B-1 : B+1)
    const first = parity ? 'V' : 'M'
    for (let high = 0; high < B; high += unit*size) {
      for (let a = high; a < high+unit; a++) {
        const start = a*B + (a ^ z) + 1
        if (start > n) continue
        const length = Math.min(size, 1 + Math.floor((n-start)/stride))
        yield {start, stride, length, first}
      }
    }
  }
}

export function compile(pieces) {
  const plans = new Map(), phases = []
  for (const {start,stride,length,first} of pieces) {
    const key = first + length
    if (!plans.has(key)) plans.set(key, packet(length,{first,pleat:false}))
    for (const phase of plans.get(key))
      phases.push(phase.map(t => ({...t, h:start + stride*(t.h-1)})))
  }
  return phases
}

function check(n) {
  // Independent target by substitution M -> MV and V -> VM.
  let word = 'M'
  while (word.length < n) word += word.replace(/[MV]/g, x => x === 'M' ? 'V' : 'M')
  word = word.slice(0,n)
  const pieces = [...diagonal(n)], seen = new Uint8Array(n)
  for (const {start,stride,length,first} of pieces) {
    assert.ok(length >= 1 && stride >= 1)
    for (let j = 0; j < length; j++) {
      const i = start-1 + j*stride
      assert.equal(seen[i],0)
      seen[i] = 1
      assert.equal(word[i],first)
    }
  }
  assert.ok(!seen.includes(0))
  const audit = auditTips(n,compile(pieces),{strict:true,visibility:'whole'})
  assert.equal(audit.word,word)
  assert.equal(audit.contacts,0)
  assert.ok(audit.cost <= n)
  return [pieces.length,audit.cost,audit.contacts]
}

if (import.meta.main) {
  const sizes = [...Array.from({length:64}, (_,i) => i+1),
    127,128,129,512,1000,4096,16384,65535,65536,65537]
  console.log('marks pieces turns contacts')
  for (const n of sizes) console.log(n,...check(n))
  console.log(sizes.length,'strict plans replayed')
}
