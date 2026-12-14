// Study 012. A budget b at width n permits only flaps of size
// max(1,n-2^(b-1)) ... floor(n/2). The child deficit is at most
// floor((2^b-n)/2). Width means panels, not physical distance.
import { validateOrdered } from '../mixed/model.ts'
import { fits, radii } from '../mixed/linear.ts'
import { project, shortestMixed } from '../review/mixed.mjs'
import { scan } from '../review/scan.mjs'

function counters() {
  return {budgets:0, trials:0, mirrors:0, forced:0, conflicts:0, fallback:false}
}

// The search changes '?' slots only. Roll back precisely those writes,
// including writes from a partial projection that encountered a conflict.
function transfer(pins, log, h, left, k) {
  const step=left ? 1 : -1
  for(let d=1; d<k; d++){
    const moving=pins[h-step*d-1]
    if(moving==='?') continue
    const j=h+step*d-1
    if(pins[j]===moving) return false
    if(pins[j]==='?'){
      log.push(j)
      pins[j]=moving==='M' ? 'V' : 'M'
    }
  }
  return true
}

function setup({gaps,signs},method,stats) {
  if(method!=='plain' && method!=='rollback') throw new RangeError('Unknown projection method')
  const plain=method==='plain', radius=radii(gaps)
  const pins=plain ? null : [...signs], log=[]
  const frame=(l,r,b,word,base)=>({
    l,r,b,word,base,k:Math.floor((r-l)/2),side:0,
    // JS arrays are shorter than 2^32. Avoid large powers and signed shifts.
    floor:b>32 ? 1 : Math.max(1,r-l-2**(b-1))
  })

  // Explicit DFS frames avoid using the JS call stack. At equal panel
  // counts only the physically shorter end can move. If both fit, keep
  // the left one. The other survivor is the reflected, sign-flipped copy.
  return function run(budget) {
    stats.budgets++
    const moves=[]
    if(gaps.length===1) return moves
    if(budget<Math.ceil(Math.log2(gaps.length))) return null
    const stack=[frame(0,gaps.length,budget,signs,0)]
    while(stack.length){
      const f=stack.at(-1)
      const {l,r,b,word,base,k}=f, n=r-l
      if(k<f.floor){
        while(log.length>base) pins[log.pop()]='?'
        stack.pop()
        moves.pop()
        continue
      }
      const balanced=2*k===n
      const left=balanced ? gaps[l]<=gaps[r-1] : f.side===0
      if(balanced || f.side===1) { f.k--; f.side=0 }
      else f.side=1
      const h=left?l+k:r-k
      stats.trials++
      if(balanced && k===f.floor) stats.forced++
      if(!fits(gaps,radius,h,left,k,n-k)) continue
      stats.mirrors++
      const saved=log.length
      let child
      if(plain){
        const p=project(word,h-l,left)
        if(!p){stats.conflicts++;continue}
        child=p.signs
      }else if(!transfer(pins,log,h,left,k)){
        while(log.length>saved) pins[log.pop()]='?'
        stats.conflicts++
        continue
      }
      const sense=(plain?word[h-l-1]:pins[h-1])==='V'?'V':'M'
      moves.push({at:h,left,sense})
      if(n-k===1) return moves
      stack.push(frame(left?h:l,left?r:h,b-1,child,saved))
    }
    return null
  }
}

export function within(strip,budget,{method='rollback'}={}) {
  validateOrdered(strip)
  if(!Number.isSafeInteger(budget) || budget<0) throw new RangeError('Expected a nonnegative safe budget')
  const stats=counters()
  const moves=setup(strip,method,stats)(budget)
  return {found:moves!==null,moves:moves??[],stats}
}

// Iterative deepening proves optimality. For loose budgets, repeated
// shape enumeration can be costly. The default switches to the general
// exact memo solver after a failed width budget if the next slack > 64.
// Disable that policy to use the parameterized algorithm at every depth.
export function shortest(strip,{method='rollback',fallback=true}={}) {
  validateOrdered(strip)
  const stats=counters(), n=strip.gaps.length
  const run=setup(strip,method,stats)
  const start=Math.ceil(Math.log2(n))
  for(let budget=start; ;budget++){
    const moves=run(budget)
    if(moves) return {turns:moves.length,moves,stats}
    if(budget===start){
      // Detect impossible strips and get a constructive ceiling before
      // considering a looser deadline. The scan consumes a writable copy.
      const plan=[]
      if(scan(strip.gaps,[...strip.signs],m=>plan.push(m))===null)
        return {turns:Infinity,moves:[],stats}
      if(plan.length===budget+1) return {turns:plan.length,moves:plan,stats}
    }
    if(fallback && 2**(budget+1)-n>64){
      stats.fallback=true
      const answer=shortestMixed(strip)
      return {...answer,stats:{...stats,memo:answer.stats}}
    }
  }
}
