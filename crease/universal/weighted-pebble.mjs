// The inverse transfer: price the actual Pebble planner from its split tree.
// Valid specifically for 2^m−1 marks. All three initial/terminal residues
// and all duplicates of clipped sites are included in this exact objective.
import {pebble} from '../construction/pebble.mjs'
import {pathToFileURL} from 'node:url'

function table(m) {
  if(!Number.isInteger(m)||m<2||m>50)throw new RangeError('expected exponent 2 through 50')
  const count=m-1
  const doubled=[], carried=[0]
  let base=2*m-1
  for(let l=0;l<count;l++){
    const t=m-l-2
    // Number of turns in dyadic preparations with one leaf. There are
    // 2^t centers or 2^t−1 centers after a single clipped source.
    const all=t===0 ? 2 : 2*t+2
    const clipped=t===0 ? 0 : t===1 ? 2 : t===2 ? 5 : 3*t+1
    base+=clipped
    doubled.push(2*clipped)
    carried.push(carried[l]+all+clipped+1)
  }
  function charge(i,k,j) {
    // Both signs of a doubling at the entry period. The lifetime of
    // the suspended power is exactly the upper child's leaf range.
    return (k-i)*doubled[j-1]+carried[j]-carried[k]
  }
  return {base,count,charge}
}

export function price(m,split) {
  const {base,count,charge}=table(m)
  function visit(i,j) {
    if(j-i===1)return 0
    const k=split(i,j)
    if(!Number.isInteger(k)||k<=i||k>=j)throw new RangeError('invalid split')
    return charge(i,k,j)+visit(i,k)+visit(k,j)
  }
  return base+visit(0,count)
}

export function optimal(m) {
  const {base,count,charge}=table(m)
  const matrix=()=>Array.from({length:count},()=>Array(count+1).fill(0))
  const cost=matrix(), cut=matrix()
  for(let len=2;len<=count;len++)for(let i=0,j=len;j<=count;i++,j++){
    cost[i][j]=Infinity
    for(let k=i+1;k<j;k++){
      const candidate=cost[i][k]+cost[k][j]+charge(i,k,j)
      if(candidate<cost[i][j]){
        cost[i][j]=candidate
        cut[i][j]=k
      }
    }
  }
  return {cost:base+cost[0][count],split:(i,j)=>cut[i][j]}
}

export function weightedPebble(m,goal={}) {
  const {split,cost}=optimal(m)
  const plan=pebble(2**m-1,goal,split)
  if(plan.reduce((s,p)=>s+p.length,0)!==cost)throw new Error('turn price mismatch')
  return plan
}

if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
  console.log('j,balanced,weightedPebble')
  for(const j of [5,8,10,14,20,30,50]){
    console.log([j,price(j,(i,k)=>Math.floor((i+k)/2)),optimal(j).cost].join(','))
  }
}
