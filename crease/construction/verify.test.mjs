import test from 'node:test'
import assert from 'node:assert/strict'
import { replay } from './verify.mjs'

const turn = (h, left = true, sense = 'M') => ({ h, left, sense })
const path = (...hs) => hs.map(h => turn(h))

// Independent inverse oracle for small witnesses. Work from the world
// hinge back to material, without sampling any vertex of the strip.
// A point strictly on the occupied side has an unchanged and a reflected
// preimage, with opposite slopes. At equality any preimage is a tangency.
// Discarding this branch also covers idle turns with no preimage.
function inverse(previous, h, sense) {
  let points = [[h, sense]]
  for (let i = previous.length - 1; i >= 0; i--) {
    const t = previous[i]
    const prior = []
    for (const [v, sign] of points) {
      if (t.left ? v > t.h : v < t.h) {
        prior.push([v, sign], [2 * t.h - v, sign === 'M' ? 'V' : 'M'])
      }
    }
    points = prior
  }
  return points.sort(([a], [b]) => a - b)
}

function exterior(n, phases, phase, j, sites) {
  assert.throws(() => replay(n, phases), {
    code: 'EXTERIOR', phase, turn: j, h: phases[phase - 1][j - 1].h, sites,
  })
}

test('two-site zig-zag separates the two rules, and a reset repairs it', () => {
  assert.deepEqual(replay(2, [path(1, 2)], { finite: true }), { word: 'MM', cost: 2 })
  exterior(2, [path(1, 2)], 1, 2, [0])
  assert.deepEqual(replay(2, [path(1), path(2)]), { word: 'MM', cost: 2 })
})

test('an old tangent at the hinge stays put while two other sites are written', () => {
  const { trace, word } = replay(5, [[...path(3, 4), turn(5, true, 'V')]], { trace: true })
  assert.deepEqual(trace.map(t => t.sites), [[3], [2, 4], [1, 5]])
  assert.deepEqual(trace[2].before, [6, 5, 4, 5, 4, 5, 6])
  assert.equal(word, 'MVMMV')
  assert.deepEqual(trace.map(t => t.word), ['??M??', '?VMM?', word])
  assert.deepEqual(replay(5, [path(2, 4, 5), path(3)], { finite: true }), { word: 'MMMMM', cost: 4 })
  exterior(5, [path(2, 4, 5), path(3)], 1, 2, [0])
})

test('both rays detected at the endpoints, far outside them, or after reflection', () => {
  exterior(5, [path(3, 6)], 1, 2, [0, 6])
  exterior(5, [path(3, 1000006)], 1, 2, [-1000000, 1000006])
  exterior(5, [[turn(3, false), turn(-1000000)]], 1, 2, [-1000000, 1000006])
  exterior(5, [path(4), [], path(1, 4)], 3, 2, [-2])
  exterior(5, [path(3, Number.MAX_SAFE_INTEGER)], 1, 2, [6 - Number.MAX_SAFE_INTEGER, Number.MAX_SAFE_INTEGER])
  exterior(5, [[turn(3), turn(-100, false), turn(-Number.MAX_SAFE_INTEGER)]],
    1, 3, [206 - Number.MAX_SAFE_INTEGER, Number.MAX_SAFE_INTEGER - 200])
  // Two idle reflections translate both outer rays to start at +194.
  // Addressing them far to the left needs labels larger than safe integers.
  exterior(5, [[turn(3, false), turn(103), turn(200, false), turn(-Number.MAX_SAFE_INTEGER)]],
    1, 4, ['-9007199254741185', '9007199254741191'])
})

test('idle moves still count and can change the world frame, last phase wins', () => {
  const phase = [turn(3), turn(-100, false), turn(-204, false)]
  assert.deepEqual(replay(5, [phase]), { word: '?MMV?', cost: 3 })
  assert.throws(() => replay(5, [phase], { effective: true }), { code: 'IDLE', phase: 1, turn: 2 })
  const phases = [phase, [], [turn(3, false, 'V')]]
  const copy = structuredClone(phases)
  const { word, cost, trace } = replay(5, phases, { trace: true })
  assert.equal(word, '?MVV?')
  assert.equal(cost, 4)
  assert.deepEqual(trace[3].before, [0, 1, 2, 3, 4, 5, 6])
  assert.deepEqual(phases, copy)
  assert.deepEqual(replay(0, [[], []]), { word: '', cost: 0 })
})

test('seven-site witness, mirrored sides and independent parity flips', () => {
  for (const left of [true, false]) {
    for (const odd of ['M', 'V']) {
      for (const even of ['M', 'V']) {
        const plan = [[4, 6, 7], [5], [2], [1]].map(phase =>
          phase.map(h => turn(left ? h : 8 - h, left, h % 2 ? odd : even)))
        for (const finite of [true, false]) {
          assert.deepEqual(replay(7, plan, { finite, effective: true }), {
            word: (odd + even).repeat(3) + odd, cost: 6,
          })
        }
      }
    }
  }
})

test('malformed or inexact moves fail before returning any certificate', () => {
  for (const invalid of [null, undefined, turn(1.5), turn(2, 'false'), turn(3, true, 'm'), turn(2 ** 53)]) {
    assert.throws(() => replay(5, [[invalid]]), TypeError)
  }
  for (const layers of [undefined, 0, 1]) {
    assert.throws(() => replay(1, [[{ ...turn(1), layers }]]), /layer selector/)
  }
  assert.throws(() => replay(1, [[]], { finite: 1 }), TypeError)
  assert.throws(() => replay(2, [null]), TypeError)
  assert.throws(() => replay(-1, []), RangeError)
  assert.throws(() => replay(2, [path(Number.MAX_SAFE_INTEGER)], { finite: true }), /safe integer/)
})

