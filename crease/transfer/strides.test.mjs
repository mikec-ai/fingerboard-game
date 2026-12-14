import assert from 'node:assert/strict'
import test from 'node:test'
import { execFileSync } from 'node:child_process'
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { auditWrites } from './strides.mjs'
import { foldWrites } from './strides-fold.mjs'
import { stereoPlan } from './strides-pcm.mjs'
import { packet } from './packet.mjs'
import { grid } from '../construction/grid.mjs'
import { replay } from '../construction/verify.mjs'

const write = (start, step, count, value = 1) => ({ start, step, count, value })
const turn = h => ({ h, left: true, sense: 'M' })

// Independent literal oracle. Include both exterior addresses and absent
// interior ones, then inspect all candidates in numeric order.
function direct(n, writes, target) {
  const owners = new Map()
  for (const [i, w] of writes.entries()) {
    for (let j = 0; j < w.count; j++) owners.set(w.start + j * w.step, i)
  }
  const indices = new Set([...Array(n).keys(), ...owners.keys()])
  for (const x of [...indices].sort((a, b) => a - b)) {
    const writer = owners.get(x) ?? null
    const expected = x < 0 || x >= n ? null : target[x % target.length]
    const actual = writer === null ? null : writes[writer].value
    if (expected !== actual) {
      const reason = expected === null ? 'stray' : writer === null ? 'missing' : 'wrong'
      return { ok: false, index: BigInt(x), writer, expected, actual, reason }
    }
  }
  return { ok: true }
}

test('disjoint, nested, overwritten, clipped and corrupt schedules against literal addresses', () => {
  let seed = 15
  function pick(n) {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0
    return Math.floor(seed / 2**32 * n)
  }
  const seen = new Set()
  for (let i = 0; i < 20000; i++) {
    const n = pick(50), width = pick(8) + 1
    const target = Array.from({ length: width }, () => pick(3) - 1)
    const writes = []
    if (pick(2) && n) writes.push(write(0, 1, n, pick(3) - 1))
    const m = pick(16)
    for (let j = 0; j < m; j++) {
      const step = [1, 2, 6, 12, 60][pick(5)]
      const start = pick(9) ? pick(n) : pick(n + 4) - 2
      const count = 1 + pick(Math.max(1, Math.ceil((n - start) / step) + pick(2)))
      writes.push(write(start, step, count, pick(3) - 1))
    }
    const result = auditWrites(n, writes, target)
    assert.deepEqual(result, direct(n, writes, target))
    seen.add(result.reason ?? 'valid')
  }
  assert.deepEqual(seen, new Set(['missing', 'wrong', 'stray', 'valid']))
})

test('earliest counterexample beats the first bad residue and the latest bad writer', () => {
  const writes = [write(0, 1, 100), write(2, 4, 25, -1), write(40, 4, 15, -1)]
  assert.deepEqual(auditWrites(100, writes), {
    ok: false, reason: 'wrong', index: 2n, writer: 1, actual: -1, expected: 1,
  })
  assert.equal(auditWrites(100, [write(0, 2, 49), write(1, 2, 4)]).index, 9n)
  assert.equal(auditWrites(100, [...writes, write(-7, 1, 1)]).index, -7n)
  assert.deepEqual(auditWrites(1, [write(0, 1, 2), write(1, 1, 1, -1)]), {
    ok: false, reason: 'stray', index: 1n, writer: 1, actual: -1, expected: null,
  })
})

test('arbitrary linked factors, explicit nonchain rejection and deep or widely separated scales', () => {
  const writes = [write(0, 2, 15), write(1, 2, 15), write(0, 3, 10)]
  assert.throws(() => auditWrites(30, writes), /divisibility chain/)
  assert.deepEqual(auditWrites(30, writes, [1, 1, 1]), { ok: true })
  for (const w of [write(0, 0, 1), write(0, 1, -1), write(2**53, 1, 1), write(1, 1, 1, null)]) {
    assert.throws(() => auditWrites(4, [w]))
  }
  assert.throws(() => auditWrites(0, [], []))
  const deep = Array.from({ length: 5999 }, (_, j) => write(1, 2n << BigInt(j), 2))
  assert.equal(auditWrites(1n << 6000n, deep).index, 0n)
  const huge = 1n << 50000n
  assert.equal(auditWrites(huge, [write(0, huge / 2n, 2)]).index, 1n)
})

