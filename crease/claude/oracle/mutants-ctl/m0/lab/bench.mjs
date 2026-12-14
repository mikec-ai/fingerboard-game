// Run once per independent method/size/family. Timing is supplementary.
// All compared answers must have the same cost and pass the same checker.
import {execFileSync} from 'node:child_process'
import {createHash} from 'node:crypto'
import {cpus} from 'node:os'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
import {families,quadratic,verify} from './quadratic.mjs'
import {sparse} from './sparse.mjs'
import {dyadic} from './dyadic.mjs'

const methods = {
  quadratic: s=>({moves:quadratic(s),states:(s.length+1)*(s.length+2)/2}),
  sparse: s=>{
    const {moves,threshold,heavy,wideStates,bandStates}=sparse(s)
    return {moves,states:wideStates+bandStates,threshold,heavy}
  },
  dyadic,
}

if (process.argv[2]==='measure') {
  const [, , , name, family, size, rounds]=process.argv
  const solve=methods[name]
  const p=families(+size)[family]
  const warm=families(384)
  for (let i=0;i<10;i++) for (const input of Object.values(warm)) solve(input)
  let info
  const ms=[]
  for (let t=0;t<+rounds;t++) {
    global.gc()
    const start=performance.now()
    const {moves,...stats}=solve(p)
    ms.push(performance.now()-start)
    verify(p,moves)
    const result={...stats,turns:moves.length}
    if (info) assert.deepEqual(result,info)
    info=result
  }
  console.log(JSON.stringify({...info,ms,median:ms.toSorted((a,b)=>a-b)[ms.length>>1],
    peakKiB:process.resourceUsage().maxRSS}))
} else {
  const rows=[]
  const hashes=createHash('sha256')
  for (const n of [512,4096,16384]) {
    for (const [family,input] of Object.entries(families(n))) {
      hashes.update(JSON.stringify([n,family,input])+'\n')
      const row={n,family}
      const names=Object.keys(methods)
      const offset=rows.length%names.length
      for (const name of names.slice(offset).concat(names.slice(0,offset))) {
        const output=execFileSync(process.execPath,['--expose-gc',fileURLToPath(import.meta.url),
          'measure',name,family,String(n),'5'],{encoding:'utf8'})
        row[name]=JSON.parse(output)
      }
      assert.equal(row.quadratic.turns,row.sparse.turns)
      assert.equal(row.quadratic.turns,row.dyadic.turns)
      console.error(n,family,row.dyadic.turns,...names.map(m=>row[m].median.toFixed(3)))
      rows.push(row)
    }
  }
  console.log(JSON.stringify({node:process.version,cpu:cpus()[0].model,platform:process.platform,
    inputs:hashes.digest('hex'),rows},null,2))
}
