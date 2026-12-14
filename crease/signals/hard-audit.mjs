// Count optima for every target simultaneously in the infinite integer model.
// Every paid turn moves a whole side. Only full resets are free.
// No planner or prescribed family supplies data to the dynamic program.
import assert from 'node:assert/strict'

// Normalize the occupied half-line to point left after each turn. The two
// ways to fold about h differ by a subsequent reflection about h, absorbed
// into later axes and signs. A phase therefore has strictly decreasing axes.
// Both guard rays point left after the first turn, never to move again.
function library(n, strict) {
  const paths=[]
  function walk(axes, mask, lower) {
    const upper = axes.at(-1)?.h ?? n+1
    for (let h=lower+1; h<upper; h++) {
      // Pull the candidate hinge back through the previous folds. Branch
      // along a mirror with opposite orientation. The only equality case
      // is an old tip. That branch contributes no fresh site.
      let up=0, down=0, contact=false
      function inverse(x, i, forward) {
        if (!i) {
          assert.ok(x>=1 && x<=n)
          if (forward) up|=1<<(x-1)
          else down|=1<<(x-1)
          return
        }
        const a=axes[i-1].h
        if (x===a) contact=true
        if (x>=a) return
        inverse(x,i-1,forward)
        inverse(2*a-x,i-1,!forward)
      }
      inverse(h,axes.length,true)
      if (strict && contact) continue
      assert.ok((up & (1<<(h-1))) && !(up & down) && !(mask & (up|down)))
      const steps=axes.concat({h,up,down}), hit=mask|up|down
      paths.push({steps,hit})
      walk(steps,hit,axes.length ? lower : Math.max(0,2*h-n-1))
    }
  }
  walk([],0,0)
  return paths
}

export function oracle(n, {strict=true}={}) {
  return table(n,strict,false)
}

function table(n, strict, disjoint) {
  if (!Number.isInteger(n) || n<1 || n>15 || typeof strict!=='boolean')
    throw new RangeError('expected 1..15 sites and a Boolean tip rule')
  const paths=library(n,strict)
  assert.ok(paths.length<32768) // choice stores signed 16-bit indices
  const full=(1<<n)-1
  // A ternary digit is 0 (unconstrained), 1 (M), or 2 (V). ones[mask]
  // converts a binary support mask to the code requiring M on every bit.
  const ones=new Int32Array(full+1), count=new Uint8Array(full+1)
  const rows=[Int32Array.of(0)]
  const costs=new Uint8Array(3**n).fill(n), choice=new Int16Array(3**n).fill(-1)
  costs[0]=0
  for (let u=1; u<=full; u++) {
    const bit=u & -u, rest=u^bit
    ones[u]=ones[rest]+3**(31-Math.clz32(bit))
    count[u]=count[rest]+1
    const base=rows[rest], row=rows[u]=new Int32Array(2*base.length)
    for (let i=0;i<base.length;i++) {
      row[i]=base[i]+ones[bit]
      row[i+base.length]=base[i]+2*ones[bit]
    }

    // Fix the final phase. For each hinge, either sense is possible. It
    // imposes one of two assignments on the required sites that it hits.
    // Earlier phases can ignore all those sites, including wrong ink.
    for (let p=0;p<paths.length;p++) {
      const {steps,hit}=paths[p], needed=u & hit, k=steps.length
      if (disjoint && hit!==needed) continue
      if (!needed || (k>1 && k>=count[needed])) continue // singleton replacements
      let add=[0]
      for (const {up,down} of steps) {
        const a=ones[u&up], b=ones[u&down]
        if (!a && !b) continue
        const length=add.length
        for (let i=0;i<length;i++) {
          add.push(add[i]+2*a+b)
          add[i]+=a+2*b
        }
      }
      const prefix=rows[u^needed]
      for (let i=0;i<prefix.length;i++) {
        const prior=prefix[i], price=costs[prior]+k
        for (let j=0;j<add.length;j++) {
          const z=prior+add[j]
          if (choice[z]===-1 || costs[z]>price) {
            costs[z]=price
            choice[z]=p
          }
        }
      }
    }
  }

  function bits(w) {
    if (typeof w!=='string'||w.length!==n||/[^MV]/.test(w))
      throw new RangeError('expected '+n+' M/V signs')
    let v=0
    for (let i=0;i<n;i++) if (w[i]==='V') v|=1<<i
    return v
  }
  return {
    price(w) {return costs[ones[full]+ones[bits(w)]]},
    plan(w) {
      const v=bits(w), phases=[]
      for (let u=full; u;) {
        const {steps,hit}=paths[choice[ones[u]+ones[v&u]]]
        phases.push(steps.map(({h,up,down})=>{
          const error=(v^down)&(up|down)&u
          assert.ok(!error || error===((up|down)&u))
          return {h,left:false,sense:error?'V':'M'}
        }))
        u &= ~hit
      }
      return phases.reverse()
    }
  }
}

