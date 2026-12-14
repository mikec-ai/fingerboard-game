import assert from 'node:assert/strict'
import {readFileSync,existsSync} from 'node:fs'
import {chromium} from 'playwright'
import {packet} from '../../transfer/packet.mjs'
import {chunks} from '../../transfer/packet-chunks.mjs'
import {auditTips} from '../../transfer/tips.mjs'

if(!process.argv[2])throw Error('Usage: node check.mjs <output.html>')
const html=readFileSync(process.argv[2],'utf8')
const data=JSON.parse(html.match(/<script id="data" type="application\/json">(.+?)<\/script>/)[1])
const n=255
assert.equal(data.n,n)
// Exhaustive check of the optimum with every candidate period through
// n+1. The stack oracle, independent of both the emitter and the reverse
// support analysis, supplies the actual signs and touched sites.
for(const [name,make] of Object.entries({Packet:packet,Chunks:chunks})){
  const program=make(n),known=new Set()
  const {snapshots,cost}=data[name]
  assert.equal(snapshots.length,program.length+1)
  let paid=0
  for(const [j,row] of snapshots.entries()){
    const phase=program[program.length-j]??[]
    assert.equal(row.phase,program.length+1-j)
    assert.equal(row.cost,paid+=phase.length)
    assert.deepEqual(row.hinges,phase.map(t=>t.sense+t.h))
    const {word}=auditTips(n,[phase],{strict:true})
    const touched=[],fresh=[]
    for(let i=0;i<n;i++)if(word[i]!=='?'){
      touched.push(i+1)
      if(!known.has(i+1)){
        assert.equal(word[i],'M')
        fresh.push(i+1)
        known.add(i+1)
      }
    }
    const sorted=x=>x.slice().sort((a,b)=>a-b)
    assert.deepEqual(sorted(row.touched),touched)
    assert.deepEqual(sorted(row.fresh),fresh)
    assert.equal(row.count,known.size)
    assert.equal(row.gain,fresh.length)
    if(j===0)continue
    const U=2**Math.floor(Math.log2(known.size))
    assert.equal(row.U,U)
    for(const [id,k] of [1,2,4].entries()){
      const fit=row.fits[id]
      const p0=Math.ceil((n+1)/(k*U))
      assert.equal(fit.minimum,p0)
      assert.ok(fit.period>=p0&&fit.top.length<=k)
      let best=0
      for(let p=p0;p<=n+1;p++){
        const freq=Array(p).fill(0)
        for(const x of known)freq[x%p]++
        if(p===fit.period)for(const [r,f] of fit.top)assert.equal(freq[r],f)
        const score=freq.sort((a,b)=>b-a).slice(0,k).reduce((s,c)=>s+c,0)
        best=Math.max(best,score)
      }
      assert.equal(fit.exceptions,known.size-best)
    }
  }
  assert.equal(known.size,n)
  assert.equal(cost,paid)
}
function layout(){
  if(document.documentElement.scrollWidth>innerWidth)throw Error('Document overflow')
  for(const b of document.querySelectorAll('button,input,summary')){
    if(b.offsetWidth<44||b.offsetHeight<44||b.clientWidth+1<b.scrollWidth)throw Error('Control size '+b.outerHTML)
  }
  for(const board of document.querySelectorAll('.map')){
    if(board.scrollWidth>board.clientWidth+2||board.scrollHeight>board.clientHeight+2)throw Error('Grid overflow')
  }
}
function inspect(){
  const data=JSON.parse(document.getElementById('data').textContent)
  let checked=0
  for(const [id,classes] of [...document.querySelectorAll('#classes button')].entries()){
    classes.click()
    for(const button of document.querySelectorAll('#jump button')){
      button.click()
      for(const name of ['Packet','Chunks']){
        const target=data[name].snapshots.findIndex(s=>s.count>=+button.textContent)
        if(+document.querySelector('#'+name+' input').value!==target)throw Error('Wrong first crossing')
      }
    }
    for(const name of ['Packet','Chunks']){
      const q=s=>document.querySelector('#'+name+' '+s)
      const slider=q('input'),seen=new Set()
      for(const [t,row] of data[name].snapshots.entries()){
        const check=(ok,msg)=>{if(!ok)throw Error(name+' '+t+' '+msg)}
        slider.value=t
        slider.dispatchEvent(new Event('input'))
        const fit=row.fits?.[id],matches=fit?.top.map(([r])=>r)
        for(const x of row.fresh)seen.add(x)
        const cells=[...q('.map').children]
        check(cells.length===data.n,'grid size')
        check(q('.fit').textContent===(fit?.exceptions??0)+' outside','miss count')
        check(q('.number').textContent===seen.size+' exposed','support size')
        check(q('.gain').textContent==='+'+row.fresh.length+' new','gain')
        check(q('.cost').textContent===row.cost+' / '+data[name].cost+' turns','turns')
        check(q('.prev').disabled===(t===0)&&q('.next').disabled===(t===+slider.max),'endpoints')
        if(t){
          check(q('.phase').textContent.includes('Period '+fit.period+' '),'witness period')
          check(q('.rule').textContent.includes(row.hinges.join(', ')),'phase instructions')
          check(q('p.fresh').textContent.includes(row.fresh.slice().sort((a,b)=>a-b).join(', ')),'new sites')
        }
        let misses=0
        cells.forEach((b,i)=>{
          const x=i+1,active=seen.has(x),miss=active&&!matches.includes(x%fit.period)
          if(miss)misses++
          check(+b.textContent===x,'label')
          check(b.classList.contains('fresh')===row.fresh.includes(x),'new')
          check(b.classList.contains('miss')===miss&&b.classList.contains('hit')===(active&&!miss),'class')
        })
        check(misses===(fit?.exceptions??0),'miss count on grid')
        checked++
      }
    }
  }
  return checked
}
const system='/usr/bin/chromium'
const executablePath=process.env.CHROMIUM||(existsSync(system)?system:undefined)
const browser=await chromium.launch({executablePath,args:['--no-sandbox']})
try{
  for(const [width,height] of [[320,720],[390,844],[844,390],[1280,880]]){
    const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true,reducedMotion:'reduce'})
    const errors=[]
    page.setDefaultTimeout(5000)
    page.on('request',r=>errors.push(r.url()))
    page.on('pageerror',e=>errors.push(e.message))
    await page.setContent(html)
    await page.evaluate(layout)
    assert.match(await page.textContent('#summary'),/0 in Packet and 8 in Chunks/)
    await page.tap('#jump button:last-child')
    assert.equal(await page.textContent('#Packet .gain'),'+128 new')
    await page.tap('#Packet .prev')
    assert.equal(await page.textContent('#Packet .number'),'127 exposed')
    await page.tap('#Packet .next')
    await page.tap('#Packet summary')
    await page.tap('#Chunks summary')
    await page.press('#Chunks input','Home')
    assert.equal(await page.textContent('#Chunks .number'),'0 exposed')
    const cases=await page.evaluate(inspect)
    await page.evaluate(layout)
    assert.deepEqual(errors,[])
    console.log(width+'×'+height,'offline',cases,'verified support views')
    await page.close()
  }
}finally{await browser.close()}
