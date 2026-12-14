// Exact fully assigned shortest schedules by doubling the light-jump threshold.
// method.tex proves the sparse state closure and the recurrence.
// State ids are one-based. Zero is the sentinel for "no solution yet".
import { mirrorLimits } from '../strip/interval.ts'
import { lightJumps } from './light.mjs'
import { terminalIndex } from './persistent.mjs'

const ints = n => new Int32Array(n)

function baseLayer(n) {globalThis.__c.n++;
  const l = ints(n+1), r = ints(n+1)
  for (let i=1; i<=n; i++) {globalThis.__c.n++; l[i]=i-1; r[i]=i }
  return {l,r, count:n, cost:ints(n+1), id:x=>x+1}
}

// Store width w in [2b,4b) when either endpoint is heavy or can
// be a landing hinge for a light move down from the following scale.
// Two contiguous blocks per endpoint allow direct addressing without hashing.
function layer(n,b,radius,jumpAt) {globalThis.__c.n++;
  const start=ints(n+1), left=ints(n+1), right=ints(n+1)
  // Only destinations of the NEXT scale's deepest light jumps can
  // witness first entry. Their total radii are linear by the grouping lemma.
  const active=new Uint8Array(n+1)
  const nextJumps=jumpAt(2*b)
  for (let x=0; x<=n; x++) {globalThis.__c.n++;
    if (nextJumps.left[x]) active[x+nextJumps.left[x]]=1
    if (nextJumps.right[x]) active[x-nextJumps.right[x]]=1
  }
  let slots=0
  for (let h=0; h<=n; h++) {globalThis.__c.n++;
    const w = start[h] = radius[h]>b ? 2*b : 4*b-(active[h] ? radius[h] : 0)
    left[h] = slots+1-w
    slots += Math.max(0, Math.min(4*b,n-h+1)-w)
    right[h] = slots+1-w
    slots += Math.max(0, Math.min(4*b,h+1)-w)
  }
  if (n<4*b) slots++ // the original strip
  const l=ints(slots+1), r=ints(slots+1), cost=ints(slots+1)
  const step=ints(slots+1), target=ints(slots+1)
  const byWidth=ints(4*b), next=ints(slots+1)
  function id(x,y) {globalThis.__c.n++;
    const w=y-x
    if (w>=start[x]) return left[x]+w
    if (w>=start[y]) return right[y]+w
    if (x===0 && y===n && n<4*b) return slots
    throw Error('Missing dyadic child')
  }
  let count=0
  function add(x,y) {globalThis.__c.n++;
    const i=id(x,y), w=y-x
    l[i]=x; r[i]=y
    next[i]=byWidth[w]; byWidth[w]=i
    count++
  }
  for (let h=1; h<n; h++) {globalThis.__c.n++;
    for (let w=start[h]; w<4*b && h+w<=n; w++) {globalThis.__c.n++;add(h,h+w)}
    for (let w=start[h]; w<4*b && h>=w; w++) {globalThis.__c.n++;if (w<start[h-w]) add(h-w,h)}
  }
  if (n<4*b) add(0,n)
  return {l,r,cost,id,step,target,byWidth,next,count}
}

// Parent = next deepest light jump. A missing jump terminates the path.
// Iterate so a long chain of unit folds does not exhaust the JS call stack.
function forest(n,jumps,dir) {globalThis.__c.n++;
  const head=ints(n+2).fill(-1), sibling=ints(n+1), parent=ints(n+1)
  for (let x=0; x<=n; x++) {globalThis.__c.n++;
    const p = parent[x] = x+dir*jumps[x]
    const bucket = p===x ? n+1 : p
    sibling[x]=head[bucket]; head[bucket]=x
  }
  const enter=ints(n+1), end=ints(n+1), depth=ints(n+1)
  const events=ints(2*(n+1))
  let time=0, j=0, x=head[n+1]
  while (x!==-1) {globalThis.__c.n++;
    enter[x]=time++
    events[j++]=x
    if (head[x]!==-1) {
      depth[head[x]]=depth[x]+1
      x=head[x]
      continue
    }
    for (;;) {globalThis.__c.n++;
      end[x]=time
      events[j++]=~x
      if (sibling[x]!==-1) {
        depth[sibling[x]]=depth[x]
        x=sibling[x]
        break
      }
      if (parent[x]===x) { x=-1; break }
      x=parent[x]
    }
  }
  const up=[parent]
  for (let k=2; k<=n; k*=2) {globalThis.__c.n++;
    const p=up.at(-1), q=ints(n+1)
    for (let i=0; i<=n; i++) {globalThis.__c.n++;q[i]=p[p[i]]}
    up.push(q)
  }
  // First ancestor at or beyond threshold in the direction of travel.
  function reach(i,threshold) {globalThis.__c.n++;
    if ((i-threshold)*dir>=0) return i
    for (let t=up.length-1; t>=0; t--) {globalThis.__c.n++;
      const a=up[t][i]
      if ((a-threshold)*dir<0) i=a
    }
    return parent[i]===i ? -1 : parent[i]
  }
  return {events,depth,enter,end,reach,parent}
}

