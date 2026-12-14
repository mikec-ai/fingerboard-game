// Two independent tests of the window-collision proof.
// (1) exact ranks of two sets of equality constraints, including overlaps.
// (2) deliberately small batches for a real strict signed replay. The proof
// uses much larger batches and an all-length solver instead of Packet.
import assert from 'node:assert/strict'
import {auditTips} from '../transfer/tips.mjs'
import {compile} from './diagonal.mjs'

function allWindows(s,r) {
  const rows=[]
  for(let i=0;i<=s/2-r;i++)for(let j=s/2;j<=s-r;j++)rows.push([i,j])
  return rows
}
function rank(s,r,a,b) {
  const root=Array.from({length:s},(_,i)=>i)
  function find(x){while(x!==root[x])x=root[x];return x}
  let k=0
  for(const [i,j] of [a,b])for(let u=0;u<r;u++){
    const x=find(i+u),y=find(j+u)
    if(x!==y){root[x]=y;k++}
  }
  return k
}
function challenge(s,r) {
  const windows=allWindows(s,r)
  let variance=0,dependent=0
  for(const a of windows)for(const b of windows){
    const k=rank(s,r,a,b)
    const shift=a[0]-b[0]
    const overlap=shift===a[1]-b[1]?Math.max(0,r-Math.abs(shift)):0
    assert.equal(k,2*r-overlap)
    if(overlap&&shift)dependent++
    variance+=2**(-k)-2**(-2*r)
  }
  const mean=windows.length/2**r
  assert.ok(variance<=3*mean)
  console.log({s,r,mean,variance,dependent})
}
function trial(n,batches) {
  const covered=new Uint16Array(n),parts=[]
  const sign=i=>i.toString(2).split('1').length%2?'M':'V'
  const stats=[]
  let base=0
  for(const [s,r] of batches) {
    const prior=covered.slice(),size=2**r
    let count=0
    for(const [a,b] of allWindows(s,r)){
      const stride=2**(base+a)+2**(base+b)
      const mask=(size-1)*stride
      // An anchor has both windows clear. Earlier batches constrain
      // disjoint bit positions, so their success is constant along this AP.
      for(let i=0;i<n;i++)if(!(i&mask)&&!prior[i]){
        const length=Math.min(size,1+Math.floor((n-1-i)/stride))
        const first=sign(i)
        for(let t=0;t<length;t++){
          const x=i+t*stride
          assert.equal(prior[x],0)
          assert.equal(sign(x),first)
          covered[x]++
        }
        parts.push({start:i+1,length,stride,first})
        count++
      }
    }
    base+=s
    stats.push(count)
  }
  let singles=0,overlap=0
  for(let i=0;i<n;i++){
    if(covered[i]>1)overlap++
    if(!covered[i]){parts.push({start:i+1,length:1,stride:1,first:sign(i)});singles++}
  }
  let expected='M'
  while(expected.length<n)expected+=expected.replace(/[MV]/g,v=>v==='V'?'M':'V')
  const run=auditTips(n,compile(parts),{strict:true,visibility:'whole'})
  assert.equal(run.contacts,0)
  assert.equal(run.word,expected.slice(0,n))
  assert.ok(overlap&&singles&&stats.every(Boolean))
  console.log({n,batches,stats,overlap,singles,turns:run.cost})
}
for(const h of [5,6])challenge(2**h,2*h-9)
for(const n of [4095,4096,65535,65536])trial(n,[[8,2],[4,1]])
trial(65536,[[16,4]])