// Visit every nonempty effective prefix under both side choices. In the
// small finite controls try both senses too. Test legality in the second
// model up to and including the first illegal hinge.
function enumerate(n, first = null, observer = null) {
  const counts = { finite: 0, strict: 0, rejected: 0, all: 0, hit4: 0 }
  const phase = []
  function visit(lo, hi, word, strict) {
    for (let h = lo + 1; h < hi; h++) {
      if (first !== null && !phase.length && h !== first) continue
      for (const sense of first === null ? ['M', 'V'] : ['M']) {
        const hits = inverse(phase, h, sense)
        const outside = []
        const marks = Array.from(word)
        for (const [site, sign] of hits) {
          if (site < 1 || site > n) outside.push(site)
          else {
            assert.equal(marks[site - 1], '?')
            marks[site - 1] = sign
          }
        }
        const updated = marks.join('')
        assert.notEqual(updated, word)
        for (const left of [true, false]) {
          phase.push(turn(h, left, sense))
          counts.finite++
          if (observer) observer(phase)
          const expect = { word: updated, cost: phase.length }
          assert.deepEqual(replay(n, [phase], { finite: true, effective: true }), expect)
          const accepted = strict && !outside.length
          if (accepted) {
            counts.strict++
            assert.deepEqual(replay(n, [phase], { effective: true }), expect)
            if (!updated.includes('?')) counts.all++
            if (updated[3] && updated[3] !== '?') counts.hit4++
          } else if (strict) {
            counts.rejected++
            exterior(n, [phase], 1, phase.length, outside)
          }
          if (first === null || accepted) {
            visit(left ? h : Math.min(lo, 2 * h - hi),
              left ? Math.max(hi, 2 * h - lo) : h, updated, accepted)
          }
          phase.pop()
        }
      }
    }
  }
  visit(0, n + 1, '?'.repeat(n), true)
  return counts
}

test('exhaustive finite histories through five marks agree with the inverse oracle', () => {
  // Finite, strict, first illegal transitions, strict all-written.
  const expected = [
    [4, 4, 0, 4], [40, 8, 32, 0], [348, 28, 64, 16],
    [3120, 48, 256, 0], [27924, 148, 512, 64],
  ]
  for (let n = 1; n <= expected.length; n++) {
    const { finite, strict, rejected, all } = enumerate(n)
    assert.deepEqual([finite, strict, rejected, all], expected[n - 1])
    assert.equal(all > 0, n % 2 === 1)
  }
})

test('no legal strict phase that starts at 10 can bend 4 on a 15-site target', () => {
  const out = enumerate(15, 10)
  assert.deepEqual(out, { finite: 4374, strict: 486, rejected: 3888, all: 0, hit4: 0 })
  const candidate = [path(10, 16)]
  assert.equal(replay(15, candidate, { finite: true }).word[3], 'V')
  exterior(15, candidate, 1, 2, [16])
})

// Optional direct comparison against the executable Lean definitions.
// Supply both LEAN and LEAN_PATH pointing at the build of Finite.olean.
// The adapter uses the real finite runner rather than reimplementing it.
const adapter = `
import Finite
open Crease.Reset

private def parse : List String → Option (List Turn)
  | [] => some []
  | h :: side :: sense :: rest => do
    let t : Turn := ⟨← h.toInt?, side == "L", sense == "M"⟩
    return t :: (← parse rest)
  | _ => none

private def readPhase (line : String) : Option (List Turn) :=
  if line.isEmpty then some [] else parse (line.splitOn " ")

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let field :: rest := line.trim.splitOn ":" | throw (IO.userError "missing size")
    let some n := field.toNat? | throw (IO.userError "bad size")
    let some p := rest.mapM readPhase | throw (IO.userError "bad program")
    let u := Crease.Finite.run n p blank
    let letters := (List.range n).map fun i => match u (Int.ofNat i + 1) with
      | none => "?"
      | some true => "M"
      | some false => "V"
    IO.println (toString (cost p) ++ ":" ++ String.join letters)
`

if (process.env.LEAN && process.env.LEAN_PATH) {
  test('the compiled finite Lean runner and JS agree on prices and signs', async () => {
    const { mkdtempSync, writeFileSync, rmSync } = await import('node:fs')
    const { tmpdir } = await import('node:os')
    const { join } = await import('node:path')
    const { execFileSync } = await import('node:child_process')
    const samples = [], expected = [], two = []
    function add(n, phases) {
      const { word, cost } = replay(n, phases, { finite: true })
      const encode = t => [t.h, t.left ? 'L' : 'R', t.sense].join(' ')
      samples.push([n, ...phases.map(p => p.map(encode).join(' '))].join(':'))
      expected.push(cost + ':' + word)
    }
    for (let n = 1; n <= 4; n++) {
      enumerate(n, null, phase => {
        add(n, [phase])
        if (n === 2) two.push(phase.slice())
      })
    }
    for (const first of two) for (const last of two) add(2, [first, last])
    add(0, [])
    add(5, [[], path(2, 4, 5), [], path(3)])
    add(5, [[turn(3), turn(-100, false), turn(-204, false)]])
    add(15, [path(10, 16)])
    assert.equal(samples.length, 5116)
    const dir = mkdtempSync(join(tmpdir(), 'crease-014-'))
    try {
      const code = join(dir, 'Compare.lean')
      writeFileSync(code, adapter)
      const output = execFileSync(process.env.LEAN, ['--run', code], {
        encoding: 'utf8', input: samples.join('\n') + '\n',
      }).trimEnd().split('\n')
      assert.equal(output.length, samples.length)
      output.forEach((actual, i) => assert.equal(actual, expected[i], samples[i]))
    } finally {
      rmSync(dir, { recursive: true, force: true })
    }
  })
}