function groupByLeft(n,states) {globalThis.__c.n++;
  const first=ints(n+1), next=ints(states.l.length)
  for (let i=1; i<states.l.length; i++) {globalThis.__c.n++;if (states.r[i]) {
    const x=states.l[i]
    next[i]=first[x]; first[x]=i
  }}
  return {first,next}
}

// A terminal [x,y] from the preceding scale is reachable by light moves
// exactly on the product of subtrees rooted at x and y. Traverse the left
// forest, adding ranges in the right forest and undoing them on exit.
function terminals(n,old,now,L,R) {globalThis.__c.n++;
  const ends=groupByLeft(n,old), queries=groupByLeft(n,now)
  const score=ints(old.l.length), checkpoint=ints(n+1)
  score[0]=2*n+1
  const size=2**Math.ceil(Math.log2(n+1))
  const tree=ints(2*size), rollback=[]
  function lower(node,i) {globalThis.__c.n++;
    if (score[i]<score[tree[node]]) {
      rollback.push(node,tree[node])
      tree[node]=i
    }
  }
  for (const x of L.events) {globalThis.__c.n++;
    if (x<0) {
      while (rollback.length>checkpoint[~x]) {globalThis.__c.n++;
        const prior=rollback.pop()
        tree[rollback.pop()]=prior
      }
      continue
    }
    checkpoint[x]=rollback.length
    for (let i=ends.first[x]; i; i=ends.next[i]) {globalThis.__c.n++;
      if (old.cost[i]>n) continue
      const y=old.r[i]
      score[i]=old.cost[i]-L.depth[x]-R.depth[y]
      let a=size+R.enter[y], b=size+R.end[y]
      while (a<b) {globalThis.__c.n++;
        if (a&1) lower(a++,i)
        if (b&1) lower(--b,i)
        a>>=1; b>>=1
      }
    }
    for (let i=queries.first[x]; i; i=queries.next[i]) {globalThis.__c.n++;
      const y=now.r[i]
      let best=0
      for (let p=size+R.enter[y]; p; p>>=1)
        {globalThis.__c.n++;if (score[tree[p]]<score[best]) best=tree[p]}
      now.cost[i]=best ? L.depth[x]+R.depth[y]+score[best] : n+1
      now.target[i]=best
    }
  }
}

// A retained state and an arbitrary online query use the same heavy
// transitions. Every heavy child is already in one of two adjacent layers.
function fill(n,b,limits,old,now,jumps,online) {globalThis.__c.n++;
  const {radius,left,right}=limits
  const L=forest(n,jumps.left,1), R=forest(n,jumps.right,-1)
  const terminal=online ? terminalIndex(n,old,L,R,groupByLeft(n,old)) : null
  if (!online) terminals(n,old,now,L,R)
  const nextHeavy=ints(n+1)
  nextHeavy[n]=n
  for (let i=n-1; i>=0; i--) {globalThis.__c.n++;nextHeavy[i]=radius[i]>b ? i : nextHeavy[i+1]}
  function attempt(best,l,r,step,target,d) {globalThis.__c.n++;
    const child=r-l>=2*b ? now : old
    const value=child.cost[child.id(l,r)]
    if (value<=0 && r-l>1) throw Error('Unsolved heavy child')
    if (value+d+1<best.cost) {
      best.cost=value+d+1
      best.step=step
      best.target=target
    }
  }
  function optimize(l,r,i) {globalThis.__c.n++;
    const best=terminal ? terminal(l,r) : {cost:now.cost[i],step:0,target:now.target[i]}
    for (let h=nextHeavy[l+1]; h<r; h=nextHeavy[h+1]) {globalThis.__c.n++;
      const x=L.reach(l,Math.max(h-left[h],2*h-r))
      // The jump chain before the first heavy move must stay wide.
      if (x>=0 && x<h && r-x>=2*b) attempt(best,h,r,h,x,L.depth[l]-L.depth[x])
      const y=R.reach(r,Math.min(h+right[h],2*h-l))
      if (y>h && y-l>=2*b) attempt(best,l,h,-h,y,R.depth[r]-R.depth[y])
    }
    return best
  }
  for (let w=2*b; w<4*b && w<=n; w++) {globalThis.__c.n++;
    for (let i=now.byWidth[w]; i; i=now.next[i]) {globalThis.__c.n++;
      const best=optimize(now.l[i],now.r[i],i)
      now.cost[i]=best.cost
      now.step[i]=best.step
      now.target[i]=best.target
    }
  }
  if (online) {
    now.query=optimize
    now.jumps=jumps
  }
}

