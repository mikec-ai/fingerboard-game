// Audit of the page-6 arguments against the exhaustive table.
import { buildTable, encode, decode } from './table.mjs'
import { child } from './lib.mjs'
import { shortestMixed, canonical, project } from '../../review/mixed.mjs'
import { spanBound, capacityBound, singletonBound } from '../../review/explore/span.mjs'
const NB=+(process.argv[2]??13), NS=+(process.argv[3]??11)
const T=buildTable(NB)
const opt=w=>T[w.length][encode(w)]
const flip=c=>c==='M'?'V':c==='V'?'M':'?'
// same predicate as Codex's (not exported there); re-stated for the audit
function weaker(deep,shallow,left){const shift=left?shallow.length-deep.length:0;let even=0,odd=0
  for(let i=0;i<deep.length;i++) if(deep[i]!=='?'){const other=shallow[shift+i];if(other==='?')return false
    const rel=deep[i]===other?1:-1;if(i%2){if(odd&&odd!==rel)return false;odd=rel}else{if(even&&even!==rel)return false;even=rel}}
  return true}
const res={boundsWords:0,span:0,cap:0,single:0,spanTight:0,capTight:0,singleTight:0,widthTight:0,canonViol:0,parityViol:0,domPairs:0,domViol:0,restrViol:0,solverWords:0,solverViol:0,maxGapCap:0,maxGapSingle:0}
const first={}
const note=(k,v)=>{res[k]++; first[k]??=v}
for(let n=1;n<=NB;n++){
  for(let code=0;code<3**n;code++){
    const w=decode(code,n), o=T[n][code]
    res.boundsWords++
    const sp=Math.max(spanBound(w),Math.ceil(Math.log2(n+1))), cp=capacityBound(w), sg=singletonBound(w)
    if(sp>o) note('span',w); if(cp>o) note('cap',w); if(sg>o) note('single',w)
    if(sp===o)res.spanTight++; if(cp===o)res.capTight++; if(sg===o)res.singleTight++; if(Math.ceil(Math.log2(n+1))===o)res.widthTight++
    if(o-cp>res.maxGapCap){res.maxGapCap=o-cp;first.maxGapCap=w}
    if(o-sg>res.maxGapSingle){res.maxGapSingle=o-sg;first.maxGapSingle=w}
    if(opt(canonical(w))!==o) note('canonViol',w)
    // flipping one index parity preserves the optimum
    const f=[...w].map((c,i)=>i%2?flip(c):c).join(''); if(opt(f)!==o) note('parityViol',w)
    // restriction: dropping an end mark never increases the optimum
    if(n>1&&(opt(w.slice(1))>o||opt(w.slice(0,-1))>o)) note('restrViol',w)
    if(n<=NS){
      // dominance claim on same-end children
      for(const left of [true,false]){const kids=[]
        for(let k=Math.floor((n+1)/2);k>=1;k--){const h=left?k:n+1-k;const t=child(w,h,left);if(t===null)continue
          for(const dp of kids) if(weaker(dp,t,left)){res.domPairs++; if(opt(dp)>opt(t)) note('domViol',w+' deep '+dp+' shallow '+t)}
          kids.push(t)}}
      res.solverWords++
      const strip={gaps:Array(n+1).fill(1),signs:w}
      for(const o2 of [{},{quotient:false,dominance:false,bound:'width'},{dominance:false,bound:'width'},{quotient:false,bound:'width'},{quotient:false,dominance:false,bound:'span'},{quotient:false,dominance:false,bound:'capacity'}])
        if(shortestMixed(strip,o2).turns!==o) note('solverViol',w+JSON.stringify(o2))
    }
  }
}
console.log(JSON.stringify({NB,NS,res,first},null,1))
