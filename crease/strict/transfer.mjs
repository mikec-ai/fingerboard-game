// Study 017. Decompose one phase after material replay. Read only its
// positive half and one sign per component, never the hidden mirror signs.
// Output omits the first bend h. A component of rank j has 2^j V sites
// centered at v and 2^j M sites centered at 2h-v, on the same generators.
export function cubes(n,trace){
  const first=trace.find(frame=>frame.sites.length)
  if(!first)return []
  const h=first.sites[0], rows=[]
  const positive=[]
  for(const {turn,sites,word} of trace)for(const x of sites){
    if(x>h)positive.push({turn,x,sign:word[x-1]==='V'?1:-1})
  }
  function split(lo,hi,anchor,basis,hits){
    if(!hits.length)return
    const {turn,x,sign}=hits[0]
    const radius=Math.min(x-lo,hi-x)
    const a=x-radius,b=x+radius
    const v=h+sign*(x-anchor)
    rows.push({turn,v,basis})
    const inside=[],outer=[]
    for(const hit of hits.slice(1)){
      if(hit.x<x&&hit.x>a)inside.push(hit)
      else if(hit.x<a||hit.x>b)outer.push(hit)
    }
    split(a,x-0.25,x,[...basis,Math.abs(x-anchor)],inside)
    if(a>lo)split(lo,a,anchor,basis,outer)
    else split(b,hi,anchor,basis,outer)
  }
  // Neither reflected boundary can hit an integer.
  split(h+0.25,n+0.75,h,[],positive)
  return rows
}

export function expand(center,basis){
  let sites=[center]
  for(const g of basis)sites=sites.flatMap(x=>[x-g,x+g])
  return sites
}
