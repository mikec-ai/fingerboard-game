import { solve } from './solver.mjs'
import { rng } from './lib.mjs'
import { shortestMixed } from '../../review/mixed.mjs'
const n=+process.argv[2], which=process.argv[3]??'codex', R=rng(+(process.argv[4]??5))
const f=w=>which==='codex'?shortestMixed({gaps:Array(n+1).fill(1),signs:w}).stats.states:solve(w).stats.states
let best={v:0}
for(let rs=0;rs<6;rs++){
  let w=Array.from({length:n},()=>'MV?'[(R()*3)|0]), v=f(w.join(''))
  for(let it=0;it<400;it++){const u=[...w]; const i=(R()*n)|0; u[i]='MV?'[(R()*3)|0]; if(R()<.3){const j=(R()*n)|0;u[j]='MV?'[(R()*3)|0]}
    const x=f(u.join('')); if(x>=v){w=u;v=x}}
  if(v>best.v) best={v,w:w.join('')}
}
console.log(n,which,best.v,best.w)
