// Template certificate checker for very wide strict programs. It verifies the
// emitted turns, not just a cost formula. Rejection does not imply illegality.
import assert from 'node:assert/strict'

// For C>=0 sum (-1)^(popcount(i)+popcount(C-i)) over 0<=i<q.
// Split i into even and odd terms. Their low bits contribute (-1)^C.
// Use integer arithmetic within the 50-bit interface. Memoize across phases.
const memo = new Map()
function prefix(C,q) {
  if (!q) return 0
  if (!C) return 1
  const key=C+'/'+q
  if (!memo.has(key)) {
    const even=prefix(Math.floor(C/2),Math.ceil(q/2))
    const odd=prefix(Math.floor((C-1)/2),Math.floor(q/2))
    memo.set(key, (C%2?-1:1)*(even+odd) || 0)
  }
  return memo.get(key)
}
const wanted = h => (h-1).toString(2).replaceAll('0','').length%2?'V':'M'

export function certifyOdd(phase,base,d,width) {
  // Check a sufficient local invariant for every position in a scaled
  // interval. Non-lattice sites never cross a hinge. Previous tips are
  // transported exactly, including tips that merge away from the hinge.
  assert.ok(phase?.length)
  let prev=width, tips=new Set()
  for (const t of phase) {
    const h=(t.h-base)/d
    assert.ok(t.left===false && !('layers' in t) && ['M','V'].includes(t.sense))
    assert.ok(Number.isSafeInteger(h) && h>0 && h<prev && !tips.has(h),'geometry')
    if (prev===width) assert.equal(2*h,width,'guard')
    // Original stationary material at h is fresh since all earlier axes
    // were higher. All exterior rays are at positions <=0 after turn one.
    if (h%2) assert.equal(t.sense,wanted(t.h),'last sign')
    const start=Math.ceil(h/2), end=Math.floor(prev/2)
    // h < 2i+1 < prev. Its image is 2(h-1-i)+1. Check every such
    // pair has opposite signs, even if there is no fresh layer left.
    assert.ok(end<=h,'overshoot')
    assert.equal(prefix(h-1,end)-prefix(h-1,start),start-end,'mirror mismatch')
    tips=new Set([...tips].map(x=>Math.min(x,2*h-x)))
    tips.add(h)
    prev=h
  }
  assert.equal(prev,1,'missing final odd site')
}

export function certify(n,phases) {
  assert.ok(Number.isSafeInteger(n) && n>=0 && n<=2**50)
  assert.ok(Array.isArray(phases))
  let b=0,index=0
  // Parse n+1 as a sum of distinct powers, with the final endpoint absent.
  const bits=(n+1).toString(2)
  const single=h=>assert.deepEqual(phases[index++],[{h,left:false,sense:wanted(h)}])
  for (let pos=0;pos<bits.length;pos++) {
    if (bits[pos]==='0') continue
    const size=2**(bits.length-1-pos)
    assert.equal(b%size,0)
    for (let d=1;2*d<size;d*=2) {
      const cells=size/d
      const w=4**Math.floor(Math.log2(cells)/2)
      for (let x=b;x<b+size;x+=d*w) {
        assert.equal(x%(d*w),0)
        certifyOdd(phases[index++],x,d,w)
      }
    }
    if (size>=2) single(b+size/2)
    b+=size
    if (b<=n) single(b)
  }
  assert.equal(b,n+1)
  assert.equal(index,phases.length,'extra phase')
  return phases.reduce((a,p)=>a+p.length,0)
}

if (import.meta.main) {
  const {batches}=await import('./batches.mjs')
  const {reconstruct}=await import('./batches-audit.mjs')
  for (let c=0;c<256;c++) {
    let sum=0
    for(let i=0;i<=c;i++){
      sum+=wanted(i+1)===wanted(c-i+1)?1:-1
      assert.equal(prefix(c,i+1),sum)
    }
  }
  for(let n=0;n<=512;n++){
    const ps=batches(n)
    const cost=certify(n,ps)
    if(n) assert.equal(cost,reconstruct(n,ps).cost)
  }
  for(let m=2;m<=25;m++){
    const n=4**m, ps=batches(n)
    assert.equal(certify(n,ps),(m**3+4*m*m-7*m+14)/2)
    assert.equal(ps.length,3*m)
  }
  const N=2**50
  for(const n of [65535,65536,65537,N-2,N-1,N]){
    const ps=batches(n)
    console.log({n,turns:certify(n,ps),phases:ps.length})
  }
  const test=batches(N)
  test[0].at(-1).sense='V'
  assert.throws(()=>certify(N,test),/last sign/)
  assert.throws(()=>certify(N,batches(N).slice(0,-1)))
  const hit=batches(64)
  hit[0][3].h=16
  assert.throws(()=>certify(64,hit),/geometry/)
  // This legal first phase ends with incorrect signs on the odd sites.
  const failed=batches(64)
  failed[0]=[32,16,8,4,2,1].map(h=>({h,left:false,sense:wanted(h)}))
  assert.throws(()=>certify(64,failed),/mirror mismatch/)
  assert.notEqual(reconstruct(64,failed).word,reconstruct(64,batches(64)).word)
  console.log('Wide certificate challenges passed.')
}
