// Every middle range, including those that miss the sparsity target.
import {support,concentrate} from './support.mjs'
import {packet} from '../transfer/packet.mjs'
import {golden} from './golden.mjs'
import {upper} from './upper.mjs'
import {chunks} from '../transfer/packet-chunks.mjs'

console.log('planner,a,n,U,k,suffix_start,suffix_cost,count,minimum,period,misses,within_U_over_a,trials')
for(const m of [5,8,10,14,20,30,50])for(const planner of m<=14?[packet,chunks,upper,golden]:[packet,upper]){
  const n=2**m-1
  const plan=planner===upper?upper(n).phases:[...planner(n)]
  const {levels}=support(n,plan,{compact:planner===packet||planner===upper})
  for(const level of levels){
    const {U,cost,phase,count}=level
    if(Math.log2(U)<m/3||Math.log2(U)>2*m/3)continue
    for(const k of [1,2,4,8]){
      const {minimum,period,exceptions,trials}=concentrate(n,level,k)
      console.log([planner.name,m,n,U,k,phase,cost,count,minimum,period,exceptions,exceptions*m<=U,trials].join(','))
    }
  }
}
