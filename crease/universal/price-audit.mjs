// A sufficient certificate using only world turns. Recover an arbitrary
// center count from the prefix, and forget the sign of every setup bend.
// A successful audit therefore requires a later writer for each one.
import {auditWrites} from '../transfer/strides.mjs'

function decode(phase,goal,writes){
  const h=[],v=[]
  let pivot=0
  for(const t of phase){
    if(!Number.isSafeInteger(t.h)||t.left!==true||!['M','V'].includes(t.sense)||'layers' in t)
      throw new TypeError('invalid turn')
    const i=h.length
    h.push(BigInt(t.h))
    const flip=goal.pleat&&t.h%2===0
    v.push((t.sense===goal.first)!==flip?1:-1)
    if(i&&h[i]<=h[i-1])throw new RangeError('increasing world hinges required')
    if(i>1&&h[i]-h[i-1]<h[i-1]-h[i-2])pivot=i-1
  }
  if(!h.length)throw new RangeError('empty phase')
  const emit=(x,s,k,value)=>writes.push({start:x-1n,step:s,count:k,value})
  if(h.length===1){
    emit(h[0],1n,1n,v[0])
    return
  }
  const B=h[pivot],first=2n*h[0]-B
  let q=1n, pitch=1n
  if(pivot){
    pitch=h[pivot]-h[pivot-1]
    if((B-h[0])%pitch!==0n||h.at(-1)-B>=pitch)throw new RangeError('outside pitch')
    q=1n+(B-h[0])/pitch
    let remainder=q
    for(let i=1;i<=pivot;i++){
      const next=1n<<BigInt(pivot-i)
      if(next>=remainder||remainder>2n*next||h[i]-h[i-1]!==pitch*(remainder-next))
        throw new RangeError('invalid arbitrary-count preparation')
      remainder=next
    }
  }
  // Every fresh setup crossing belongs to this progression, all in
  // range as soon as the two extreme terminal arms are in range.
  emit(first,pitch,2n*q-1n,0)
  for(let i=pivot+1;i<h.length;i++){
    const d=h[i]-B
    emit(first-d,2n*pitch,q,-v[i])
    emit(first+d,2n*pitch,q,v[i])
  }
}

export function auditPrice(n,turns,{first='M',pleat=false}={}){
  const writes=[]
  let phase=[],cost=0n
  for(const t of turns){
    if(t===null){
      decode(phase,{first,pleat},writes)
      phase=[]
    }else{
      phase.push(t)
      cost++
    }
  }
  if(phase.length)throw new RangeError('missing final reset')
  return {...auditWrites(n,writes,1),cost}
}
