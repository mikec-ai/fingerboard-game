import test from 'node:test'
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { schedule } from './scan.mjs'
import { vertexMasks } from '../lab/vertex-masks.mjs'
import { replay } from '../mixed/oracle.mjs'

test('forced-prefix scan preserves full words, counts and scripts for both tie choices',()=>{
  const digest=createHash('sha256')
  let total=0, accepted=0, different=0, mass=0
  for (let n=1;n<=7;n++) {
    const census=vertexMasks(n)
    const names=Array.from({length:3**(n-1)},(_,i)=>{
      let signs=''
      for(let j=1;j<n;j++,i=Math.floor(i/3)) signs+='?MV'[i%3]
      return signs
    })
    for(let g=0;g<3**n;g++){
      const gaps=Array.from(g.toString(3).padStart(n,'0'),c=>Number(c)+1)
      const full=census(gaps)
      const count=new Uint8Array(names.length)
      // Enumerate all partial requests compatible with each accepted full word.
      for(let w=0;w<full.length;w++) if(full[w]) {
        function visit(i,v,power){
          if(i===n-1) {count[v]++;return}
          visit(i+1,v,power*3)
          visit(i+1,v+power*((w>>i)&1?1:2),power*3)
        }
        visit(0,0,1)
      }
      digest.update(count)
      const scripts=[]
      for(const [i,signs] of names.entries()){
        const strip={gaps,signs}
        total++
        mass+=count[i]
        if(count[i]) accepted++
        for(let t=0;t<2;t++){
          const a=schedule(strip,t===0)
          if((a.foldable ? 2**a.exponent : 0)!==count[i])
            assert.fail(JSON.stringify({strip,t,a,expected:count[i]}))
          if(!a.foldable) continue
          replay(strip,a)
          if(i===0) scripts[t]=a.moves
          assert.equal(a.moves.length,scripts[t].length)
          for(const [j,{at,left}] of a.moves.entries()){
            assert.equal(at,scripts[t][j].at)
            assert.equal(left,scripts[t][j].left)
          }
        }
        if(count[i] && scripts[0].some((m,j)=>m.at!==scripts[1][j].at || m.left!==scripts[1][j].left)) different++
      }
    }
  }
  assert.deepEqual({total,accepted,different,mass},
    {total:1793613,accepted:397782,different:344739,mass:1756071})
  assert.equal(digest.digest('hex'),'54f67531accdbd7403ab66c0f9c9235ec5ae6cddcbdb105a0d452e021208c334')
})

test('a longer first turn can create a conflict that the visible prefix avoids',()=>{
  const strip={gaps:[1,2,2,1,1,2],signs:'M???V'}
  const a=schedule(strip)
  assert.equal(a.exponent,2)
  assert.equal(a.moves[0].at,1)
  assert.equal(schedule({gaps:strip.gaps.slice(2),signs:'V?V'}).foldable,false)
  const b=2n**300n
  assert.deepEqual(schedule({...strip,gaps:strip.gaps.map(x=>b+BigInt(x))}),a)
})
