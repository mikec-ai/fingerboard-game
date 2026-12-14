// Study 017. Forward input phases, reverse visits. All coordinates and
// residues here are ONE-based material coordinates, except that residue
// zero denotes the multiples of a period. No planner or saved state.
import {foldWrites} from '../transfer/strides-fold.mjs'

const safe=Number.isSafeInteger
const power=x=>x>=1&&2**Math.round(Math.log2(x))===x
const size=r=>(r.hi-r.lo)/r.step+1

// General bounded oracle. Pull each world hinge back through every
// previous turn. Reaching an old axis means forbidden contact. Both
// preimages are needed, and the reflected one reverses orientation.
export function expose(phase,limit=2**20){
  const out=[]
  for(let i=0;i<phase.length;i++){
    const {h,left,sense}=phase[i]
    if(!safe(h)||typeof left!=='boolean'||!['M','V'].includes(sense)||'layers' in phase[i])
      throw new TypeError('invalid whole-side turn')
    let current=[[h,sense==='M'?1:-1]]
    for(let j=i-1;j>=0;j--){
      const prev=phase[j],next=[]
      for(const [x,v] of current){
        if(x===prev.h)throw new Error('old tip contact')
        if((x<prev.h)===prev.left)continue
        const y=prev.h+(prev.h-x)
        if(!safe(y))throw new Error('unsafe reflection')
        next.push([x,v],[y,-v])
      }
      if(next.length>limit)throw new Error('enumeration limit')
      current=next
    }
    if(!current.length)throw new Error('empty fold')
    for(const [x,v] of current)out.push({lo:x,hi:x,step:1,value:v})
    if(out.length>limit)throw new Error('enumeration limit')
  }
  return out
}

// Leaf ranges are disjoint sets on a common residue of stride d.
// Children have stride 2d. Only split when required by a sparser
// incoming run. No expansion of a complete dyadic row into points.
function add(node,d,lo,hi,step){
  if(lo>hi)return 0
  if(!node.children){
    const a=node.rows
    if(lo===hi||step===d){
      let i=0,gain=(hi-lo)/d+1
      while(i<a.length&&a[i].hi<lo-d)i++
      let j=i
      while(j<a.length&&a[j].lo<=hi+d){
        const row=a[j++]
        gain-=Math.max(0,(Math.min(row.hi,hi)-Math.max(row.lo,lo))/d+1)
        lo=Math.min(lo,row.lo)
        hi=Math.max(hi,row.hi)
      }
      a.splice(i,j-i,{lo,hi,step:d})
      return gain
    }
    if(a.some(x=>x.lo<=lo&&hi<=x.hi))return 0
    node.children=[{rows:[]},{rows:[]}]
    for(const row of a)add(node,d,row.lo,row.hi,d)
    node.rows=null
  }
  const side=Math.floor(lo/d)%2,child=node.children
  if(step>d||lo===hi)return add(child[side],2*d,lo,hi,step)
  return add(child[side],2*d,lo,hi-(hi-lo)%(2*d),2*d)+
    add(child[1-side],2*d,lo+d,hi-(hi-lo-d)%(2*d),2*d)
}
function collect(node,out=[]){
  if(node.children)for(const c of node.children)collect(c,out)
  else for(const row of node.rows)out.push(row)
  return out
}
function runs(phase){
  return foldWrites([phase],{strict:true}).map(({start,count,step,value})=>{
    const lo=Number(start+1n),hi=Number(start+1n+(count-1n)*step)
    const d=count===1n?1:Number(step)
    if(!safe(lo)||!safe(hi)||!safe(d)||!power(d))throw new Error('expected safe dyadic runs')
    return {lo,hi,step:d,value}
  })
}

