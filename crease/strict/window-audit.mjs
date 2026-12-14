// Sufficient certificate for the rotation-window construction. Reads only
// world turns, no annotations. Use a different arithmetic representation:
// Fibonacci convergent F_201 / F_200, with an exact floor-sum verifier.
const f=[0n,1n]
while(f.length<=201)f.push(f.at(-2)+f.at(-1))
const Q=f[200],K=f[201]
const abs=x=>x<0n?-x:x
function residue(x){
  const u=BigInt(x)*K%Q
  return 2n*u>Q?u-Q:u
}
function require(ok,reason){
  if(!ok)throw new Error(reason)
}
function sumFloors(n,m,a,b){
  let s=0n
  while(true){
    s+=n*(n-1n)/2n*(a/m)+n*(b/m)
    a%=m
    b%=m
    const z=n*a+b
    if(z<m)return s
    n=z/m
    b=z%m
    ;[m,a]=[a,m]
  }
}

// Count h with |centered(h*K mod Q)| <= bound in a disjoint interval.
// Crossing an integer boundary is a difference of two floor sums.
export function countWindow(l,r,bound){
  if(r<l||bound<0n)return 0n
  const n=BigInt(r-l+1)
  if(2n*bound>=Q-1n)return n
  const t=BigInt(l)*K
  return sumFloors(n,Q,K,t+bound)-sumFloors(n,Q,K,t-bound-1n)
}

function stage(n,i){
  const g=Number(f[i+1]),d=Number(f[i-8]),margin=g+2*d
  let m=i
  const width=j=>Number(f[j+3]+f[j+1]-f[i+1]-f[i-1])
  const fits=j=>width(j)+margin<=(n-1)/2
  const delta=abs(residue(f[i]))
  const repairBound=56n*abs(residue(f[i-1]))
  if(!fits(m))return {base:true,repairs:countWindow(1,n,repairBound),repairBound}
  while(fits(m+2))m+=2
  const D=width(m),stops=new Set(),gaps=[]
  // Track actual tip heights after every prefix, including the last pair.
  // Height zero is the just-created minimum. No positive height reaches d.
  let z=new Set([0])
  function step(x){
    require(!z.has(x),'old tip on axis')
    z=new Set([0,...Array.from(z,y=>Math.abs(y-x))])
    require([...z].every(v=>!v||v>d),'undersized flank')
    gaps.push(x)
  }
  for(let j=m;j>=i;j-=2){
    step(Number(2n*f[j]))
    if(j===i)stops.add(gaps.length)
    step(Number(f[j+1]))
    if(j===i)stops.add(gaps.length)
  }
  require(Math.max(...z)<=g&&gaps.reduce((s,x)=>s+x,0)===D,'net height')
  const end=n-D-margin, ranges=[]
  for(let center=1+D+margin;;center=Math.min(end,center+2*D)){
    const l=center-g-d,r=center+g+d,last=ranges.at(-1)
    if(last&&last.r+1>=l)last.r=r
    else ranges.push({l,r})
    if(center===end)break
  }
  let hits=0n
  for(const {l,r} of ranges){
    require(l-D-d>=1&&r+D+d<=n,'unguarded anchor range')
    hits+=countWindow(l,r,49n*delta)-countWindow(l,r,4n*delta-1n)
  }
  const repairs=countWindow(1,margin,repairBound)+countWindow(n-margin+1,n,repairBound)
  return {repairs,repairBound,margin,delta,d,gaps,stops,ranges,hits}
}

export function auditWindows(n,program,{first='M',pleat=false}={}){
  require(Number.isSafeInteger(n)&&n>=0&&n<=2**50,'size')
  require(['M','V'].includes(first)&&typeof pleat==='boolean','goal')
  let i=10,phaseCount=0,cost=0,carriers=0,centers=0
  const iterator=program[Symbol.iterator]()
  function row(){
    const {done,value:p}=iterator.next()
    require(!done&&Array.isArray(p)&&p.length,'missing phase')
    for(const t of p){
      require(t.left===true&&Number.isSafeInteger(t.h)&&t.h>0&&t.h<=n&&
        !('layers' in t)&&['M','V'].includes(t.sense),'invalid turn')
    }
    cost+=p.length
    phaseCount++
    return p
  }
  const rising=t=>(t.sense===first)!==(pleat&&t.h%2===0)
  for(;;i++){
    const s=stage(n,i),seen=new Set()
    if(!s.base){
      centers+=Number(s.hits)
      // Require every translation and every allowed truncation exactly once.
      // The count comes from a Euclidean recursion, not a planner enumeration.
      for(let a=Number(s.hits)*s.stops.size;a>0;a--){
        const p=row(),h=p[0].h,r=residue(h),k=p.length-2
        require(s.stops.has(k)&&s.ranges.some(({l,r})=>l<=h&&h<=r),'unexpected carrier')
        require(abs(r)>=4n*s.delta&&abs(r)<=49n*s.delta,'outside center band')
        const key=h+':'+k
        require(!seen.has(key),'duplicate prefix')
        seen.add(key)
        for(let j=0;j<k;j++)require(p[j+1].h-p[j].h===s.gaps[j],'unexpected gap')
        const last=p[k+1]
        require(last.h-p[k].h===s.d,'bad probe')
        require(rising(last)===(r*residue(s.d)>0n),'wrong arm')
        carriers++
      }
    }
    seen.clear()
    for(let a=Number(s.repairs);a>0;a--){
      const p=row(),{h}=p[0]
      require(p.length===1&&rising(p[0])&&!seen.has(h),'incorrect singleton')
      require((s.base||h<=s.margin||h>n-s.margin)&&abs(residue(h))<=s.repairBound,'unexpected repair')
      seen.add(h)
    }
    if(s.base)break
  }
  require(iterator.next().done,'trailing phase')
  return {cost,phaseCount,carriers,centers,stages:i-10}
}
