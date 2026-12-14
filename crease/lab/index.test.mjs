import assert from 'node:assert/strict'
import test from 'node:test'
import { minimumAssigned } from './assigned-oracle.mjs'
import { shortestIndex, shortestAssigned } from './assigned.mjs'
import { replay } from '../mixed/oracle.mjs'
import { families, quadratic } from './quadratic.mjs'

// The input to replay is the actual isolated substrip. The API returns
// original hinge coordinates, so only the verifier translates them.
function check(index,strip,l,r,reference) {
  const sub={gaps:strip.gaps.slice(l,r),signs:strip.signs.slice(l,r-1)}
  const cost=reference(sub), got=index.cost(l,r)
  const plan=index.plan(l,r)
  try {
    assert.equal(got,cost)
    if (got===Infinity) assert.equal(plan,null)
    else {
      assert.equal(plan.moves.length,cost)
      const moves=plan.moves.map(m=>({...m, at:m.at-l}))
      replay(sub,{foldable:true,moves})
    }
  } catch(cause) {
    throw new Error(JSON.stringify({strip,l,r,plan}),{cause})
  }
  return cost
}

test('every cut of every binary-width strip through five signs versus vertex search', () => {
  let queries=0,possible=0
  for (let n=1; n<=6; n++) {
    for (let i=0; i<2**(2*n-1); i++) {
      const gaps=Array.from({length:n},(_,j)=>1+((i>>j)&1))
      const signs=Array.from({length:n-1},(_,j)=>'MV'[(i>>(j+n))&1]).join('')
      const strip={gaps,signs}, index=shortestIndex(strip)
      for (let l=0;l<n;l++) for (let r=l+1;r<=n;r++) {
        const cost=check(index,strip,l,r,minimumAssigned)
        possible+=Number.isFinite(cost)
        queries++
      }
    }
  }
  assert.deepEqual({queries,possible},{queries:52186,possible:45690})
})

test('internal substrip queries spanning all scales on long structured words', () => {
  let state=69321
  const sample=n=>(state=state*16807%2147483647)%n
  for (const signs of Object.values(families(256))) {
    const strip={signs,gaps:Array(257).fill(1)}
    const index=shortestIndex(strip)
    for (let i=0; i<128; i++) {
      const l=sample(257), r=l+1+sample(257-l)
      check(index,strip,l,r,sub=>sub.signs ? quadratic(sub.signs).length : 0)
    }
  }
})

test('nonuniform signed cuts with exact widths and incomplete strips', () => {
  const strip={gaps:[2,1,2,1,3,1,1,3,3,2,2,3],signs:'MMMVMVMVVMV'}
  const index=shortestIndex(strip)
  const large=strip.gaps.map(x=>(1n<<300n)+BigInt(x))
  const rank=shortestIndex({...strip,gaps:large})
  for (let l=0;l<12;l++) for (let r=l+1;r<=12;r++) {
    check(index,strip,l,r,minimumAssigned)
    assert.equal(rank.cost(l,r),index.cost(l,r))
    assert.deepEqual(rank.plan(l,r),index.plan(l,r))
  }
  assert.equal(index.plan(0,3),null)
  assert.equal(index.cost(0,3),Infinity)
  assert.equal(index.cost(0,2),1)
  for (const pair of [[2,2],[0,13],[-1,2],[0.5,2],[2,1]]) assert.throws(()=>index.cost(...pair))
  for (const input of [{gaps:[1,2], signs:'?'},{gaps:[0], signs:''},{gaps:[1n,1],signs:'M'}])
    for (const f of [shortestIndex,shortestAssigned]) assert.throws(()=>f(input))
})
