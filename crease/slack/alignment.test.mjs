import assert from 'node:assert/strict'
import test from 'node:test'
import { compile, omissions, tightProgram } from './register.mjs'
import { within } from './search.mjs'
import { replay } from '../mixed/oracle.mjs'

const flip=c=>c==='M'?'V':'M'

// Enumerate both flap directions even at a midpoint. For deeper cases
// use one seeded path instead. The perfect hinge y is only a prediction.
function* paths(n,k,draw) {
  const path=[]
  function* extend(l,r,offset,w) {
    if(w===1) {yield path;return}
    const y=offset+w/2, min=r-l-w/2, max=Math.floor((r-l)/2)
    for(let f=draw ? min+draw(max-min+1) : min;f<=max;f++) {
      for(const left of draw ? [Boolean(draw(2))] : [true,false]) {
        const at=left ? l+f : r-f
        path.push({at,left,f,y,d:r-l-2*f})
        if(left) yield* extend(at,r,y,w/2)
        else yield* extend(l,at,offset,w/2)
        path.pop()
      }
      if(draw) return
    }
  }
  yield* extend(0,n,0,2**k)
}

// Model the *surviving* ordered marks explicitly. Reflect just those
// covered by each flap. Shorten its outer panel without splitting a
// stationary panel or changing any covered joint.
function unfold(path,draw) {
  let y=[], signs=[], gaps=[1000], m=1
  for(const {left,f} of path.toReversed()) {
    const sense=draw(2)?'M':'V'
    const flap=(left?gaps.slice(0,f):gaps.slice(-f)).reverse()
    flap[left?0:f-1]-=draw(4)
    const start=left?0:y.length-f+1
    const reflected=y.slice(start,start+f-1).reverse()
    const bent=signs.slice(start,start+f-1).reverse().map(flip)
    if(left) {
      y=reflected.map(v=>m-v).concat([m],y.map(v=>m+v))
      signs=bent.concat([sense],signs)
      gaps=flap.concat(gaps)
    } else {
      y=y.concat([m],reflected.map(v=>2*m-v))
      signs=signs.concat([sense],bent)
      gaps=gaps.concat(flap)
    }
    m*=2
  }
  return {gaps,signs,y}
}

// Track signs directly on a unit chain. A fresh hinge has differently
// placed neighbors. The constructed physical gaps are replayed separately.
function demands(path,signs) {
  const x=Array.from({length:signs.length+2},(_,i)=>i), result=[]
  for(const {at,left} of path) {
    let sense
    for(let i=1;i<signs.length+1;i++) {
      if(x[i]!==at || x[i-1]===x[i+1] || signs[i-1]==='?') continue
      const local=x[i-1]<at ? signs[i-1] : flip(signs[i-1])
      if(sense && sense!==local) return null
      sense=local
    }
    result.push(sense)
    for(let i=0;i<x.length;i++) if(left?x[i]<at:x[i]>at) x[i]=2*at-x[i]
  }
  return result
}

test('every omitted mark, safe shift and class demand against explicit survivors',()=>{
  let state=0xc42b34e2
  function draw(k) {
    state^=state<<13
    state^=state>>>17
    state^=state<<5
    return Math.floor(k*(state>>>0)/2**32)
  }
  let shapes=0, masks=0, rejected=0, publicCases=0, publicFailures=0
  let empty=0, bothLevels=0
  function inspect(k,D,sample) {
    const P=2**k, n=P-D, T=2**Math.ceil(Math.log2(D+1)), W=P/T
    for(const path of paths(n,k,sample)) {
      shapes++
      const {gaps,signs,y}=unfold(path,draw)
      const holes=[]
      for(let j=1,i=0;j<P;j++) {
        if(y[i]===j) i++
        else holes.push(j)
      }
      assert.equal(holes.length,D)
      assert.deepEqual(omissions(path,T,W),holes)
      for(const h of path) assert.equal(y[h.at-1],h.y)
      // Matching endpoint distances force no shift change in the
      // sorted, strictly increasing sequence of perfect indices.
      for(let j=0;j<T;j++) {
        const l=j*W,r=(j+1)*W-D-2
        if(r<l) empty++
        else assert.equal(y[r]-y[l],r-l)
      }
      for(const mode of ['full','partial','random']) {
        const word=signs.map(c=>{
          if(mode==='full') return c
          if(draw(2)) return '?'
          return mode==='partial' ? c : draw(2)?'M':'V'
        }).join('')
        const strip={gaps,signs:word}
        const mask=compile(word,T,W,D)(path), need=demands(path,word)
        masks++
        assert.equal(mask===null,need===null)
        if(!mask) rejected++
        else {
          let low=false, high=false
          const moves=path.map(({at,left,y},i)=>{
            const q=2**(k-i-1), reversed=Math.floor(y/q)%4===3
            const sense=Boolean(mask[1]&q)!==reversed?'V':'M'
            assert.equal(Boolean((mask[0]|mask[1])&q),Boolean(need[i]))
            if(need[i]) {
              assert.equal(sense,need[i])
              if(q>=T) high=true
              else low=true
            }
            return {at,left,sense}
          })
          if(low&&high) bothLevels++
          replay(strip,{foldable:true,moves})
        }
        // The public search can find a different shape. Compare only
        // success and actual replay, including large comparisons.
        if(sample ? k<=11 && D<=15 : k<=4 || shapes%29===0) {
          const a=tightProgram(strip)
          assert.equal(a.stats.mode,'registered')
          assert.equal(a.found,within(strip,k).found)
          if(a.found) replay(strip,{foldable:true,moves:a.moves})
          else publicFailures++
          const large=gaps.map(g=>2n**130n+BigInt(g)**3n)
          assert.deepEqual(tightProgram({gaps:large,signs:word}),a)
          publicCases++
        }
      }
    }
  }
  for(let k=0;k<=6;k++) for(let d=0;d<2**Math.floor(k/2);d++) inspect(k,d)
  assert.equal(shapes,1979)
  for(let k=7;k<=14;k++) for(let j=0;j<25;j++) {
    const limit=2**Math.floor(k/2)
    inspect(k,j%3===0 ? limit-1 : draw(limit),draw)
  }
  const counts={shapes,masks,rejected,publicCases,publicFailures,empty,bothLevels}
  assert.deepEqual(counts,{shapes:2179,masks:6537,rejected:2135,
    publicCases:837,publicFailures:234,empty:5401,bothLevels:4096})
  console.log(counts)
})
