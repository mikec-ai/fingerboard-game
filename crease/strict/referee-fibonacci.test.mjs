// Independent audit of the irrational-window argument. Enumerate the
// translated copies of actual terminal writes. Neither a proposed planner
// nor its checker supplies the stages, carrier shapes or rotation test.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { replay } from '../construction/verify.mjs'

const F = [0,1]
while (F.length<32) F.push(F.at(-1)+F.at(-2))
const flip = sign => sign==='M'?'V':'M'
const turn = h => ({h,left:true,sense:'M'})
const stats = {lengths:0,stages:0,copies:0,terminal:0,clipped:0,armlabels:[0,0],old:0,first:0,singleFailures:0}

// Sign of a+b*phi via squaring only. All operands stay exact on this
// corpus. The floating approximation only proposes a nearest integer,
// whose two endpoints are explicitly checked by the integer predicate.
function sign(a,b){
  const u = 2*a+b
  if(!Number.isSafeInteger(u*u+5*b*b))throw new Error('out of exact range')
  if(!u || !b || u*b>0)return Math.sign(u+b)
  return Math.sign(u)*Math.sign(u*u-5*b*b)
}
function window(i,n){
  const rows = new Int8Array(n+1)
  const parity = i%2===0 ? 1 : -1
  for(let x=1;x<=n;x++){
    const a=-Math.round(1.61803398875*x)
    assert.ok(sign(2*a+1,2*x)>0&&sign(2*a-1,2*x)<0)
    const s = sign(a,x)
    // phi^-i = (-1)^i (F_(i+1) - F_i phi)
    const compare = k => sign(s*a-k*parity*F[i+1],s*x+k*parity*F[i])
    rows[x]=s*(compare(4)<0?1:compare(49)<=0?2:compare(56)<=0?3:4)
  }
  return rows
}

function shape(i,m){
  const gaps = []
  for(let j=m;j>=i;j-=2)gaps.push(2*F[j],F[j+1])
  const D = gaps.reduce((sum,d) => sum+d,0)
  assert.equal(D,F[m+3]+F[m+1]-F[i+1]-F[i-1])
  const g=F[i+1],d=F[i-8],margin=g+2*d
  return {i,m,gaps,D,g,d,margin,width:2*(D+margin)+1}
}

// Every left-turn itinerary is translation equivariant. Replay once
// per prefix at the tightest permitted guard, then translate all writes.
const templates = new Map()
function direct({i,m,gaps,D,g,d}){
  const key=i+','+m
  if(templates.has(key))return templates.get(key)
  const H=1+D+d
  const hits=new Set(), final=new Set(), copies=[]
  let h=H
  const phase=[turn(H)]
  for(let p=0;p<=gaps.length;p++){
    if(p)phase.push(turn(h+=gaps[p-1]))
    if(p<gaps.length-1)continue
    const {trace}=replay(2*H-1,[[...phase,turn(h+d)]],{trace:true,effective:true})
    for(const {h:y,before} of trace){
      for(let k=1;k<before.length-1;k++)if(before[k]===y){
        assert.notEqual(before[k-1],before[k+1])
      }
    }
    if(p===gaps.length) {
      const before = trace.at(-3).before
      const previous = trace.slice(0,-3).flatMap(t => t.sites).sort((a,b)=>a-b)
      const oldHeights = previous.map(x => before[x]-trace.at(-4).h)
      const f=F[i]
      for(const value of oldHeights)assert.ok([0,f,g,2*g,f+2*g].includes(value))
      for(let j=1;j<oldHeights.length;j++){
        const lo = Math.min(oldHeights[j-1],oldHeights[j])
        const hi = Math.max(oldHeights[j-1],oldHeights[j])
        assert.ok([2*f-g,2*f,2*f+g].some(t => lo<t && t<hi))
      }
      for(const x of trace.at(-2).sites)final.add(x-H)
    }
    const last=trace.at(-1), fresh=trace.at(-2).sites
    const expected=[]
    for(const x of fresh){
      hits.add(x-H)
      expected.push(x-d,x+d)
      assert.equal(last.word[x-d-1],'V')
      assert.equal(last.word[x+d-1],'M')
    }
    assert.deepEqual(last.sites,expected)
    copies.push({p,prep:trace.slice(0,-1).flatMap(t => t.sites).map(x => x-H),
      arms:last.sites.map(x => [x-H,last.word[x-1]])})
  }
  const sorted = [...hits].sort((a,b)=>a-b)
  assert.equal(sorted[0],-D)
  assert.equal(sorted.at(-1),D)
  let index=0
  for(let x=-D;x<=D;x++){
    while(sorted[index]<x-g)index++
    assert.ok(Math.abs(sorted[index]-x)<=g)
  }
  // The single-prefix shortcut does not guarantee the same covering radius.
  const last = [...final].sort((a,b)=>a-b)
  if (last.some((x,i) => i && x-last[i-1]>2*g+1))stats.singleFailures++
  templates.set(key,copies)
  return copies
}

function check(n){
  stats.lengths++
  let target=window(9,n)
  assert.ok(target.every(v=>Math.abs(v)<=3))
  for(let i=10;;i++){
    const old=window(i,n)
    const selected=new Set()
    let row=shape(i,i)
    if(row.width>n){
      for(let x=1;x<=n;x++)if(Math.abs(target[x])<=3)stats.terminal++
      return
    }
    while(shape(i,row.m+2).width<=n)row=shape(i,row.m+2)
    const {m,D,g,d,margin}=row
    const copies=direct(row)
    assert.ok(n<=10*D)
    const wants = Math.sign(old[d])
    const last=n-D-margin
    let anchors=0
    for(let center=1+D+margin;;center=Math.min(last,center+2*D)){
      anchors++
      for(let H=center-g-d;H<=center+g+d;H++){
        if(Math.abs(old[H])!==2||selected.has(H))continue
        selected.add(H)
      }
      if(center===last)break
    }
    assert.ok(anchors<=5)
    const reached=new Set()
    for(const H of selected)for(const {p,prep,arms} of copies){
      assert.ok(H-D-d>=1&&H+D+d<=n)
      const rising=Math.sign(old[H])===wants
      for(const t of prep)assert.ok(Math.abs(old[H+t])<=3)
      for(const [t,s] of arms){
        if((rising?s:flip(s))==='M')reached.add(H+t)
        else assert.ok(Math.abs(old[H+t])<=3)
      }
      stats.armlabels[Number(rising)]++
      if(p<row.gaps.length)stats.first++
      if(m>=i+6)stats.old++
      stats.copies++
    }
    for(let x=1;x<=n;x++){
      if(Math.abs(target[x])>3||Math.abs(old[x])<=3)continue
      if(x<=margin||x>n-margin){stats.clipped++;continue}
      assert.ok(reached.has(x),'Missing gain at '+[n,i,x])
    }
    stats.stages++
    target=old
  }
}

test('Fibonacci windows, guards, opposite arms and all translated gains',()=>{
  for(const n of [1,89,377,4095,8192,12345,21903])check(n)
  for(const [i,m] of [[10,10],[10,12],[11,15],[10,16],[10,18]]){
    const {width}=shape(i,m)
    for(const delta of [-1,0,1])check(width+delta)
  }
  assert.ok(stats.singleFailures&&stats.first&&stats.old&&stats.clipped&&stats.terminal&&stats.armlabels.every(Boolean))
  console.log('Independent rotation and replay checks',stats)
})
