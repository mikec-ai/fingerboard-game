import {shortestIndex,shortestAssigned} from './assigned.mjs'
import {cutIndex} from './cuts.mjs'
import {replay} from '../mixed/oracle.mjs'
import {createHash} from 'node:crypto'
import assert from 'node:assert/strict'
import test from 'node:test'

// Separate interval reference. Recompute the projected overlap on every
// opening in physical coordinates. No jump tables or dominance pruning.
test('online queries match every direct interval cost on both sides of scale boundaries', () => {
  const H=createHash('sha256')
  let intervals=0,feasible=0,plans=0,seed=123456789,strips=0
  const rand=()=>seed=(Math.imul(seed,1664525)+1013904223)>>>0
  for(let b=32;b<=256;b*=2)for(let n=b-1;n<=b+1;n++)for(let t=0;t<12;t++) {
    const gaps=Array.from({length:n},(_,k)=>{
      switch(t) {
        case 0: return 1
        case 1: return k+1
        case 2: return n-k
        case 3: return 1+(k%3)
        case 4: return Math.min(k+1,n-k)
        case 5: return k===n-1 ? 1 : 2
        default: return 1+rand()%3
      }
    })
    let signs=Array.from({length:n-1},(_,j)=> (t===0||t===1||t===2||t===4 ? ((j+1)/((j+1)&-(j+1)))%4===1 :rand()>>>31)?'V':'M').join('')
    if(t>=8&&n%2===0) {
      for(let j=0;j<n/2;j++) gaps[n-1-j]=gaps[j]
      signs=signs.slice(0,n/2)+[...signs.slice(0,n/2-1)].reverse().map(c=>c==='M'?'V':'M').join('')
    }
    strips++
    const index=shortestIndex({gaps,signs})
    const cuts=cutIndex({gaps,signs})
    const x=[0]
    for(const g of gaps)x.push(x.at(-1)+g)
    const F=Array.from({length:n+1},()=>new Float64Array(n+1))
    for(let w=1;w<=n;w++)for(let l=0,r=w;r<=n;l++,r++) {
      intervals++
      let opt=w===1?0:Infinity
      for(let h=l+1;h<r;h++) {
        const a=x[h]-x[l], b=x[r]-x[h], overlap=Math.min(a,b)
        let d=1,good=true
        for(;;d++) {
          const left=x[h]-x[h-d], right=x[h+d]-x[h]
          if(left>=overlap&&right>=overlap) break
          if(left!==right||signs[h-1-d]===signs[h-1+d]){good=false;break}
        }
        if(!good)continue
        if(a<=b)opt=Math.min(opt,1+F[h][r])
        if(b<=a)opt=Math.min(opt,1+F[l][h])
      }
      F[l][r]=opt
      assert.equal(cuts.possible(l,r),Number.isFinite(opt))
      if(opt!==index.cost(l,r))throw Error('cost '+[n,t,l,r,opt,index.cost(l,r)])
      H.update(String(opt)+'\n')
      if(Number.isFinite(opt))feasible++
      if(w===n||n<=65||(l*17+r*13)%37===0) {
        const p=index.plan(l,r)
        if((p?.moves.length??Infinity)!==opt) throw Error('plan '+[n,t,l,r])
        if(p){
          plans++
          replay({gaps:gaps.slice(l,r),signs:signs.slice(l,r-1)},{foldable:true,moves:p.moves.map(m=>({...m,at:m.at-l}))})
        }
        if(w===n&&(shortestAssigned({gaps,signs})?.moves.length??Infinity)!==opt) throw Error('one-shot')
      }
    }
  }
  assert.deepEqual({strips,intervals,feasible,plans},{strips:144, intervals:1575408, feasible:699272, plans:65336})
  assert.equal(H.digest('hex'),'25b2b6047ca34219b73fefb36f53cac6c4684cb1aa098d712f484ffe121a2c65')
})
