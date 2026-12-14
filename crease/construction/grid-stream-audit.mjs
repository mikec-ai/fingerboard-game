// A sufficient certificate check for reverse streams of M-right dyadic
// phases. Reads only emitted turns and the target. No schedule, clipping,
// template parameters, saved sites or planner internals are trusted.
//
// A stamp is an individual site or a residue in one certified period.
// Multiples of powers of two cluster strongly. Index by trailing zero
// count and the remaining quotient, using sparse pages in each row.
function stamps(){
  const rows=Array.from({length:52},()=>new Map())
  return function mark(x,insert=false){
    let i=0
    if(!x)i=51
    else{
      while(x%65536===0){i+=16;x/=65536}
      while(x%2===0){i++;x/=2}
    }
    const key=Math.floor(x/8192), row=rows[i], j=Math.floor(x%8192/32), mask=1<<(x%32)
    let page=row.get(key)
    if(!page){
      if(!insert)return false
      row.set(key,page=new Uint32Array(256))
    }
    if(page[j]&mask)return true
    if(insert)page[j]|=mask
    return false
  }
}

// When moving down the modulus chain, a full row is the disjoint union
// of its two lifts. At the largest observed period, prove a row directly
// from the singleton stamps. Never cache a failed lookup.
function covered(n,row,r){
  if(row.mark(r))return true
  if(row.parent){
    if(!covered(n,row.parent,r)||!covered(n,row.parent,r+row.p))return false
  }else{
    for(let x=r||row.p;x<=n;x+=row.p)if(!row.points(x))return false
  }
  row.mark(r,true)
  return true
}

// Consecutive orders in a group agree on the physical terminal offsets.
// Each block covers a consecutive range of center indices of one parity.
function matches(g,phase,t){
  if(!g || (phase[t].h-g.c)%g.p!==0 || phase.length-t-1!==g.stops.length)return false
  if(t && phase[t].h-phase[t-1].h!==g.p)return false
  for(let i=t+1;i<phase.length;i++)
    if(phase[i].h-phase[t].h!==g.stops[i-t-1])return false
  return true
}

function extend(g,lo,hi){
  const a=(lo-g.c)/g.p, b=(hi-g.c)/g.p, i=a%2
  const span=g.spans[i]
  if(!span)g.spans[i]=[a,b]
  else{
    if(span[1]+2<a||b+2<span[0])throw new Error('nonconsecutive blocks')
    span[0]=Math.min(a,span[0])
    span[1]=Math.max(b,span[1])
  }
}

function certify(n,g,row,points){
  // Wrong ink must be overwritten later, without using any marks from
  // this group. This includes every possible orientation in preparation.
  const {c,p,spans,stops}=g
  if(!covered(n,row,c))throw new Error('uncovered axis '+c+' mod '+p)
  for(const d of stops){
    const r=c-d<0?c-d+p:c-d
    if(!covered(n,row,r))throw new Error('uncovered left arm '+r+' mod '+p)
  }
  // Right arms are correct. Every member of their class not actually
  // written by these blocks needs a separate certificate at that site.
  for(const d of stops){
    const x=c+d, k=x>p?-1:0
    for(let i=k;i<=k+1;i++){
      const span=spans[i&1]
      for(let j=i;x+j*p<=n;j+=2){
        if(span && span[0]<=j && j<=span[1])j=span[1]
        else if(!points(x+j*p))throw new Error('missing edge '+(x+j*p))
      }
    }
    row.mark(x%p,true)
  }
}

export function auditGridStream(n,reverse,{first='M',pleat=false}={}){
  if(!Number.isSafeInteger(n)||n<0||n>2**50||!['M','V'].includes(first)||
     typeof pleat!=='boolean')throw new TypeError('invalid target')
  const points=stamps()
  let unique=0, cost=0, phases=0, writes=0n, wrong=0n, groups=0
  let group, row
  function save(h){if(!points(h,true))unique++}
  function finish(){
    if(!group)return
    certify(n,group,row,points)
    group=null
    groups++
  }
  function turn(item){
    const {left,h,sense}=item
    if(!Number.isSafeInteger(h)||h<1||h>n||left!==true||'layers' in item||
       sense!==((first==='M')!==(pleat&&h%2===0)?'M':'V'))
      throw new Error('bad hinge or sense')
    return h
  }
  for(const phase of reverse){
    if(!Array.isArray(phase)||!phase.length)throw new TypeError('expected nonempty phase')
    phases++
    cost+=phase.length
    const origin=turn(phase[0])
    if(phase.length===1){finish();save(origin);continue}

    // The final decrease separates the bisections from the addresses.
    // After a bisection the next gap halves. In the sweep, positive
    // nondecreasing gaps leave the processed part behind or tangent.
    let t=0, prev=0
    for(let i=1;i<phase.length;i++){
      const gap=turn(phase[i])-phase[i-1].h
      if(gap<=0)throw new Error('hinges out of order')
      if(gap<prev)t=i-1
      prev=gap
    }
    for(let i=2;i<=t;i++)
      if(phase[i-1].h-phase[i-2].h!==2*(phase[i].h-phase[i-1].h))
        throw new Error('non-dyadic stem')
    const B=phase[t].h, end=phase.at(-1).h
    if(2*origin-end<1)throw new Error('exterior left arm')
    if(t && end-B>=B-phase[t-1].h)throw new Error('stop beyond cell')
    // q=2^t centers. The setup bends 2q-1 sites, q-1 incorrectly.
    // Each terminal bends another 2q, of which q are incorrect.
    const bad=(BigInt(phase.length-t)<<BigInt(t))-1n
    wrong+=bad
    writes+=bad*2n

    if(!matches(group,phase,t)){
      finish()
      if(!t){
        // A single center has no identifiable pitch. Test each left
        // arm directly and record its right partner and the center.
        for(let i=1;i<phase.length;i++){
          const x=2*origin-phase[i].h
          if(!points(x)&&!(row&&covered(n,row,x%row.p)))throw new Error('uncovered point '+x)
          save(phase[i].h)
        }
        save(origin)
        continue
      }
      const p=B-phase[t-1].h
      if(!row)row={p,points,mark:stamps()}
      while(row.p>p && row.p%2===0)row={p:row.p/2,parent:row,mark:stamps()}
      if(row.p!==p)throw new Error('expected descending dyadic periods')
      const stops=new Float64Array(phase.length-t-1)
      for(let i=t+1;i<phase.length;i++)stops[i-t-1]=phase[i].h-B
      group={p,c:B%p,spans:[],stops}
    }
    extend(group,2*origin-B,B)
  }
  finish()
  if(row){
    for(let i=0;i<row.p;i++)if(!covered(n,row,i))throw new Error('uncovered residue '+i)
  }else if(unique!==n)throw new Error('missing site')
  return {cost,phases,groups,writes:String(writes+BigInt(phases)),wrong:String(wrong)}
}
