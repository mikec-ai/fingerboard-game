// Whole-side folds. Each emitted phase starts flat. The chosen centers
// come from an irrational rotation. No floating point rotation is used.
const F=[0,1]
while(F.at(-1)<2**51)F.push(F.at(-1)+F.at(-2))
const B=F.map(BigInt)
for(let i=B.length;i<=100;i++)B.push(B[i-1]+B[i-2])
const mod=(a,b)=>(a%b+b)%b
const div=(a,b)=>(a-mod(a,b))/b
const turn=(h,sense='M')=>({h,left:true,sense})

// Sign of a + b·phi by conjugation, phi = (1+sqrt(5))/2.
function sgn(a,b){
  const u=2n*a+b
  if(b<0n)return -sgn(-a,-b)
  if(u>=0n)return b||u?1:0
  return 5n*b*b>u*u?1:-1
}
function nearest(x){
  // A convergent gives a seed. Certify both sides of the half-integer cut.
  let k=div(2n*x*B[100]+B[99],2n*B[99])
  while(sgn(-2n*k-1n,2n*x)>0)k++
  while(sgn(-2n*k+1n,2n*x)<0)k--
  return k
}
// Relative position in a band measured in units phi^(-i).
function band(h,i,lo,hi){
  const x=BigInt(h),k=nearest(x),s=sgn(-k,x)
  const dir=BigInt(s),u=BigInt(i%2?1:-1)
  const ge=r=>sgn(-k*dir+u*BigInt(r)*B[i+1],x*dir-u*BigInt(r)*B[i])
  return ge(lo)>=0 && ge(hi)<=0 ? s : 0
}

// Enumerate a bounded number of hits per length F_i in a fixed-width
// window. The exact cut above filters conservative rational candidates.
export function* windows(left,right,i,lo,hi){
  const f=B[i],g=B[i+1],inverse=i%2?-g:g
  const radius=BigInt(hi+2)
  for(let a=BigInt(left);a<=BigInt(right);a+=f){
    const center=nearest(f*a)
    for(let j=-radius;j<=radius&&j< -radius+f;j++){
      const h=a+mod((j-center)*inverse,f)
      if(h>BigInt(right))continue
      const dir=band(h,i,lo,hi)
      if(dir)yield [Number(h),dir]
    }
  }
}

function* positions(first,last,D){
  for(let h=first;h<last;h+=2*D)yield h
  yield last
}

export function geometry(n,i){
  const g=F[i+1],d=F[i-8],pad=g+2*d
  let m=i-2,D=0
  while(2*(D+2*F[m+2]+F[m+3]+pad)+1<=n){
    m+=2
    D+=2*F[m]+F[m+1]
  }
  const offsets=[0]
  for(let j=m;j>=i;j-=2){
    offsets.push(offsets.at(-1)+2*F[j])
    offsets.push(offsets.at(-1)+F[j+1])
  }
  return {g,d,pad,m,D,offsets}
}

// Compact descriptions. A singleton is a direct repair. A carrier is
// translated as a whole, truncated, then extended by a final short turn.
export function* instructions(n){
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('mark count')
  for(let i=10;;i++){
    const {g,d,pad,m,D,offsets}=geometry(n,i)
    if(m<i){
      for(const [h] of windows(1,n,i-1,0,56))yield {i,h}
      return
    }
    const seen=new Set()
    for(const a of positions(1+D+pad,n-D-pad,D)){
      for(const [h,s] of windows(a-g-d,a+g+d,i,4,49)){
        if(seen.has(h))continue
        seen.add(h)
        const sense=(s>0)===(i%2===1)?'M':'V'
        const first=offsets.length-2
        for(let t=first;t<offsets.length;t++)yield {i,h,offsets,t,d,sense}
      }
    }
    for(const start of [1,n-pad+1]){
      for(const [h] of windows(start,start+pad-1,i-1,0,56))yield {i,h}
    }
  }
}

export function expand({h,offsets,t,d,sense},{first='M',pleat=false}={}){
  const row=[turn(h)]
  if(offsets){
    for(let j=1;j<=t;j++)row.push(turn(h+offsets[j]))
    row.push(turn(h+offsets[t]+d,sense))
  }
  for(const u of row)if((first==='V')!==(pleat&&u.h%2===0))u.sense=u.sense==='M'?'V':'M'
  return row
}

export function* golden(n,goal={}){
  if(!['M','V'].includes(goal.first??'M')||
     typeof (goal.pleat??false)!=='boolean')throw new TypeError('goal')
  for(const code of instructions(n))yield expand(code,goal)
}
