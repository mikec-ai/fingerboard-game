// Position of a minimum on a nonempty half-open interval. A monotone
// stack of candidate positions fits in one word, one mask per local end.
// With w >= log2(n) bits, a sparse table over complete blocks needs
// O(n log n / w) words. JavaScript uses 32-bit indices.
export function rangeArgMin(values) {
  const n=values.length
  const masks=new Uint32Array(n)
  const row=new Int32Array(Math.ceil(n/32))
  const choose=(i,j)=>values[i]<=values[j] ? i : j
  let mask=0
  for (let i=0; i<n; i++) {
    const pos=i&31, block=i>>>5
    if (!pos) {
      mask=0
      row[block]=i
    }
    const base=i-pos
    while (mask) {
      const last=31-Math.clz32(mask)
      if (values[base+last]<values[i]) break
      mask^=1<<last
    }
    mask|=1<<pos
    masks[i]=mask
    row[block]=choose(row[block],i)
  }
  const table=[row]
  for (let k=1; 2*k<=row.length; k*=2) {
    const prev=table.at(-1), next=new Int32Array(row.length-2*k+1)
    for (let j=0; j<next.length; j++) next[j]=choose(prev[j],prev[j+k])
    table.push(next)
  }
  function local(l,r) {
    const candidates=masks[r-1]&(-1<<(l&31))
    const first=31-Math.clz32(candidates&-candidates)
    return l-(l&31)+first
  }
  return (l,r)=>{
    const a=l>>>5, b=(r-1)>>>5
    if (a===b || b===a+1) return local(l,r)
    let best=choose(local(l,(a+1)*32),local(b*32,r))
    if (b>a+1) {
      const d=31-Math.clz32(b-a-1)
      best=choose(best,choose(table[d][a+1],table[d][b-2**d]))
    }
    return best
  }
}
