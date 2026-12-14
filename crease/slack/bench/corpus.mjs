// Frozen before benchmarking. No import of a planner, verifier or bound.
import {createHash} from 'node:crypto'
import assert from 'node:assert/strict'

export const methods=['previous','plain','rollback']
export const samples=7, timeoutMs=10000, heapMiB=512
const reverse=s=>[...s].reverse().join('')
const opposite=s=>[...s].map(c=>c==='M'?'V':'M').join('')
function random(seed) {
  let x=seed
  return k=>{
    x ^= x<<13
    x ^= x>>>17
    x ^= x<<5
    return Math.floor((x>>>0)/2**32*k)
  }
}

// Unfold a legal left turn of size k. A stationary tail of k panels or
// more supplies k-1 mirrored signs. Every chosen script attains log2
// ceiling, so an independently replayed witness certifies optimality.
function unfold(s,k,label) {
  assert.ok(k>=1 && k<=s.length+1)
  return opposite(reverse(s.slice(0,k-1)))+label+s
}

function planted(group,n,density,seed,reflect=false) {
  const draw=random(seed), m=n/2
  const inner=group==='distributed' ? 30 : n
  const half=2**(Math.ceil(Math.log2(inner))-1)
  const sizes=[]
  for(let k=1;k<half;k*=2) sizes.push(k)
  sizes.push(inner-half)
  if(n!==inner) sizes.push(n-inner)
  let word=''
  for(const k of sizes) word=unfold(word,k,draw(2)?'V':'M')
  assert.equal(word.length,n-1)
  assert.equal(sizes.length,Math.ceil(Math.log2(n)))
  // Each pair about m can contain at most one pin. This makes the first
  // greedy fold legal. Force equal pinned marks on opposite sides of
  // specific later hinges by prescribing positions in the planted word.
  let force
  if(n===inner) {
    const t=(n+2)/4
    const pins=[m-1,m+2,m+2*t-3,m+2*t-2]
    // Pin the shorter optimal opening so the first projected pair at
    // the midpoint agrees with its far mate at 2t-3 after reflection.
    word=word.slice(0,m-2)+word[m]+word.slice(m-1)
    force=new Set(pins)
  } else {
    // Distributed loss: N -> 30 -> 16. Both first choices ending at
    // 32, and both half turns from the greedy survivor, must fail.
    function choose(required,selected) {
      if(!required.length) return selected
      const [[h,l,r], ...rest]=required
      for(let d=1;d<Math.min(h-l,r-h);d++) {
        const i=h-d, j=h+d
        if(i===m || j===m || selected.has(n-i) || selected.has(n-j)) continue
        if(word[i-1]!==word[j-1]) continue
        const result=choose(rest,new Set([...selected,i,j]))
        if(result) return result
      }
    }
    force=choose([[n-32,0,n],[32,0,n],[m+Math.floor(m/2),m,n],
      [n-Math.floor(m/2),m,n]],new Set())
    assert.ok(force,'Missing required obstruction')
  }
  const pairs=[]
  for(let i=1;i<m;i++) if(!force.has(i) && !force.has(n-i)) pairs.push(i)
  const count=Math.round((n-1)*density/100)
  assert.ok(force.size<=count && count<m)
  while(force.size<count) {
    const [i]=pairs.splice(draw(pairs.length),1)
    force.add(draw(2)?i:n-i)
  }
  const partial=[...word].map((c,i)=>force.has(i+1)?c:'?').join('')
  const signs=reflect?reverse(partial):partial
  return {group,id:group+'-'+n+'-'+density,seed,strip:{signs,gaps:Array(n).fill(1)},
    sizes:sizes.reverse(),reflect}
}

export function corpus() {
  const cases=[21,24,27,30,33,36].map((p,i)=>planted('primary',62,p,0x147aa325+i*0x051ed23f,!!(i%2)))
  for(const n of [58,54,46])
    for(const d of [24,39]) cases.push(planted('distributed',n,d,0x87b1f305+n*397+d,d===39))
  for(const n of [30,126])
    for(const d of [25,40]) cases.push(planted('scale',n,d,0xed75b201+n*431+d,d===40))
  const add=(id,signs,gaps=Array(signs.length+1).fill(1))=>
    cases.push({group:'control',id,strip:{gaps,signs}})
  add('all-free','?'.repeat(61))
  add('history','M????VM')
  add('hard-pins','MMMMVVM')
  add('one-color','M'.repeat(13))
  add('alternating','MV'.repeat(7))
  const draw=random(0x40d70f87)
  add('random',Array.from({length:13},()=>'?MVVMM'[draw(6)]).join(''))
  add('unequal','M???M??',[3,1,1,2,2,1,1,3])
  add('incompatible','M???V??',[3,1,1,2,2,1,1,3])
  add('valley','??',[2,1,2])
  return cases
}
export function fingerprint() {
  const spec={methods,samples,timeoutMs,heapMiB,cases:corpus()}
  return createHash('sha256').update(JSON.stringify(spec)).digest('hex')
}
if(import.meta.main) console.log(fingerprint())
