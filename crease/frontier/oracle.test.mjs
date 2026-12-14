import assert from 'node:assert/strict'
import test from 'node:test'
import { createHash } from 'node:crypto'
import { vertexMasks } from '../lab/vertex-masks.mjs'
import { possible as vertexDecision } from '../mixed/oracle.mjs'
import { mixedIndex } from './mixed.mjs'

// Both alphabets store the first interior mark in the least significant
// digit. Expand a query against every complete signing, counting words once
// even if the geometry permits several histories for a given word.
function labels(n) {
  const words = [], matches = []
  for (let w=0; w<3**(n-1); w++) {
    let pinned = 0, mountains = 0, signs = ''
    for (let i=0; i<n-1; i++) {
      const digit = Math.floor(w / 3**i) % 3
      signs += 'VM?'[digit]
      if (digit !== 2) pinned |= 1 << i
      if (digit === 1) mountains |= 1 << i
    }
    const compatible = []
    for (let f=0; f<2**(n-1); f++)
      if ((f & pinned) === mountains) compatible.push(f)
    words.push(signs)
    matches.push(compatible)
  }
  return { words, matches }
}

// A material cut removes its boundary marks. No inferred signs from
// the larger strip are allowed to leak back into the smaller problem.
function intervals(n,words) {
  const pairs = []
  for (let l=0; l<n; l++) for (let r=l+1; r<=n; r++) {
    const pow = 3**l, mod = 3**(r-l-1)
    const subword = Uint16Array.from(words, (_,w) => Math.floor(w/pow) % mod)
    pairs.push({l,r,subword})
  }
  return pairs
}

function audit(index, counts, pairs) {
  let feasible = 0
  for (const {l,r} of pairs) {
    const ways = counts[l][r]
    if (index.possible(l,r) !== (ways > 0)) throw Error('Wrong decision at '+[l,r])
    if (index.exponent(l,r) !== (ways ? Math.log2(ways) : null))
      throw Error('Wrong count at '+[l,r]+' expected '+ways+' words')
    const block = index.blocker(l,r)
    if (ways) {
      feasible++
      if (block !== null) throw Error('False obstruction at '+[l,r])
    } else {
      // Enumerate all contained intervals in the specified tie order.
      // No assumptions about monotonicity or the order of minimal blocks.
      let found = false
      for (let x=r-1; x>=l && !found; x--) for (let y=x+1; y<=r; y++) {
        if (counts[x][y]) continue
        if (block?.l !== x || block?.r !== y || !counts[x+1][y] || !counts[x][y-1])
          throw Error('Wrong blocker at '+[l,r]+' expected '+[x,y])
        found = true
        break
      }
      if (!found) throw Error('Missing failure in the oracle')
    }
  }
  if (index.count !== BigInt(feasible)) throw Error('Wrong feasible interval total')
  return feasible
}

test('opposite pins conflict through an unknown even though every proper cut works', () => {
  const gaps = [3,1,1,2,2,1,1,3]
  const signs = 'M???V??'
  const a = mixedIndex({gaps,signs}, {counts:true})
  assert.equal(vertexDecision({gaps,signs}),false)
  assert.equal(a.possible(),false)
  assert.equal(a.exponent(),null)
  assert.deepEqual(a.blocker(), {l:0,r:8})
  assert.equal(a.count,35n)
  assert.equal(a.exponent(0,7),3)
  assert.equal(a.exponent(1,8),4)
  // The center fold forces mark 7 opposite mark 1. The next turn forces
  // 7 opposite 5. Pinning 1 and 5 alike resolves both constraints.
  const repaired = mixedIndex({gaps,signs:'M???M??'}, {counts:true})
  assert.equal(repaired.count,36n)
  assert.equal(repaired.exponent(),2)
  assert.equal(mixedIndex({gaps,signs:'???????'}, {counts:true}).exponent(),3)
})

