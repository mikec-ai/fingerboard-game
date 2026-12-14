// Independent inverse replay of strict whole-side programs on the infinite line.
// Only the comparison driver below loads planners or the ordered-stack oracle.
import assert from 'node:assert/strict'

const flip = s => s === 'M' ? 'V' : 'M'

export function reconstruct(n, phases) {
  assert.ok(Number.isSafeInteger(n) && n >= 0 && Array.isArray(phases))
  const ink = Array(n).fill('?'), writer = new Uint32Array(n)
  let cost = 0, crossings = 0
  for (const [p, phase] of phases.entries()) {
    assert.ok(Array.isArray(phase))
    for (const [j, turn] of phase.entries()) {
      const {h, left, sense} = turn
      if (!Number.isSafeInteger(h) || typeof left !== 'boolean' ||
          !['M','V'].includes(sense) || 'layers' in turn) throw new TypeError('invalid whole-side turn')
      const at = `phase ${p+1}, turn ${j+1}, hinge ${h}`
      const before = crossings
      cost++
      // Invert the preceding folds. Nothing survives on the vacated side.
      // Equality means a real old tip since each earlier hinge was effective.
      // Else both the stationary point and its reflected copy are candidates.
      const todo = [[j, h, sense]]
      while (todo.length) {
        const [k, x, sign] = todo.pop()
        if (!k) {
          // The initially flat strip has a crossing everywhere, even on its rays.
          if (x < 1 || x > n) throw new RangeError(`${at}: exterior material ${x}`)
          ink[x-1] = sign
          writer[x-1] = cost
          crossings++
          continue
        }
        const prev = phase[k-1]
        if (x === prev.h) throw new RangeError(`${at}: old tip from turn ${k}`)
        if ((x < prev.h) === prev.left) continue
        const mirror = 2 * prev.h - x
        if (!Number.isSafeInteger(mirror)) throw new RangeError('unsafe reflection')
        todo.push([k-1, x, sign], [k-1, mirror, flip(sign)])
      }
      if (before === crossings) throw new RangeError(`${at}: idle turn`)
    }
  }
  return {word: ink.join(''), writer, cost, crossings}
}

// Substitution M → MV, V → VM. The two children have opposite signs.
function target(n) {
  const t = ['M']
  for (let i = 1; i < n; i++) {
    const parent = t[Math.floor(i / 2)]
    t.push(i % 2 ? flip(parent) : parent)
  }
  return t.join('')
}

function controls() {
  const right = h => ({h, left: false, sense: 'M'})
  const left = h => ({...right(h), left: true})
  const run = (...turns) => reconstruct(16, [turns])
  assert.throws(() => run(right(8), right(6), right(4)), /old tip from turn 1/)
  assert.throws(() => run(left(1), right(2)), /exterior material 0/)
  assert.throws(() => run(right(16), left(15)), /exterior material 17/)
  assert.throws(() => run(right(8), left(9)), /idle/)
  assert.throws(() => run({...right(1), layers: 1}), /whole-side/)
  assert.equal(run(left(2), right(3)).word.slice(0,3), 'VMM')
  assert.equal(reconstruct(1, [[right(1)], [{...right(1), sense: 'V'}]]).word, 'V')
  assert.equal(target(16), 'MVVMVMMVVMMVMVVM')
}

// Exercise both moving sides and invalid histories outside either planner.
function census(auditTips) {
  const counts = [0, 0, 0, 0] // rejected, valid at one, two and three turns
  function outcome(run) {
    try {
      const {cost, word, crossings} = run()
      return [cost, word, crossings]
    } catch (error) {
      if (!(error instanceof RangeError)) throw error
      return [0]
    }
  }
  function extend(prefix) {
    for (let h=1; h<=7; h++) for (const left of [true, false]) for (const sense of 'MV') {
      const phase = [...prefix, {h, left, sense}]
      const result = outcome(() => reconstruct(7, [phase]))
      assert.deepEqual(result, outcome(() => auditTips(7, [phase], {strict:true, visibility:'swing'})))
      counts[result[0]]++
      if (phase.length < 3) extend(phase)
    }
  }
  extend([])
  assert.deepEqual(counts, [22464, 28, 144, 128])
}

