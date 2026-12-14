// A predeclared follow-up to the six distributed cases. Keep the first
// generator byte-for-byte frozen. Here we plant one additional turn.
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { replay } from '../../mixed/oracle.mjs'
import { halves,solve } from './protocol.mjs'
import { samples,methods,heapMiB } from './corpus.mjs'

export const scaleTimeout=30000

function fixture(n,density) {
  const seed=0x120dcafe+97*n+density
  let state=seed
  function draw(max) {
    state^=state<<13; state^=state>>>17; state^=state<<5
    return Math.floor((state>>>0)/2**32*max)
  }
  const sizes=[n-62,30,16,8,4,2,1]
  const word=[]
  for(const size of sizes.toReversed()){
    const flap=word.slice(0,size-1).reverse().map(x=>x==='M'?'V':'M')
    word.unshift(...flap,draw(2)?'V':'M')
  }
  assert.equal(word.length,n-1)
  const m=n/2
  const hinges=[n-64,64,m+Math.floor(m/2),n-Math.floor(m/2)]
  function place(i,pins){
    if(i===hinges.length) return pins
    const h=hinges[i], low=i<2?0:m
    for(let d=1;d<Math.min(h-low,n-h);d++){
      const a=h-d,b=h+d
      if(a===m || b===m || pins.has(n-a) || pins.has(n-b)) continue
      if(word[a-1]!==word[b-1]) continue
      const chosen=place(i+1,new Set([...pins,a,b]))
      if(chosen) return chosen
    }
  }
  const pins=place(0,new Set())
  assert.ok(pins)
  const pairs=[]
  for(let i=1;i<m;i++) if(!pins.has(i)&&!pins.has(n-i)) pairs.push(i)
  const count=Math.round((n-1)*density/100)
  assert.ok(pins.size<=count && count<m)
  while(pins.size<count){
    const [j]=pairs.splice(draw(pairs.length),1)
    pins.add(draw(2)?j:n-j)
  }
  const partial=word.map((s,i)=>pins.has(i+1)?s:'?')
  const reflect=density===43
  if(reflect) partial.reverse()
  return {group:'extended',id:'extended-'+n+'-'+density,seed,
    strip:{gaps:Array(n).fill(1),signs:partial.join('')},sizes,reflect}
}
export const extended=[122,118,110].flatMap(n=>[36,43].map(d=>fixture(n,d)))
export const scaleInputs=createHash('sha256').update(JSON.stringify({
  methods,samples,heapMiB,scaleTimeout,extended
})).digest('hex')

export function extraSolve(strip,method){
  if(strip.gaps.every(g=>g===1)){
    const moves=halves(strip,true)
    if(moves){
      replay(strip,{foldable:true,moves})
      return {turns:moves.length,moves,stats:{probe:'power'}}
    }
  }
  return solve(strip,method)
}
