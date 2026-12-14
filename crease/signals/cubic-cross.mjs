// One phase for odd sites in (0, 4**m). Move right to left at every
// hinge and use the desired sign of its stationary original.
// The lead's compiler may select the cheaper old schedule at small m.
export function linearOddPath(m) {
  if (!Number.isInteger(m) || m < 1 || m > 26) throw new RangeError('expected 1 <= m <= 26')
  if (m === 1) return [2, 1]
  if (m === 2) return [8, 6, 3, 1]
  const path = [4 ** m / 2]
  for (let H = 4 ** (m - 1); H >= 256; H /= 4) {
    const b = H / 32
    // The two short steps displace tips away from the next stage.
    path.push(48*b, 36*b, 36*b-2, 28*b, 27*b, 27*b-2, 16*b)
  }
  // Step through H+1 instead of H-2, which may hold an inherited tip.
  if (m >= 4) path.push(96, 72, 66, 65, 32)
  return [...path, 24, 18, 17, 8, 7, 3, 1]
}

async function check() {
  const {default: assert} = await import('node:assert/strict')
  const {auditTips} = await import('../transfer/tips.mjs')
  const {oddPath} = await import('./cross-batch.mjs')

  // Start with a superset of possible tips. Folding acts pointwise,
  // so a safe superset mapped into the next one suffices.
  const bound = b => new Set([20*b+2, 20*b+4, 24*b, 32*b-4, 32*b-2, 32*b,
    48*b-4, 48*b-2, 64*b])
  function carry(tips, path) {
    for (const h of path) {
      assert(!tips.has(h), 'contact at ' + h)
      tips = new Set([h, ...Array.from(tips, t => Math.min(t, 2*h-t))])
    }
    return tips
  }
  for (let m=5; m<=26; m++) {
    const b = 4 ** (m-1) / 32
    assert.deepEqual(carry(bound(b), linearOddPath(m).slice(1,8)), bound(b/4))
  }
  carry(bound(2), linearOddPath(4).slice(1))

  // Test the scale-free sign conditions on whole blocks. An odd
  // offset reflected within a block of width b retains its parity
  // of digit sum since log2(b)-1 is even. Two short steps move just
  // one odd position each, checked below by material replay.
  const parity = i => i.toString(2).replaceAll('0','').length % 2
  for (const [r, end] of [[48,64], [36,48], [28,36], [27,28], [16,27]]) {
    for (let i=r; i<end; i++) assert.notEqual(parity(i), parity(2*r-1-i))
  }
  let word = 'M'
  const turns = path => path.map(h => ({h, left: false, sense: word[h-1]}))
  for (let m=1; m<=9; m++) {
    const width = 4 ** m, path = linearOddPath(m)
    while (word.length < width) word += word.replace(/[MV]/g, c => c === 'M' ? 'V' : 'M')
    const result = auditTips(width-1, [turns(path)], {strict: true, visibility: 'whole'})
    assert.equal(result.cost, m >= 4 ? 7*m-15 : 2**m)
    for (let i=0; i<width; i+=2) assert.equal(result.word[i], word[i])
    console.log({width, old: oddPath(m).length, linear: result.cost})
  }

  function contact(width, path, axis) {
    assert.throws(() => auditTips(width-1, [turns(path)], {strict: true, visibility: 'whole'}),
      e => /old tip contact/.test(e.message) && path[e.turn-1] === axis)
  }
  // Four long folds are sign-compatible but block the next stage.
  contact(256, [128, 96, 72, 56, 32, 24], 24)
  // Each short step is necessary for this particular continuation.
  contact(1024, linearOddPath(5).filter(h => h !== 286), 96)
  contact(1024, linearOddPath(5).filter(h => h !== 214), 24)
  contact(4096, linearOddPath(6).map(h => h === 65 ? 62 : h), 62)
}

if (import.meta.main) await check()
