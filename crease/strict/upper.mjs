// Strict all-layer compiler. Couple the two parities of an ordinary
// doubling through a single preparation at twice the required period.
// At the last level before a retained power is used, it may switch sign.
import {centers} from '../construction/rays.mjs'
import {retarget} from '../construction/sweep.mjs'
import {packet} from '../transfer/packet.mjs'

const turn=(h,sense='M')=>({h,left:true,sense})
export const price=phases=>phases.reduce((s,p)=>s+p.length,0)
const smallPower=q=>{let r=1;while(2*r<=q)r*=2;return r}

// Each target offset t has its reflected source at -t, relative to axis.
// Setup pitch is the radius of a cell. Neighboring axes are 2*pitch apart.
function cells(n,axis,pitch,arms,saved){
  const Q=2*pitch,D=Math.abs(arms.at(-1))
  let d=0,g=0
  for(const t of arms){
    const next=Math.abs(t)
    if(next>=pitch||next-d<=g)throw new Error('non-strict path')
    g=next-d; d=next
  }
  const lo=Math.ceil((1+D-axis)/Q),hi=Math.floor((n-D-axis)/Q)
  const deferred=new Set(),phases=[]
  function edge(k){
    for(const t of arms){
      const h=axis+k*Q+t
      if(h>=1&&h<=n&&!saved.has(h))deferred.add(h)
    }
  }
  edge(lo-1)
  edge(hi+1)
  function block(i,q,fresh){
    const cost=1+Math.log2(q)+arms.length
    if(cost>=fresh*arms.length){
      for(let j=i+q-fresh;j<i+q;j++)edge(j)
      return
    }
    const prep=centers(axis+i*Q+(q-1)*pitch,q,pitch)
    const B=prep.at(-1).h
    for(const t of arms)prep.push(turn(B+Math.abs(t),t>0?'M':'V'))
    phases.push(prep)
  }
  if(lo<=hi){
    const q=hi-lo+1,r=smallPower(q)
    block(lo,r,r)
    if(r<q){
      let tail=1
      while(tail<q-r)tail*=2
      block(hi-tail+1,tail,q-r)
    }
  }
  return {phases,deferred,cost:price(phases)+deferred.size}
}

function plan(n,root,ratio,origin,options){
  const saved=new Set()
  for(const x of [origin,origin+1,origin+root,origin+root+1])if(x>=1&&x<=n)saved.add(x)
  let P=root,negative=false,coupled=0,switched=0
  const backward=[]
  function add(...choices){
    const best=choices.reduce((v,w)=>v.cost<=w.cost?v:w)
    backward.push(...best.phases)
    for(const h of best.deferred)saved.add(h)
  }
  const path=(c,pitch,arms)=>cells(n,origin+c,pitch,arms,saved)
  function ordinary(c,arms){
    add(path(c,P,arms))
    add(path(c+P,P,arms))
  }
  function paired(c,t){
    const dir=Math.sign(t)
    add(path(c,P/2,[t]),path(c+dir*P/2,P/2,[t-dir*P/2]))
  }
  function double(x){
    if(!options.couple)return ordinary(x,[x])
    const both=[x,x-P]
    add(path(x,P,both),path(x+P,P,both))
    coupled++
  }
  function consume(cache){
    const c=P/4
    // All incoming records except the top are positive. The top can
    // use either sign because it is about to be consumed.
    const negated=cache.filter(x=>x!==2)
    const z=negative?-c:c
    add(path(z,P,[z,-3*z]),path(z+P,P,[z,-3*z]))
    if(c===2){
      paired(0,-z)
      paired(0,-1)
    }else add(path(0,P/2,[...negated.map(x=>-x),-z]))
    negative=false

    const immediate=c/2
    const buddy=cache.find(x=>x<immediate&&x!==2)
    if(options.flip&&immediate!==2&&buddy&&cache.includes(immediate)){
      // Targets P/2-immediate and P/2+buddy from immediate and -buddy.
      add(path(c,P/2,[c-immediate,c+buddy]))
      negative=true
      switched++
    }
    for(const x of cache){
      if(negative&&(x===buddy||x===immediate))continue
      if(x===2)paired(1+P/2,1)
      else paired(c,c+x)
    }
    P/=2
  }
  function visit(lo,hi,cache){
    if(hi-lo===1)return consume(cache)
    const mid=lo+Math.max(1,Math.floor((hi-lo)*ratio))
    for(let x=2**lo;x<2**mid;x*=2)double(x)
    visit(mid,hi,[...cache,2**lo])
    visit(lo,mid,cache)
  }
  visit(0,Math.log2(root)-1,[])
  if(P!==2||negative)throw new Error('bad traversal')
  const phases=backward.reverse()
  for(const h of saved)phases.push([turn(h)])
  return {phases,cost:price(phases),origin,ratio,coupled,switched}
}

// Expose the proposed compiler separately from the portfolio. Report
// regressions against Packet even when the latter is the fallback.
export function upper(n,{couple=true,flip,ratios=[.4,.5,.56],...goal}={}){
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('mark count')
  if(!ratios.length||ratios.some(r=>!(r>0&&r<1)))throw new RangeError('split fraction')
  let P=4
  while(P<n)P*=2
  let best
  for(const toggle of flip===undefined?[false,true]:[flip])for(const ratio of ratios)for(const origin of new Set([-1,0,1,Math.floor(P/3),Math.floor(n/3),Math.floor((n+1)/2)])){
    const p=plan(n,P,ratio,origin,{couple,flip:toggle})
    if(!best||p.cost<best.cost)best=p
  }
  return {...best,phases:retarget(best.phases,goal)}
}

export function chooseUpper(n,goal){
  const control=packet(n,goal),proposed=upper(n,goal)
  return proposed.cost<price(control)?proposed.phases:control
}
