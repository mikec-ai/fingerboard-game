// Local phase demonstrator. Coordinates in a template are relative to
// the first hinge H. Shifting H translates every material preimage.
import {readFileSync,writeFileSync} from 'node:fs'
import assert from 'node:assert/strict'
import {expose} from '../support.mjs'

const n=2**18-1,i=12,phi=(1+Math.sqrt(5))/2
const f=[0,1]
while(f.length<=21)f.push(f.at(-1)+f.at(-2))
const turn=(h,sense='M')=>({h,left:true,sense})
const wrap=x=>(x*phi-Math.round(x*phi))*phi**i
const targets=[57,73,89].map(goal=>{
  let best=0
  for(let x=130700;x<=131700;x++)
    if(Math.abs(wrap(x)-goal)<Math.abs(wrap(best)-goal))best=x
  return best
})
const phases=[]
for(const m of [16,18,20])for(const half of [false,true]){
  const gaps=[]
  for(let j=m;j>=i;j-=2)gaps.push(2*f[j],f[j+1])
  if(half)gaps.pop()
  let D=0
  const plan=[turn(0),...gaps.map(g=>turn(D+=g))]
  const prep=expose(plan).map(w=>w.lo)
  assert.ok(prep.every(r=>Math.abs(wrap(r))<phi**3))
  const height=x=>gaps.reduce((y,g)=>Math.abs(y-g),Math.abs(x))
  const tips=prep.filter(r=>!height(r)).sort((a,b)=>a-b)
  const clearance=Math.min(...prep.map(height).filter(Boolean))
  assert.ok(clearance>=f[i-2])
  const d=f[i-8]
  assert.ok(wrap(-d)>0)
  for(const delta of [d,d+1]){
    const arms=expose([...plan,turn(D+delta,'V')]).slice(prep.length)
    const sorted=xs=>xs.sort((a,b)=>a-b)
    for(const v of [1,-1])
      assert.deepEqual(sorted(arms.filter(w=>w.value===v).map(w=>w.lo)),tips.map(r=>r-v*delta))
  }
  phases.push({m,half,gaps,D,prep,tips,clearance})
}
const data={n,i,d:f[i-8],targets,phases}
const read=name=>readFileSync(new URL(name,import.meta.url),'utf8')
const html=read('index.html')
  .replace('/* style */',()=>read('style.css'))
  .replace('/* data */',()=>JSON.stringify(data))
  .replace('/* script */',()=>read('player.js'))
if(!process.argv[2])throw Error('Usage: node build.mjs <output.html>')
writeFileSync(process.argv[2],html)
console.log(phases.length,'Fibonacci preparations •',Buffer.byteLength(html),'bytes')
