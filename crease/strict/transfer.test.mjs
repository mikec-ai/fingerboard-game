import {test} from 'node:test'
import assert from 'node:assert/strict'
import {replay} from '../construction/verify.mjs'
import {auditTips} from '../transfer/tips.mjs'
import {packet} from '../transfer/packet.mjs'
import {cubes,expand} from './transfer.mjs'

function choose(n,r){
  let v=1
  for(let i=1;i<=r;i++)v=v*(n-i+1)/i
  return v
}

function check(n,{trace}){
  const h=trace[0].sites[0], rows=cubes(n,trace)
  const counts=Array(trace.length).fill(0)
  const turns=trace.map(()=>[])
  const used=new Set([h])
  for(const {v,basis,turn} of rows){
    counts[basis.length]++
    let sum=Math.abs(v-h)
    assert.ok(sum>0)
    for(let i=basis.length-1;i>=0;i--){
      assert.ok(basis[i]>sum)
      sum+=basis[i]
    }
    for(const [c,sign] of [[v,'V'],[2*h-v,'M']]){
      for(const x of expand(c,basis)){
        assert.equal(used.has(x),false)
        used.add(x)
        assert.equal(trace[turn-1].word[x-1],sign)
        turns[turn-1].push(x)
      }
    }
  }
  for(let j=0;j<trace.length;j++){
    assert.ok(counts[j]<=choose(trace.length-1,j+1))
    if(j)assert.deepEqual(turns[j].sort((a,b)=>a-b),trace[j].sites)
  }
  return counts
}

test('disjoint signed cubes on all effective histories through eleven marks',()=>{
  const stats=[0,0],ranks=[]
  for(let n=1;n<=11;n++){
    function walk(prefix,strict,candidates){
      for(const h of candidates)for(const left of [true,false])for(const sense of ['M','V']){
        const phase=[...prefix,{h,left,sense}]
        let out
        try {out=replay(n,[phase],{trace:true,effective:true})}
        catch(e){if(e.code==='IDLE'||e.code==='EXTERIOR')continue;throw e}
        const {before}=out.trace.at(-1)
        const clean=strict&&!before.some((y,i)=>y===h&&i>0&&i<=n&&before[i-1]===before[i+1])
        stats[Number(clean)]++
        const counts=check(n,out)
        counts.forEach((a,i)=>ranks[i]=(ranks[i]??0)+a)
        // An effective next axis must meet a straight material joint.
        const after=before.map(x=>(left?x<h:x>h)?2*h-x:x)
        const next=new Set()
        for(let i=1;i<=n;i++)if(after[i-1]!==after[i+1])next.add(after[i])
        walk(phase,clean,next)
      }
    }
    walk([],true,Array.from({length:n},(_,i)=>i+1))
  }
  assert.deepEqual(stats,[25984,5240])
  assert.deepEqual(ranks,[94512,8896,0,0,0,0])
})

test('a strict packet program supplies every V site from its actual suffix',()=>{
  const n=4095, phases=packet(n)
  assert.equal(auditTips(n,phases,{strict:true}).word,'M'.repeat(n))
  const covered=new Set(),ranks=[]
  for(const phase of phases.toReversed()){
    const out=replay(n,[phase],{trace:true,effective:true})
    check(n,out).forEach((a,i)=>ranks[i]=(ranks[i]??0)+a)
    for(const {v,basis} of cubes(n,out.trace)){
      for(const x of expand(v,basis))assert.ok(covered.has(x))
    }
    for(const {sites} of out.trace)for(const x of sites)covered.add(x)
  }
  assert.equal(covered.size,n)
  assert.deepEqual(ranks,[49,55,53,49,44,35,30,20,12,5,1,0])
})

test('a single strict turn can have three V sites, and a carried boundary needs trimming',()=>{
  const phase=hinges=>hinges.map(h=>({h,left:true,sense:'M'}))
  const strict=phase([10,14,17,19])
  const out=replay(19,[strict],{trace:true,effective:true})
  assert.equal(auditTips(19,[strict],{strict:true}).word,out.word)
  assert.deepEqual(out.trace[3].sites,[1,5,7,13,15,19])
  assert.deepEqual(out.trace[3].sites.filter(x=>out.word[x-1]==='V'),[1,7,15])
  assert.deepEqual(check(19,out),[2,2,0,0])
  out.trace[3].word='M'+out.trace[3].word.slice(1)
  assert.throws(()=>check(19,out))

  const carried=phase([6,9,10,11])
  assert.throws(()=>auditTips(11,[carried],{strict:true}),/old tip contact/)
  const target=replay(11,[carried],{trace:true,effective:true})
  assert.deepEqual(check(11,target),[1,2,0,0])
})
