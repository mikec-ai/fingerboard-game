// Read the phases using base-four digits and verify every turn with the
// previous reflection checker. No call to a path generator in the verifier.
import assert from 'node:assert/strict'
import {certifyOdd, certify as blocks} from './batches-wide.mjs'

export function lattices(n, phases) {
  assert.ok(Number.isSafeInteger(n) && n>=0 && n<=2**50)
  assert.ok(Array.isArray(phases))
  let index=0
  for (let d=1; d<=n; d*=2) {
    // Number of odd multiples of d, using only exact integer arithmetic.
    const length=2*Math.floor((n+d)/(2*d))
    const digits=length.toString(4)
    let x=0
    for (let j=0; j<digits.length; j++) {
      const power=4**(digits.length-1-j)
      const width=Math.max(2,power)
      for (let span=Number(digits[j])*power; span>0; span-=width) {
        assert.ok(span>=width && x%width===0 && d*(x+width-1)<=n)
        certifyOdd(phases[index++],d*x,d,width)
        x+=width
      }
    }
    assert.equal(x,length)
  }
  assert.equal(index,phases.length)
  return phases.reduce((sum,p)=>sum+p.length,0)
}

if (import.meta.main) {
  const {batches,compileBlocks}=await import('./batches.mjs')
  const {cubic,compileLattices,bestOdd}=await import('./cubic.mjs')
  const {oddPath}=await import('./cross-batch.mjs')
  for (const n of [-1,1.2,NaN,Infinity,2**50+1]) assert.throws(()=>cubic(n), RangeError)
  for (let n=0; n<=1024; n++) assert.ok(lattices(n,cubic(n))<=blocks(n,batches(n)))
  const N=2**50
  const rows={}
  const sizes=new Set([1000,10000,43690,52428])
  for (let m=2; m<=25; m++) {
    const W=4**m
    for (const n of [W-3,W-2,W-1,W,W+1,W+2,(W-1)/3]) if (n<=N) sizes.add(n)
  }
  console.log('n baseline linearOnly retileOnly cubic phases')
  for (const n of sizes) {
    const ps=cubic(n)
    const a=blocks(n,batches(n)), b=blocks(n,compileBlocks(n,bestOdd))
    const c=lattices(n,compileLattices(n,oddPath)), e=lattices(n,ps)
    assert.ok(e<=Math.min(b,c) && Math.max(b,c)<=a)
    rows[n]=[a,b,c,e,ps.length]
    console.log(n,...rows[n])
  }
  // Deliberately corrupt the large phase at a boundary, a tip, a sign,
  // a sign-incompatible mirror, and a phase boundary respectively.
  const bad=change=>{
    const ps=cubic(N)
    change(ps)
    assert.throws(()=>lattices(N,ps),assert.AssertionError)
  }
  bad(ps=>ps[0][0].h++)
  bad(ps=>ps[0].splice(3,1))
  bad(ps=>ps[0].at(-1).sense='V')
  bad(ps=>ps[0].splice(5,1))
  bad(ps=>ps.pop())
  if (process.argv[2]) {
    const {readFileSync,writeFileSync}=await import('node:fs')
    const page=readFileSync(new URL('./cubic.html',import.meta.url),'utf8')
    writeFileSync(process.argv[2],page.replace('/*DATA*/null',JSON.stringify(rows)))
  }
  console.log('Checked', sizes.size, 'four-way comparisons plus lengths 0 through 1024 and five mutations.')
}
