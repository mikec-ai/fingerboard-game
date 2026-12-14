// Both material ends remain infinite. A batch executes its stem once,
// folds and undoes each leaf in turn, then undoes the stem. Signs persist.
import {centers} from '../construction/rays.mjs'
import {retarget} from '../construction/sweep.mjs'

function windowPlan(m,offset,emit){
  const length=2**m,n=length-1,t=Math.round(length/3)
  const saved=new Set(), active=[0]
  const save=x=>{if(x>=1 && x<=n)saved.add(x)}
  for(let P=2;P<length;P*=2){
    const q=length/(2*P), c=P/2+t%P
    const right=(c-t-P/2)%(2*P)===0
    const radius=active.map(a=>P/2+(right?a:-a))
    const edge=P===2?1:3*P/4
    // One edge can be too close at P=4. Defer only the needy arms
    // of that cell. The other arm and the center remain on the next list.
    const lo=Number(c<=edge), hi=q-Number(c+edge>=2*P)
    for(const i of [0,q-1])if(i<lo || i>=hi)
      for(const d of radius)save(c+2*i*P+(right?d:-d))
    if(hi>lo){
      let r=1
      while(2*r<=hi-lo)r*=2
      for(const start of hi-lo===r?[lo]:[lo,hi-r]){
        const stem=centers(offset+c+(2*start+r-1)*P,r,P)
        emit(stem,radius.map(d=>({h:stem.at(-1).h+d,left:true,sense:right?'M':'V'})))
      }
    }
    active.push(-P/2,P/2)
  }
  for(const a of active){
    const site=(t+a+length)%length
    save(site)
  }
  for(const x of saved)emit([],[{h:offset+x,left:true,sense:'M'}])
}

export function rewind(n,goal={}){
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('invalid mark count')
  const batches=[]
  function emit(stem,leaves){
    const [s,l]=retarget([stem,leaves],goal)
    batches.push({stem:s,leaves:l})
  }
  if(!n)return batches
  let m=1
  while(2**(m+1)<=n+1)m++
  windowPlan(m,0,emit)
  const shift=n+1-2**m
  if(shift)windowPlan(m,shift,emit)
  return batches
}
export const price=batches=>batches.reduce((s,b)=>s+b.stem.length+b.leaves.length,0)

// Expand a batch into complete resets for an independent sign oracle.
// A copied stem can only rewrite the identical marks. Those sites stay
// bent at every leaf, so no leaf ever writes one. Charge the true price
// before expansion, never the expanded phase lengths.
export const expand=batches=>batches.flatMap(({stem,leaves})=>leaves.map(t=>[...stem,t]))
