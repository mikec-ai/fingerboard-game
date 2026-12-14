// A strict phase starting from almost one lattice cannot double it cheaply.
// Exhaustive witnesses come from the material/ordered-stack checkers alone.
import assert from 'node:assert/strict'
import {test} from 'node:test'
import {replay} from '../construction/verify.mjs'
import {auditTips} from '../transfer/tips.mjs'

const mod=(x,d)=>(x%d+d)%d
const turn=h=>({h,left:true,sense:'M'})

// Enumerate the affine combinations independently of physical replay.
function tracking(S,residues){
  const A=new Set(residues),expand=new Set()
  for(const a of A)for(const c of A)for(const d of A)
    expand.add(mod(2*a+c-d,S))
  return {S,A,expand}
}

function challenge(trace,word,{S,A,expand},extras,stats){
  const n=word.length
  const k=A.size,h=trace[0].h,b=mod(2*h,S)
  const grows=expand.has(b)
  const tracked=x=>A.has(mod(x,S))
  if(grows)stats.expansions++
  const cuts=new Set([0,h,n+1])
  let H=1,next=1
  for(let x=1;x<=n;x++){
    if(tracked(x))continue
    const known=word[x-1]==='V'||extras.has(x)
    if(known){
      H++
      cuts.add(x)
      if(2*h-x>=1&&2*h-x<=n)cuts.add(2*h-x)
    }
    if((known||word[x-1]!=='?')&&!(grows&&tracked(b-x)))next++
  }
  const ends=Array.from(cuts).sort((x,y)=>x-y)
  assert.ok(ends.length-1<=2*H)
  if(grows)assert.ok(next<=2*H)
  for(let i=1;i<ends.length;i++){
    const left=ends[i-1],right=ends[i]
    const hits=[]
    for(const {turn,sites} of trace)for(const x of sites){
      if(x<=left||x>=right)continue
      assert.ok(tracked(word[x-1]==='V'?x:b-x))
      if(grows)continue
      assert.equal(tracked(x),word[x-1]==='V')
      hits.push({turn,x})
    }
    if(grows)continue
    let lo=left,hi=right,lastTime=0
    const prior=[0,0]
    for(const {turn,x} of hits){
      assert.ok(turn>lastTime)
      assert.ok(lo<x && x<hi)
      lastTime=turn
      const side=Number(x-lo>hi-x)
      const gap=side?hi-x:x-lo
      // The initial endpoint of a cut need not be an earlier tip.
      if(side?hi!==right:lo!==left){
        assert.ok(gap>prior[side])
        if(prior[side])stats.comparisons++
        prior[side]=gap
      }
      if(side)hi=x
      else lo=x
    }
    const W=(right-left)/S
    assert.ok(hits.length<=2+8*k*k+4*k*Math.sqrt(W))
    if(k===1)assert.ok(hits.length<=8+Math.sqrt(12*W))
    stats.longest=Math.max(stats.longest,hits.length)
    stats.windows++
  }
  const T=(n+1)/S
  assert.ok(next<=(6+16*k*k)*H+4*k*Math.sqrt(2*H*T))
  if(H<=T)assert.ok(next<=28*k*k*Math.sqrt(H*T))
  if(k===1){
    assert.ok(next<=18*H+Math.sqrt(24*H*T))
    if(H<=T)assert.ok(next<=23*Math.sqrt(H*T))
  }
  stats.instances++
}

test('all strict histories through nine sites, shifted lattices and extra known sites',()=>{
  const stats={histories:0,instances:0,windows:0,comparisons:0,longest:0,expansions:0}
  const multi={...stats},unions=[],empty=new Set()
  for(let S=2;S<=7;S++){
    const all=Array.from({length:S},(_,i)=>i)
    for(let mask=1;mask<(1<<S)-1;mask++){
      const A=all.filter(x=>mask&(1<<x))
      if(A.length>=2)unions.push(tracking(S,A))
    }
  }
  for(let n=1;n<=9;n++){
    function walk(prefix){
      for(let h=1;h<=n;h++)for(const left of [true,false])for(const sense of ['M','V']){
        const phase=[...prefix,{h,left,sense}]
        let result
        try{result=replay(n,[phase],{trace:true,effective:true})}
        catch(e){
          if(e.code==='IDLE'||e.code==='EXTERIOR')continue
          throw e
        }
        const last=result.trace.at(-1)
        if(last.before.some((z,i)=>z===h&&i&&i<=n&&last.before[i-1]===last.before[i+1]))continue
        assert.equal(auditTips(n,[phase],{strict:true}).word,result.word)
        stats.histories++
        // The width available for the next effective hinge shrinks by
        // the distance just moved. It starts at min(h,n+1-h) after
        // the first hinge since both rays extend in one direction.
        for(let S=2;S<=n+1;S++)for(let r=0;r<S;r++){
          const grid=tracking(S,[r])
          challenge(result.trace,result.word,grid,empty,stats)
          challenge(result.trace,result.word,grid,new Set([h,n+1-h]),stats)
        }
        for(const grid of unions)challenge(result.trace,result.word,grid,empty,multi)
        multi.histories++
        walk(phase)
      }
    }
    walk([])
  }
  assert.equal(stats.histories,1876)
  console.log('Clean-window checks',{single:stats,multi})
})

function example(k,strict){
  const radius=i=>strict?1+2*i*(i+1):1+4*i
  const h=4+radius(k-1),n=2*h-1
  const phase=[turn(h),...Array.from({length:k},(_,i)=>turn(h+radius(i)))]
  const {word,contactTurns}=auditTips(n,[phase],{visibility:'whole'})
  assert.equal(replay(n,[phase],{effective:true}).word,word)
  if(k===10&&strict){
    const {trace}=replay(n,[phase],{trace:true,effective:true})
    const challengeStats={instances:0,windows:0,comparisons:0,longest:0,expansions:0}
    challenge(trace,word,tracking(4,[0]),new Set(),challengeStats)
    assert.equal(challengeStats.longest,k)
    assert.ok(challengeStats.comparisons>=2*(k-4))
  }
  let off=0
  for(let x=1;x<=n;x++){
    if(word[x-1]==='V')assert.equal(x%4,0)
    else if(word[x-1]==='M'&&x%4!==0)off++
  }
  assert.equal(off,k+1)
  return {H:off+1,T:(n+1)/4,contactTurns}
}

test('the square-root gain is attainable and old-tip contact invalidates the bound',()=>{
  for(const k of [3,10,30,80]){
    const {H,T,contactTurns}=example(k,true)
    assert.equal(contactTurns,0)
    assert.ok(H>=Math.sqrt(T))
  }
  const {H,T,contactTurns}=example(1200,false)
  assert.ok(H>23*Math.sqrt(T))
  assert.equal(contactTurns,1198)
  console.log('Carried-tip control', {H,T,contactTurns})
})


test('disjoint sign classes alone do not force the single path',()=>{
  const phase=[5,8,9].map(turn)
  const {word,trace}=replay(9,[phase],{effective:true,trace:true})
  assert.equal(auditTips(9,[phase],{strict:true}).word,word)
  assert.equal(word,'VVM?M?VMM')
  // V lies in {1,2} mod 5 and M except the root in {3,4}.
  // The last hinge splits both children of site 2 in the window (0,5).
  const {A,expand}=tracking(5,[1,2]),b=0
  for(const a of A)for(const c of A)assert.notEqual((a+c)%5,b)
  assert.ok(expand.has(b)) // 2*2+2-1
  assert.deepEqual(trace[2].sites.filter(x=>x<5),[1,3])
})