const word=(n,i)=>i.toString(2).padStart(n,'0').replaceAll('0','M').replaceAll('1','V')

async function audit() {
  const {readFileSync}=await import('node:fs')
  const {runInNewContext}=await import('node:vm')
  const {execFileSync}=await import('node:child_process')
  const {auditTips}=await import('../transfer/tips.mjs')
  const {replay}=await import('../construction/verify.mjs')
  const {createHash}=await import('node:crypto')
  const labels = createHash('sha256')
  // The older Python enumerator tracks forward vertices. Compare every
  // useful phase modulo the two choices of sense on each world axis.
  const ref=JSON.parse(execFileSync('python3',['-B','-c', `
import json
from check_crease import phases
print(json.dumps([[sorted([[min(a,b^a),max(a,b^a)] for b,a in steps]
                          for mask,steps in phases(n,strict))
                   for strict in (True,False)] for n in range(1,16)]))
`],{cwd:import.meta.dirname, encoding:'utf8'}))
  // Independent shortest paths on the page use panel centers, all four
  // actions (two sides and two senses), and forward BFS including resets.
  const html=readFileSync(new URL('./Crease-Signals.html',import.meta.url),'utf8')
  const script=html.match(/<script>([\s\S]*?)<\/script>/)[1]
  const fields={which:{selectedIndex:0},rule:{checked:true},cards:{},restore:{},result:{}}
  const {solve}=runInNewContext(script+'\n;({solve})',{document:{getElementById:id=>fields[id]}})

  let checked=0, matched=0, paths=0, cheaper=0, firstGap
  for (let n=1;n<=15;n++) {
    const both=[]
    for (const strict of [true,false]) {
      const combos=library(n,strict)
      const compare=combos.filter(p=>p.steps.length>1).map(p=>p.steps.map(
        ({up,down})=>[Math.min(up,down),Math.max(up,down)]))
      assert.deepEqual(compare.sort(),ref[n-1][strict?0:1].sort())
      paths+=compare.length
      const test=oracle(n,{strict}), hist={}
      const prices=[]
      let high=0, first=''
      for (let i=0;i<2**n;i++) {
        const w=word(n,i), cost=test.price(w), plan=test.plan(w)
        labels.update(w+' '+Number(strict)+' '+cost+'\n')
        const a=auditTips(n,plan,{strict,visibility:strict?'swing':'whole'})
        const b=replay(n,plan,{effective:true})
        for (const r of [a,b]) {
          assert.equal(r.word,w)
          assert.equal(r.cost,cost)
        }
        if (n<=9) {
          assert.equal(cost,solve(w,strict).length)
          matched++
        }
        checked++
        if (cost>high) { high=cost; first=w }
        hist[cost]=(hist[cost]??0)+1
        prices.push(cost)
      }
      for(let i=0;i<2**n;i++){
        assert.equal(prices[i],prices[i^(2**n-1)]) // exchange M and V
        assert.equal(prices[i],prices[i^(0x5555%(2**n))]) // exchange at odd sites
        if (!strict) {
          assert.ok(prices[i]<=both[0][i])
          if(prices[i]<both[0][i]){
            cheaper++
            firstGap??=[word(n,i),both[0][i],prices[i]]
          }
        }
      }
      assert.equal(prices[0],high) // all-M maximizes cost within this finite test
      both.push(prices)
      console.log(n, strict?'strict':'carried', hist, first)
    }
  }
  const sha256=labels.digest('hex')
  assert.equal(sha256,'0e20fd1f62edff7445c870c045c2e74c4185b9c05a9363da7c9e59e9db980435')
  assert.deepEqual(firstGap,['MMMVV',4,3])
  const carried=oracle(5,{strict:false}).plan('MMMVV')
  assert.equal(auditTips(5,carried,{visibility:'whole'}).contacts,1)
  assert.throws(()=>auditTips(5,carried,{strict:true}),/old tip/)
  console.log({checked,matched,paths,cheaper,firstGap,sha256})

  // Demand disjoint support across phases to test why erasures matter.
  for (const strict of [true,false]) {
    let first
    for (let n=1;n<=12&&!first;n++) {
      const allow=oracle(n,{strict}), avoid=table(n,strict,true)
      for (let i=0;i<2**n;i++) {
        const w=word(n,i)
        assert.ok(allow.price(w)<=avoid.price(w))
        if (allow.price(w)<avoid.price(w)) {
          first=[w,allow.price(w),avoid.price(w)]
          break
        }
      }
    }
    assert.deepEqual(first,['MMMMMMM',6,7])
    console.log('First overwrite saving',strict,first)
  }
}
if(import.meta.main) await audit()
