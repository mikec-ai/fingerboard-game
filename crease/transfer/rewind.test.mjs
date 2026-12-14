import assert from 'node:assert/strict'
import {test} from 'node:test'
import {rewind,price,expand} from './rewind.mjs'
import {checkPattern} from './periodic-audit.mjs'
import {auditTips} from './tips.mjs'

// Independently evaluate the true rewind state, retaining marks after each
// leaf. The exterior rays are affine until the first illegal intersection.
function direct(n,batches){
  const ink=new Array(n).fill('?')
  let folds=0
  function step(x,{h,left,sense}){
    assert.equal(left,true)
    assert.ok(Number.isSafeInteger(h))
    for(const [i,j] of [[0,1],[n+1,n]])assert.ok((h-x[i])*(x[j]-x[i])>0)
    let hits=0
    for(let i=1;i<=n;i++)if(x[i]===h){
      assert.notEqual(x[i-1],x[i+1],'touch')
      ink[i-1]=x[i-1]<h?sense:sense==='M'?'V':'M'
      hits++
    }
    assert.ok(hits)
    folds++
    return x.map(z=>z<h?2*h-z:z)
  }
  for(const {stem,leaves} of batches){
    let x=Array.from({length:n+2},(_,i)=>i)
    for(const t of stem)x=step(x,t)
    for(const t of leaves)step(x,t)
  }
  return {word:ink.join(''),folds}
}

test('undo each leaf separately, compare signs with the fully expanded stack replay',()=>{
  for(const first of ['M','V'])for(const pleat of [false,true])for(let n=0;n<=256;n++){
    const batches=rewind(n,{first,pleat})
    const w=first+(pleat?(first==='M'?'V':'M'):first)
    const {word,folds}=direct(n,batches)
    assert.equal(word,w.repeat(Math.ceil(n/2)).slice(0,n))
    assert.equal(folds,price(batches))
    assert.equal(auditTips(n,expand(batches),{strict:true}).word,word)
  }
  const p=rewind(31)
  p[0].leaves[0].h=p[0].stem.at(-1).h
  assert.throws(()=>direct(31,p))
})
test('translated windows, early clipping and large non-powers',()=>{
  for(let m=2;m<=50;m++){
    const N=2**m, b=rewind(N-1)
    assert.ok(price(b)<=(3*m*m+m)/2+1)
    if(m>=5)assert.equal(price(b),(3*m*m+m)/2+1)
    if(m<=16||m%5===0)for(const n of [N-1,N,Math.floor(5*N/7)]){
      const q=rewind(n,{first:'V',pleat:true})
      assert.deepEqual(checkPattern(n,expand(q),'VM'),{ok:true})
    }
  }
  const n=32767, p=rewind(n)
  assert.deepEqual(direct(n,p),{folds:346,word:'M'.repeat(n)})
  assert.equal(auditTips(n,expand(p),{strict:true}).word,'M'.repeat(n))
  for(const n of [-1,NaN,2**50+1])assert.throws(()=>rewind(n))
})
