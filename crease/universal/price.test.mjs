import assert from 'node:assert/strict'
import {test} from 'node:test'
import {priceShape,pricePath,priceProgram} from './price.mjs'
import {auditPrice} from './price-audit.mjs'
import {auditTips} from '../transfer/tips.mjs'

test('inverse ordered columns on both signs and pleats',()=>{
  for(const first of ['M','V'])for(const pleat of [false,true]){
    const goal={first,pleat},pair=first+(pleat?(first==='M'?'V':'M'):first)
    for(let n=0;n<=192;n++){
      const p=priceProgram(n,goal)
      const v=auditTips(n,p.arrays(),{visibility:'whole'})
      assert.equal(v.word,pair.repeat(Math.ceil(n/2)).slice(0,n))
      assert.equal(BigInt(v.cost),p.price)
      assert.deepEqual(auditPrice(n,p,goal),{ok:true,cost:p.price})
    }
  }
})

test('worst-case rank, slot, and paired creation bounds',()=>{
  for(const a of [...Array.from({length:500},(_,i)=>i+2),10001,65537,160001]){
    const s=priceShape(a)
    assert.ok(s.K<=2+8*s.b)
    assert.ok(s.moved<=4*(a-1))
    assert.ok(s.weighted<=3*a*a/2)
  }
  for(const w of [4n,16n,1024n]){
    const m=50n, R=2n*(8n*m+4n)**2n+1n
    const targets=Array.from({length:Number(m)},(_,i)=>({d:BigInt(i+1)*w*R/4n+BigInt(i%3),right:true}))
    for(const shift of [0n,w/2n]){
      const path=pricePath(targets,w,shift)
      let last=0n,gap=0n,k=0
      for(const {d,count,step} of path){
        assert.ok(d-last>=gap)
        if(count>1n)assert.ok(step>=d-last)
        if(d===targets[k]?.d)k++
        else assert.equal(d%w,shift)
        gap=count>1n?step:d-last
        last=d+step*(count-1n)
      }
      assert.equal(k,targets.length)
    }
  }
})

test('full sign coverage of arbitrary-count stems and contact-aware prices',()=>{
  for(const j of [5,8,10,14,20,30,50])for(const first of ['M','V'])for(const pleat of [false,true]){
    for(const n of [2**j-1,2**j,Math.min(2**50,2**j+1),Math.floor(5*2**j/7)]){
      const p=priceProgram(n,{first,pleat})
      assert.deepEqual(auditPrice(n,p,{first,pleat}),{ok:true,cost:p.price})
      const wide=priceProgram(n,{wide:true})
      const {K,a}=wide.shape
      assert.ok(wide.price<=BigInt(4*a*a+30*a)+BigInt(a)*(6n*wide.J+9n*BigInt(K))+6n*wide.J+
        2n*BigInt(wide.J.toString(2).length*(a+1)))
    }
  }
  for(const j of [8,13,16,20]){
    const n=2**j-1,p=priceProgram(n,{adaptive:false})
    assert.ok(p.J>1n)
    assert.deepEqual(auditPrice(n,p),{ok:true,cost:p.price})
  }
  const p=priceProgram(1023,{wide:true})
  assert.deepEqual(auditPrice(1023,p),{ok:true,cost:p.price})
})

test('mutations and invalid inputs are rejected',()=>{
  assert.throws(()=>priceProgram(-1))
  assert.throws(()=>priceProgram(2**50+1))
  assert.throws(()=>priceProgram(256,{first:'?'}))
  assert.throws(()=>priceProgram(2**50,{wide:true}).arrays())
  const p=[...priceProgram(511)]
  p.at(-2).sense='V'
  assert.ok(!auditPrice(511,p).ok)
  p.at(-2).sense='M'
  p.push({h:513,left:true,sense:'M'},null)
  assert.equal(auditPrice(511,p).reason,'stray')
  assert.throws(()=>auditPrice(511,p.slice(0,-1)))
})

// Test only the additional label identities of price-three.tex. This
// fixture neither compiles the refinement nor assumes its asymptotic cost.
test('interior labels pair successive axes without compromising separation',()=>{
  const pow=d=>1n<<BigInt(d)
  const abs=x=>x<0n?-x:x
  const norm=(x,P)=>abs((x%P+P+P/2n)%P-P/2n)
  for(const a of [4,5,6,16,29,50,137,256,511,1024,4097,16384]){
    const m=4+Math.floor(Math.log2(a)/4)
    const b=Math.ceil(Math.cbrt((a-1)/m)),K=2+6*b+m
    let k=2
    while(k<=m||2**k-1<=36*K)k+=2
    const L=pow(k)-1n
    assert.equal(L%3n,0n)
    // Measured in units R, so the circle has length L*S. Using all
    // maxima 18j of feasible regular labels tests the separation
    // bounds with simultaneous interior labels and a full stack.
    for(let hi=a-1;hi>=3;hi-=Math.max(m,Math.floor(a/20))){
      const lo=Math.max(0,hi-m),creation=hi+1
      const records=[{r:3n,e:0}]
      for(let j=1;j<K&&j<lo;j++)records.push({r:18n*BigInt(j+1),e:j})
      for(let i=lo+1;i<=hi-2;i++){
        const r=L-pow((k+(i-a)%k)%k)
        const x=r*pow(a)+pow(i)
        assert.notEqual(r%3n,0n)
        assert.equal(x%(L*pow(i)),0n)
        records.push({r,e:i,x})
        if(i>lo+1){
          const P=L*pow(creation),z=records.at(-2).x
          assert.equal((x-2n*z)%P,0n)
          assert.equal(norm(x-z,P),P/pow(creation-i+1))
        }
      }
      let prev
      while(records.at(-1).x){
        const {x,e}=records.at(-1)
        const S=pow(e+2),P=L*S
        assert.equal(norm(x,P),P/4n)
        if(prev)assert.equal(prev%P,P/2n)
        for(const transfer of [false,true]){
          if(!prev&&!transfer)continue
          const ds=(transfer?records.slice(0,-1):records)
            .map(t=>norm(t.r*pow(a)+pow(t.e)+(transfer?P/2n-x:0n),P))
            .sort((x,y)=>x===y?0:x<y?-1:1)
          let last=0n
          for(const d of ds){
            assert.ok(d<P/2n)
            assert.ok((d-last)*(transfer?8n:2n)>=S)
            last=d
          }
        }
        records.pop()
        prev=x
      }
    }
  }
})
