// Signed block covers for the Thue–Morse word. Integer coordinates are
// one-based for marks. A phase always begins on the fully reopened line.
const bit = i => i.toString(2).split('1').length % 2 === 0 ? 1 : 0
const move = (h,left,v=0) => ({h,left,sense:v?'V':'M'})

// [normalized hinge distances, open column, target sign bit in that column]
// The 16-block cover is sufficient on its own for the all-length bound.
const sixteen = [
  [[8,4,2,1],0,0],
  [[8],5,1],
  [[8,2,3],1,1]
]

// Each path covers all odd sites of its open interval. Even ink is temporary.
const leaves = new Map([[1,[1]],[2,[2,1]],[4,[8,6,3,1]],[6,[32,24,18,14,8,7,3,1]]])

function odd(p) {
  const path=leaves.get(p)
  if(path)return [path.map(h=>move(h,false,bit(h-1)))]
  const half=2**(p-1)
  if(p%2){
    const left=odd(p-1)
    return left.concat(left.map(phase=>phase.map(t=>move(t.h+half,t.left,Number(t.sense==='M')))))
  }
  const width=2**(p-4)
  const child=odd(p-4), out=[]
  for(const [offsets,column,minus] of sixteen){
    let origin=0
    const setup=offsets.map(x=>move(origin+=x*width,true))
    const base=origin+column*width
    for(const phase of child)out.push([...setup,...phase.map(t=>
      move(base+t.h,t.left,Number(t.sense==='V')^minus))])
  }
  return out
}

// Aligned powers of two. For each scale d the next level repairs
// the even local sites. Only the optional endpoint is written at scale B.
export function columns16(n) {
  if(!Number.isSafeInteger(n)||n<0||n>0xffffffff)throw new RangeError('invalid mark count')
  const phases=[]
  let b=0
  for(let p=32;p>=0;p--){
    const B=2**p
    if(b+B-1>n||b===n)continue
    for(let s=0;s<p;s++){
      const d=2**s, flip=bit(b)^(s%2)
      for(const phase of odd(p-s))phases.push(phase.map(t=>
        move(b+d*t.h,t.left,Number(t.sense==='V')^flip)))
    }
    if(b+B<=n)phases.push([move(b+B,false,bit(b+B-1))])
    b+=B
    if(b>=n)break
  }
  return phases
}
