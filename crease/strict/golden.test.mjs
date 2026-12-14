import {test} from 'node:test'
import assert from 'node:assert/strict'
import {auditTips} from '../transfer/tips.mjs'
import {golden,geometry,windows} from './golden.mjs'
import {auditWindows,countWindow} from './window-audit.mjs'

test('actual world turns with both signs and parities on ordered stacks',()=>{
  for(const first of ['M','V'])for(const pleat of [false,true]){
    const goal={first,pleat},second=pleat?(first==='M'?'V':'M'):first
    for(const n of [0,1,2,5,31,93,255,580,587,589,600,1013,1024,2047,4095,8193,16383]){
      const ps=[...golden(n,goal)]
      const t=auditTips(n,ps,{strict:true,visibility:'swing'})
      assert.equal(t.word,(first+second).repeat(Math.ceil(n/2)).slice(0,n))
      assert.equal(t.contacts,0)
      assert.equal(t.cost,auditWindows(n,ps,goal).cost)
    }
  }
})

test('Fibonacci thresholds and both inclusive edges of the irrational window',()=>{
  let a=0n,b=1n
  for(let j=0;j<200;j++)[a,b]=[b,a+b]
  const dist=x=>{const r=x*b%a;return r*2n>a?a-r:r}
  const fib=[0,1]
  while(fib.at(-1)<2**51)fib.push(fib.at(-1)+fib.at(-2))
  for(let i=9;i<=73;i++){
    const f=fib[i],w=dist(BigInt(f))
    for(const l of [1,2**49,2**50-12345]){
      const r=Math.min(l+321,l+3*f,2**50)
      for(const [low,high] of [[4,49],[0,56],[1,1],[0,0]]){
        const p=[...windows(l,r,i,low,high)].map(entry=>entry[0]).sort((x,y)=>x-y)
        const expected=[]
        for(let x=l;x<=r;x++)if(dist(BigInt(x))>=BigInt(low)*w&&dist(BigInt(x))<=BigInt(high)*w)expected.push(x)
        assert.deepEqual(p,expected)
        assert.equal(BigInt(p.length),countWindow(l,r,BigInt(high)*w)-countWindow(l,r,BigInt(low)*w-1n))
      }
    }
    for(const c of [1,4,49,56]){
      const x=f*c
      if(x>2**50||BigInt(c)*w*2n>=a)continue
      assert.equal([...windows(x,x,i,c,c)].length,1)
    }
  }
  for(const i of [10,11,18,24]){
    const g=geometry(2**50,i)
    const need=2*(2*fib[i]+fib[i+1]+g.pad)+1
    assert.equal(geometry(need-1,i).m,i-2)
    assert.equal(geometry(need,i).m,i)
    assert.equal(geometry(need+1,i).m,i)
  }
})

test('strict transcript certificates at the interface limit and off-grid',()=>{
  for(const [first,pleat,n] of [['M',false,2**50-1],['V',false,2**50],
      ['M',true,Math.floor(5*2**50/7)],['V',true,2**41+1]]){
    const goal={first,pleat}
    const r=auditWindows(n,golden(n,goal),goal)
    assert.ok(r.centers>10000)
    assert.equal(r.carriers,2*r.centers)
    if(n===2**50-1)assert.deepEqual(r,{cost:1263330,phaseCount:55576,carriers:39044,centers:19522,stages:59})
  }
})

test('damaged certificates and illegal inputs fail closed',()=>{
  const n=4095,p=[...golden(n)]
  const bad=(plan,pattern)=>assert.throws(()=>auditWindows(n,plan),pattern)
  bad(p.slice(0,-1),/missing phase/)
  bad([...p,p[0]],/trailing/)
  const c=structuredClone(p[0])
  bad([c,c],/duplicate/)
  c.at(-1).sense=c.at(-1).sense==='M'?'V':'M'
  bad([c],/wrong arm/)
  c.at(-1).h++
  bad([c],/bad probe/)
  c[0].left=false
  bad([c],/invalid turn/)
  bad([p[1],p[0],p[0]],/duplicate/)
  for(const size of [-1,1.2,2**50+1])assert.throws(()=>[...golden(size)])
  assert.throws(()=>[...golden(3,{first:'?V'})])
})
