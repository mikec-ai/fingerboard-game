import assert from 'node:assert/strict'
import test from 'node:test'
import { createHash } from 'node:crypto'
import { optimum, verify } from '../review/oracle/vertex.mjs'
import { replay } from '../mixed/oracle.mjs'
import { tightProgram } from './register.mjs'
import { tightShapes } from './count.mjs'
import { sparse } from './sparse.mjs'

test('every partial unit word through nine marks matches original vertices',()=>{
  const hash=createHash('sha256')
  let checked=0, yes=0
  for (let n=1; n<=10; n++) {
    const gaps=Array(n).fill(1), k=Math.ceil(Math.log2(n))
    const shapes=Number(tightShapes(n)), depth=Math.ceil(Math.log2(2**k-n+1))
    for (let code=0; code<3**(n-1); code++) {
      const pins=[]
      let signs='', x=code
      for (let i=1; i<n; i++) {
        const s='?MV'[x%3]
        x=Math.floor(x/3)
        if (s!=='?') pins.push([i,s])
        signs+=s
      }
      const strip={gaps,signs}
      const wanted=optimum(strip)===k
      const a=sparse(n,pins.reverse())
      assert.equal(a.found,wanted,signs)
      assert.equal(a.moves.length,wanted ? k : 0)
      assert.ok(a.stats.depth<=depth)
      assert.ok(a.stats.suffixes<=shapes)
      assert.ok(a.stats.trials<=depth*shapes)
      if (wanted) { verify(strip,a.moves); yes++ }
      hash.update(Uint8Array.of(wanted?1:0))
      checked++
    }
  }
  assert.equal(checked,29524)
  assert.equal(yes,20952)
  assert.equal(hash.digest('hex'),'d095b264293b596db7640715f692c5176026715ad2a6adcf179ba6f9cc12d111')
})

// Fix a script, then read each *original* sign separately by following
// its own motion until its first bend. No sorting, merging or dyadic rule.
function readSign(pos,moves) {
  let reversed=false
  for (const {at,left,sense} of moves) {
    if (pos===at) return (sense==='M')!==reversed ? 'M' : 'V'
    if ((pos<at)===left) {
      pos=at+(at-pos)
      reversed=!reversed
    }
  }
  throw Error('Unbent pin')
}

function checkLarge(n,pins,moves) {
  let lo=0, hi=n
  assert.equal(moves.length,Math.ceil(Math.log2(n)))
  for (const {at,left,sense} of moves) {
    assert.ok(Number.isInteger(at) && lo<at && at<hi)
    assert.ok(sense==='M' || sense==='V')
    assert.ok(left ? at-lo<=hi-at : hi-at<=at-lo)
    if (left) lo=at
    else hi=at
  }
  assert.equal(hi-lo,1)
  for (const [pos,sign] of pins) assert.equal(readSign(pos,moves),sign)
}

test('planted scripts and edits agree with the dense registered search',()=>{
  let state=17431, cases=0, yes=0, registered=0
  const draw=n=>(state=state*48271%2147483647)%n
  for (let k=5; k<=12; k++) for (let d=0; d<=15; d++) {
    const n=2**k-d, gaps=Array(n).fill(1)
    let l=0, r=n
    const moves=[]
    for (let space=2**k; space>1; space/=2) {
      const min=r-l-space/2
      const flap=min+draw(Math.floor((r-l)/2)-min+1)
      const left=Boolean(draw(2)), at=left ? l+flap : r-flap
      moves.push({at,left,sense:draw(2)?'M':'V'})
      if (left) l=at
      else r=at
    }
    const full=Array.from({length:n-1},(_,i)=>readSign(i+1,moves))
    const erased=full.map(c=>draw(5) ? '?' : c)
    const edit=full.slice(), j=draw(n-1)
    edit[j]=edit[j]==='M'?'V':'M'
    for (const signs of [full,erased,edit]) {
      const pins=[]
      for (let i=0; i<n-1; i++) if (signs[i]!=='?') pins.push([i+1,signs[i]])
      const strip={gaps,signs:signs.join('')}
      const a=sparse(n,pins), b=tightProgram(strip)
      assert.equal(a.found,b.found)
      if (signs!==edit) assert.ok(a.found)
      if (a.found) { replay(strip,{foldable:true,moves:a.moves}); yes++ }
      if (b.stats.mode==='registered') registered++
      cases++
    }
  }
  assert.deepEqual({cases,yes,registered},{cases:384,yes:258,registered:300})
})

test('30-bit inputs include high valuation, deep prefixes, and failure after every suffix',()=>{
  const max=2**30
  const pins=[[3*max/4,'M'],[max/2,'V'],[max/4,'V'],[1,'V'],[max/2,'V']]
  const a=sparse(max,pins)
  assert.equal(a.stats.trials,0)
  assert.equal(a.stats.suffixes,1)
  checkLarge(max,pins,a.moves)
  assert.equal(sparse(max,[[max/4,'V'],[3*max/4,'V']]).found,false)
  for (const n of [max-1,max-2,max-3,max-12,max/2+1]) {
    const free=[[1,'M'],[2,'V']]
    const b=sparse(n,free)
    checkLarge(n,free,b.moves)
    assert.ok(b.stats.depth<=Math.ceil(Math.log2(max-n+1)))
  }
  // A cluster of 31 M pins cannot be completed in 30 turns. In this
  // large fixture every prefix reaches a suffix before detecting it.
  const n=max-15
  const blocked=sparse(n,Array.from({length:31},(_,i)=>[i+1,'M']))
  assert.equal(blocked.found,false)
  assert.deepEqual(blocked.moves,[])
  assert.equal(BigInt(blocked.stats.suffixes),tightShapes(n))
  assert.equal(blocked.stats.conflicts,blocked.stats.suffixes)
})

test('duplicates, contradictory pairs, validation and a one-panel strip',()=>{
  const n=2**29+1, high=n-1
  const claims=Object.freeze([[high,'V'],[3,'M'],[high,'M']].map(Object.freeze))
  const a=sparse(n,claims)
  assert.equal(a.found,false)
  assert.equal(a.stats.trials,0)
  assert.deepEqual(a.moves,[])
  assert.deepEqual(sparse(4,[[1,'V'],[1,'V']]),sparse(4,[[1,'V']]))
  assert.equal(sparse(1).found,true)
  assert.deepEqual(sparse(1).moves,[])
  for (const bad of [0,1.1,2**30+1,NaN]) assert.throws(()=>sparse(bad),RangeError)
  for (const bad of [null,{},[null],[[1]],[[1,'?']],[[0,'M']],[[4,'V']],[[1.5,'M']]])
    assert.throws(()=>sparse(4,bad),TypeError)
})
