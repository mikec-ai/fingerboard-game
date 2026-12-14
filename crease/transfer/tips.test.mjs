import assert from 'node:assert/strict'
import test from 'node:test'
import { grid } from '../construction/grid.mjs'
import { replay } from '../construction/verify.mjs'
import { replaySelective } from '../construction/selective.mjs'
import { packet } from './packet.mjs'
import { auditTips } from './tips.mjs'

// Independent finite-panel replay. At every boundary, read the left
// stack down and the right stack up, making a closed walk. Check every
// pair of joints for interleaving, even away from the current hinge.
// The ordinary verifier separately establishes strict exterior safety.
function forward(n, phases) {
  const direct = replay(n, phases, { effective: true })
  let first
  for (const phase of phases) {
    const x = Array.from({ length: n + 2 }, (_, i) => i)
    const rows = new Map(Array.from({ length: n + 1 }, (_, i) => [i, [i]]))
    function joints(z, h) {
      return (rows.get(z) ?? []).map(i => x[i] === h ? i : i + 1)
    }
    for (const { h, left, sense } of phase) {
      const L = joints(h - 1, h), R = joints(h, h)
      for (const [z, row] of rows) {
        if ((z < h) !== left) continue
        const dest = 2 * h - 1 - z
        const stay = rows.get(dest) ?? [], move = row.reverse()
        rows.set(dest, sense === 'V' ? move.concat(stay) : stay.concat(move))
        rows.delete(z)
      }
      for (let i = 0; i < x.length; i++) if ((x[i] < h) === left) x[i] = 2 * h - x[i]
      if (L.length !== R.length) first ??= { L, R, landed: joints(left ? h : h - 1, h) }
      for (const v of new Set(x)) {
        const walk = joints(v - 1, v).concat(joints(v, v).reverse())
        const open = new Map(), pairs = []
        for (const [i, j] of walk.entries()) {
          if (!j || j > n) continue
          if (!open.has(j)) open.set(j, i)
          else {
            const a = open.get(j)
            for (const [b, c] of pairs) assert.ok(!(b < a && a < c && c < i))
            pairs.push([a, i])
            open.delete(j)
          }
        }
        assert.equal(open.size, 0)
      }
    }
  }
  return { first, word: direct.word }
}

test('first Grid contact has two carried tips nested between two new bends', () => {
  const plan = grid(116)
  const { first, word } = forward(116, plan)
  assert.deepEqual(first, { L: [74, 56, 66, 64, 64, 66], R: [74, 56], landed: [74, 56, 66, 64, 64, 66, 56, 74] })
  const r = auditTips(116, plan)
  assert.equal(r.word, word)
  assert.deepEqual(r.firstContact, { phase: 27, turn: 4, h: 74, left: true, sense: 'M', tips: 2, k: 2, top: true, bottom: false })
  for (const opts of [{ strict: true }, { visibility: 'swing' }]) {
    assert.throws(() => auditTips(116, plan, opts), { phase: 27, turn: 4, h: 74 })
  }
  assert.throws(() => replaySelective(116, plan), { phase: 27, turn: 4, h: 74, code: 'BLOCKED' })
})

test('the visibility rule distinguishes the swing face, buried packets and illegal rays', () => {
  const moves = (...hs) => [hs.map(h => ({ h, left: true, sense: 'M' }))]
  const p = moves(3, 4, 5)
  assert.throws(() => auditTips(5, p, { visibility: 'swing' }), /opposite swing/)
  p[0][2].sense = 'V'
  assert.equal(auditTips(5, p, { visibility: 'swing' }).word, replay(5, p).word)
  const buried = moves(5, 6, 8, 9)
  assert.equal(replay(9, buried).cost, 4)
  assert.throws(() => auditTips(9, buried), /buried crossing/)
  const whole = auditTips(9, buried, { visibility: 'whole' })
  assert.equal(whole.buriedTurns, 1)
  assert.equal(whole.word, forward(9, buried).word)
  assert.throws(() => auditTips(2, moves(1, 2)), /exterior material 0/)
  assert.throws(() => auditTips(5, moves(3, 1_000_003)), /exterior material/)
  assert.throws(() => auditTips(5, moves(3, 3)), /no fresh/)
})

