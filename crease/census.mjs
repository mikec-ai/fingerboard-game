import { solve } from './solver.mjs'
import { replay } from './replay.mjs'
import assert from 'node:assert/strict'

// BFS over vertex positions, including moves that strand incompatible creases.
// No lookahead. We can reflect the left side every time by mirror symmetry
// (invert future world bends if necessary). Coordinates normalized by translation.
function oracle(pattern) {
  const start = Array.from({length:pattern.length+2}, (_,i)=>i)
  const queue = [[start,0]], seen = new Set()
  for (const [x,depth] of queue) {
    const width = Math.max(...x)
    if (width===1) return depth
    for(let h=1;h<width;h++){
      const signs = new Set()
      for(let i=1;i<x.length-1;i++){
        if(x[i]===h && x[i-1]!==x[i+1])
          signs.add((x[i+1]>h)===(pattern[i-1]==='M'))
      }
      if(signs.size!==1) continue
      const next = x.map(v=>Math.abs(v-h)), key = next.join(',')
      if(!seen.has(key)){
        seen.add(key)
        queue.push([next,depth+1])
      }
    }
  }
  return Infinity
}
assert.throws(()=>replay('M',[]),/Unfinished/)
assert.throws(()=>replay('M',[{at:1,left:true,sense:'V'}]),/Wrong/)
assert.throws(()=>replay('M',[{at:0,left:true,sense:'M'}]),/hinge/)
assert.throws(()=>replay('MMM',[{at:2,left:true,sense:'V'},{at:3,left:true,sense:'M'}]),/Wrong/)
let total=0,wins=0,maxGap=0,example,checked=0
for (let n=1;n<=12;n++) {
  let better=0
  for (let i=0;i<2**n;i++) {
    const s=i.toString(2).padStart(n,'0').replaceAll('0','M').replaceAll('1','V')
    const a=solve(s,true), b=solve(s)
    replay(s,a); replay(s,b)
    assert.equal(b.length,oracle(s),s); checked++
    assert.ok(b.length<=a.length)
    total++
    if(a.length>b.length){wins++;better++}
    if(a.length-b.length>maxGap){
      maxGap=a.length-b.length
      example=[s,a.length,b.length]
      console.log('record',example)
    }
  }
  console.log(n,better,2**n)
}
console.log({total,wins,maxGap,example,checked})
