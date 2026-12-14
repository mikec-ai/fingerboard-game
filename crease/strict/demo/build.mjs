import {readFileSync,writeFileSync} from 'node:fs'
import {packet} from '../../transfer/packet.mjs'
import {chunks} from '../../transfer/packet-chunks.mjs'
import {support,concentrate} from '../support.mjs'
const read=file=>readFileSync(new URL(file,import.meta.url),'utf8')
const n=255
function trace(planner){
  const plan=planner(n)
  const {steps,cost}=support(n,plan,{details:true})
  const rows=[]
  const seen=new Set()
  const snapshots=[{phase:plan.length+1,count:0,gain:0,cost:0,fresh:[],touched:[],hinges:[]}]
  for(const {phase,count,gain,cost,writes} of steps){
    const fresh=[]
    for(const row of writes)if(!seen.has(row.lo)){
      fresh.push(row.lo)
      seen.add(row.lo)
      rows.push(row)
    }
    const U=2**Math.floor(Math.log2(count))
    const fits=[1,2,4].map(k=>concentrate(n,{U,count,rows},k))
    const hinges=plan[phase-1].map(t=>t.sense+t.h)
    snapshots.push({phase,count,gain,cost,fresh,touched:writes.map(r=>r.lo),U,fits,hinges})
  }
  return {cost,snapshots}
}
if(!process.argv[2])throw Error('Usage: node build.mjs <output.html>')
const data={n,Packet:trace(packet),Chunks:trace(chunks)}
const html=read('index.html')
  .replace('/* style */',()=>read('style.css'))
  .replace('/* data */',()=>JSON.stringify(data))
  .replace('/* player */',()=>read('player.js'))
writeFileSync(process.argv[2],html)
console.log('Study 017 •',Buffer.byteLength(html),'bytes')
