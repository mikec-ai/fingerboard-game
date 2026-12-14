import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { challenge, sha256 } from './challenge.mjs'
import { catalogue, optimum, remaining, verify } from './vertex.mjs'
import { ordinal } from '../../mixed/ordinal.ts'
import { partition } from '../../mixed/partition.ts'
import { shortestAssigned, shortestIndex } from '../../lab/assigned.mjs'
import { mixedIndex } from '../../frontier/mixed.mjs'

// The three earlier claims can be audited without installing a challenger.
const challenger = process.argv.includes('--mixed') ? await import('../mixed.mjs') : null
const scanner = challenger ? await import('../scan.mjs') : null
const rows = challenge()
const input = sha256(rows)
assert.equal(input,'c9c8ac925130d4ca8d12cf3b237e59734ec541d2bf38cf05b5d13c8043d4c9d7')
const hash = createHash('sha256')
const totals = {geometries:rows.length, feasible:0, variable:0, fixed:0, solved:0,
  improved:0, interior:0, parents:0, parentYes:0, cuts:0, cutYes:0,
  pricedTies:0, mixedGain:0, fixedCuts:0}
const pairs = {queries:0, feasible:0, slower:0, conflict:0}
const byFamily = {}

function regressions() {
  const strip={gaps:Array(8).fill(1),signs:'M????VM'}
  // Same depth and surviving boundaries, different costs to finish.
  for (const [at,sense,cost] of [[7,'M',2],[6,'V',3]]) {
    const moves=[{at,left:false,sense},{at:4,left:false,sense:'M'}]
    assert.equal(remaining(strip,moves),cost)
    assert.throws(()=>verify(strip,moves),/Incomplete/)
    assert.throws(()=>remaining(strip,[{at,left:false,sense:sense==='M'?'V':'M'}]),/Conflicting/)
  }
  assert.equal(optimum(strip),4)
  assert.equal(optimum({...strip,signs:'M???V??'}),4)
  assert.equal(optimum({...strip,signs:'M???M??'}),3)
  assert.equal(optimum({gaps:[7],signs:''}),0)
  assert.equal(optimum({gaps:[4,1,4],signs:'??'}),Infinity)
  for (const gaps of [[1,0], [1.5,1], [Number.MAX_SAFE_INTEGER,1], [1,1,1]])
    assert.throws(()=>optimum({gaps,signs:'?'}))
  assert.throws(()=>optimum({gaps:[2,2],signs:'X'}))
}

const word = (w,n) => Array.from({length:n},(_,i)=>w & (1<<i) ? 'M' : 'V').join('')

// Reuse a single no-pin geometry schedule. Test membership of every full
// word against the partition, then replay every feasible word by selecting
// only the turn senses. The independent search supplies both extrema.
function allWords(gaps,records) {
  const n=gaps.length-1
  const free={gaps,signs:'?'.repeat(n)}
  const schedules=[ordinal(free)]
  const classes=partition(gaps)
  const count=records.filter(({min})=>min!==Infinity).length
  const feasible=count>0
  if (scanner) for (const left of [true,false]) {
    const common=scanner.schedule(free,left)
    assert.equal(common.exponent,feasible ? Math.log2(count) : null)
    schedules.push(common)
  }
  for (const common of schedules) assert.equal(common.foldable,feasible)
  assert.equal(Boolean(classes),feasible)
  if (feasible) {
    totals.feasible++
    if (records.some(({min,max})=>min<max)) totals.variable++
  }
  for (const [w,{min,max}] of records.entries()) {
    const signs=word(w,n), strip={gaps,signs}
    hash.update([Number.isFinite(min)?min:-1,max].join(',')+'\n')
    totals.fixed++
    const accepted=classes!==null && classes.root.slice(1).every((root,i)=>
      Number(signs[i]!==signs[root-1])===classes.parity[i+1])
    assert.equal(accepted,Number.isFinite(min),signs)
    const plan=shortestAssigned(strip)
    if (min===Infinity) {
      assert.equal(plan,null,signs)
      continue
    }
    assert.equal(plan.moves.length,min,signs)
    verify(strip,plan.moves)
    for (const common of schedules) {
      assert.equal(common.moves.length,max,signs)
      verify(strip,common.moves.map(({at,left})=>({at,left,sense:signs[at-1]})))
    }
    totals.solved++
    if (min<max) totals.improved++
    if (min>Math.ceil(Math.log2(n+1)) && min<max) totals.interior++
  }
}

function reference(records,signs,prices) {
  let min=Infinity, max=-1, words=0, cost=Infinity, ways=0
  matching: for (const [w,rec] of records.entries()) {
    if (rec.min===Infinity) continue
    let sum=0
    for (let i=0; i<signs.length; i++) {
      const m=Boolean(w & (1<<i))
      if (signs[i]!=='?' && (signs[i]==='M')!==m) continue matching
      sum+=prices[i][m ? 0 : 1]
    }
    words++
    min=Math.min(min,rec.min)
    max=Math.max(max,rec.max)
    if (sum<cost) { cost=sum; ways=1 }
    else if (sum===cost) ways++
  }
  return {min,max,words,cost,ways}
}

