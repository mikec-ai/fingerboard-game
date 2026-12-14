// One bounded set of real programs. No bundler or network dependency.
import assert from 'node:assert/strict'
import {readFileSync, writeFileSync} from 'node:fs'
import {anchor} from '../anchor.mjs'
import {auditTips} from '../../transfer/tips.mjs'

const n=24
const plans={}
for(let code=0;code<64;code++){
  const motif=code.toString(2).padStart(6,'0').replaceAll('0','M').replaceAll('1','V')
  const phases=anchor(n,motif)
  const {word}=auditTips(n,phases,{strict:true,visibility:'swing'})
  assert.equal(word,motif.repeat(n/6))
  plans[motif]=phases
}
const read=name=>readFileSync(new URL(name,import.meta.url),'utf8')
const html=read('index.html')
  .replace('/* style */',()=>read('style.css'))
  .replace('/* plans */',()=>JSON.stringify({n,plans}))
  .replace('/* player */',()=>read('player.js'))
if(!process.argv[2])throw Error('Usage: node build.mjs <output.html>')
writeFileSync(process.argv[2],html)
console.log(Object.keys(plans).length,'strict programs •',n,'marks •',Buffer.byteLength(html),'bytes')