test('a late conflict has a left boundary beyond the number of unknowns', () => {
  // A prefix of four panels translates the conflicting piece. Its left
  // boundary now exceeds a sentinel derived from the number of variables.
  const gaps = [2,2,2,2,3,1,1,2,2,1,1,3], signs = 'MMMMMMVMVV?'
  const a = mixedIndex({gaps,signs}, {counts:true})
  const plain = mixedIndex({gaps,signs})
  assert.equal(a.count,73n)
  assert.equal(plain.count,a.count)
  for (let l=0; l<12; l++) for (let r=l+1; r<=12; r++) {
    const piece = {gaps:gaps.slice(l,r),signs:signs.slice(l,r-1)}
    const feasible = vertexDecision(piece)
    assert.equal(plain.possible(l,r),feasible)
    assert.deepEqual(plain.blocker(l,r),feasible ? null : {l:4,r:12})
    assert.deepEqual(a.blocker(l,r),plain.blocker(l,r))
    if (!feasible) assert.equal(a.exponent(l,r),null)
  }
})

test('nested center folds preserve completion counts at arbitrary cut offsets', () => {
  // In a doubled piece the end panels are longer than every inner one.
  // Any off-center turn strands a mark inside a rigid panel. Folding the
  // midpoint leaves a half with the same property down to two panels.
  // Each level therefore contributes exactly one free sign. On odd
  // marks the forced signs alternate, so positions 1 and n-3 agree.
  let piece = [1,1]
  for (let k=2; k<=10; k++) {
    piece = piece.concat(piece)
    const n = piece.length
    piece[0] = piece[n-1] = k
    if (k<3) continue
    for (const l of [0,1,31,32,63]) {
      const gaps = [...Array(l).fill(1),...piece,1,2]
      for (const [one,other,expected] of [['?','?',k],['M','M',k-1],['M','V',null]]) {
        const marks = Array(gaps.length-1).fill('?')
        marks[l] = one
        marks[l+n-4] = other
        const a = mixedIndex({gaps,signs:marks.join('')}, {counts:true})
        assert.equal(a.exponent(l,l+n),expected)
        assert.equal(a.possible(l,l+n),expected!==null)
      }
    }
  }
})

test('mixed cut decisions, exact counts and rightmost blockers match the vertex search', () => {
  const digest = createHash('sha256')
  const cache = new Map()
  let parents = 0, possible = 0, queries = 0, feasible = 0, mass = 0
  for (let n=1; n<=7; n++) {
    const solve = vertexMasks(n)
    const {words,matches} = labels(n)
    const pairs = intervals(n,words)
    const counts = Array.from({length:n}, () => new Uint8Array(n+1))
    for (let i=0; i<3**n; i++) {
      const digits = i.toString(3).padStart(n,'0')
      const gaps = Array.from(digits, c=>Number(c)+1)
      const full = solve(gaps)
      const ways = Uint8Array.from(matches, ids => {
        let total = 0
        for (const id of ids) if (full[id]) total++
        return total
      })
      digest.update(Uint8Array.from([n,...gaps])).update(ways)
      // Smaller geometries were solved in earlier rounds.
      cache.set(digits,ways)
      const rows = pairs.map(({l,r,subword}) => ({
        l,r,subword,answers:cache.get(digits.slice(l,r)),
      }))
      for (let w=0; w<words.length; w++) {
        const strip = {gaps,signs:words[w]}
        for (const {l,r,subword,answers} of rows) {
          const c = answers[subword[w]]
          counts[l][r] = c
          mass += c
        }
        try {
          // Independently challenge the expansion convention on short
          // words by searching directly with unknown marks.
          if (n<=5) assert.equal(vertexDecision(strip),ways[w] > 0)
          feasible += audit(mixedIndex(strip,{counts:true}),counts,pairs)
        } catch (cause) {
          throw new Error(JSON.stringify(strip),{cause})
        }
        possible += Number(ways[w] > 0)
        parents++
        queries += pairs.length
      }
    }
  }
  assert.deepEqual({parents,possible,queries,feasible,mass},
    {parents:1793613,possible:397782,queries:48679788,feasible:37931724,mass:60967656})
  assert.equal(digest.digest('hex'),'12d22c004d28d5154f283a6d222c4034b068d9479646bf92af00717c5e4cd42f')
})
