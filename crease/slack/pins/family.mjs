// A witness against enumerating every distinguishable optimal history.
// Unit panels. Positions below are original integer boundary indices.
// No bitwise arithmetic on positions, which may need more than 32 bits.
export function family(p,m) {
  if (!Number.isInteger(p) || p<3 || !Number.isInteger(m) || m<2*p+6)
    throw new RangeError('Need p >= 3 and m >= 2p+6')
  const P=2**m, F=P/64, B=2**(2*p-1), choices=F/B
  const W=12*P, S=Array(p+2)
  S[p+1]=W
  for (let i=p; i>=0; i--) S[i]=2*S[i+1]-P
  const N=S[0], L=N-W
  if (!Number.isSafeInteger(2*N)) throw new RangeError('Need exact coordinates')
  const pins=Array.from({length:p},(_,i)=>N+W-2*S[i+1])
  const at = (x,left) => ({at:L+x,left})

  // p degrees of freedom in a common strip. Final turn fixes the left
  // endpoint at L for every prefix. a[i] is the offset of the new V pin.
  function prefix(digits) {
    if (digits.length!==p || !digits.every(x=>Number.isInteger(x) && x>=0 && x<choices))
      throw new RangeError('One lattice digit per pin required')
    const a=digits.map((x,i)=>(i===0?35:i===1?41:43)*F + 2**Math.max(1,2*i) + B*x)
    const moves=a.map((y,i)=>({at:N-S[i+1]+y/2,left:true}))
    moves.push(at(0,true))
    return {a,moves}
  }

  // The star sums a[0]+a[j] and the extra edge a[1]+a[2] recover the
  // vector. Target any sum in 'reject' which differs from 'accept'.
  // Return an unsigned shortest continuation in original coordinates.
  const edges=Array.from({length:p-1},(_,i)=>[0,i+1]).concat([[1,2]])
  function suffix(reject,accept,edge) {
    const x=reject.a, y=accept.a
    const differs=([i,j])=>x[i]+x[j]!==y[i]+y[j]
    const pair=edge ?? edges.find(differs)
    if (!pair || !differs(pair)) throw new Error('Need a distinguishing pair')
    const [i,j]=pair
    const h=(x[i]+x[j])/2
    const moves=[at(W/2,false),at(W/4,false),at(W/8,false),at(h,true)]
    // Restrict midpoint folds of [z,z+P] to the material [lo,hi].
    // Retain the longer actual side, choosing either side on a tie.
    let z=2*h-y[i]-P/8, lo=h, hi=W/8
    for (let width=P; width>1; width/=2) {
      const mid=z+width/2
      const left=mid-lo<=hi-mid
      moves.push(at(mid,left))
      if (left) z=lo=mid
      else hi=mid
    }
    return moves
  }
  // Incomparable sets of valid suffixes can still have an intersection.
  // One common unsigned solution follows the dyadic grid anchored at L.
  const common=[]
  for (let x=8*P; x>=1; x/=2) common.push(at(x,false))
  return {N,L,pins,choices,edges,prefix,suffix,common}
}
