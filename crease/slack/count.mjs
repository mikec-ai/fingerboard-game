// Ordered turn skeletons, ignoring senses and normalizing midpoint ties.
// Rødseth and Sellers (2005), §2: binary overpartitions of D are
// equinumerous with ordinary binary partitions of 2D.
export function partitionTable(max) {
  if(!Number.isSafeInteger(max) || max<0 || max>0xfffffffe) throw new RangeError('Invalid maximum')
  const p=[1n]
  for(let i=1;i<=max;i++) p.push(p[i-1]+(i%2===0?p[i/2]:0n))
  return p
}

// At the minimum possible k, every binary overpartition is realizable
// on free unit panels. At a looser budget this is only an upper bound.
export function tightShapes(n) {
  if(!Number.isSafeInteger(n) || n<1) throw new RangeError('Invalid panel count')
  const k=n===1 ? 0 : (n-1).toString(2).length
  const d=2**k-n
  return partitionTable(2*d).at(-1)
}