test('forward order and signs agree for both moving sides and all eight swing choices', () => {
  for (const left of [true, false]) for (let mask = 0; mask < 8; mask++) {
    const phase = [3, 4, 5].map((v, i) => ({
      h: left ? v : 6 - v, left, sense: (mask >> i) & 1 ? 'V' : 'M',
    }))
    const r = auditTips(5, [phase])
    assert.equal(r.word, forward(5, [phase]).word)
    assert.equal(r.contacts, 1)
    assert.equal(r.oppositeTurns, Number(phase[1].sense === phase[2].sense))
  }
})

test('all four Grid targets through 600 marks, first contact exactly 116', () => {
  for (const first of ['M', 'V']) for (const pleat of [false, true]) {
    let earliest = null
    for (let n = 1; n <= 600; n++) {
      const r = auditTips(n, grid(n, { first, pleat }))
      const alt = first === 'M' ? 'V' : 'M'
      assert.equal(r.word, (first + (pleat ? alt : first)).repeat(Math.ceil(n / 2)).slice(0, n))
      if (r.contacts) earliest ??= n
    }
    assert.equal(earliest, 116)
  }
})

test('independent contact counts through the million-mark fixture with TIPS_LONG=1', () => {
  const cases = [
    [116, 150, 72, 11], [1023, 786, 3324, 119], [4095, 1474, 26496, 297],
    [16383, 2261, 116092, 489], [65535, 3132, 355584, 615],
  ]
  if (process.env.TIPS_LONG === '1') cases.push([262144, 4292, 1812160, 781], [1048576, 5554, 8025664, 959])
  for (const [n, cost, tips, turns] of cases) {
    const r = auditTips(n, grid(n))
    assert.equal(r.word, 'M'.repeat(n))
    assert.deepEqual([r.cost, r.contacts, r.contactTurns, r.oppositeTurns], [cost, tips, turns, turns])
    console.log(JSON.stringify({ n, cost, tips, turns, crossings: r.crossings, opposite: r.oppositeTurns }))
  }
})

test('packet avoids contact without granting any visibility exception', () => {
  for (const n of [116, 1023, 4095, 16383]) {
    const r = auditTips(n, packet(n), { strict: true, visibility: 'swing' })
    assert.equal(r.word, 'M'.repeat(n))
    assert.equal(r.contacts, 0)
  }
})

test('all effective single-phase prefixes on hinges 1..n through n=9 agree in whole-side mode', () => {
  let total = 0, tied = 0, opposite = 0, buried = 0
  for (let n = 1; n <= 9; n++) {
    function explore(prior) {
      for (let h = 1; h <= n; h++) {
        // Legality of the axis precedes the independent side/sense choices.
        const probe = { h, left: true, sense: 'M' }
        try { replay(n, [[...prior, probe]], { effective: true }) }
        catch (e) {
          if (e.code !== 'IDLE' && e.code !== 'EXTERIOR') throw e
          continue
        }
        for (const left of [true, false]) for (const sense of ['M', 'V']) {
          const phase = [...prior, { h, left, sense }]
          const r = auditTips(n, [phase], { visibility: 'whole' })
          assert.equal(r.word, replay(n, [phase], { effective: true }).word)
          total++
          if (r.contacts) tied++
          if (r.oppositeTurns) opposite++
          if (r.buriedTurns) {
            assert.equal(n, 9)
            buried++
          }
          explore(phase)
        }
      }
    }
    explore([])
  }
  assert.deepEqual({ total, tied, opposite, buried }, { total: 6228, tied: 4352, opposite: 2816, buried: 256 })
})
