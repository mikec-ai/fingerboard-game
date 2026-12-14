import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { chromium } from 'playwright'
import { replay } from '../verify.mjs'

const html = readFileSync(process.argv[2] ?? new URL('index.html', import.meta.url), 'utf8')
const plans = JSON.parse(html.match(/<script id="plans" type="application\/json">(.*)<\/script>/)[1])
const expected = []
// On illegal turns use a longer finite strip to independently locate
// every attempted crossing, then check the strict exterior guard.
for (const finite of [false, true]) for (const h of [10, 8]) for (let i = 1; i <= 7; i++) {
  const twin = 2*h-i
  const steps = [[{h, left:true, sense:'M'}, {h:twin, left:true, sense:'V'}]]
  const attempt = replay(finite ? 15 : 19, steps, {finite:true, trace:true}).trace[1]
  const blocked = !finite && twin > 15
  if (blocked) assert.throws(() => replay(15,steps), {code:'EXTERIOR',sites:[twin]})
  else assert.deepEqual(replay(15,steps,{finite,trace:true}).trace[1].sites,attempt.sites)
  expected.push({ ...geometry(attempt), status:blocked?'Blocked':'Allowed', word:'',
    heading:attempt.sites.length===1?'Site '+i+' alone':'Sites '+attempt.sites.join(' and '), index:i, count:7 })
}
function geometry({h,before,sites}) {
  const touch = []
  for (let i=1;i<before.length-1;i++) {
    if (before[i]===h && before[i-1]===before[i+1]) touch.push(i)
  }
  return {h,before,sites,touch}
}
for (const {n,steps,finite} of plans) for (const pleat of [false,true]) {
  const phases = steps.map(p=>p.map(([h,left,s])=>({
    h,left:Boolean(left),sense:pleat&&h%2===0?(s==='M'?'V':'M'):s
  })))
  const {trace,word,cost} = replay(n, phases, {trace:true,effective:true,finite})
  const target = pleat ? 'MV'.repeat(n).slice(0,n) : 'M'.repeat(n)
  assert.equal(word,target)
  for (const [j,f] of trace.entries()) {
    const right = [...f.word].filter((v,i)=>v===target[i]).length
    expected.push({ ...geometry(f), status:right+' / '+n+' right', word:f.word,
      heading:'Hinge '+f.h+' · '+f.sense, index:j+1, count:cost })
  }
}

