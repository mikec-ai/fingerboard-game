// A single strict entry point for repeating motifs. Keep the asymptotic
// construction independent of the size-dependent practical comparison.
import {classify} from '../transfer/periodic.mjs'
import {anchor} from '../universal/anchor.mjs'
import {golden} from './golden.mjs'
import {chooseUpper} from './upper.mjs'

export function* compile(n,motif,{policy='order'}={}){
  if(!Number.isSafeInteger(n)||n<0||n>2**50)throw new RangeError('mark count')
  if(!['order','practical'].includes(policy))throw new TypeError('policy')
  const {mixed,constant,sign}=classify(motif)
  if(mixed){
    yield* anchor(n,motif,{proof:policy==='order'})
    return
  }
  if(!constant.includes(null)){
    const solve=policy==='order'?golden:chooseUpper
    yield* solve(n,{first:sign(1),pleat:sign(2)!==sign(1)})
    return
  }
  if(policy==='practical'){
    yield* anchor(n,motif)
    return
  }
  // The slow-branch proof applies separately to each residue copy.
  // Affine dilation leaves every off-lattice site off the hinge.
  const p=motif.length
  for(let r=1;r<=Math.min(n,p);r++){
    const count=1+Math.floor((n-r)/p)
    for(const row of golden(count,{first:sign(r)})){
      yield row.map(t=>({...t,h:r+p*(t.h-1)}))
    }
  }
}
