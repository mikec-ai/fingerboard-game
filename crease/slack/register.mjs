// Tight-budget experiment, separate from the frozen search timings.
// Register the pins of a long strip against every possible shift of a
// perfect word. See the study for the deletion and interval arguments.
import { validateOrdered } from '../mixed/model.ts'
import { fits, radii } from '../mixed/linear.ts'
import { within } from './search.mjs'

// Bit q in a mask means the perfect-word class with low bit q.
// Relative to the class sign, the residues q and 3q mod 4q have
// respectively the same and the opposite sense. JS arrays allow k<=32.
function pin(mask,sign,y) {
  if(sign==='?') return
  const q=y&-y
  const opposite=(y&(2*q))!==0
  mask[Number((sign==='V')!==opposite)] |= q
}

// The safe interior of block j is jW < x < (j+1)W-D. No deletion
// splits its image. Its shift is constant but only known at query time.
function interior(signs,start,end,T,D) {
  const table=Array.from({length:D+1},()=>[0,0])
  const residue=new Uint8Array(2*T)
  for(let x=start;x<end;x++){
    const sign=signs[x-1]
    if(sign==='?') continue
    residue[x%(2*T)] |= sign==='M'?1:2
    // High levels require x+shift divisible by T. At most one shift.
    const shift=(-x)&(T-1)
    if(shift<=D) pin(table[shift],sign,x+shift)
  }
  // For low levels, merge the presence bits for progressively shorter
  // residue classes. There are two possible pinned signs per class.
  for(let q=T/2;q>=1;q/=2){
    const mod=4*q
    for(let s=0;s<=D;s++){
      const a=residue[((q-s)%mod+mod)%mod], b=residue[((3*q-s)%mod+mod)%mod]
      if((a&1)||(b&2)) table[s][0]|=q
      if((a&2)||(b&1)) table[s][1]|=q
    }
    for(let i=0;i<2*q;i++) residue[i]|=residue[i+2*q]
  }
  return table
}

// Reverse the non-forced prefix. Reflect every existing hole and trim
// d more *surviving* signs at the moving end. All coordinates are in
// the perfect word. No actual panel coordinates or signs are needed.
export function omissions(path,T,W) {
  let holes=[]
  for(let i=Math.log2(T)-1,m=W;i>=0;i--,m*=2){
    const {left,d}=path[i]
    // Keep holes sorted. Reflecting swaps their order. If r of the
    // first x positions are already missing, trim through x=d+r.
    const mirror=holes.toReversed().map(y=>left?m-y:2*m-y)
    const both=left ? mirror.concat(holes.map(y=>m+y)) : holes.concat(mirror)
    let r=0
    if(left){
      while(r<both.length && both[r]<=d+r) r++
      holes=Array.from({length:d+r},(_,j)=>j+1).concat(both.slice(r))
    }else{
      while(r<both.length && 2*m-both[both.length-1-r]<=d+r) r++
      holes=both.slice(0,both.length-r).concat(Array.from({length:d+r},(_,j)=>2*m-d-r+j))
    }
  }
  return holes
}

export function compile(signs,T,W,D) {
  const blocks=[]
  for(let j=0;j<T;j++){
    const start=j*W+1, end=(j+1)*W-D
    // Each boundary is at most D+1 original marks. Keep these raw.
    blocks.push({start,end,table:interior(signs,start,end,T,D),
      boundary:j+1===T?'':signs.slice(end-1,end+D)})
  }
  return path=>{
    const holes=omissions(path,T,W), mask=[0,0]
    let shift=0
    const locate=x=>{
      while(shift<holes.length && holes[shift]<=x+shift) shift++
      return x+shift
    }
    for(const {start,end,table,boundary} of blocks){
      if(start<end) {
        locate(start)
        mask[0]|=table[shift][0]
        mask[1]|=table[shift][1]
      }
      for(let i=0;i<boundary.length;i++) pin(mask,boundary[i],locate(end+i))
      if(mask[0]&mask[1]) return null
    }
    return mask
  }
}

// Decide the minimum width budget, deliberately exposing no general
// optimization claim on failure. Geometry is checked on original gaps.
// For W<T, N<T^2 is already bounded in D, so use direct projection.
export function tightProgram(strip) {
  validateOrdered(strip)
  const {gaps,signs}=strip, n=gaps.length
  const k=Math.ceil(Math.log2(n)), D=2**k-n
  const T=2**Math.ceil(Math.log2(D+1)), W=2**k/T
  if(W<T){
    const a=within(strip,k)
    return {...a,stats:{...a.stats,mode:'direct'}}
  }
  const accept=compile(signs,T,W,D)
  const radius=radii(gaps)
  const path=[], stats={mode:'registered',blocks:T,shifts:D+1,shapes:0}
  function visit(l,r,space,origin) {
    if(space===1){
      stats.shapes++
      const mask=accept(path)
      if(!mask) return null
      return path.map(({at,left,y})=>{
        const q=y&-y
        const valley=Boolean(mask[1]&q)!==Boolean(y&(2*q))
        return {at,left,sense:valley?'V':'M'}
      })
    }
    const n=r-l, half=space/2, y=origin+half
    for(let f=Math.floor(n/2);f>=n-half;f--){
      const balanced=2*f===n
      for(let side=0;side<(balanced?1:2);side++){
        const left=balanced?gaps[l]<=gaps[r-1]:side===0, at=left?l+f:r-f
        if(!fits(gaps,radius,at,left,f,n-f)) continue
        path.push({at,left,y,d:n-2*f})
        const answer=left?visit(at,r,half,y):visit(l,at,half,origin)
        if(answer) return answer
        path.pop()
      }
    }
    return null
  }
  const moves=visit(0,n,2**k,0)
  return {found:moves!==null,moves:moves??[],stats}
}