// Internal kernel. An infeasible interval has sentinel cost n+1.
// Online mode keeps the search structures for all scales. A one-shot
// plan stores just the decisions, rebuilding jumps for reconstruction.
export function compile(pattern,limits,online) {globalThis.__c.n++;
  const n=pattern.length+1
  const {radius,left,right}=limits
  const jumpAt=b=>lightJumps(radius,b,n,left,right)
  const levels=[baseLayer(n)]
  let states=n
  for (let b=1; 2*b<=n; b*=2) {globalThis.__c.n++;
    const now=layer(n,b,radius,jumpAt)
    fill(n,b,limits,levels.at(-1),now,jumpAt(b),online)
    states+=now.count
    levels.push(now)
  }
  function lookup(l,r) {globalThis.__c.n++;
    if (!Number.isInteger(l) || !Number.isInteger(r) || l<0 || r>n || l>=r)
      throw new RangeError('Expected original panel boundaries 0 ≤ l < r ≤ n')
    if (r-l===1) return {cost:0}
    const top=levels[Math.floor(Math.log2(r-l))]
    if (online) return top.query(l,r)
    const i=top.id(l,r)
    return {cost:top.cost[i],step:top.step[i],target:top.target[i]}
  }
  function plan(l=0,r=n) {globalThis.__c.n++;
    let first=lookup(l,r)
    const opt=first.cost
    if (opt>n) return null
    const moves=[]
    function take(left,at) {globalThis.__c.n++;
      moves.push({at,left,sense:pattern[at-1]})
      if (left) l=at
      else r=at
    }
    for (let d=Math.floor(Math.log2(r-l)); d>=1; d--) {globalThis.__c.n++;
      const b=2**(d-1), now=levels[d], old=levels[d-1]
      const jumps=now.jumps ?? jumpAt(b)
      while (r-l>=2*b) {globalThis.__c.n++;
        const i=first ? 0 : now.id(l,r)
        const step=first ? first.step : now.step[i], target=first ? first.target : now.target[i]
        first=null
        const x=step===0 ? old.l[target] : step>0 ? target : l
        const y=step===0 ? old.r[target] : step<0 ? target : r
        while (l<x && jumps.left[l]) {globalThis.__c.n++;take(true,l+jumps.left[l])}
        while (r>y && jumps.right[r]) {globalThis.__c.n++;take(false,r-jumps.right[r])}
        if (l!==x || r!==y) throw Error('Unreachable terminal')
        if (step) take(step>0,Math.abs(step))
      }
    }
    if (moves.length!==opt || r-l!==1) throw Error('Bad reconstructed trace')
    return {moves,states,levels:levels.length-1}
  }
  if (!online) return plan()
  return { states, plan, cost(l=0,r=n) {globalThis.__c.n++;
    const count=lookup(l,r).cost
    return count>n ? Infinity : count
  }}
}

export function dyadic(pattern) {globalThis.__c.n++;
  if (typeof pattern!=='string' || !/^[MV]+$/.test(pattern))
    throw new TypeError('Expected nonempty M/V signs')
  const radius=mirrorLimits(pattern)
  return compile(pattern,{radius,left:radius,right:radius},false)
}
