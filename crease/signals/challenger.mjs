// Signed quarter-block recursion. Run from the repo root with Node 24+
// and Python 3.10+ (for the common-stride control from aperiodic.py).
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { auditTips } from '../transfer/tips.mjs'

function sign(h) {
  let parity = 0
  for (let x = h - 1; x; x = Math.floor(x / 2)) parity ^= x % 2
  return 'MV'[parity]
}

const turn = (h, sense = 'M') => ({ h, left: false, sense })

// Multiply local coordinates by d and translate by b. At fixed d,
// final turns fill odd coordinates, preparations touch only evens.
export function challenger(n) {
  if (!Number.isSafeInteger(n) || n < 0 || n > 0xffffffff) throw new RangeError('invalid length')
  const phases = []
  function tree(b, d, a, w, path) {
    if (w === 1) {
      const h = b + d * (a + 1)
      phases.push([...path, turn(h, sign(h))])
      return
    }
    const next = [...path, turn(b + d * (a + w / 2))]
    // Choose a quarter in the stationary half. For width four there
    // is just one odd hinge inside the stationary half.
    tree(b, d, a, w / 4, next)
    if (w > 4) tree(b, d, a + w / 4, w / 4, next)
  }

  let b = 0
  for (let block = 4 ** 15; block >= 1; block /= 4) {
    while (b + block <= n) {
      for (let d = 1; d <= block; d *= 2) {
        const length = block / d
        // A power of two with odd exponent splits into two square powers.
        const w = Math.log2(length) % 2 ? length / 2 : length
        tree(b, d, 0, w, [])
        if (w > 1 && w < length) tree(b, d, w, w, [])
      }
      b += block
    }
  }
  return phases
}

function audit(word, phases) {
  const result = auditTips(word.length, phases, { strict: true, visibility: 'whole' })
  assert.equal(result.word, word)
  assert.equal(result.contacts, 0)
  return result.cost
}

function compare() {
  const sizes = [...Array.from({ length: 64 }, (_, i) => i + 1),
    127, 128, 129, 512, 1000, 4096, 16384, 65535, 65536, 65537]
  // Reproduce the previous experiment including its strict Packet replay.
  const samples = JSON.parse(execFileSync('python3', ['-B', '-c', `
import json, subprocess, sys
from aperiodic import words, stride_counts, runs, REPLAY
data, cases = [], []
for n in json.loads(sys.argv[1]):
    for name, word in words(n).items():
        pieces, q = min(stride_counts(word))
        data.append([name, word, q, pieces])
        cases.append((word, q, list(runs(word, q))))
prices = json.loads(subprocess.check_output(
    ['node', '--input-type=module', '-e', REPLAY], input=json.dumps(cases), text=True))
assert len(data) == len(prices)
print(json.dumps([row + [price] for row, price in zip(data, prices)]))
`, JSON.stringify(sizes)], { cwd: import.meta.dirname, encoding: 'utf8', maxBuffer: 4 * 1024 * 1024 }))
  const counts = {}
  console.log('n word q pieces Packet phases repairs turns')
  for (const [name, word, q, pieces, packet] of samples) {
    const n = word.length, plan = challenger(n), base = plan.length
    // Price the identical signed program on other targets by paying
    // one singleton phase per difference. No checker feedback is used.
    for (let i = 0; i < n; i++) {
      if (word[i] !== sign(i + 1)) plan.push([turn(i + 1, word[i])])
    }
    const cost = audit(word, plan)
    if (name === 'Thue-Morse') {
      assert.equal(plan.length, base)
      if (n === 65536) assert.deepEqual([q, pieces, packet, base, cost], [3, 21847, 61440, 511, 3842])
    }
    const tally = counts[name] ??= [0, 0, 0]
    tally[1 + Math.sign(cost - packet)]++
    if (n > 64) console.log(n, name, q, pieces, packet, base, plan.length - base, cost)
  }
  console.log('wins, ties, losses', counts)
}

if (import.meta.main) compare()