// In the page, reconstruct positions from the rendered polyline. Compare
// this geometry, marks and active crossings against the separate verifier.
function inspect(plans) {
  const $ = id=>document.getElementById(id)
  const views = []
  function record(i) {
    const slider = $('cursor')
    slider.value = i
    slider.dispatchEvent(new Event('input'))
    const plot = $('plot')
    const points = $('profile').getAttribute('d').slice(1).split('L').map(p=>p.split(' ').map(Number))
    const v = points.map(([,y])=>y)
    const scale = Math.abs(v[1]-v[0])
    const h = +plot.dataset.hinge
    const yH = Number(plot.querySelector('line[stroke-width="1.9"]').getAttribute('y1'))
    const before = v.map(y=>h+Math.round((yH-y)/scale))
    for (const dot of plot.querySelectorAll('[data-hit],[data-touch]')) {
      const [x,y] = points[dot.dataset.hit??dot.dataset.touch]
      if (+dot.getAttribute('cx')!==x || +dot.getAttribute('cy')!==y || y!==yH) throw Error('Misplaced crossing')
    }
    const ids = tag=>Array.from(plot.querySelectorAll('[data-'+tag+']'),el=>+el.dataset[tag])
    if (document.documentElement.scrollWidth>innerWidth) throw Error('Page overflow')
    for (const node of document.querySelectorAll('button,select,input')) {
      if (!node.offsetHeight) continue
      if (node.offsetHeight<44 || node.offsetWidth<44) throw Error('Small control '+node.id)
      if (node.scrollWidth>node.clientWidth+1) throw Error('Overflow '+node.id)
    }
    if ($('prev').disabled !== (i===1) || $('next').disabled !== (i===+slider.max)) throw Error('Unexpected limit')
    const [index,count] = $('where').textContent.split(' of ').map(Number)
    const palette = {'#264e38':'M','#b8ffc6':'M','#58382f':'V','#ffab86':'V','#1f4137':'?'}
    const word = Array.from(plot.querySelectorAll('#marks .mark'),el=>{
      const ink = el.getAttribute(el.tagName==='line'?'stroke':'fill')
      if (!palette[ink]) throw Error('Unknown displayed mark '+ink)
      return palette[ink]
    }).join('')
    if (word!==plot.dataset.word) throw Error('Rendered marks disagree')
    views.push({ h,before,sites:ids('hit'),touch:ids('touch'),word,status:$('status').textContent,
      heading:$('head').textContent,index,count })
  }
  $('challenge').click()
  for (const paper of ['long','short']) for (const hinge of ['off','center']) {
    $(paper).click()
    $(hinge).click()
    for (let i=1;i<=7;i++) record(i)
  }
  $('solve').click()
  for (const [j,p] of plans.entries()) for (const goal of ['uniform','pleat']) {
    $('route').value=p.n+' · '+(p.finite?'Cut':'Infinite')
    $('route').dispatchEvent(new Event('change'))
    if (!$('methods').hidden) {
      const method=$('method'+j)
      method.click()
      if (method.getAttribute('aria-pressed')!=='true') throw Error('Inactive method')
      if (+method.lastChild.textContent!==p.steps.flat().length) throw Error('Wrong cost')
    }
    $(goal).click()
    for (let i=1;i<=+$('cursor').max;i++) record(i)
  }
  return views
}
const browser = await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--no-sandbox']})
try {
  for (const [width,height] of [[320,720],[390,844],[844,390],[1280,880]]) {
    const page = await browser.newPage({viewport:{width,height},offline:true,hasTouch:true,reducedMotion:'reduce'})
    page.setDefaultTimeout(6000)
    const issues = []
    page.on('pageerror',e=>issues.push(e.message))
    page.on('request',r=>issues.push(r.url()))
    await page.setContent(html)
    const tap = id=>page.locator('#'+id).tap()
    const status = ()=>page.locator('#status').textContent()
    const slider = page.locator('#cursor')
    assert.equal(await status(),'Blocked')
    await tap('short')
    assert.equal(await status(),'Allowed')
    await tap('long')
    await tap('next')
    assert.equal(await status(),'Allowed')
    await tap('prev')
    assert.equal(await status(),'Blocked')
    await tap('swap')
    await slider.press('End')
    assert.equal(await status(),'15 / 15 right')
    await tap('play')
    assert.equal(await slider.inputValue(),'1')
    await tap('play')
    await slider.press('ArrowRight')
    assert.equal(await slider.inputValue(),'2')
    if (width===1280) {
      await slider.press('End')
      await slider.press('ArrowLeft')
      await tap('play')
      await page.waitForFunction(()=>document.getElementById('play').textContent==='Replay')
      assert.equal(await status(),'15 / 15 right')
    }
    const large = label=>plans.findIndex(p=>p.n===255&&p.label===label)
    const sweep=large('Sweep'),rays=large('Rays')
    if (sweep>=0&&rays>=0) {
      await page.selectOption('#route','255 · Infinite')
      await tap('method'+sweep)
      await tap('peak')
      const peak = await page.locator('[data-hit]').count()
      const peakTurn = await slider.inputValue()
      assert.ok(peak>1)
      assert.equal(await page.locator('#verdict').textContent(),peak+' bends in one turn.')
      await tap('method'+rays)
      assert.equal(await slider.inputValue(),peakTurn)
      await slider.press('End')
      await tap('method'+sweep)
      assert.equal(+(await slider.inputValue()),Math.min(plans[sweep].steps.flat().length,plans[rays].steps.flat().length))
    }
    const seen = await page.evaluate(inspect,plans)
    assert.equal(seen.length,expected.length)
    for (const [j,v] of seen.entries()) assert.deepEqual(v,expected[j])
    assert.deepEqual(issues,[])
    console.log(width+'×'+height+' offline, 28 collisions and '+(seen.length-28)+' plan frames matched replay.')
    await page.close()
  }
} finally { await browser.close() }
