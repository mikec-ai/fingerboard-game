import assert from 'node:assert/strict'
import {readFileSync,existsSync} from 'node:fs'
import {chromium} from 'playwright'
import {anchor} from '../anchor.mjs'
import {auditTips} from '../../transfer/tips.mjs'

if(!process.argv[2])throw Error('Usage: node check.mjs <output.html>')
const html=readFileSync(process.argv[2],'utf8')
const {n,plans}=JSON.parse(html.match(/<script id="data" type="application\/json">(.+?)<\/script>/)[1])
assert.equal(n,24)
assert.equal(Object.keys(plans).length,64)
// Independently reconstruct signs AND all touched sites after every
// paid turn. Inverse stack queries share no replay code with player.js.
const cases=[]
for(let bits=0;bits<64;bits++){
  const motif=Array.from({length:6},(_,i)=>(bits>>i)&1?'V':'M').join('')
  const src=anchor(n,motif)
  assert.deepEqual(plans[motif],src)
  const moments=[{ink:'·'.repeat(n),writes:[]}]
  const prefix=[]
  for(const phase of src){
    prefix.push([])
    for(const turn of phase){
      prefix.at(-1).push(turn)
      const audit=()=>auditTips(n,prefix,{strict:true,visibility:'swing'}).word
      const ink=audit().replaceAll('?','·')
      // Flipping just the final world sense changes exactly its writes,
      // including those which had already been assigned the same sign.
      prefix.at(-1).pop()
      prefix.at(-1).push({...turn,sense:turn.sense==='V'?'M':'V'})
      const opposite=audit().replaceAll('?','·')
      const writes=Array.from(ink,(s,i)=>s!==opposite[i]?i+1:0).filter(Boolean)
      prefix.at(-1).pop()
      prefix.at(-1).push(turn)
      moments.push({ink,writes,axis:phase[0].h})
    }
  }
  assert.equal(moments.at(-1).ink,motif.repeat(4))
  cases.push({motif,moments})
}

function layout(){
  if(document.documentElement.scrollWidth>innerWidth)throw Error('Horizontal overflow')
  for(const el of document.querySelectorAll('button,input')){
    if(el.offsetWidth<44||el.offsetHeight<44||el.scrollWidth>el.clientWidth+1)
      throw Error('Control size '+el.outerHTML)
  }
  for(const row of document.querySelectorAll('code')){
    if(row.children.length!==24||row.firstChild.offsetTop!==row.lastChild.offsetTop||
      row.scrollWidth>row.clientWidth+1)throw Error('Sign row layout')
  }
}
function verify({cases,all}){
  const $=id=>document.getElementById(id)
  const check=(ok,message)=>{if(!ok)throw Error(message+' at '+$('goal').textContent+', turn '+$('time').textContent)}
  const t=()=>+$('cursor').value
  const seek=i=>{$('cursor').value=i;$('cursor').dispatchEvent(new Event('input'))}
  let fast=0,checked=0,rewrites=0
  for(const {motif,moments} of cases){
    const goal=motif.repeat(4)
    Array.from($('motif').children).forEach((b,i)=>{if(b.dataset.sign!==motif[i])b.click()})
    check($('goal').textContent===goal,'Edited target')
    const mixed=[0,1].every(p=>new Set(Array.from(goal).filter((_,i)=>i%2===p)).size===2)
    check($('regime').dataset.fast===String(mixed),'Growth rate')
    if(mixed)fast++
    check(+$('cursor').max===moments.length-1,'Cost')
    const mark=()=>Array.from($('ink').children).findIndex(b=>b.classList.contains('focus'))
    const i=mark(),before=t()
    check(i>=0&&moments[before].ink[i]!==goal[i]&&moments[before].writes.includes(i+1),'Penultimate sign')
    const {axis,ink,writes}=moments[before],mirror=2*axis-i-2
    check(writes.includes(mirror+1)&&ink[i]!==ink[mirror],'Opposite mirror sign')
    check($('action').textContent.includes('at '+axis+' pairs '+(i%2?'even':'odd')+
      ' marks '+(i+1)+' and '+(mirror+1)+'.'),'Mirror explanation')
    $('jump').click()
    const after=t()
    check(mark()===i&&before<after&&moments[after].ink[i]===goal[i],'Guided repair')
    check(moments[after].writes.includes(i+1)&&
      moments.slice(before+1).filter(m=>m.writes.includes(i+1)).length===1,'Last touch')
    $('jump').click()
    check(t()===before,'Guide rewind')
    rewrites++
    for(const k of all?moments.keys():[0,before,after,moments.length-1]){
      seek(k)
      const {ink,writes}=moments[k]
      check($('ink').textContent===ink,'Signs')
      check($('time').textContent===k+' / '+(moments.length-1),'Cursor')
      const count=Array.from(ink).filter((s,i)=>s===goal[i]).length
      check($('status').textContent===count+' / 24 match','Matched count')
      const labels=Array.from($('drawing').querySelectorAll('text'),el=>+el.textContent)
      check(String(labels)===String(writes),'Relief labels')
      Array.from($('ink').children).forEach((b,i)=>{
        check(b.classList.contains('write')===writes.includes(i+1),'Touched')
        check(b.classList.contains('match')===(ink[i]===goal[i]),'Match')
      })
      checked++
    }
  }
  return {fast,checked,rewrites}
}

const system='/usr/bin/chromium'
const executablePath=process.env.CHROMIUM||(existsSync(system)?system:undefined)
const browser=await chromium.launch({executablePath,args:['--no-sandbox']})
try{
  for(const [width,height] of [[320,720],[390,844],[844,390],[1024,768],[1280,880]]){
    const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true,reducedMotion:width===1024?'no-preference':'reduce'})
    const errors=[]
    page.on('request',r=>errors.push(r.url()))
    page.on('pageerror',e=>errors.push(e.message))
    page.setDefaultTimeout(5000)
    await page.setContent(html)
    await page.evaluate(layout)
    const time=async()=>+(await page.inputValue('#cursor'))
    assert.equal(await time(),14)
    assert.match(await page.textContent('#action'),/at 8 pairs odd marks 1 and 15/)
    await page.tap('#jump')
    assert.equal(await time(),26)
    assert.match(await page.textContent('#action'),/V with M at mark 1/)
    await page.tap('#motif button:nth-child(5)')
    assert.equal(await page.getAttribute('#regime','data-fast'),'false')
    await page.tap('[data-sample="MMMMMM"]')
    await page.tap('[data-sample="MMMVMV"]')
    await page.tap('[data-sample="MMMVVV"]')
    await page.tap('#start')
    assert.equal(await time(),0)
    await page.tap('#next')
    assert.equal(await time(),1)
    await page.tap('#prev')
    assert.equal(await time(),0)
    await page.press('#cursor','End')
    await page.press('#cursor','ArrowLeft')
    await page.tap('#play')
    await page.waitForFunction(()=>document.getElementById('play').textContent==='Replay')
    await page.tap('#play')
    await page.tap('#play')
    assert.equal(await page.textContent('#play'),'Play')
    const summary=await page.evaluate(verify,{cases,all:width===1280})
    assert.equal(summary.fast,36)
    assert.equal(summary.rewrites,64)
    await page.evaluate(layout)
    assert.deepEqual(errors,[])
    console.log(width+'×'+height,'offline',summary)
    await page.close()
  }
}finally{await browser.close()}
