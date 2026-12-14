// Two independent checks on the lower bound. First exercise the geometry
// by direct material replay. Then eliminate the two intermediate counts
// algebraically and test both potential functions by rational arithmetic.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { replay } from '../construction/verify.mjs'

const sites = (word, sign) => Array.from(word, (c,i) => c === sign ? i + 1 : 0).filter(Boolean)
const fails = (a,i) => 2*a[i] !== a[i-1] + a[i+1] // includes either endpoint

test('full four-turn intervals force neighboring gaps for every side and sign order', () => {
  let count = 0
  for (let a = 4; a <= 12; a++) for (let b = 2; b < a; b++) {
    for (let e = 1; e < b && b+e < a; e++) {
      const center = 1+a+b+e
      const n = 2*center-1
      for (let mask = 0; mask < 256; mask++) {
        let h = center
        const phase = [a,b,e,0].map((gap,i) => {
          const left = Boolean(mask & (1 << i))
          const sense = mask & (16 << i) ? 'M' : 'V'
          const turn = {h,left,sense}
          h += left ? gap : -gap
          return turn
        })
        const {word,trace} = replay(n,[phase],{trace:true,effective:true})
        assert.deepEqual(trace.map(t => t.sites.length),[1,2,4,8])
        const bad = sites(word, 'V')
        // Put fictitious wrong neighbors as close as possible outside
        // the cell so a witness cannot rely on an empty exterior.
        const list = [0,...bad,n+1]
        assert.ok(bad.some((_,i) => i && fails(list,i) && fails(list,i+1)))
        count++
      }
    }
  }
  console.log('Full four-turn replays',count)
})

test('the last-turn test allows missing splits, carried tips and idle turns', () => {
  const n = 11
  let count = 0, carries = 0, idle = 0
  // Mirroring a complete world side only changes coordinates, so always
  // move left. Including every legal hinge permits incomplete phases.
  function visit(prefix) {
    for (let h = 1; h <= n; h++) {
      const phase = [...prefix,{h,left:true,sense:'M'}]
      let trace
      try { ({trace} = replay(n,[phase],{trace:true})) }
      catch (error) {
        if (error.code === 'EXTERIOR') continue
        throw error
      }
      const {before,sites} = trace.at(-1)
      if (!sites.length) idle++
      if (before.some((z,i) => z === h && before[i-1] === before[i+1])) carries++
      const all = trace.flatMap(frame => frame.sites).sort((a,b) => a-b)
      const early = all.filter((x,i) => !sites.includes(x) && fails(all,i))
      assert.ok(early.length <= 2*(2**phase.length-1-all.length))
      for (let i = 1; i < all.length; i++) {
        assert.ok(!sites.includes(all[i-1]) || !sites.includes(all[i]))
      }
      count++
      if (phase.length < 5) visit(phase)
    }
  }
  visit([])
  assert.ok(carries && idle)
  console.log('Last-turn replays',{count,carries,idle})
})

// X,Y,Z denote errors plus one. Given lengths k,l and X, lower bounds on Z
// are Y/2, Y-P and, for k>=4, (3X+Y-15N/8-4P)/6 by the neighbor inequality.
// All three increase with Y, so substitute max(X/2,X-N). The lines below
// have common denominator 48. They relax integrality and ignore all other
// geometric restrictions. A failed test would challenge this proof route.
function bounds(k,l) {
  const N = 1n << BigInt(k-1), P = 1n << BigInt(l-1)
  const lines = [[12n,0n],[24n,-24n*N],[24n,-48n*P],[48n,-48n*(N+P)]]
  if (k >= 4) lines.push([28n,-15n*N-32n*P],[32n,-23n*N-32n*P])
  return lines
}

const max = (a,b) => a > b ? a : b

// Evaluate 120 Q times the potential at value 2^j * t/Q.
// 120 clears the rational slopes, the half increments and the 1/8 gap.
function score(j,t,Q,large) {
  while (t < Q) { t *= 2n; j-- }
  assert.ok(t >= Q && t <= 2n*Q)
  const m = BigInt(j), x = t-Q
  if (!large) return 60n*m*(m+1n)*Q + 120n*(m+1n)*x
  const h15 = max(8n*x,120n*x-105n*Q)
  return 60n*m*(m+2n)*Q + 4n*(2n*m+3n)*h15
}

// Between line intersections and the two scores' breakpoints the
// difference is affine. Check every endpoint including fractional ones.
function band(j,large) {
  const base = 1n << BigInt(j)
  let count = 0
  for (let k = 1; k <= 2*j; k++) for (let l = 1; k+l <= 2*j+1; l++) {
    const lines = bounds(k,l)
    function point(p,q) {
      if (q < 0n) { q = -q; p = -p }
      if (q === 0n || p < q*base || p > 2n*q*base) return
      const Q = 48n*q*base
      const z = lines.reduce((v,[a,b]) => max(v,a*p+b*q), 0n)
      const drop = score(j,48n*p,Q,large) - score(j,z,Q,large)
      assert.ok(drop <= (120n*BigInt(k+l)-(large ? 0n : 15n))*Q)
      count++
    }
    point(base,1n)
    point(2n*base,1n)
    if (large) point(31n*base,16n)
    for (const [i,[a,b]] of lines.entries()) {
      for (const [c,d] of lines.slice(0,i)) point(d-b,a-c)
      for (const size of [base/4n,base/2n,base]) {
        point(48n*size-b,a)
        if (large) point(93n*size-b,a)
      }
    }
  }
  return count
}

test('pair prices at every rational breakpoint of selected dyadic bands', () => {
  const finite = [4,5,6,7,8,9,10,16].reduce((s,j) => s+band(j,false),0)
  const large = band(49,true)+band(64,true)
  console.log('Cost checks',{finite,large})
})
