import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { chromium } from 'playwright'

// Fixed hand traces, including one exterior vertex on each side. The viewer
// computes these positions by composing reflections in the opposite order
// to material traversal. Use no part of the search or browser model here.
const flat='0123456'
const schedules=[
  [[3,flat],[4,'6543456'],[5,'6545456']],
  [[2,flat],[3,'4323456'],[4,'4343456']],
  [[2,flat],[4,'4323456'],[5,'4565456'],[3,flat]]
]
function expected(plan,cut,bits){
  const marks=Array(5).fill('·'), frames=[]
  for(const [i,[h,coords]] of schedules[plan].entries()){
    const x=[...coords].map(Number)
    const hits=[],touch=[], letters=[]
    // On each infinite-ray continuation after the first turn the next
    // position is one greater than that of the adjacent outer sample.
    const pos=s=>s<0?(coords===flat?-1:x[0]+1):s>6?x[6]+1:x[s]
    for(let s=cut?1:0;s<=(cut?5:6);s++){
      if(pos(s)!==h)continue
      if(pos(s-1)===pos(s+1))touch.push(s)
      else{
        hits.push(s)
        const rising=pos(s-1)<h
        letters.push(rising!==Boolean(bits>>i&1)?'M':'V')
      }
    }
    const blocked=hits.includes(0)
    if(!blocked)hits.forEach((s,j)=>{marks[s-1]=letters[j]})
    frames.push({h,x,hits,touch,blocked,marks:marks.join(''),letters:blocked?['×',letters[1]]:letters})
    if(blocked)break
  }
  return frames
}
const html=readFileSync(process.argv[2]??new URL('index.html',import.meta.url),'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--no-sandbox']})
try {
  for(const [width,height] of [[320,720],[390,844],[844,390],[1280,880]]){
    const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true,reducedMotion:width===1280?'no-preference':'reduce'})
    page.setDefaultTimeout(6000)
    const issues=[]
    page.on('pageerror',e=>issues.push(e.message))
    page.on('request',request=>issues.push(request.url()))
    await page.setContent(html)
    const tap=selector=>page.locator(selector).tap()
    const marks=()=>page.locator('#after').getAttribute('data-marks')
    assert.equal(await marks(),'VVMMM')
    await tap('#sense')
    assert.equal(await marks(),'MVMMV')
    await tap('[data-plan="1"]')
    assert.equal(await page.locator('#story').getAttribute('data-blocked'),'true')
    await tap('[data-cut="1"]')
    assert.equal(await marks(),'VMMM·')
    await tap('[data-plan="2"]')
    assert.equal(await marks(),'MMMMM')
    await tap('#steps button:nth-child(3)')
    assert.equal(await marks(),'MMVMM')
    await tap('[data-cut="0"]')
    assert.equal(await marks(),'·M···')
    await tap('[data-plan="0"]')
    await tap('#play')
    assert.equal(await marks(),'··M··')
    assert.equal(await page.locator('#reflection').count(),width===1280?1:0)
    await tap('#play')
    await page.locator('#steps button:nth-child(2)').focus()
    await page.keyboard.press('Enter')
    assert.equal(await marks(),'·VMM·')

    // Exercise every selectable turn and sense assignment through the
    // rendered controls. Disabled continuations stay unavailable.
    const seen=await page.evaluate(schedules=>{
      const $=s=>document.querySelector(s)
      const values=[]
      for(let plan=0;plan<schedules.length;plan++)for(const cut of [0,1]){
        $('[data-cut="'+cut+'"]').click()
        const allowed=cut ? schedules[plan].length : [3,2,1][plan]
        for(let bits=0;bits<2**allowed;bits++){
          $('[data-plan="'+plan+'"]').click()
          const frames=[]
          const buttons=Array.from($('#steps').children)
          for(const [index,b] of buttons.entries()){
            if(b.disabled)continue
            b.click()
            if(bits>>index&1)$('#sense').click()
            if(b.getAttribute('aria-current')!=='step')throw Error('Wrong turn')
            if(document.documentElement.scrollWidth>innerWidth)throw Error('Page overflow')
            for(const node of document.querySelectorAll('button')){
              if(node.scrollWidth>node.clientWidth+1)throw Error('Button overflow '+node.textContent)
              if(node.offsetHeight<44)throw Error('Small target')
            }
            const points=$('#profile').getAttribute('d').slice(1).split('L').map(p=>p.split(' ').map(Number))
            const axes=Array.from(document.querySelectorAll('#plot .axis, #plot .gold'))
            const tick=el=>+el.getAttribute('y')-6
            const spacing=tick(axes[0])-tick(axes[1])
            const x=points.map(([,v])=>Math.round(+axes[0].textContent+(tick(axes[0])-v)/spacing))
            const hits=Array.from(document.querySelectorAll('[data-hit]'))
            frames.push({
              h:Number($('#pose').textContent.split(' ')[1]),x,
              hits:hits.map(d=>+d.dataset.hit),
              touch:Array.from(document.querySelectorAll('[data-touch]'),d=>+d.dataset.touch),
              blocked:$('#sense').disabled,
              marks:$('#after').dataset.marks,
              letters:hits.map(d=>d.nextElementSibling.textContent)
            })
          }
          values.push({plan,cut,bits,frames})
        }
      }
      return values
    },schedules)
    for(const {plan,cut,bits,frames} of seen)assert.deepEqual(frames,expected(plan,cut,bits))
    if(width===1280){
      await tap('[data-plan="0"]')
      await tap('#play')
      await page.waitForFunction(()=>document.querySelector('#play span').textContent==='Replay')
      assert.equal(await marks(),'VVMMM')
      await page.waitForFunction(()=>document.querySelector('#reflection').getAttribute('opacity')==='0')
    }
    assert.deepEqual(issues,[])
    console.log(width+'×'+height,seen.length+' settings, '+seen.reduce((n,r)=>n+r.frames.length,0)+' turn views checked.')
    await page.close()
  }
} finally {await browser.close()}
