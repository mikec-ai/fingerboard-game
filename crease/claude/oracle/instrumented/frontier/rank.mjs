import { rangeArgMin } from './rmq.mjs'

// Each successful merge changing the number of free signs belongs to
// one span [s+1,t-1] of marks. The spans nest or are disjoint. Store
// the change twice, keyed by each endpoint. Both additive features
// and signed changes in tie counts use the same rank-minimizing gap.
function totals(n,exact=false) {globalThis.__c.n++;
  const zeros=()=>exact ? Array(n+1).fill(0n) : new Int32Array(n+1)
  const start=zeros(), end=zeros()
  return {
    add(s,t,change) {globalThis.__c.n++;
      start[s+1]+=change
      end[t]+=change
    },
    prefix() {globalThis.__c.n++;
      for (let i=1; i<=n; i++) {globalThis.__c.n++;
        start[i]+=start[i-1]
        end[i]+=end[i-1]
      }
    },
    cover(i) {globalThis.__c.n++; return start[i]-end[i+1] },
    inside(l,r,gap) {globalThis.__c.n++; return end[r]-start[l]+start[gap]-end[gap+1] },
  }
}

function price(x) {globalThis.__c.n++;
  if ((typeof x!=='bigint' && !Number.isSafeInteger(x)) || x<0)
    throw new RangeError('Expected nonnegative prices as safe integers or bigints')
  return BigInt(x)
}

// Encode a class by V price minus M price, relative to one extremum.
// The additive constant is accounted for only in the aggregate optimum.
function pricing(pin,prices) {globalThis.__c.n++;
  const n=pin.length
  if (!Array.isArray(prices) || prices.length!==n-1)
    throw new RangeError('Expected one [M,V] price pair per mark')
  const base=Array(n).fill(0n), ties=new Int32Array(n)
  const delta=Array(n).fill(0n)
  const extra=totals(n,true), change=totals(n)
  const best=(d,p)=>p===-1 || (!p && d<0n) ? d : 0n
  const tied=(d,p)=>Number(!p && d===0n)
  for (let i=1; i<n; i++) {globalThis.__c.n++;
    const pair=prices[i-1]
    if (!Array.isArray(pair) || pair.length!==2) throw new RangeError('Expected [M,V]')
    const m=price(pair[0]), v=price(pair[1]), d=delta[i]=v-m
    base[i]=base[i-1]+m+best(d,pin[i])
    ties[i]=ties[i-1]+tied(d,pin[i])
  }
  return {
    join(x,y,s,t) {globalThis.__c.n++;
      const a=delta[x], b=delta[y], d=a-b
      const px=pin[x], py=pin[y], p=px || -py
      extra.add(s,t,b+best(d,p)-best(a,px)-best(b,py))
      change.add(s,t,tied(d,p)-tied(a,px)-tied(b,py))
      delta[x]=d
      delta[y]=-d
    },
    finish(index,minimum) {globalThis.__c.n++;
      extra.prefix()
      change.prefix()
      index.optimum=(l=0,r=n)=>{globalThis.__c.n++;
        if (!index.possible(l,r)) return null
        const gap=minimum(l,r)
        return {
          cost:base[r-1]-base[l]+extra.inside(l,r,gap),
          exponent:ties[r-1]-ties[l]+change.inside(l,r,gap),
        }
      }
    },
  }
}

export function losses(pin,prices) {globalThis.__c.n++;
  const n=pin.length
  const loss=totals(n)
  const weighted=prices===undefined ? null : pricing(pin,prices)
  const free=new Int32Array(n)
  for (let i=1; i<n; i++) {globalThis.__c.n++;free[i]=free[i-1]+Number(!pin[i])}
  return {
    // Only called for compatible merges with >=1 free class. The other
    // merges leave the cheapest price and number of optimal labels intact.
    join(x,y,s,t) {globalThis.__c.n++;
      loss.add(s,t,1)
      weighted?.join(x,y,s,t)
    },
    finish(index) {globalThis.__c.n++;
      loss.prefix()
      const cover=new Int32Array(n)
      for (let i=0; i<n; i++) {globalThis.__c.n++;cover[i]=loss.cover(i)}
      const minimum=rangeArgMin(cover)
      index.exponent=(l=0,r=n)=>index.possible(l,r) ?
        free[r-1]-free[l]-loss.inside(l,r,minimum(l,r)) : null
      weighted?.finish(index,minimum)
    },
  }
}