// Pick the turn with most surviving writes, even if it is an early preparation.
// Mutate one occurrence only. Planners can reuse the same object across phases.
function perturb(n, phases, result, tally) {
  const live = new Uint32Array(result.cost + 1)
  let chosen = 0
  for (const i of result.writer) if (++live[i] > live[chosen]) chosen = i
  const mutant = change => {
    let index = 0
    return phases.map(phase => phase.map(t => ++index === chosen ? {...t, ...change(t)} : t))
  }
  const altered = reconstruct(n, mutant(t => ({sense: flip(t.sense)})))
  assert.ok(live[chosen] > 0)
  for (let i = 0; i < n; i++) {
    assert.equal(result.word[i] !== altered.word[i], result.writer[i] === chosen)
  }
  for (const d of [-1, 1]) {
    try {
      const moved = reconstruct(n, mutant(t => ({h: t.h + d})))
      tally[moved.word === result.word ? 'survived' : 'wrong']++
    } catch (error) {
      if (!(error instanceof RangeError) || !/old tip|exterior|idle/.test(error.message)) throw error
      tally.illegal++
    }
  }
  return live[chosen]
}

if (import.meta.main) {
  const {challenger} = await import('./challenger.mjs')
  const {batches} = await import('./batches.mjs')
  const {columns16} = await import('./columns16.mjs')
  const {auditTips} = await import('../transfer/tips.mjs')
  const {replay} = await import('../construction/verify.mjs')
  const baseline = n => Number.isInteger(Math.log2(n+1)/2) ? challenger(n+1).slice(0,-1) : challenger(n)
  controls()
  census(auditTips)
  const sizes = Array.from({length:64}, (_, i) => i+1)
  for (let m = 4; m <= 8; m++) sizes.push(4**m - 1, 4**m, 4**m + 1)
  sizes.push(1000, 10000)
  const scores = () => ({columnsVsBase:[0,0,0], batchesVsBase:[0,0,0], batchesVsColumns:[0,0,0]})
  function record(scores, base, columns, final) {
    scores.columnsVsBase[1 + Math.sign(columns.cost - base.cost)]++
    scores.batchesVsBase[1 + Math.sign(final.cost - base.cost)]++
    scores.batchesVsColumns[1 + Math.sign(final.cost - columns.cost)]++
  }
  const totals = scores(), shifts = {illegal:0, wrong:0, survived:0}, columnShifts = {...shifts}
  console.log('n baseline columns16 batches phases crossings flippedSites')
  for (const n of sizes) {
    const expected = target(n)
    function check(plan) {
      const r = reconstruct(n, plan)
      const stack = auditTips(n, plan, {strict:true, visibility:'swing'})
      assert.deepEqual([stack.cost, stack.crossings, stack.contacts], [r.cost, r.crossings, 0])
      assert.equal(stack.word, r.word)
      assert.equal(r.word, expected, `wrong Thue–Morse prefix at n=${n}`)
      return r
    }
    const base = check(baseline(n))
    const control = columns16(n), columns = check(control)
    perturb(n, control, columns, columnShifts)
    const plan = batches(n), result = check(plan)
    const flipped = perturb(n, plan, result, shifts)
    console.log(n, base.cost, columns.cost, result.cost, plan.length, result.crossings, flipped)
    record(totals, base, columns, result)
    if (n >= 65535) {
      assert.equal(base.cost, 3842 + n - 65536)
      assert.ok(result.cost <= (n === 65536 ? 3000 : base.cost))
    }
  }
  console.log('wins, ties, losses', totals)
  console.log('hinge shifts', {columns16:columnShifts, batches:shifts})

  // Separate development checks. Forward material replay allows tip contact,
  // so retain strict inverse checks for every program in this comparison.
  const extra = scores()
  for (let n=1; n<=1024; n++) {
    const plan = batches(n)
    const a = reconstruct(n, baseline(n)), c = reconstruct(n, columns16(n)), b = reconstruct(n, plan)
    const direct = replay(n, plan, {effective:true})
    assert.equal(a.word, target(n))
    assert.equal(c.word, a.word)
    assert.equal(b.word, a.word)
    assert.equal(direct.word, b.word)
    assert.equal(direct.cost, b.cost)
    record(extra, a, c, b)
  }
  console.log('1–1024 separately, wins, ties, losses', extra)
  for (let p=11; p<=18; p++) for (const n of [2**p-2, 2**p+2]) {
    const expected = target(n)
    for (const planner of [columns16, batches]) assert.equal(reconstruct(n, planner(n)).word, expected)
  }
}
