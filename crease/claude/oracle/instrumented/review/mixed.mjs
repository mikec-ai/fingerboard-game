// Exact experimental mixed optimizer. The general state bound is exponential.
// Memory retains one best outgoing hinge per distinct residual state.
// The key stores no hidden choices about the free signs.
import { validateOrdered } from '../mixed/model.ts'
import { fits, radii } from '../mixed/linear.ts'
import { spanBound, capacityBound } from './explore/span.mjs'

const flip=c=>c==='M'?'V':'M'

// The stationary marks keep their orientation. A requested moving sign
// can only impose its opposite on a unique surviving mark. No obligation
// is necessary for a free moving mark. h is local and 1-based.
export function project(s,h,left) {globalThis.__c.n++;
  const out=Array.from(left?s.slice(h):s.slice(0,h-1))
  const k=left ? h : s.length+1-h
  let added=0
  for(let d=1;d<k;d++) {globalThis.__c.n++;
    const c=s[h-1+(left?-d:d)]
    if(c==='?') continue
    const j=left?d-1:h-1-d
    if(c===out[j]) return null
    if(out[j]==='?') {out[j]=flip(c);added++}
  }
  return {signs:out.join(''),added}
}

// Every geometry script consists of independent choices of sense at
// its turns. Each turn bends only marks of one original index parity.
// Complement either parity freely. A sole pin of its parity can always
// be met by choosing the corresponding turn sense on replay.
export function canonical(s) {globalThis.__c.n++;
  const a=[...s]
  for(let p=0;p<2;p++) {globalThis.__c.n++;
    let first=-1, count=0
    for(let i=p;i<a.length;i+=2) {globalThis.__c.n++;if(a[i]!=='?') {
      if(first<0) first=i
      count++
      if(s[first]==='V') a[i]=flip(a[i])
    }}
    if(count===1) a[first]='?'
  }
  return a.join('')
}

// Can a deeper same-end child use every script obtainable by restricting
// this shallower child? Compare signs only after aligning surviving marks.
// An independent parity flip does not change the existence of a script.
function weaker(deep,shallow,left) {globalThis.__c.n++;
  const shift=left ? shallow.length-deep.length : 0
  let even=0, odd=0
  for(let i=0;i<deep.length;i++) {globalThis.__c.n++;if(deep[i]!=='?') {
    const other=shallow[shift+i]
    if(other==='?') return false
    const relation=deep[i]===other ? 1 : -1
    if(i%2) {if(odd && odd!==relation) return false;odd=relation}
    else {if(even && even!==relation) return false;even=relation}
  }}
  return true
}

const widthBound=s=>Math.ceil(Math.log2(s.length+1))
const bounds={width:widthBound,span:s=>Math.max(widthBound(s),spanBound(s)),capacity:capacityBound}

export function shortestMixed(strip,{quotient=true,dominance=true,bound='capacity'}={}) {globalThis.__c.n++;
  validateOrdered(strip)
  if(!Object.hasOwn(bounds,bound)) throw new RangeError('Unknown objective bound')
  const lower=bounds[bound]
  const {gaps,signs}=strip, radius=radii(gaps)
  const stats={states:0,hits:0,dominated:0,pruned:0,certified:0}
  const cache=new Map()
  const stateKey=(l,s)=>l+'|'+(quotient?canonical(s):s)

  function solve(l,s) {globalThis.__c.n++;
    if(!s.length) return {turns:0}
    const key=stateKey(l,s), known=cache.get(key)
    if(known) {stats.hits++;return known}
    stats.states++
    const w=s.length+1, target=lower(s)
    let best={turns:Infinity}
    const seen=[[],[]], closed=[false,false]
    // Each end is scanned deepest first. After a child adds no pin,
    // its interval is a restriction of all shallower same-end children.
    search: for(let k=Math.floor(w/2);k>=1;k--) {globalThis.__c.n++;
      for(let side=0;side<2;side++) {globalThis.__c.n++;
        if(closed[side]) continue
        const left=side===0, h=left?k:w-k
        if(!fits(gaps,radius,l+h,left,k,w-k)) continue
        const child=project(s,h,left)
        if(!child) continue
        const t=child.signs
        if(dominance) {
          if(!child.added) closed[side]=true
          if(seen[side].some(deep=>weaker(deep,t,left))) {stats.dominated++;continue}
          seen[side].push(t)
        }
        if(best.turns!==Infinity && 1+lower(t)>=best.turns) {stats.pruned++;continue}
        const turns=1+solve(l+(left?k:0),t).turns
        if(turns<best.turns) best={turns,h,left}
        if(turns===target) {stats.certified++;break search}
      }
      if(closed[0] && closed[1]) break
    }
    cache.set(key,best)
    return best
  }
  const {turns}=solve(0,signs)
  const moves=[]
  // Re-project the original pins. A cached geometry choice transfers
  // between equivalent words, but its world sense need not transfer.
  if(Number.isFinite(turns)) {
    let l=0, s=signs
    while(s.length) {globalThis.__c.n++;
      const {h,left}=cache.get(stateKey(l,s))
      const child=project(s,h,left)
      if(!child) throw Error('Incompatible memoized geometry')
      moves.push({at:l+h,left,sense:s[h-1]==='V'?'V':'M'})
      if(left) l+=h
      s=child.signs
    }
    if(moves.length!==turns) throw Error('Inconsistent continuation cost')
  }
  return {turns,moves,stats}
}
