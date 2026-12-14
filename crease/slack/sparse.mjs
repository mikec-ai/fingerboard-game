// Minimum-width-budget decision on unit panels. Pins are [mark, 'M'|'V'].
// No dense input or width-sized allocation. Coordinates use at most 30 bits.
function ordered(n,pins) {
  if (!Array.isArray(pins)) throw new TypeError('Expected a pin array')
  for (const pair of pins) {
    if (!Array.isArray(pair) || pair.length!==2 || !Number.isInteger(pair[0]) ||
        pair[0]<1 || pair[0]>=n || (pair[1]!=='M' && pair[1]!=='V'))
      throw new TypeError('Expected an interior mark and an M or V sign')
  }
  // Five stable radix passes give linear preparation in this 30-bit API.
  let a=pins.slice(), b=new Array(a.length)
  for (let shift=0; shift<30 && a.length>1; shift+=6) {
    const count=new Uint32Array(64)
    for (const [x] of a) count[(x>>>shift)&63]++
    for (let i=1; i<64; i++) count[i]+=count[i-1]
    for (let i=a.length-1; i>=0; i--) b[--count[(a[i][0]>>>shift)&63]]=a[i]
    const t=a; a=b; b=t
  }
  let used=0
  for (const pair of a) {
    const last=a[used-1]
    if (last && pair[0]===last[0]) {
      if (pair[1]!==last[1]) return null
    } else a[used++]=pair
  }
  a.length=used
  return a
}

// Each surviving claim stores the world sense required at its coordinate.
// Read both sorted halves away from the hinge. Equal distances merge, and
// equal signs at those distances conflict because exactly one side flips.
function turn(pins,at,left) {
  let j=0
  while (j<pins.length && pins[j][0]<at) j++
  let i=j-1
  let sense='M'
  if (pins[j]?.[0]===at) sense=pins[j++][1]
  const next=[]
  while (i>=0 || j<pins.length) {
    const a=i>=0 ? at-pins[i][0] : Infinity
    const b=j<pins.length ? pins[j][0]-at : Infinity
    if (a===b && pins[i][1]===pins[j][1]) return null
    const fromLeft=a<=b
    const pair=fromLeft ? pins[i] : pins[j]
    const moving=left===fromLeft
    next.push(moving ? [2*at-pair[0],pair[1]==='M'?'V':'M'] : pair)
    if (a<=b) i--
    if (b<=a) j++
  }
  return {sense,pins:left ? next : next.reverse()}
}

// With exact halves, retain the left side at every turn. If q is the
// lowest set bit of a position, that mark bends at relative coordinate q.
// A reflection before that turn negates its residue modulo 4q and flips
// its sense together. Thus residues q and 3q need opposite original signs.
function phases(pins,origin) {
  let m=0,v=0
  for (const [x,sign] of pins) {
    const y=x-origin, q=y&-y
    if ((sign==='V')!==Boolean(y&(2*q))) v|=q
    else m|=q
    if (m&v) return null
  }
  return v
}

// At budget k=ceil(log2 n), deficit D=2^k-n shrinks to at most floor(D/2)
// per turn. With H=ceil(log2(D+1)) prefix levels and at most tightShapes(n)
// leaves, work is O(k + (1+p)(1+H) tightShapes(n)) in the 30-bit model.
// Failure rules out k turns only. Very large deficits can be expensive.
export function sparse(n,pins=[]) {
  if (!Number.isInteger(n) || n<1 || n>2**30)
    throw new RangeError('Expected 1 through 2^30 unit panels')
  const budget=Math.ceil(Math.log2(n)), capacity=2**budget
  const stats={budget,deficit:capacity-n,depth:0,trials:0,conflicts:0,suffixes:0}
  const claims=ordered(n,pins), moves=[]
  function visit(l,r,space,active) {
    stats.depth=Math.max(stats.depth,moves.length)
    const size=r-l
    if (size===space) {
      stats.suffixes++
      const v=phases(active,l)
      if (v===null) { stats.conflicts++; return false }
      for (let q=size/2; q>=1; q/=2)
        moves.push({at:l+q,left:false,sense:v&q?'V':'M'})
      return true
    }
    // Width exceeds half the remaining capacity. Admit just the flaps
    // that can finish. At an exact midpoint the two survivors are mirrors.
    const half=space/2
    for (let d=Math.floor(size/2); d>=size-half; d--) {
      for (let side=0; side<(2*d===size ? 1 : 2); side++) {
        const left=side===0, at=left ? l+d : r-d
        stats.trials++
        const child=turn(active,at,left)
        if (!child) { stats.conflicts++; continue }
        moves.push({at,left,sense:child.sense})
        if (visit(left?at:l,left?r:at,half,child.pins)) return true
        moves.pop()
      }
    }
    return false
  }
  if (claims===null) stats.conflicts++
  const found=claims!==null && visit(0,n,capacity,claims)
  return {found,moves,stats}
}
