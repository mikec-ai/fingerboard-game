import test from 'node:test'
import assert from 'node:assert/strict'
import { sparse } from './sparse.mjs'
import { dyadic } from './dyadic.mjs'
import { families, quadratic, verify } from './quadratic.mjs'
import { minimum } from '../oracle.mjs'
import { MODEL } from '../strip/program.ts'
import { mirrorLimits } from '../strip/interval.ts'
import { verify as vertexReplay } from '../strip/verify.ts'
import { patternsThrough } from '../patterns.mjs'
import { lightJumps } from './light.mjs'

test('both compressed solvers hit the geometric optimum and replay on every A1 word through 12 marks', () => {
  let checked=0
  for (const pattern of patternsThrough(12)) {
    const expected=minimum(pattern)
    for (const solve of [sparse,dyadic]) {
      const {moves}=solve(pattern)
      assert.equal(moves.length,expected,pattern)
      vertexReplay(pattern,{model:MODEL,pattern,moves})
      checked++
    }
  }
  assert.equal(checked,16380)
})

test('negative controls need both directions, a wide source, exact landing and a final light run', () => {
  for (const s of ['MMM','MMV','MMVV','MMVMMV','MMMVVV','MMMMVVM','MMMMVVVMM',
    'MMMVVMMVM','MMMMMVVVVMM']) {
    const expected=minimum(s)
    for (let threshold=1;threshold<=s.length+1;threshold++) {
      const a=sparse(s,{threshold})
      assert.equal(a.moves.length,expected)
      assert.ok(verify(s,a.moves))
    }
    const a=dyadic(s)
    assert.ok(verify(s,a.moves))
    assert.equal(a.moves.length,expected)
  }
  for (const solve of [sparse,dyadic]) for (const s of ['',null,'?','M?','V ','MM\n'])
    assert.throws(()=>solve(s))
  for (const threshold of [-1,0,1.5,3]) assert.throws(()=>sparse('M',{threshold}))
})

test('sweeping directed light intervals agrees with testing all centers', () => {
  let seed=31037
  const pick=n=>(seed=seed*16807%2147483647)%n
  for (const p of Object.values(families(255))) {
    const n=p.length+1, radius=mirrorLimits(p)
    const left=radius.map(v=>Math.max(0,v-pick(2))), right=radius.map(v=>Math.max(0,v-pick(2)))
    for (let b=1; b<=256; b*=2) {
      const actual=lightJumps(radius,b,n,left,right)
      for (let x=0; x<=n; x++) {
        let a=0,c=0
        for (let h=1;h<n;h++) if (radius[h]<=b) {
          if (h-x<=left[h]) a=Math.max(a,h-x)
          if (x-h<=right[h]) c=Math.max(c,x-h)
        }
        assert.equal(actual.left[x],a)
        assert.equal(actual.right[x],c)
      }
    }
  }
})

test('known and computed optima on each side of scale boundaries', () => {
  for (const n of [31,32,33,63,64,65,127,128,129,255,256,257]) {
    for (const [name,p] of Object.entries(families(n))) {
      const expected=quadratic(p).length
      for (const solve of [sparse,dyadic]) {
        const {moves}=solve(p)
        assert.equal(moves.length,expected)
        verify(p,moves)
      }
      if (name==='paperfold' && (n & (n+1))===0)
        assert.equal(expected,Math.log2(n+1))
    }
  }
})
