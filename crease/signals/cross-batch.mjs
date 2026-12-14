// One phase for the odd sites of an aligned open interval (0, 4**m).
// Every turn moves the right side left. Even-site signs are temporary.
// For an odd hinge h use the target sign at its unreflected material site.

export function oddPath(m) {
  if (!Number.isInteger(m) || m < 1 || m > 26) throw new RangeError('expected 1 <= m <= 26')
  if (m === 1) return [2, 1]
  if (m === 2) return [8, 6, 3, 1]
  const path = [4 ** m / 2]
  // At entry the rightmost point is 2H. Drift toward H from the
  // right, cross it by two, then fold at H/2 without touching a tip.
  for (let H = 4 ** (m - 1); H >= 16; H /= 4) {
    for (let a = H / 2; a >= 2; a /= 4) path.push(H + a)
    path.push(H - 2, H / 2)
  }
  return [...path, 7, 3, 1]
}

async function check() {
  const { default: assert } = await import('node:assert/strict')
  const { auditTips } = await import('../transfer/tips.mjs')
  const { replay } = await import('../construction/verify.mjs')
  let word = 'M'
  for (let m = 1; m <= 8; m++) {
    const width = 4 ** m
    while (word.length < width) word += word.replace(/[MV]/g, c => c === 'M' ? 'V' : 'M')
    const path = oddPath(m)
    const phase = path.map(h => ({ h, left: false, sense: h % 2 ? word[h-1] : 'M' }))
    const result = auditTips(width-1, [phase], { strict: true, visibility: 'swing' })
    assert.equal(result.word, replay(width-1, [phase], { effective: true }).word)
    assert.equal(result.contacts, 0)
    assert.equal(result.cost, m === 1 ? 2 : m*(m+3)/2-1)
    for (let i = 0; i < width-1; i += 2) assert.equal(result.word[i], word[i])
    console.log({width, turns: result.cost, odds: width/2})
    if (m === 3) {
      // Folding at H instead of H-2 strikes the first tip displaced to H.
      const bad = phase.map(turn => turn.h === 14 ? {...turn, h:16} : turn)
      assert.throws(() => auditTips(width-1, [bad], {strict:true}),
        e => e.turn === 4 && /old tip contact/.test(e.message))
    }
  }
}
if (import.meta.main) await check()
