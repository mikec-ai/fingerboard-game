import assert from 'node:assert/strict'
import {anchor,cost} from './anchor.mjs'
import {priceProgram} from './price.mjs'
import {auditPrice} from './price-audit.mjs'
import {periodic,classify} from '../transfer/periodic.mjs'
import {checkPattern} from '../transfer/periodic-audit.mjs'
import {grid} from '../construction/grid.mjs'
import {auditGrid} from '../construction/grid.audit.mjs'

console.log('j,n,motif,strict015,anchor,anchorFixed,grid014,paired,pairedWideCountOnly')
for(const j of [5,8,10,14,20,30,50]){
  const n=2**j-1
  for(const w of ['M','MMV','MMVV','VVMVMMV','MMMV']){
    const checked=ps=>{
      assert.deepEqual(checkPattern(n,ps,w),{ok:true})
      return cost(ps)
    }
    const row=[j,n,w,checked(periodic(n,w)),checked(anchor(n,w)),
      classify(w).mixed?checked(anchor(n,w,{proof:true})):null]
    if(w==='M'){
      const old=grid(n),pair=priceProgram(n)
      assert.equal(auditGrid(n,old).cost,cost(old))
      assert.deepEqual(auditPrice(n,pair),{ok:true,cost:pair.price})
      row.push(cost(old),pair.price,priceProgram(n,{wide:true}).price)
    }else row.push(null,null,null)
    console.log(row.join(','))
  }
}
