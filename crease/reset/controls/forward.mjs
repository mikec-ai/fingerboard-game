// Independent small breadth-first search. Keep actual vertex positions,
// world signs in material order, and optional complete resets. Fold the
// right side in world coordinates. Reject crossings on either outer ray.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
function forward(n,target) {
  const flat=Array.from({length:n+2},(_,i)=>i)
  const queue=[[flat,0,0]], seen=new Set(), reset=new Set()
  for(let a=0;a<queue.length;a++){
    const [coords,signs,cost]=queue[a]
    if(signs===target) return cost
    const origins=[coords]
    if(!reset.has(signs)) {
      reset.add(signs)
      if(coords!==flat) origins.push(flat)
    }
    for(const x of origins){
      for(const h of new Set(x.slice(1,-1))){
        if((h-x[0])*(x[1]-x[0])<=0 ||
           (h-x[n+1])*(x[n]-x[n+1])<=0) continue
        const y=x.map(v=>v<=h?v:2*h-v)
        for(const sense of [1,-1]){
          let active=false, after=signs
          for(let j=1;j<=n;j++){
            if(x[j]!==h||x[j-1]===x[j+1]) continue
            active=true
            if((x[j]-x[j-1])*sense>0) after|=1<<(j-1)
            else after&=~(1<<(j-1))
          }
          if(!active) continue
          const key=y.join(',')+'|'+after
          if(seen.has(key)) continue
          seen.add(key)
          queue.push([y,after,cost+1])
        }
      }
    }
  }
  return Infinity
}
const data=readFileSync(new URL('results.jsonl',import.meta.url),'utf8').trim().split('\n').map(JSON.parse)
for(const {n,cost} of data.filter(r=>r.n<=12)){
  const actual=forward(n,2**n-1)
  assert.equal(actual,cost)
  console.log(n,cost)
}
