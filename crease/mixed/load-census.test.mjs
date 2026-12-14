import test from 'node:test'
import assert from 'node:assert/strict'
import { minimumPeak } from './load.ts'
import { replay } from './oracle.mjs'

// Enumerate every path of the original vertices, including both moving
// sides at equal spans. Each group stores signed one-based mark IDs.
// A minus sign indicates a mark facing down before this turn.
function* histories(x) {
  const hinges = new Map()
  for (let i=1; i<x.length-1; i++) {
    if ((x[i-1]<x[i]) === (x[i+1]<x[i])) continue
    if (!hinges.has(x[i])) hinges.set(x[i], [])
    hinges.get(x[i]).push(x[i-1]<x[i] ? i : -i)
  }
  if (!hinges.size) yield []
  for (const [h, group] of hinges) {
    if (x.some((p,i) => i>0 && (p-h)*(x[i-1]-h) < 0)) continue // cuts a panel
    const span = h-Math.min(...x), other = Math.max(...x)-h
    for (const left of [true,false]) {
      if (left ? span>other : other>span) continue
      const next = x.map(p => (left ? p<h : p>h) ? 2*h-p : p)
      for (const rest of histories(next)) yield [{h, left, group}, ...rest]
    }
  }
}

function compatible(path, signs) {
  for (const {group} of path) {
    let sense
    for (const mark of group) {
      const c = signs[Math.abs(mark)-1]
      if (c === '?') continue
      const v = (mark<0) !== (c==='V')
      if (sense !== undefined && sense !== v) return false
      sense = v
    }
  }
  return true
}

function loads(path, weights) {
  return path.map(({group}) => group.reduce((s,i) => s+weights[Math.abs(i)-1],0))
}

const descending = (a,b) => b-a

test('minimum peak and every top-k sum versus complete vertex histories', () => {
  const counts = {strips:0, paths:0, comparisons:0, pinQueries:0, successes:0}
  function check(gaps) {
    const n = gaps.length-1
    const x = [0]
    for (const g of gaps) x.push(x.at(-1)+g)
    const all = [...histories(x)]
    counts.strips++
    counts.paths += all.length
    const varied = gaps.slice(0,n).map((g,i) => g*(i+1))
    const strip = {gaps, signs:'?'.repeat(n)}
    const answer = minimumPeak(strip, varied)
    assert.equal(!!answer, all.length>0)
    if (answer) {
      const chosen = all.find(path => path.length===answer.moves.length &&
        path.every(({h,left},i) => x[answer.moves[i].at]===h && answer.moves[i].left===left))
      assert.ok(chosen)
      // Reprice the same geometry with every binary vector, including zero.
      for (let mask=0; mask<=2**n; mask++) {
        const w = mask===2**n ? varied : Array.from({length:n},(_,i) => (mask>>i)&1)
        const result = minimumPeak(strip,w)
        const best = loads(chosen,w)
        assert.deepEqual(result.loads,best.map(BigInt))
        best.sort(descending)
        assert.equal(result.peak,BigInt(best[0] ?? 0))
        for (const path of all) {
          const other = loads(path,w).sort(descending)
          let excess = 0
          for (let k=0; k<n; k++) {
            excess += (other[k] ?? 0) - (best[k] ?? 0)
            assert.ok(excess>=0)
          }
          assert.equal(excess,0)
          counts.comparisons++
        }
      }
    }

    const peaks = all.map(path => Math.max(0,...loads(path,varied)))
    for (let p=0; p<3**n; p++) {
      const signs = Array.from({length:n},(_,i) => '?VM'[Math.floor(p/3**i)%3]).join('')
      const result = minimumPeak({gaps,signs},varied)
      let expected = Infinity
      for (let i=0; i<all.length; i++)
        if (compatible(all[i],signs)) expected = Math.min(expected,peaks[i])
      assert.equal(result ? Number(result.peak) : Infinity, expected)
      if (result) {
        replay({gaps,signs}, {foldable:true,moves:result.moves})
        assert.deepEqual(result.loads,answer.loads)
        counts.successes++
      }
      counts.pinQueries++
    }
  }
  for (let n=0; n<=6; n++) {
    const size = n===6 ? 2 : 3
    for (let i=0; i<size**(n+1); i++)
      check(Array.from(i.toString(size).padStart(n+1,'0'), d => Number(d)+1))
  }
  check([3,1,1,2,2,1,1,3])
  assert.deepEqual(counts, {
    strips:1221, paths:9977, comparisons:426452, pinQueries:294789, successes:100254,
  })
})