// A wrong sign may only fall on support already touched by the suffix.
// The result is a sequence of disjoint AP snapshots at the FIRST
// crossing of each dyadic size U. With details, also retain every phase.
export function support(n,plan,{details=false,compact=false,first='M',pleat=false}={}){
  if(!safe(n)||n<1||n>2**50||!Array.isArray(plan)||!['M','V'].includes(first))
    throw new TypeError('invalid input')
  if(!compact&&n>2**20)throw new RangeError('use compact mode for large dyadic inputs')
  const root={rows:[]},points=new Set(),levels=[],steps=[]
  let count=0,U=1,cost=0
  for(let i=plan.length-1;i>=0;i--){
    const phase=plan[i]
    if(!Array.isArray(phase))throw new TypeError('expected a phase array')
    const rows=compact?runs(phase):expose(phase)
    const was=count
    cost+=phase.length
    for(const {lo,hi,step,value} of rows){
      if(lo<1||hi>n)throw new Error('exterior material')
      const want=(first==='M'?1:-1)*(pleat&&lo%2===0?-1:1)
      const gain=compact?add(root,1,lo,hi,step):Number(!points.has(lo))
      if(!compact)points.add(lo)
      if(gain&&value!==want)throw new Error('wrong last sign in phase '+(i+1))
      count+=gain
    }
    const snapshot={phase:i+1,count,gain:count-was,cost}
    if(details)steps.push({...snapshot,writes:rows})
    if(count>=U){
      levels.push({...snapshot,U,rows:compact?collect(root):Array.from(points,x=>({lo:x,hi:x,step:1}))})
      U*=2
      if(count>=U)throw new Error('partner bound broken')
    }
  }
  if(count!==n)throw new Error('missing final marks')
  return {levels,steps,cost}
}

export function sites(rows,limit=2**20){
  const points=[]
  for(const row of rows){
    if(size(row)+points.length>limit)throw new Error('enumeration limit')
    for(let x=row.lo;x<=row.hi;x+=row.step)points.push(x)
  }
  return points.sort((a,b)=>a-b)
}

// At a fixed period P, an AP with stride d visits P/gcd(d,P) bins
// cyclically. Resolve each bin once. Ties prefer smaller residues.
function gcd(a,b){while(b)[a,b]=[b,a%b];return a}
function score(rows,p,k,work){
  const freq=new Map()
  for(const row of rows){
    const cycle=p/gcd(p,row.step),len=size(row)
    work.used+=Math.min(len,cycle)
    if(work.used>work.limit)throw new RangeError('projection budget exceeded')
    const whole=Math.floor(len/cycle),extra=len%cycle
    for(let j=0,x=row.lo%p;j<Math.min(len,cycle);j++,x=(x+row.step)%p)
      freq.set(x,(freq.get(x)??0)+whole+Number(j<extra))
  }
  const top=[...freq.entries()].sort((a,b)=>b[1]-a[1]||a[0]-b[0]).slice(0,k)
  return {period:p,top,hits:top.reduce((sum,[,f])=>sum+f,0)}
}

// Absolute exceptions are monotone as a suffix grows. Thus the first
// crossing of U minimizes them among ALL suffixes with U..2U-1 hits.
// Search ALL common periods >= ceil((n+1)/(kU)). For each odd part b
// only the smallest admissible b*2^j matters (every later one refines
// those classes). A dyadic run visits >= b bins before repeating.
// If the monotone bound or physical capacity cannot improve the
// incumbent, every remaining odd part can be discarded at once.
export function concentrate(n,{U,count,rows},k,{limit=2**25}={}){
  if(!safe(n)||n<1||n>2**50||!power(U)||U>count||count>n||!safe(k)||k<1)
    throw new TypeError('invalid concentration input')
  if(!rows.every(r=>power(r.step)))throw new Error('expected disjoint dyadic rows')
  const minimum=Math.ceil(Math.ceil((n+1)/U)/k)
  let trials=0,best={hits:-1}
  const work={used:0,limit}
  for(let b=1;b<=n+1;b+=2){
    if(best.hits===count||k*Math.ceil(n/b)<=best.hits)break
    let cap=0
    for(const r of rows){
      const len=size(r)
      cap+=Math.min(len,k*Math.ceil(len/b))
      if(cap>best.hits)break
    }
    if(cap<=best.hits)break
    let p=b
    while(p<minimum)p*=2
    if(k*Math.ceil(n/p)<=best.hits)continue
    const candidate=score(rows,p,k,work)
    trials++
    if(candidate.hits>best.hits)best=candidate
  }
  return {...best,exceptions:count-best.hits,trials,minimum}
}