test('signed progression addresses match direct folding, including exterior and old tip controls', () => {
  const phase = (...hs) => [hs.map(turn)]
  assert.throws(() => foldWrites(phase(3, 4, 5), { strict: true }), /old tip/)
  assert.throws(() => foldWrites(phase(3, 6, 8, 9)), /halve/)
  assert.throws(() => foldWrites(phase(10, 14, 16, 18)), /outside cell/)
  assert.throws(() => foldWrites([[{ ...turn(1), layers: 1 }]]), /all-layer/)
  assert.equal(auditWrites(5, foldWrites(phase(2, 4))).index, -1n)
  assert.equal(foldWrites(phase(4, 6, 7), { strict: true }).length, 5)
  for (const n of [7, 127, 511, 1025]) for (const first of ['M', 'V']) for (const pleat of [false, true]) {
    const plan = grid(n, { first, pleat })
    const marks = replay(n, plan, { effective: true }).word
    const sign = first === 'M' ? 1 : -1
    const target = pleat ? [sign, -sign] : [sign]
    const runs = foldWrites(plan)
    assert.deepEqual(auditWrites(n, runs, target), { ok: true })
    const literal = Array(n).fill('?')
    for (const w of runs) {
      for (let j = 0n; j < w.count; j++) literal[w.start + j * w.step] = w.value === 1 ? 'M' : 'V'
    }
    assert.equal(literal.join(''), marks)
  }
})

test('the stricter packet schedule at 2^50 minus one also certifies', () => {
  const n = 2**50 - 1
  const writes = foldWrites(packet(n), { strict: true })
  assert.deepEqual(auditWrites(n, writes), { ok: true })
})

test('full Grid certificate and a damaged final hinge at 2^50 marks', () => {
  const n = 2**50
  const writes = foldWrites(grid(n))
  assert.deepEqual(auditWrites(n, writes), { ok: true })
  const last = writes.at(-1)
  last.value *= -1
  const error = auditWrites(n, writes)
  assert.equal(error.index, last.start)
  assert.equal(error.writer, writes.length - 1)
  assert.equal(error.reason, 'wrong')
})

// The writer executes a real interleaved byte layout, with a RIFF header.
// Python's standard WAVE decoder checks every sample in both channels.
function render(path, { n, writes }) {
  const samples = Number(n), bytes = samples * 2
  const buf = Buffer.alloc(44 + bytes)
  buf.write('RIFF', 0)
  buf.writeUInt32LE(bytes + 36, 4)
  buf.write('WAVEfmt ', 8)
  buf.writeUInt32LE(16, 16)
  buf.writeUInt16LE(1, 20)
  buf.writeUInt16LE(2, 22)
  buf.writeUInt32LE(8000, 24)
  buf.writeUInt32LE(32000, 28)
  buf.writeUInt16LE(4, 32)
  buf.writeUInt16LE(16, 34)
  buf.write('data', 36)
  buf.writeUInt32LE(bytes, 40)
  for (const w of writes) {
    for (let j = 0n; j < w.count; j++) buf.writeInt16LE(w.value, 44 + 2 * Number(w.start + j * w.step))
  }
  writeFileSync(path, buf)
  return Number(execFileSync('python3', ['-I', '-c', `
import math, struct, sys, wave
with wave.open(sys.argv[1], 'rb') as f:
    assert f.getnchannels() == f.getsampwidth() == 2
    assert f.getframerate() == 8000 and f.getnframes() == 1003
    samples = struct.iter_unpack('<h', f.readframes(f.getnframes()))
    for i, (sample,) in enumerate(samples):
        phase = (i // 2 + i % 2) * math.pi / 2
        if sample != round(8192 * math.sin(phase)):
            print(i)
            break
    else:
        print(-1)
`, path]))
}

test('a 1,003-frame stereo WAVE fixture and an actual bad overwrite decode as predicted', () => {
  const folder = mkdtempSync(join(tmpdir(), 'strides-'))
  const path = join(folder, 'calibration.wav')
  const plan = stereoPlan(1003)
  const { n, writes, target } = plan
  try {
    assert.deepEqual(auditWrites(n, writes, target), { ok: true })
    assert.equal(render(path, plan), -1)
    // Implicit silence masks a missing assignment from a byte-only check.
    writes[0].start++
    writes[0].count--
    assert.equal(render(path, plan), -1)
    assert.equal(auditWrites(n, writes, target).reason, 'missing')
    writes[0].start--
    writes[0].count++
    writes.push(write(997n, 1n, 1n, 1234))
    const error = auditWrites(n, writes, target)
    assert.equal(error.index, 997n)
    assert.equal(render(path, plan), Number(error.index))
  } finally {
    rmSync(folder, { recursive: true, force: true })
  }
})

test('the same sample layout at over 2^100 virtual frames detects one late omission', () => {
  const { n, writes, target } = stereoPlan(2n**100n + 1n)
  assert.equal(writes.length, 13)
  assert.deepEqual(auditWrites(n, writes, target), { ok: true })
  const tail = writes.find(w => w.value && w.start + (w.count - 1n) * w.step === n - 1n)
  tail.count--
  assert.deepEqual(auditWrites(n, writes, target), {
    ok: false, index: n - 1n, reason: 'wrong', writer: 0, actual: 0, expected: 8192,
  })
  writes.push(write(n - 1n, 17, 1, 8192))
  assert.deepEqual(auditWrites(n, writes, target), { ok: true })
})
