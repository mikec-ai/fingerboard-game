// Compare fixed patterns, then look for different true costs within the
// same factor counts and endpoint contexts, even fixing last exits.
import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {oracle} from './hard-audit.mjs'
import {fileURLToPath} from 'node:url'

const examples=JSON.parse(execFileSync('python3',['-B','-c',`
from runpy import run_path
import json
from hard import easy, Deck
cross=run_path('hard-cross.py')['word']
print(json.dumps([[easy(n), cross(n), Deck(easy(n), (n.bit_length()-1)//2).word(0)]
                  for n in range(1,16)]))
`],{cwd:fileURLToPath(new URL('.',import.meta.url)),encoding:'utf8'}))

function key(word,h) {
  const exits=new Map()
  for(let i=h;i<word.length;i++) {
    const v=word.slice(i-h,i)
    exits.set(v,(exits.get(v)??'')+word[i])
  }
  return JSON.stringify([word.slice(0,h),[...exits].sort().map(([v,s])=>
    [v,s.length,s.replaceAll('M','').length,s.at(-1)])])
}
function factors(word,h){
  return Array.from({length:word.length-h+1},(_,i)=>word.slice(i,i+h)).sort()
}
console.log('n policy uniform pleat Thue-Morse MMVV CRT deBruijn rank0')
let tm='M'
while(tm.length<15) tm+=tm.replace(/[MV]/g,c=>c==='V'?'M':'V')
for(let n=1;n<=15;n++){
  const controls=['M'.repeat(n),'MV'.repeat(n).slice(0,n),tm.slice(0,n),
                  'MMVV'.repeat(n).slice(0,n),...examples[n-1]]
  for(const strict of [true,false]){
    const o=oracle(n,{strict})
    console.log(n,strict?'strict':'carry',...controls.map(w=>o.price(w)))
    if (n!==15) continue
    for(const h of [1,2,3,4]){
      const groups=new Map()
      for(let i=0;i<2**n;i++){
        const w=i.toString(2).padStart(n,'0').replaceAll('0','M').replaceAll('1','V')
        const k=key(w,h), cost=o.price(w)
        if(!groups.has(k)) groups.set(k,{a:w,b:w,lo:cost,hi:cost})
        const t=groups.get(k)
        if(cost<t.lo) {t.lo=cost;t.a=w}
        if(cost>t.hi) {t.hi=cost;t.b=w}
      }
      const gap=t=>t.hi-t.lo
      const best=[...groups.values()].reduce((a,b)=>gap(a)>=gap(b)?a:b)
      const {a,b,lo,hi}=best
      for(let j=1;j<=h+1;j++) assert.deepEqual(factors(a,j),factors(b,j))
      assert.equal(a.slice(-h),b.slice(-h))
      console.log('matched through',h+1,a,lo,b,hi)
      if(strict && h===2)console.log('plans',JSON.stringify([o.plan(a),o.plan(b)]))
    }
  }
}

if (process.argv[2]) {
  const {readFileSync,writeFileSync}=await import('node:fs')
  const {replay}=await import('../construction/verify.mjs')
  const {auditTips}=await import('../transfer/tips.mjs')
  const words=JSON.parse(execFileSync('python3',['-B','-c',`
from hard import Deck
import json
d=Deck('MMMMMVVVMMVVMVV',2)
print(json.dumps([d.word(i) for i in range(d.size)]))
`],{cwd:fileURLToPath(new URL('.',import.meta.url)),encoding:'utf8'}))
  const o=oracle(15)
  const data=words.map(w=>{
    for(let j=1;j<=3;j++)assert.deepEqual(factors(w,j),factors(words[0],j))
    const ps=o.plan(w), a=auditTips(15,ps,{strict:true,visibility:'swing'})
    const b=replay(15,ps,{trace:true,effective:true})
    assert.equal(a.contacts,0)
    assert.equal(a.word,w)
    assert.equal(b.word,w)
    assert.equal(b.trace.length,o.price(w))
    return {w,steps:b.trace.map(({phase,h,sense,sites,word})=>({phase,h,sense,sites,word}))}
  })
  assert.equal(data[1].steps.length,5)
  assert.equal(data[4].steps.length,9)
  const html=readFileSync(new URL('./hard.html',import.meta.url),'utf8')
  writeFileSync(process.argv[2],html.replace('/*TRACE*/null',JSON.stringify(data)))
}
