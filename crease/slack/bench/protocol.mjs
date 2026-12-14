import assert from 'node:assert/strict'
import { shortest } from '../search.mjs'
import { shortestMixed, project } from '../../review/mixed.mjs'
import { replay } from '../../mixed/oracle.mjs'
import { optimum } from '../../review/oracle/vertex.mjs'
import { fingerprint } from './corpus.mjs'

export const inputs='6f62006f6382c250d677737ef9929cb2ebc9dfedeefba2673c18652fdc129386'
export const frozen=()=>assert.equal(fingerprint(),inputs,'Study 012 workload changed')

function makeMoves({signs},sizes,left) {
  const moves=[]
  let s=signs, l=0
  for(const k of sizes) {
    const h=left?k:s.length+1-k
    const child=project(s,h,left)
    if(!child) return null
    moves.push({at:l+h,left,sense:s[h-1]==='V'?'V':'M'})
    if(left) l+=k
    s=child.signs
  }
  return s.length ? null : moves
}

// Unit panels only. Hit the panel-count lower bound with rounded halves.
// An extra diagnostic (outside timers) tries an initial peel to a power.
export function halves(strip,toPower=false) {
  const sizes=[]
  let n=strip.gaps.length
  if(toPower && n>=2) {
    const child=2**(Math.ceil(Math.log2(n))-1)
    sizes.push(n-child)
    n=child
  }
  while(n>=2) {
    const k=Math.floor(n/2)
    sizes.push(k)
    n-=k
  }
  return makeMoves(strip,sizes,true) ?? makeMoves(strip,sizes,false)
}

function cheap(strip) {
  const {gaps:g,signs:s}=strip
  for(let i=1;i<g.length-1;i++)
    if(g[i]<g[i-1] && g[i]<g[i+1])
      return {turns:Infinity,moves:[],stats:{probe:'valley'}}
  if(!g.every(w=>w===1)) return null
  if(!s.includes('?') && s.slice(0,-2)===s.slice(2)) {
    const moves=Array.from(s,(sense,i)=>({at:i+1,left:true,sense}))
    return {turns:moves.length,moves,stats:{probe:'ends'}}
  }
  const moves=halves(strip)
  return moves ? {turns:moves.length,moves,stats:{probe:'halves'}} : null
}

const solvers={
  previous:shortestMixed,
  plain:strip=>shortest(strip,{method:'plain'}),
  rollback:shortest
}

// The timed path includes construction and full independent vertex replay.
export function solve(strip,method) {
  const result=cheap(strip) ?? solvers[method](strip)
  const {turns,moves}=result
  if(turns!==Infinity && turns!==moves.length) throw Error('Wrong turn count')
  if(turns===Infinity && moves.length!==0) throw Error('Moves on rejection')
  replay(strip,{moves,foldable:turns!==Infinity})
  return result
}

// The optimum is independent of all three measured routines. A planted
// script supplies an upper bound, and only the width argument is needed
// for the lower bound. Use vertex recursion for all small controls.
export function reference(c) {
  const {strip,group,sizes,reflect}=c, n=strip.gaps.length
  const pins=strip.signs.replaceAll('?','').length
  const lower=Math.ceil(Math.log2(n))
  const power=strip.gaps.every(w=>w===1) ? halves(strip,true) : null
  if(power) {
    replay(strip,{moves:power,foldable:true})
    assert.equal(power.length,lower)
  }
  let turns
  if(group==='control') {
    if(c.id==='all-free') {
      assert.ok(power)
      turns=lower
    } else turns=optimum(strip)
  } else {
    const moves=makeMoves(strip,sizes,!reflect)
    assert.ok(moves)
    replay(strip,{moves,foldable:true})
    assert.equal(moves.length,lower)
    turns=lower
    // Either retained half after the midpoint must allow neither
    // of the next two rounded choices.
    for (const left of [true,false]) {
      const p=project(strip.signs,n/2,left)
      assert.ok(p)
      const k=Math.floor(n/4)
      assert.equal(project(p.signs,k,true),null)
      assert.equal(project(p.signs,n/2-k,false),null)
    }
    assert.equal(Boolean(power),group!=='distributed' && group!=='extended')
  }
  return {id:c.id,group,n,pins,turns:turns===Infinity?null:turns,
    probe:cheap(strip)?.stats.probe ?? null,power:Boolean(power)}
}

export function spread(ms) {
  const s=ms.toSorted((a,b)=>a-b)
  return [s[1],s[3],s[5]]
}