function blocker(cuts,l,r) {
  for (let x=r-1; x>=l; x--) for (let y=x+1; y<=r; y++)
    if (!cuts[x][y].words) return {l:x,r:y}
  return null
}

function checkMixed(piece,min) {
  if (!challenger) return
  const answer=challenger.shortestMixed(piece)
  assert.equal(answer.turns,min,JSON.stringify(piece))
  assert.equal(answer.moves.length,min===Infinity ? 0 : min)
  if (min!==Infinity) verify(piece,answer.moves)
}

// Separate post-freeze diagnostic. Try all ways to pin exactly two
// marks. Track the distinction between a forced extra turn and failure.
function twoPins(gaps,records) {
  const n=gaps.length-1
  const unrestricted=Math.min(...records.map(({min})=>min))
  for (let i=0; i<n; i++) for (let j=i+1; j<n; j++) {
    const best=Array(4).fill(Infinity)
    for (const [w,{min}] of records.entries()) {
      const k=(w>>i&1)+2*(w>>j&1)
      best[k]=Math.min(best[k],min)
    }
    for (const [k,min] of best.entries()) {
      const marks=Array(n).fill('?')
      marks[i]=k&1 ? 'M' : 'V'
      marks[j]=k&2 ? 'M' : 'V'
      checkMixed({gaps,signs:marks.join('')},min)
      pairs.queries++
      if (min!==Infinity) pairs.feasible++
      if (min>unrestricted) {
        if (min===Infinity) pairs.conflict++
        else pairs.slower++
      }
    }
  }
}

function checkParent({gaps,prices},signs,all) {
  const strip={gaps,signs}, n=gaps.length
  const frontier=mixedIndex(strip,{prices,counts:true})
  const fixed=signs.includes('?') ? null : shortestIndex(strip)
  const cuts=Array.from({length:n},()=>[])
  let count=0n
  // Shorter pieces first, so every contained failure is available before
  // we apply the canonical blocker ordering to a larger failed piece.
  for (let width=1; width<=n; width++) for (let l=0; l+width<=n; l++) {
    const r=l+width
    const piece={gaps:gaps.slice(l,r),signs:signs.slice(l,r-1)}
    const ref=reference(all[l][r],piece.signs,prices.slice(l,r-1))
    cuts[l][r]=ref
    const {min,max,words,cost,ways}=ref
    const ok=words>0
    hash.update([ok?min:-1,max,words,ok?cost:-1,ways].join(',')+'\n')
    assert.equal(frontier.possible(l,r),ok)
    assert.equal(frontier.exponent(l,r),ok ? Math.log2(words) : null)
    assert.deepEqual(frontier.optimum(l,r),ok ? {cost:BigInt(cost),exponent:Math.log2(ways)} : null)
    assert.deepEqual(frontier.blocker(l,r),ok ? null : blocker(cuts,l,r))
    if (fixed) {
      assert.equal(fixed.cost(l,r),min)
      const plan=fixed.plan(l,r)
      if (ok) {
        assert.equal(plan.moves.length,min)
        verify(piece,plan.moves.map(m=>({...m,at:m.at-l})))
      } else assert.equal(plan,null)
      totals.fixedCuts++
    }
    checkMixed(piece,min)
    if (scanner) for (const left of [true,false]) {
      const common=scanner.schedule(piece,left)
      assert.equal(common.foldable,ok)
      assert.equal(common.exponent,ok ? Math.log2(words) : null)
      assert.equal(common.moves.length,ok ? max : 0)
      if (ok) verify(piece,common.moves)
    }
    totals.cuts++
    if (ok) { count++; totals.cutYes++ }
    if (ways>1) totals.pricedTies++
  }
  assert.equal(frontier.count,count)
  const {min,max}=cuts[0][n]
  assert.equal(optimum(strip),min)
  const common=ordinal(strip)
  assert.equal(common.foldable,min!==Infinity)
  totals.parents++
  if (common.foldable) {
    assert.equal(common.moves.length,max)
    verify(strip,common.moves)
    totals.parentYes++
    if (signs.includes('?') && min<max) totals.mixedGain++
  }
}

regressions()
for (const row of rows) {
  const {gaps,words}=row, n=gaps.length
  const all=Array.from({length:n},()=>[])
  let parent
  try {
    // Fresh vertex search even for cuts in blocked or solvable parents.
    for (let l=0; l<n; l++) for (let r=l+1; r<=n; r++)
      all[l][r]=catalogue(gaps.slice(l,r))
    const before={...totals}
    allWords(gaps,all[0][n])
    twoPins(gaps,all[0][n])
    for (parent of words) checkParent(row,parent,all)
    const group=byFamily[row.family] ??= {fixed:0,solved:0,interior:0,parentYes:0,cutYes:0}
    for (const key of Object.keys(group)) group[key]+=totals[key]-before[key]
  } catch (cause) {
    throw new Error(JSON.stringify({row,parent}),{cause})
  }
}
const evidence=hash.digest('hex')
assert.equal(evidence,'f941226cec340e78b1a74533c0c1d355319413bc57965ca28c725d50d914a846')
assert.deepEqual(pairs,{queries:7360,feasible:5444,slower:276,conflict:76})
console.log({input,evidence,...totals,byFamily,pairs,challenger:Boolean(challenger)})
