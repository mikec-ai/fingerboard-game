import assert from 'node:assert/strict'
import test from 'node:test'
import { createHash } from 'node:crypto'
import { cutIndex } from './cuts.mjs'

test('blockers favor the largest start even when an earlier failure is shorter', () => {
  const a = cutIndex({gaps:[2,1,2,1,1,2,3], signs:'MMMVMV'})
  assert.deepEqual(a.blocker(0,7), {l:2,r:6})
  assert.deepEqual(a.blocker(0,5), {l:0,r:3})
  assert.deepEqual(a.blocker(1,7), {l:2,r:6})
  assert.equal(a.blocker(1,5), null)
  assert.equal(a.count, 19n)
  assert.equal(a.possible(),false)
  assert.deepEqual(a.blocker(),{l:2,r:6})
  for (const [l,r] of [[-1,2],[0,8],[1,1],[3,2],[0.5,1],[0,NaN]]) {
    assert.throws(() => a.possible(l,r),RangeError)
    assert.throws(() => a.blocker(l,r),RangeError)
  }
})

test('a boundary mark is excluded, and one panel always counts', () => {
  const single = cutIndex({gaps:[5],signs:''})
  assert.equal(single.possible(0,1),true)
  assert.equal(single.blocker(0,1),null)
  assert.equal(single.count,1n)
  const pinned = cutIndex({gaps:[2,1,1,2],signs:'MVM'})
  assert.equal(pinned.count,9n)
  assert.equal(pinned.possible(0,4),false)
  assert.equal(pinned.possible(0,3),true)
  assert.equal(pinned.possible(1,4),true)
  const flipped = cutIndex({gaps:[2,1,1,2],signs:'MVV'})
  assert.equal(flipped.count,10n)
})

// Independent coordinate oracle. One bit per complete sign word allows
// all assignments to travel together through each geometry search.
function vertexMasks(n) {
  const total=1<<(n-1)
  const full=(1n<<BigInt(total))-1n
  const bit=Array.from({length:total},(_,w)=>1n<<BigInt(w))
  const mountains=Array(n).fill(0n)
  for (let j=1; j<n; j++)
    for (let w=0; w<total; w++) if (w & (1<<(j-1))) mountains[j]|=bit[w]
  return function solve(gaps) {
    const memo=new Map()
    const x=[0]
    for (const g of gaps) x.push(x.at(-1)+g)
    function visit(x) {
      const key=x.join(',')
      if (memo.has(key)) return memo.get(key)
      const choices=new Map()
      for (let j=1; j<n; j++) {
        const h=x[j]
        if ((x[j-1]<h)===(x[j+1]<h)) continue
        const senses=choices.get(h) ?? [full,full]
        const up=x[j-1]<h ? mountains[j] : full^mountains[j]
        senses[0]&=up
        senses[1]&=full^up
        choices.set(h,senses)
      }
      let words=choices.size ? 0n : full
      next: for (const [h,[m,v]] of choices) {
        for (let j=0; j<n; j++) if ((x[j]-h)*(x[j+1]-h)<0) continue next
        words|=(m|v)&visit(x.map(a=>Math.abs(a-h)))
      }
      memo.set(key,words)
      return words
    }
    const mask=visit(x)
    return bit.map(b=>(b&mask)!==0n)
  }
}

test('every substrip, count and canonical blocker agree with unrestricted vertex search', () => {
  // Every proper substrip is itself a smaller case. Save the vertex
  // decision per word once. The first sign is the least significant bit.
  const decisions=new Map()
  const hash=createHash('sha256')
  let strips=0, queries=0, failures=0, minimal=0
  for (let n=1; n<=8; n++) {
    const solve=vertexMasks(n)
    const words=Array.from({length:2**(n-1)},(_,w)=>
      Array.from({length:n-1},(_,j)=>w & (1<<j) ? 'M' : 'V').join(''))
    for (let i=0; i<3**n; i++) {
      const digits=i.toString(3).padStart(n,'0')
      const gaps=Array.from(digits,d=>Number(d)+1)
      decisions.set(digits,solve(gaps))
      const byEnds=Array.from({length:n},(_,l)=>
        Array.from({length:n+1},(_,r)=>decisions.get(digits.slice(l,r))))
      for (const [w,signs] of words.entries()) {
        const ok=(l,r)=>byEnds[l][r][(w>>l)&((1<<(r-l-1))-1)]
        const index=cutIndex({gaps,signs})
        const pairs=[]
        let count=0
        for (let r=1; r<=n; r++) {
          // All minimal obstructions end in increasing order of start.
          // Detect each independently by checking both immediate trims.
          for (let l=0; l<r; l++) {
            if (!ok(l,r) && ok(l+1,r) && ok(l,r-1)) pairs.push(l,r)
          }
          for (let l=0; l<r; l++) {
            queries++
            const yes=ok(l,r)
            if (index.possible(l,r)!==yes) throw Error('Decision '+[digits,signs,l,r])
            const block=index.blocker(l,r)
            if (yes) {
              count++
              if (block!==null) throw Error('False obstruction '+[digits,signs,l,r])
            } else {
              failures++
              if (block?.l!==pairs.at(-2) || block?.r!==pairs.at(-1) || block.l<l || block.r>r)
                throw Error('Obstruction '+[digits,signs,l,r])
            }
          }
        }
        assert.equal(index.count,BigInt(count))
        strips++
        minimal+=pairs.length/2
        hash.update(Uint8Array.from([n,...gaps,w,pairs.length/2,...pairs]))
      }
    }
  }
  assert.deepEqual({strips,queries,failures,minimal},
    {strips:1007769,queries:34707585,failures:9600416,minimal:1353120})
  assert.equal(hash.digest('hex'),'da47db9bab947ba15ae13ad6314a2238e4712e8b7de5fc8ac8662dbc0c5cda5c')
})
