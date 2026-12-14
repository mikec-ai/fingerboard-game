import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { family } from './family.mjs'

const hash=createHash('sha256')
let checks=0, above36=0

// Independent sparse replay. Unknown signs can always be assigned when
// their joint first bends. Track each original pin separately, even if
// several are superposed. A reflected pin needs the opposite world sense.
function play({N,pins},moves) {
  let lo=0, hi=N
  let active=pins.map(x=>({x,m:true}))
  const trace=[]
  for (const {at,left} of moves) {
    assert.ok(Number.isSafeInteger(at) && lo<at && at<hi)
    assert.ok(left ? at-lo<=hi-at : hi-at<=at-lo)
    let mountain
    const next=[]
    for (const {x,m} of active) {
      if (x===at) {
        if (mountain!==undefined && m!==mountain) return {conflict:true}
        mountain=m
      } else {
        next.push((x<at)===left ? {x:2*at-x,m:!m} : {x,m})
      }
    }
    trace.push({at,left,sense:mountain===false?'V':'M'})
    if (left) lo=at
    else hi=at
    active=next
  }
  return {lo,hi,active,trace}
}

// Check an entire uncompressed chain too. Inspect every original joint
// and every panel at each turn, without the sparse sign update above.
function vertices({N,pins},trace) {
  const x=Int32Array.from({length:N+1},(_,j)=>j)
  const prescribed=new Uint8Array(N)
  for (const i of pins) prescribed[i]=1
  let bent=0
  for (const {at,left,sense} of trace) {
    let lo=N, hi=0, count=0
    for (let i=0; i<=N; i++) {
      lo=Math.min(lo,x[i]); hi=Math.max(hi,x[i])
      if (i && Math.abs(x[i]-x[i-1])!==1) throw Error('Broken panel')
      if (!i || i===N || x[i]!==at || x[i-1]===x[i+1]) continue
      count++
      if (prescribed[i]) assert.equal(x[i-1]<at,sense==='M')
    }
    assert.ok(count>0)
    assert.ok(left ? at-lo<=hi-at : hi-at<=at-lo)
    bent+=count
    for (let i=0; i<=N; i++) if (left ? x[i]<at : x[i]>at) x[i]=2*at-x[i]
  }
  assert.equal(bent,N-1)
  for (let i=1; i<N; i++) assert.equal(x[i-1],x[i+1])
}

function check(f,a,b,edge,dense=false) {
  const first=f.prefix(a), second=f.prefix(b)
  const suffix=f.suffix(first,second,edge)
  // Read the implicit padding origin from the first dyadic midpoint.
  const F=(f.N-f.L)/(12*64)
  const h=suffix[3].at-f.L, z=suffix[4].at-f.L-32*F
  assert.ok(38*F<h && h<43*F)
  assert.ok(32*F<z && z<37*F)
  if (z>36*F) above36++
  for (const {moves,a:offsets} of [first,second]) {
    const state=play(f,moves)
    assert.equal(state.lo,f.L)
    assert.equal(state.hi,f.N)
    assert.deepEqual(state.active,offsets.map(x=>({x:f.L+x,m:false})))
    const shared=play(f,moves.concat(f.common))
    assert.equal(shared.hi-shared.lo,1)
    assert.equal(shared.active.length,0)
    assert.equal(f.common.length,suffix.length)
  }
  // Conflict may only be observed later when the two aligned pins bend.
  const rejected=play(f,first.moves.concat(suffix))
  assert.equal(rejected.conflict,true)
  const accepted=play(f,second.moves.concat(suffix))
  assert.equal(accepted.hi-accepted.lo,1)
  assert.equal(accepted.active.length,0)
  const k=accepted.trace.length
  assert.ok(2**(k-1)<f.N && f.N<=2**k)
  if (dense) vertices(f,accepted.trace)
  hash.update(JSON.stringify([f.N,a,b,suffix,accepted.trace])+'\n')
  checks++
}

const small=family(3,12)
const cube=Array.from({length:8},(_,w)=>[w&1,w>>1&1,w>>2&1])
for (const a of cube) for (const b of cube) if (a!==b)
  check(small,a,b,undefined,checks===0)
for (let p=4; p<=9; p++) {
  const f=family(p,2*p+8)
  const low=Array(p).fill(0), high=Array(p).fill(f.choices-1)
  for (const edge of f.edges) {
    check(f,low,high,edge)
    check(f,high,low,edge)
    const one=low.slice()
    one[edge[0]]=high[0]
    check(f,low,one,edge)
  }
}
const digest=hash.digest('hex')
assert.equal(checks,173)
assert.equal(above36,36)
assert.equal(digest,'6389f31e08f76a3ca92e23a8add235133d08b56413f4319d7c1eba516826c0b9')
console.log({checks,above36,materializedPanels:small.N,digest})
