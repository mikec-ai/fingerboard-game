import assert from 'node:assert/strict'
import test from 'node:test'
import { baseline } from './baseline.ts'
import { linear, radii, fits } from './linear.ts'

test('Manacher radii, endpoint clipping and exact trial counts on nonuniform strips', () => {
  let seed = 17
  const draw = (k: number) => (seed = seed*16807 % 2147483647) % k
  for (let j=0; j<400; j++) {
    const n = 2 + draw(80)
    const gaps = Array.from({length:n+1}, () => draw(5) ? 1 : 1+draw(7))
    const signs = Array.from({length:n}, () => 'MV?'[draw(3)]).join('')
    const rs = radii(gaps)
    for (let h=1; h<=n; h++) {
      let radius = 0
      while (radius<h && h+radius<=n && gaps[h-1-radius]===gaps[h+radius]) radius++
      assert.equal(rs[h],radius)
      for (const left of [true,false]) {
        const k = left ? h : n+1-h
        const room = n+1-k
        const valid = k<=room && Array.from({length:k}, (_,i) => {
          const a = gaps[h-1-i], b = gaps[h+i]
          return i===k-1 ? (left ? a<=b : b<=a) : a===b
        }).every(Boolean)
        assert.equal(fits(gaps,rs,h,left,k,room),valid)
      }
    }
    const a = {trials:0, comparisons:0}, b = {...a}
    assert.deepEqual(linear({gaps,signs},a), baseline({gaps,signs},b))
    assert.equal(a.trials,b.trials)
    assert.ok(a.trials<=2*n && a.comparisons<=4*n)
  }
})

test('physical distance, end exceptions, induction of signs and safe boundaries', () => {
  const gaps = [1,2,2,1,1,2]
  const solution = linear({gaps,signs:'MM?MV'})
  assert.ok(solution.foldable)
  assert.deepEqual(solution.moves.map(m => m.at),[1,2,4,5])
  assert.equal(linear({gaps,signs:'MMVMV'}).foldable,false)
  assert.equal(linear({gaps:[2,1,1,4,4], signs:'????'}).moves[0].at,2)
  assert.equal(linear({gaps:[2**52,2**52-1],signs:'M'}).moves[0].left,false)
  assert.throws(() => linear({gaps:[2**52,2**52],signs:'?'}))
  assert.equal(linear({gaps:[1,2],signs:'?'}).foldable,true)
})

test('quadratic family versus linear comparison budget, including index construction', () => {
  for (const m of [2,8,32,128,512,2048]) {
    const strip = {gaps:[2,...Array(2*m-1).fill(1),2],signs:'M'+'?'.repeat(2*m-2)+'V'}
    const a = {trials:0, comparisons:0}, b = {...a}
    assert.deepEqual(linear(strip,a),baseline(strip,b))
    assert.equal(b.comparisons,m*(m+1))
    assert.equal(a.trials,b.trials)
    assert.ok(a.comparisons <= 8*m)
  }
})
