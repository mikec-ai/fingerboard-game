import { createHash } from 'node:crypto'

// Seed chosen before running the solvers. Related cuts, reflected pieces,
// and pin variants are a stress test, not independent workload samples.
export function challenge() {
  let state = 136291
  const draw = n => (state = state*48271 % 2147483647) % n
  const sign = () => 'MV'[draw(2)]
  const flip = s => s==='M' ? 'V' : 'M'
  const random = n => Array.from({length:n},sign).join('')
  function grow(n) {
    let gaps=[211], signs=''
    while (gaps.length<=n) {
      const k=1+draw(Math.min(gaps.length,n+1-gaps.length))
      if (draw(2)) {
        gaps.reverse()
        signs=[...signs].reverse().join('')
      }
      const arm=gaps.slice(0,k).reverse()
      if (draw(4)!==0) arm[0]=1+draw(arm[0])
      gaps=arm.concat(gaps)
      signs=[...signs.slice(0,k-1)].reverse().map(flip).join('')+sign()+signs
    }
    return {gaps,signs}
  }
  const rows=[]
  function add(family,{gaps,signs}) {
    const n=signs.length
    const words=[signs, '?'.repeat(n), random(n)]
    for (const period of [2,3,4]) {
      words.push([...signs].map(x=>draw(period) ? x : '?').join(''))
      const changed=[...words.at(-1)]
      const i=draw(n)
      changed[i]=flip(signs[i])
      words.push(changed.join(''))
    }
    const prices=Array.from(signs,()=>[draw(13),draw(13)])
    rows.push({family,gaps,words:[...new Set(words)],prices})
  }
  for (let n=8; n<=12; n++) {
    for (let i=0; i<3; i++) add('grown',grow(n))
    const wide=grow(n)
    const factor=Math.floor(Number.MAX_SAFE_INTEGER / wide.gaps.reduce((a,b)=>a+b))
    add('scaled',{...wide,gaps:wide.gaps.map(g=>g*factor)})
    for (let p=2; p<=3; p++) {
      const gaps=Array.from({length:n+1},(_,i)=>i<p ? 7 : 41)
      if (p===2) gaps.reverse()
      add('plateau',{gaps,signs:random(n)})
    }
    const core=grow(n-4)
    add('blocked',{gaps:[997,47,...core.gaps,53,997],signs:random(2)+core.signs+random(2)})
    const half=Array.from({length:n>>1},()=>1+draw(7))
    add('mirror',{gaps:half.concat(n%2 ? [8,8] : [8],half.toReversed()),signs:random(n)})
  }
  return rows
}

export const sha256 = rows => createHash('sha256')
  .update(rows.map(row=>JSON.stringify(row)+'\n').join('')).digest('hex')
