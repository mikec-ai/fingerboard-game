import assert from 'node:assert/strict'
import test from 'node:test'
import { vertexMasks } from '../lab/vertex-masks.mjs'
import { replay } from '../mixed/oracle.mjs'
import { mixedIndex } from './mixed.mjs'

// Price every feasible *full* word first. Send its cost to each partial
// assignment it extends. Distinct folding histories do not multiply a word.
function optima(valid,prices) {
  const best = new Map()
  function record(bits,cost,signs) {
    if (signs.length === prices.length) {
      const prev = best.get(signs)
      if (!prev || cost < prev.cost) best.set(signs,{cost,ways:1})
      else if (cost === prev.cost) prev.ways++
      return
    }
    record(bits>>1,cost,signs+'?')
    record(bits>>1,cost,signs+(bits&1 ? 'M' : 'V'))
  }
  for (let bits=0; bits<valid.length; bits++) if (valid[bits]) {
    let cost = 0n
    for (let i=0; i<prices.length; i++) cost += BigInt(prices[i][bits>>i&1 ? 0 : 1])
    record(bits,cost,'')
  }
  return best
}

test('two unique local minimizers can become a tie after folding', () => {
  const gaps = [2,1,1,2], signs = '???'
  const prices = [[3,5],[1,2],[3,5]]
  const a = mixedIndex({gaps,signs},{prices,counts:true})
  assert.deepEqual(a.optimum(0,2),{cost:3n,exponent:0})
  assert.deepEqual(a.optimum(2,4),{cost:3n,exponent:0})
  assert.deepEqual(a.optimum(),{cost:9n,exponent:1})
  assert.equal(a.exponent(),2)
  // A hard pin retains its price, even when it is the dearer orientation.
  const pinned = mixedIndex({gaps,signs:'V??'},{prices})
  assert.deepEqual(pinned.optimum(0,2),{cost:5n,exponent:0})
  assert.deepEqual(pinned.optimum(),{cost:9n,exponent:0})
  assert.equal(mixedIndex({gaps,signs:'V?V'},{prices}).optimum(),null)
})

test('an exact sum and one-unit difference survive beyond safe Number range', () => {
  const strip = {gaps:[2,1,1,2],signs:'?M?'}
  const h = 2n**100n
  const prices = [[h,h+1n],[h+2n,0n],[h,h]]
  const a = mixedIndex(strip,{prices})
  assert.deepEqual(a.optimum(),{cost:3n*h+2n,exponent:0})
  assert.deepEqual(a.optimum(1,4),{cost:2n*h+2n,exponent:1})
  const m = Number.MAX_SAFE_INTEGER
  const b = mixedIndex(strip,{prices:[[m-1,m],[m,0],[m,m]]})
  assert.deepEqual(b.optimum(),{cost:3n*BigInt(m)-1n,exponent:0})
  assert.deepEqual(b.optimum(1,2),{cost:0n,exponent:0})
})

test('nested priced pieces across word boundaries match replayed complete words', () => {
  // Each half has its outermost panel extended. Only a center fold can
  // continue to completion. At its level the signs of successive crossing
  // marks alternate in material order. Enumerate and replay all 2^k words.
  let gaps = [1,1]
  for (let k=2; k<=9; k++) {
    gaps = gaps.concat(gaps)
    const n = gaps.length
    gaps[0] = gaps[n-1] = k
    if (k%2===0) continue
    const words = []
    for (let bits=0; bits<n; bits++) {
      const marks = [], moves = []
      for (let step=n/2; step>=1; step/=2) {
        let phase = Number(Boolean(bits&step))
        for (let i=step; i<n; i+=2*step) {
          marks[i-1] = 'MV'[phase]
          phase ^= 1
        }
        moves.push({at:n-step,left:true,sense:marks[n-step-1]})
      }
      const signs = marks.join('')
      replay({gaps,signs},{foldable:true,moves})
      words.push(signs)
    }
    for (const l of [0,31,32,63]) {
      const padding = Array(l).fill(1)
      const signs = '?'.repeat(l) + words[l%n].replace(/./g,(s,i)=>l && i%23===0 ? s : '?')
      const prices = Array.from(signs,(_,i)=>[2n**80n+BigInt(i%7),2n**80n+BigInt(i%9)])
      const a = mixedIndex({gaps:padding.concat(gaps),signs},{prices})
      let cost, ways = 0
      next: for (const word of words) {
        let sum = 0n
        for (let i=0; i<n-1; i++) {
          if (signs[l+i]!=='?' && signs[l+i]!==word[i]) continue next
          sum += prices[l+i][word[i]==='M' ? 0 : 1]
        }
        if (cost===undefined || sum<cost) { cost=sum; ways=1 }
        else if (sum===cost) ways++
      }
      assert.deepEqual(a.optimum(l,l+n),{cost,exponent:Math.log2(ways)})
    }
  }
})

test('every priced cut matches a census of compatible feasible full signings', () => {
  const cache = new Map()
  let words = [''], parents = 0, queries = 0, feasible = 0, ties = 0, mass = 0, sum = 0n
  for (let n=1; n<=6; n++) {
    const solve = vertexMasks(n)
    for (let code=0; code<3**n; code++) {
      const digits = code.toString(3).padStart(n,'0')
      const gaps = Array.from(digits,c=>Number(c)+1)
      cache.set(digits,solve(gaps))
      // One reproducible price vector per geometry. Include zeros,
      // tied individual labels and dependencies on discarded material.
      const prices = Array.from({length:n-1},(_,i)=>[
        (code+3*i+gaps[i])%5, (n+2*code+i+gaps[i+1])%5,
      ])
      const rows = []
      for (let l=0; l<n; l++) for (let r=l+1; r<=n; r++) {
        const valid = cache.get(digits.slice(l,r))
        rows.push({l,r,best:optima(valid,prices.slice(l,r-1))})
      }
      for (const signs of words) {
        const a = mixedIndex({gaps,signs},{prices})
        parents++
        for (const {l,r,best} of rows) {
          const expected = best.get(signs.slice(l,r-1))
          const actual = a.optimum(l,r)
          if (expected ? actual?.cost !== expected.cost || actual.exponent !== Math.log2(expected.ways)
                       : actual !== null) {
            throw Error('Wrong priced cut '+JSON.stringify({gaps,signs,prices,l,r,actual,expected},
              (_,v)=>typeof v==='bigint' ? String(v)+'n' : v))
          }
          queries++
          if (expected) {
            feasible++
            if (expected.ways>1) ties++
            mass+=expected.ways
            sum+=expected.cost
          }
        }
      }
    }
    words = words.flatMap(w=>[w+'M',w+'V',w+'?'])
  }
  assert.deepEqual({parents,queries,feasible,ties,mass,sum},
    {parents:199290,queries:4038744,feasible:3345012,ties:263592,mass:3631548,sum:7381560n})
})
