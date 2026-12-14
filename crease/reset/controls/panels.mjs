// Small independent model for the controls. Panel j is material [j,j+1].
// x is twice the world center of a panel. Its face is +1 when upright.
// Each infinite ray continues its boundary panel outwards in material order.
// Masks are indexed by the original joints 1..n, here n <= 15.
import assert from 'node:assert/strict'

export function flat(n) {
  return {
    x: Array.from({ length: n + 1 }, (_, j) => 2 * j + 1),
    face: Array(n + 1).fill(1), m: 0, v: 0,
  }
}

// If a hinge hits a ray, solve for the original location of that crossing.
// These include 0 and n+1. Neither is an allowed joint on the infinite line.
export function exterior({ x, face }, h) {
  const n = x.length - 1
  const first = (1 + (2 * h - x[0]) * face[0]) / 2
  const last = n + (1 + (2 * h - x[n]) * face[n]) / 2
  const hits = []
  if (first <= 0) hits.push(first)
  if (last > n) hits.push(last)
  return hits
}

// Every paid turn must separate a pair of adjacent interior panels.
export function candidates({ x }) {
  const result = new Set()
  for (let i = 1; i < x.length; i++) {
    if (x[i] !== x[i - 1]) result.add((x[i] + x[i - 1]) / 4)
  }
  return result
}

// Free, complete unfolding returns the panels to flat. Keep old marks
// outside the phase so that later bends overwrite only the touched sites.
export function overwrite(old, phase) {
  const keep = ~(phase.m | phase.v)
  return { m: (old.m & keep) | phase.m, v: (old.v & keep) | phase.v }
}

// Only the explicit finite counterexample may disable the two rays.
export function turn(sheet, h, left, sense, { finite = false, allowIdle = false } = {}) {
  assert.ok(Number.isInteger(h))
  if (!finite && exterior(sheet, h).length) throw Error('exterior crossing')
  const x = [], face = []
  let m = 0, v = 0, previous
  for (let j = 0; j < sheet.x.length; j++) {
    const moving = (sheet.x[j] < 2 * h) === left
    x.push(moving ? 4 * h - sheet.x[j] : sheet.x[j])
    face.push(moving ? -sheet.face[j] : sheet.face[j])
    if (j > 0) {
      const bit = 1 << (j - 1)
      if (moving !== previous) {
        assert.equal(sheet.face[j - 1], sheet.face[j])
        if (sense === sheet.face[j]) m |= bit
        else v |= bit
      }
      // Continuity at the shared endpoint, and persistent tangency.
      assert.equal(x[j - 1] + face[j - 1], x[j] - face[j])
      assert.equal(x[j] === x[j - 1], Boolean((sheet.m | sheet.v | m | v) & bit))
    }
    previous = moving
  }
  if (!allowIdle) assert.ok(m | v, 'no new bend')
  assert.equal((m | v) & (sheet.m | sheet.v), 0, 'rewrote an old bend')
  return { x, face, m: sheet.m | m, v: sheet.v | v }
}
