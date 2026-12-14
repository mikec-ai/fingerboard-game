import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {execFileSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import {chromium} from 'playwright'

const here=name=>new URL(name,import.meta.url)
const read=file=>readFileSync(file,'utf8')
const strides=read(process.argv[2]??here('strides.html'))
const adjoint=read(process.argv[3]??here('adjoint.html'))
const library=strides.match(/<script id="audit">([^]*?)<\/script>/)[1].trim()
assert.equal(library,read(here('../strides.mjs')).replace(/^export /gm,'').trim(),'Run pack.mjs after solver changes')
for(const file of [strides,adjoint]){
  assert.equal(file.match(/<style id="theme">([^]*?)<\/style>/)[1].trim(),read(here('theme.css')).trim())
}
const solve=(...args)=>JSON.parse(execFileSync('python3',[fileURLToPath(here('../adjoint.py')),'--demo','32',...args]))
const sim=solve()
sim.budgets={}
for(const b of ['2','3','4','8'])sim.budgets[b]=solve('--budget',b).methods.binomial
const data=JSON.parse(adjoint.match(/<script id="experiment" type="application\/json">([^]*?)<\/script>/)[1])
assert.deepEqual(data,sim,'Embedded schedules or temperature history are stale')

// An explicit stencil independent of the stored states and gradient.
// Evaluate the three trial losses and a numerical derivative at each cell.
function lossAt(cell,change){
  const h=Float64Array.from(sim.heaters)
  h[cell]+=change
  const n=sim.cells
  let a=new Float64Array(n+2)
  for(let t=0;t<sim.steps;t++){
    const z=new Float64Array(n+2)
    for(let i=1;i<=n;i++){
      const v=a[i]
      z[i]=.68*v+.16*(a[i-1]+a[i+1])+.01*h[i-1]-.008*v*v*v
      if(!change)assert.ok(Math.abs(z[i]-sim.states[t+1][i-1])<2e-15)
    }
    a=z
  }
  return sim.target.reduce((total,v,i)=>total+(a[i+1]-v)**2,0)/(2*n)
}
const trials=sim.gradient.map((g,j)=>{
  const eps=1e-5
  assert.ok(Math.abs(g-(lossAt(j,eps)-lossAt(j,-eps))/(2*eps))<1e-11)
  return [-.1,0,.1].map(delta=>[lossAt(j,delta).toFixed(8),(sim.loss+delta*g).toFixed(8)])
})

function checkLayout(){
  if(document.documentElement.scrollWidth>innerWidth)throw Error('Overflow')
  for(const el of document.querySelectorAll('button,select,input')){
    if(el.offsetWidth<44||el.offsetHeight<44)throw Error('Small target '+el.id)
    if(el.tagName==='BUTTON'&&el.scrollWidth>el.clientWidth+1)throw Error('Label clipped '+el.id)
  }
}

function inspectBytes(){
  const $=id=>document.getElementById(id)
  let count=0,dense=0,record
  // Observe the actual instructions passed to the embedded library.
  const actual=window.auditWrites
  window.auditWrites=(n,writes,tags)=>{
    const result=actual(n,writes,tags)
    record={n,writes,tags,result}
    return result
  }
  const check=(ok,message)=>{if(!ok)throw Error(message+' after '+count+' checks')}
  const bands=[0xA1,0xB2,0xC3]
  const hex=v=>v.toString(16).toUpperCase().padStart(2,'0')
  for(const bits of [5,24,50,60]){
    const size=1n<<BigInt(bits),n=size*3n
    $('scale').value=String(bits)
    $('scale').dispatchEvent(new Event('change'))
    for(const [b,band] of ['uv','vis','ir'].entries())for(const fault of ['missing','wrong','stray']){
      $(band).click()
      $(fault).click()
      const frames=fault==='stray'?[size]:bits===5?Array.from({length:32},(_,i)=>BigInt(i)):
        [0n,1n,size/2n-1n,size/2n,size-6n,size-2n,size-1n]
      for(const f of frames){
        if(fault!=='stray'){
          $('frame').value=String(f)
          $('seek').requestSubmit()
        }
        const at=3n*f+BigInt(b)
        for(const repaired of [false,true]){
          if(repaired)$('repair').click()
          const {writes,result,tags}=record
          check(record.n===n&&bands.every((v,i)=>v===tags[i]),'Wrong layout')
          check(result.ok===repaired,'Audit verdict')
          if(!repaired){
            check(result.index===at&&result.reason===fault,'Witness')
            check(result.actual===(fault==='missing'?null:0),'Bad value')
            check(result.writer===(fault==='missing'?null:12),'Bad writer')
            check(result.expected===(fault==='stray'?null:bands[b]),'Expected tag')
          }
          check($('address').textContent===at.toLocaleString('en-US'),'Rounded address')
          check($('problem').textContent===(repaired?'Clean':{missing:'Missing',wrong:'Overwritten',stray:'Past end'}[fault]),'Wrong status')
          // Independently materialize all 96 bytes and the exterior
          // sentinels for every small case, using the observed writes.
          function expected(i){
            if(!repaired&&i===at)return fault==='missing'?null:0
            return i>=0n&&i<n?bands[Number(i%3n)]:null
          }
          if(bits===5){
            const a=Array(99).fill(null)
            for(const w of writes)for(let k=0n;k<w.count;k++){
              const index=w.start+k*w.step
              check(index>=0n&&index<99n,'Dense range')
              a[Number(index)]=w.value
            }
            check(a.every((v,i)=>v===expected(BigInt(i))),'Dense mismatch')
            dense++
          }
          const visible=$('window').querySelectorAll('b')
          check(visible.length===21,'Neighborhood size')
          visible.forEach((cell,j)=>{
            const i=(f+BigInt(j%7-3))*3n+BigInt(Math.floor(j/7)),v=expected(i)
            check(cell.dataset.byte===String(i),'Neighborhood location')
            check(cell.textContent===(v===null?(i<0n||i>=n?'—':'∅'):hex(v)),'Neighborhood tag')
          })
          count++
        }
      }
    }
  }
  window.auditWrites=actual
  return {count,dense}
}

function inspectReverse({sim,trials}){
  const $=id=>document.getElementById(id)
  const check=(ok,message)=>{if(!ok)throw Error(message)}
  const input=(id,k)=>{$(id).value=k;$(id).dispatchEvent(new Event('input'))}
  let frames=0,tests=0
  const methods=Object.entries(sim.methods).concat(Object.entries(sim.budgets))
  for(const [name,m] of methods){
    const key=/^\d+$/.test(name)?'binomial':name
    if(name===key)$(key).click()
    else{
      $('budget').value=name
      $('budget').dispatchEvent(new Event('change'))
    }
    check($(key).getAttribute('aria-pressed')==='true','Selected method')
    check(+$(key).children[1].textContent===m.peak&&+$(key).children[2].textContent===m.forward,'Work totals')
    check($('costs').textContent.includes(m.savedBytes.toLocaleString('en-US')+' bytes'),'Storage')
    for(const [i,step] of m.trace.entries()){
      input('cursor',i+1)
      const t=step.time,cell=i%sim.cells
      input('cellIndex',cell)
      check($('reverse').textContent==='Undo '+t+' → '+(t+1),'Reverse step')
      check(+$('kept').textContent===step.checkpoints.length,'Saves')
      check(+$('work').textContent===step.forward&&+$('redo').textContent===step.forward-sim.steps,'Cumulative work')
      check($('point').textContent==='T '+sim.states[t][cell].toFixed(5),'Temperature')
      check(Math.abs(parseFloat($('column').style.left)-100*t/sim.steps)<.001,'Heat cursor')
      check(Math.abs(parseFloat($('cell').style.top)-100*cell/sim.cells)<.001,'Heater cursor')
      Array.from($('saved').children).forEach((el,k)=>{
        check(el.classList.contains('on')===step.checkpoints.includes(k),'Wrong saved time')
        check(el.classList.contains('now')===(t===k),'Wrong working state')
      })
      frames++
    }
  }
  for(let i=0;i<sim.cells;i++){
    input('cellIndex',i)
    check($('slope').textContent.endsWith(sim.gradient[i].toExponential(4)),'Wrong gradient')
    for(const [k,id] of ['minus','zero','plus'].entries()){
      $(id).click()
      check($('effect').textContent.endsWith(trials[i][k][0]),'Actual loss')
      check($('estimate').textContent.endsWith(trials[i][k][1]),'Predicted loss')
      tests++
    }
  }
  return {frames,tests}
}

const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--no-sandbox']})
try{
  for(const [width,height] of [[320,720],[390,844],[844,390],[1280,880]]){
    const errors=[]
    const open=async html=>{
      const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true,reducedMotion:'reduce'})
      page.setDefaultTimeout(6000)
      page.on('request',r=>errors.push(r.url()))
      page.on('pageerror',e=>errors.push(e.message))
      await page.setContent(html)
      await page.evaluate(checkLayout)
      return page
    }
    const a=await open(strides)
    await a.locator('#missing').tap()
    await a.locator('#end').tap()
    await a.locator('#repair').tap()
    assert.equal(await a.textContent('#problem'),'Clean')
    await a.fill('#frame',String(2n**60n))
    await a.locator('#frame').press('Enter')
    assert.equal(await a.isVisible('#hint'),true)
    await a.fill('#frame',String(2n**60n-2n))
    await a.locator('#frame').press('Enter')
    assert.equal(await a.textContent('#problem'),'Missing')
    const bytes=await a.evaluate(inspectBytes)
    await a.evaluate(checkLayout)
    await a.close()
    const b=await open(adjoint)
    await b.locator('#restart').tap()
    await b.locator('#cursor').press('End')
    assert.equal(await b.textContent('#work'),'497')
    await b.locator('#play').tap()
    await b.locator('#play').tap()
    assert.equal(await b.textContent('#play'),'Play')
    await b.locator('#heat').tap()
    assert.ok([11,12].includes(+(await b.inputValue('#cellIndex'))))
    await b.locator('#cursor').press('End')
    await b.locator('#cursor').press('ArrowLeft')
    await b.locator('#play').tap()
    await b.waitForFunction(()=>document.getElementById('play').textContent==='Replay')
    const heat=await b.evaluate(inspectReverse,{sim,trials})
    await b.locator('#recommend').tap()
    const best=sim.gradient.reduce((p,v,i)=>Math.abs(v)>Math.abs(sim.gradient[p])?i:p,0)
    assert.equal(+(await b.inputValue('#cellIndex')),best)
    const loss=lossAt(best,sim.gradient[best]>0?-.1:.1)
    const rank=1+sim.gradient.flatMap((_,i)=>[lossAt(i,-.1),lossAt(i,.1)]).filter(v=>v<loss).length
    assert.match(await b.textContent('#result'),new RegExp('ranks '+rank+' of 48'))
    await b.evaluate(checkLayout)
    await b.close()
    assert.deepEqual(errors,[])
    console.log(width+'×'+height+' offline',bytes,heat)
  }
}finally{await browser.close()}
