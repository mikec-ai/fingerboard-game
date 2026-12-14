// Independent coordinate oracle. One bit per complete sign word allows
// all assignments to travel together through each geometry search.
export function vertexMasks(n) {
  const total=1<<(n-1)
  const full=(1n<<BigInt(total))-1n
  const bit=Array.from({length:total},(_,w)=>1n<<BigInt(w))
  const mountains=Array(n).fill(0n)
  for (let j=1; j<n; j++)
    for (let w=0; w<total; w++) if (w & (1<<(j-1))) mountains[j]|=bit[w]
  return function solve(gaps) {
    const memo=new Map()
    const x=[0]
    for (const g of gaps) x.push(x.at(-1)+g)
    function visit(x) {
      const key=x.join(',')
      if (memo.has(key)) return memo.get(key)
      const choices=new Map()
      for (let j=1; j<n; j++) {
        const h=x[j]
        if ((x[j-1]<h)===(x[j+1]<h)) continue
        const senses=choices.get(h) ?? [full,full]
        const up=x[j-1]<h ? mountains[j] : full^mountains[j]
        senses[0]&=up
        senses[1]&=full^up
        choices.set(h,senses)
      }
      let words=choices.size ? 0n : full
      next: for (const [h,[m,v]] of choices) {
        for (let j=0; j<n; j++) if ((x[j]-h)*(x[j+1]-h)<0) continue next
        words|=(m|v)&visit(x.map(a=>Math.abs(a-h)))
      }
      memo.set(key,words)
      return words
    }
    const mask=visit(x)
    return bit.map(b=>(b&mask)!==0n)
  }
}
