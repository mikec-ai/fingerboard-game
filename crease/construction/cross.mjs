// Optional differential test with Claude's unmodified, independent search.
// See README for the exact revision. No code from that branch is bundled.
import {resolve} from 'node:path'
import {pathToFileURL} from 'node:url'
import assert from 'node:assert/strict'
import {pebble} from './pebble.mjs'
import {sweep} from './sweep.mjs'
import {pleat} from './pleat.mjs'
const {makeSim} = await import(pathToFileURL(resolve(process.argv[2])).href)
let steps = 0, chosen = 0, checked = 0
// 59 maps to the reference state's separator (ASCII 124).
for(let n=1;n<=58;n++){
  const sim = makeSim(n)
  for(const first of ['M','V']) for(const method of [sweep,pebble,pleat]){
    const program = method===pleat ? pleat(n,first) : method(n,{first,pleat:true})
    let M=0, V=0
    for(const phase of program){
      let key=sim.keyOf(sim.flat())
      // Simulator fixes cell zero by turning the whole world over
      // whenever the left material ray moves. Track the affine change.
      let sign=1, base=1
      for(const {h,left,sense,layers} of phase){
        const p=1+sign*(h-base)
        const sd=(left?-1:1)*sign, top=(sense==='V')===(sign===1)
        const matches=sim.folds(key,layers?'some':'all').filter(t=>
          t.p===p && t.sd===sd && t.top===top && (!layers || t.j===layers))
        assert.equal(matches.length,1,JSON.stringify({n,p,sd,top,layers,h,method:method.name}))
        const step=matches[0]
        steps++
        key=step.key
        if(layers){ chosen++; assert.equal(step.cnt,layers) }
        if(n<=31) {
          M=(M&~step.V)|step.M
          V=(V&~step.M)|step.V
        }
        // Both rays move on the second turn of each crimp.
        if(layers || (sd===-1 && p>=1)) {sign=-sign; base=2*h-base}
      }
    }
    // The reference simulator uses 32-bit masks. Compare full output
    // only for short strips. Longer programs still check every motion.
    if(n<=31){
      checked++
      for(let i=0;i<n;i++){
        const mountain=(i%2===0)===(first==='M')
        assert.equal((M>>>i)&1,+mountain)
        assert.equal((V>>>i)&1,+!mountain)
      }
    }
  }
}
console.log({steps,chosen,checked})
