// Infinite strip. Only original integer positions 1..n may bend.
// After every phase unfold completely. Original signs keep the last bend.
// Orient folded coordinates anew after each bend: x -> |x-h|. This
// always moves the left side. Global reflection changes no reachable
// pattern since all world senses are independently selectable.
import assert from 'node:assert/strict'
const all=n=>2**n-1
const size=mask=>{let k=0;for(;mask;mask&=mask-1) k++;return k}
const vec=n=>Array.from({length:n+2},(_,i)=>i)

function phases(n){
  const output=[]
  function visit(x,reach,steps,bent){
    for(let h=1;h<=reach;h++){
      let up=0,down=0
      for(let i=1;i<=n;i++) if(x[i]===h && x[i-1]!==x[i+1]){
        if(x[i-1]<h) up|=1<<(i-1)
        else down|=1<<(i-1)
      }
      const touched=up|down
      assert.ok(touched && !(touched&bent))
      assert.equal(Math.abs(size(up)-size(down)),steps.length?0:1)
      const next=[...steps,{h,up,down}]
      const union=bent|touched
      assert.ok(size(union)<=all(next.length))
      output.push({steps:next,union})
      // Farthest preimage on each infinite ray increases by h.
      const limit=steps.length ? reach-h : Math.min(h-1,n-h)
      visit(x.map(v=>Math.abs(v-h)),limit,next,union)
    }
  }
  visit(vec(n),n,[],0)
  return output
}

function potential(L){
  let total=0
  for(let i=1;i<=L;i++){
    const s=Math.floor(Math.log2(i))
    total+=(s+1)/2**s
  }
  return total
}

// Solve backward. Each bit still needs to receive its final correct
// direction. If a phase touches any such bit, it must satisfy it now.
function optimize(n,target=all(n)){
  const list=phases(n).sort((a,b)=>b.steps.length-a.steps.length)
  const dp=new Map([[0,{cost:0,plan:[]}]])
  function solve(mask){
    if(dp.has(mask))return dp.get(mask)
    let best={cost:size(mask),plan:[]}
    for(let j=1;j<=n;j++) if(mask&(1<<(j-1))) best.plan.push([[j,target&(1<<(j-1))?'M':'V']])
    const floor=Math.ceil(Math.log2(size(mask)+1))
    if(floor!==best.cost) outer:for(const {steps,union} of list){
      const left=mask&~union
      if(left===mask || steps.length+Math.ceil(Math.log2(size(left)+1))>=best.cost)continue
      const chosen=[]
      for(const {h,up,down} of steps){
        const m=mask & ((up&target)|(down&~target))
        const v=mask & ((down&target)|(up&~target))
        if(m && v)continue outer
        chosen.push([h,v?'V':'M'])
      }
      const prefix=solve(left), cost=prefix.cost+steps.length
      if(cost<best.cost) best={cost,plan:[...prefix.plan,chosen]}
      if(cost===floor) break
    }
    dp.set(mask,best)
    return best
  }
  return {...solve(all(n)),states:dp.size,shapes:list.length}
}

// Independent replay over a padded interval. A coordinate with an
// exterior preimage is illegal. The two rays past the padding are
// monotone and their nearest values are beyond each chosen hinge.
function check(n,plan,target=all(n)){
  const margin=2*n+4
  let correct=0,steps=0
  for(const phase of plan){
    const before=n-size(correct)
    let x=Array.from({length:2*margin+n+1},(_,i)=>i-margin)
    let used=0,surplus=0
    for(const [h,s] of phase){
      assert.ok(x.at(-1)>h && (!used?x[0]<h:x[0]>h))
      let crossings=0
      for(let i=1;i+1<x.length;i++){
        if(x[i]!==h || x[i-1]===x[i+1]) continue
        const position=i-margin
        assert.ok(position>0 && position<=n,'exterior crease '+position)
        const bit=1<<(position-1)
        assert.ok(!(used&bit))
        used|=bit;crossings++
        const m=(s==='M')===(x[i-1]<h)
        const hit=m===Boolean(bit&target)
        if(hit) correct|=bit
        else correct&=~bit
        surplus+=hit?1:-1
      }
      assert.ok(crossings)
      x=x.map(v=>Math.abs(v-h))
      steps++
    }
    const after=n-size(correct)
    assert.ok(surplus<=1 && size(used)<=all(phase.length))
    assert.ok(potential(before)-potential(after)<=phase.length)
  }
  assert.equal(correct,all(n))
  return steps
}

for(let n=1;n<=15;n++){
  const result=optimize(n)
  assert.equal(check(n,result.plan),result.cost)
  assert.ok(result.cost>=potential(n))
  const alternating=all(n)&0x55555555
  const flip=result.plan.map(phase=>{
    let parity=0
    return phase.map(([h,s])=>{
      parity^=h&1
      return [h,parity?s:(s==='M'?'V':'M')]
    })
  })
  assert.equal(check(n,flip,alternating),result.cost)
  console.log(JSON.stringify({n,lower:potential(n),...result}))
}
assert.throws(()=>check(5,[[[2,'M'],[2,'M']]]),/exterior crease/)
