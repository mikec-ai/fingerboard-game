// node crease/frontier/bench.mjs > /tmp/measurements.json
// Each timed sample builds an index including the blocker map and total.
// The independent archive audit recomputes deterministic fields only.
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { cpus } from 'node:os'
import { fileURLToPath } from 'node:url'
import assert from 'node:assert/strict'
import { baseline, adaptive } from './baseline.mjs'
import { mixedIndex } from './mixed.mjs'

export const sizes = [256,1024,4096]
const methods = {baseline, adaptive, mixed:mixedIndex}
const rounds = 5

export function families(n) {
  if (!Number.isInteger(Math.log2(n)) || n<8) throw RangeError('Expected a power of two ≥ 8')
  const equal = Array(n).fill(1)
  const unknown = '?'.repeat(n-1)
  // Recursive symmetric heights. At eight panels this is 3,1,1,2,2,1,1,3.
  // Mark 1 and mark n/2+1 both pair with mark n-1 and must agree.
  const nested = equal.map((_,i)=>{
    if (!i || i===n-1) return Math.log2(n)
    const k=i+i%2
    return 31-Math.clz32(k & -k)
  })
  const pins = sign=>'M'+unknown.slice(0,n/2-1)+sign+unknown.slice(n/2+1)
  // Odd end-wall interval [n/4,3n/4+1) has no opening. In the last
  // family short three-panel blockers keep the sliding windows tiny.
  return {
    equal:{gaps:equal,signs:unknown},
    nested:{gaps:nested,signs:pins('V')},
    repaired:{gaps:nested,signs:pins('M')},
    blocked:{gaps:equal.map((_,i)=>i===n/4 || i===3*n/4 ? 2 : 1),signs:unknown},
    islands:{gaps:equal.map((_,i)=>i%64===1 || i%64===57 ? 2 : 1),signs:unknown},
    short:{gaps:equal.map((_,i)=>i%2 ? 1 : 2),signs:unknown}
  }
}

// For each right boundary the prefix blocker specifies both the last
// impossible start and its first impossible end. This determines all
// answers by restriction. Include flat parts of the staircase too.
function signature(index,n) {
  const hash=createHash('sha256')
  let count=0n
  for (let r=1; r<=n; r++) {
    const block=index.blocker(0,r)
    const last=block?.l ?? -1
    assert.equal(index.possible(last+1,r),true)
    if (block) {
      assert.equal(index.possible(last,r),false)
      assert.ok(block.r<=r)
      assert.equal(index.possible(last,block.r),false)
      assert.equal(index.possible(last,block.r-1),true)
    }
    hash.update(JSON.stringify(block)+'\n')
    count+=BigInt(r-1-last)
  }
  assert.equal(index.count,count)
  return {count:String(count),frontier:hash.digest('hex')}
}

function measure(method,family,n) {
  const build=methods[method], input=families(n)[family]
  const warm=Object.values(families(128))
  for (let i=0;i<5;i++) for (const strip of warm) build(strip)
  build(input)
  let info
  const ms=[]
  for (let i=0;i<rounds;i++) {
    global.gc()
    const t=performance.now()
    const index=build(input)
    ms.push(performance.now()-t)
    const result={...signature(index,n),...index.stats}
    if (info) assert.deepEqual(result,info)
    info=result
  }
  return {...info,ms,median:ms.toSorted((a,b)=>a-b)[rounds>>1],peakKiB:process.resourceUsage().maxRSS}
}

function corpus(run) {
  const hash=createHash('sha256')
  const rows=[]
  for (const n of sizes) for (const [family,strip] of Object.entries(families(n))) {
    hash.update(JSON.stringify([n,family,strip])+'\n')
    const row={n,family}
    const order=Object.keys(methods)
    order.push(...order.splice(0,rows.length%order.length))
    for (const method of order) {
      const {count,frontier,...data}=run(method,family,n,strip,rows.length)
      if (row.count!==undefined) {
        assert.equal(count,row.count)
        assert.equal(frontier,row.frontier)
      }
      Object.assign(row,{count,frontier,[method]:data})
    }
    rows.push(row)
  }
  return {inputs:hash.digest('hex'),rows}
}

// No subprocesses or timing assertions during routine correctness checks.
export function audit(archive) {
  const result=corpus((method,family,n,strip,i)=>{
    const index=methods[method](strip)
    const {ms,median,peakKiB}=archive.rows[i][method]
    assert.ok(Array.isArray(ms) && ms.length===rounds && ms.every(m=>Number.isFinite(m) && m>0))
    assert.equal(median,ms.toSorted((a,b)=>a-b)[rounds>>1])
    assert.ok(Number.isInteger(peakKiB) && peakKiB>0)
    return {...signature(index,n),...index.stats,ms,median,peakKiB}
  })
  assert.equal(archive.inputs,result.inputs)
  assert.deepEqual(archive.rows,result.rows)
}

if (import.meta.main) {
  if (process.argv[2]==='measure') {
    const [method,family,n]=process.argv.slice(3)
    console.log(JSON.stringify(measure(method,family,Number(n))))
  } else {
    const result=corpus((method,family,n)=>{
      const raw=execFileSync(process.execPath,['--expose-gc',fileURLToPath(import.meta.url),
        'measure',method,family,String(n)],{encoding:'utf8'})
      const data=JSON.parse(raw)
      console.error(n,family,method,data.median.toFixed(3))
      return data
    })
    console.log(JSON.stringify({node:process.version,cpu:cpus()[0].model,platform:process.platform,...result},null,2))
  }
}
