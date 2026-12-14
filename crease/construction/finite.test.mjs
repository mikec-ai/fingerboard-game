// Study 014. A local obstruction to repairing a thin interior cluster.
// Works on an isolated finite strip as well as a subinterval of larger
// material. The phase may write either sign and may bend outside the slab.
// See Superbee crease/014/finite for the analytical proof and scope.

import assert from 'node:assert/strict'
import {test} from 'node:test'
import {replay} from './verify.mjs'

// I = [0,N], W = [a,b]. Count only sites strictly inside I.
// Determine the projected positions directly from the material vertices.
// The outer margins may also contain new creases on this turn.
function extend(x, h, writes, phase, choose) {
  const N = x.length-1
  const left = choose === 1
  const y = x.map(v => (left ? v < h : v > h) ? 2*h-v : v)
  const hits = []
  for (let j = 1; j < N; ++j) {
    if (x[j] !== h || x[j-1] === x[j+1]) continue
    assert.equal(writes[j], undefined)
    const dir = Math.sign(x[j+1]-x[j-1])
    if (hits.length) assert.equal(dir, -hits.at(-1).dir)
    hits.push({j,dir})
  }
  assert.ok(hits.length)
  const turn = {h,left,sense:'M'}
  return {y,hits,phase:[...phase,turn]}
}

// The maximal all-correct surplus in W occurs when every turn's sense
// separately maximizes its own contribution. We still enumerate all signs
// here and independently verify the individual hypotheses.
function audit(N,a,b,writes,phase,stats) {
  const k = phase.length
  const w = b-a
  const margin = Math.min(a,N-b)
  const charged = writes.filter(Boolean)
  const first = charged.filter(t => a<=t.j && t.j<=b)
  if (first.length < 2) return
  for (let bits=0; bits<2**k; ++bits) {
    // Uniform M. The orientation of an alternating target is constant on
    // every turn by parity, so all possible success masks are the same.
    let B=0, A=0
    for (const {j,dir,t} of charged) {
      if (dir === (bits>>t & 1 ? -1 : 1)) A+=Number(a<=j&&j<=b)
      else B++
    }
    assert.ok(charged.length <= 2*B+k)
    stats.candidates++
    if (margin > w*(2*B+k+1)) {
      stats.qualified++
      assert.ok(A <= B+1)
      if (A === B+1) stats.tight++
    } else if (A>B+1) {
      stats.excludedFailures++
    }
  }
}

function enumerate(N,hCount,hCandidates,inspect) {
  const x = Array.from({length:N+1},(_,i)=>i)
  function visit(pos,writes,phase) {
    if (phase.length === hCount) return
    const lo = Math.min(...pos), hi = Math.max(...pos)
    for (const h of hCandidates(lo,hi,phase.length)) {
      if (h<=lo || h>=hi) continue
      // Both sides modulo reflection, with a deterministic mixture of
      // world sides to exercise the direction convention.
      const {y,hits,phase:next} = extend(pos,h,writes,phase,(h+phase.length)&1)
      const updated=writes.slice()
      for(const hit of hits) updated[hit.j]={...hit,t:phase.length}
      inspect(updated,next)
      visit(y,updated,next)
    }
  }
  visit(x,[],[])
}

test('local balance needs a margin, and bending extra sites changes the problem',()=>{
  const turns = [1,2].map(h=>({h,left:true,sense:'M'}))
  assert.equal(replay(2,[turns],{finite:true}).word,'MM')
  assert.throws(()=>replay(2,[turns]),e=>e.code==='EXTERIOR')
  const literal = [2,3].map(h=>({h,left:true,sense:'M'}))
  assert.equal(replay(7,[literal],{finite:true}).word,'VMM????')
  const full = Array.from({length:7},(_,i)=>({h:i+1,left:true,sense:'M'}))
  assert.equal(replay(7,[full],{finite:true}).word,'MMMMMMM')
})

test('one-phase margin inequality across extreme and interior hinges',()=>{
  const stats = {candidates:0, qualified:0, tight:0, excludedFailures:0}
  // All effective hinge histories through 3 turns per width and all
  // interior windows with widths 1 or 2. Include the violating small cases.
  for(let N=3;N<=14;++N) {
    enumerate(N,3,(lo,hi)=>Array.from({length:hi-lo-1},(_,i)=>lo+i+1),(writes,phase)=>{
      for(let a=1;a<N;++a) for(let w=1;w<=2&&a+w<N;++w) audit(N,a,a+w,writes,phase,stats)
    })
  }
  // Larger padded domains allow non-vacuous cases with many prior bends.
  // Representative turns only. The sign enumeration is exhaustive.
  for(const N of [128,512]) {
    const c=N/2
    enumerate(N,5,(lo,hi,t)=>!t?[c-3,c,c+2]:
      [lo+1,lo+2,lo+4,hi-1,hi-2,hi-4].filter((h,i,L)=>L.indexOf(h)===i),
      (writes,phase)=>audit(N,c-3,c+3,writes,phase,stats))
  }
  assert.ok(stats.qualified && stats.tight && stats.excludedFailures)
  console.log('One-phase margin tests',stats)
})

test('nested-window asymptotic constants at large symbolic widths',()=>{
  // n=2^m-1 sites. Width 2^i slabs, power-ladder errors around each
  // center. A schedule above m^3 turns already meets the lower bound.
  for (const m of [4096,8192,16384]) {
    const i=Math.ceil(m/3)
    const b=Math.floor(i/2)
    const t=Math.floor(Math.log2(b+1))
    const log2span=Math.log2(4*m**3)*t+(b+2)
    assert.ok(log2span<i)
    // At least 2^(m/2-1) separate slabs. A short phase has <m/4 turns.
    assert.ok(3*Math.log2(m)+m/4<m/2-1)
  }
})

// Reduce an isolated material interval by end folds and legal crimps.
// This checks the selective extension for uniform targets only. With odd
// crimp distances the two correct writes of a pleat can cancel instead.
function reducible(gaps,signs) {
  if(signs.length<=1) return true
  if(gaps[0]<=gaps[1] && reducible(gaps.slice(1),signs.slice(1))) return true
  if(gaps.at(-1)<=gaps.at(-2) && reducible(gaps.slice(0,-1),signs.slice(0,-1))) return true
  for(let i=0; i+1<signs.length; ++i) {
    const [a,b,c]=gaps.slice(i,i+3)
    if(signs[i]===signs[i+1] || a<b || c<b) continue
    const g=gaps.toSpliced(i,3,a+c-b)
    if(reducible(g,signs.toSpliced(i,2))) return true
  }
  return false
}

test('uniform selective extension charges all but one mark to opposite signs',()=>{
  for(let w=1;w<=6;++w) {
    // A central run with optionally one additional mark in each margin.
    const candidates=[-w-1,...Array.from({length:w+1},(_,j)=>j),2*w+1]
    for(let mask=0;mask<3**candidates.length;++mask) {
      let bits=mask, B=0, A=0
      const sites=[-2*w-2], signs=[]
      for (const j of candidates) {
        const digit=bits%3
        bits=(bits-digit)/3
        if(!digit) continue
        sites.push(j)
        signs.push(digit)
        if(digit===2) ++B
        else if(0<=j&&j<=w) ++A
      }
      if(A<=B+1) continue
      sites.push(3*w+2)
      const gaps=sites.slice(1).map((j,i)=>j-sites[i])
      assert.equal(reducible(gaps,signs),false)
    }
  }
  assert.equal(reducible([20,1,20],[1,2]),true)
  assert.equal(reducible([20,1,20],[1,1]),false)
})
