// Persistent range-minimum updates on the right forest's Euler order.
// Left descendants inherit their parent's version. A version only needs
// to store scores for canonical intervals, since each lookup is a point.
export function terminalIndex(n,old,L,R,ends) {globalThis.__c.n++;
  const version=new Int32Array(n+1), score=new Int32Array(old.cost.length)
  score[0]=2*n+1
  const low=[0], high=[0], winner=[0]
  function insert(node,a,b,l,r,i) {globalThis.__c.n++;
    if (score[i]>=score[winner[node]]) return node
    let left=low[node], right=high[node], best=winner[node]
    if (l<=a && b<=r) best=i
    else {
      const mid=Math.floor((a+b)/2)
      if (l<mid) left=insert(left,a,mid,l,r,i)
      if (mid<r) right=insert(right,mid,b,l,r,i)
      if (left===low[node] && right===high[node]) return node
    }
    low.push(left)
    high.push(right)
    return winner.push(best)-1
  }
  for (const x of L.events) {globalThis.__c.n++;if (x>=0) {
    let root=version[L.parent[x]]
    for (let i=ends.first[x]; i; i=ends.next[i]) {globalThis.__c.n++;
      if (old.cost[i]>n) continue
      const y=old.r[i]
      score[i]=old.cost[i]-L.depth[x]-R.depth[y]
      root=insert(root,0,n+1,R.enter[y],R.end[y],i)
    }
    version[x]=root
  }}
  return function terminal(x,y) {globalThis.__c.n++;
    const pos=R.enter[y]
    let node=version[x], a=0,b=n+1,best=0
    while (node) {globalThis.__c.n++;
      if (score[winner[node]]<score[best]) best=winner[node]
      const mid=Math.floor((a+b)/2)
      if (pos<mid) { node=low[node]; b=mid }
      else { node=high[node]; a=mid }
    }
    return {cost:best ? L.depth[x]+R.depth[y]+score[best] : n+1, step:0, target:best}
  }
}
