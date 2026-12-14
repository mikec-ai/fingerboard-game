import { chromium } from 'playwright'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { optimum, remaining, verify } from '../oracle/vertex.mjs'

// Reflect the original vertices. Collect requests from straight joints
// facing either direction, without relying on the planner's projection.
function residual(signs,hinges) {
  let x=Array.from({length:9},(_,i)=>i)
  for (const h of hinges) x=x.map(v=>v>h?2*h-v:v)
  const word=Array(3).fill('?')
  for (let i=1;i<8;i++) {
    const s=signs[i-1]
    if (s==='?' || x[i-1]===x[i+1]) continue
    word[x[i]-1]=x[i-1]<x[i]?s:s==='M'?'V':'M'
  }
  return word.join('')
}
function parse(lines) {
  return lines.map(line=>{
    const [,side,num,bend]=line.match(/^\d\d(Left|Right) at (\d+) · (mountain|valley)$/)
    return {at:Number(num),left:side==='Left',sense:bend==='mountain'?'M':'V'}
  })
}
function inspect({signs,routes,best,plan}) {
  const strip={gaps:Array(8).fill(1),signs}
  assert.equal(best,'Best from the start · '+optimum(strip)+' turns')
  assert.equal(plan.length,optimum(strip))
  verify(strip,parse(plan))
  for (const [j,{word,left,steps}] of routes.entries()) {
    const h=7-j
    const moves=parse(steps), prefix=moves.slice(0,2)
    assert.deepEqual(prefix.map(x=>[x.at,x.left]),[[h,false],[4,false]])
    verify(strip,moves)
    const cost=remaining(strip,prefix)
    assert.equal(left,cost+' turns left')
    assert.equal(moves.length,2+cost)
    assert.equal(word,residual(signs,[h,4]))
  }
}
const html=readFileSync(process.argv[2],'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',args:['--no-sandbox']})
try {
  for (const width of [320,390,844,1280]) {
    const page=await browser.newPage({viewport:{width,height:width===844?390:900},
      offline:true,hasTouch:true,reducedMotion:width===1280?'no-preference':'reduce'})
    const errors=[]
    page.on('request',r=>errors.push(r.url()))
    page.on('pageerror',e=>errors.push(e.message))
    await page.setContent(html)
    const checkWidth=async()=>assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    const text=s=>page.locator(s).textContent()
    await checkWidth()
    await page.screenshot({path:join(tmpdir(),'crease-011-'+width+'.png'),fullPage:true})
    assert.equal(await text('#route-a .path'),'6 V → 6 V → 2 M')
    assert.equal(await text('#route-b .path'),'7 M → 5 V → 3 M')
    assert.equal(await text('#route-a code'),'MM?')
    assert.equal(await text('#route-b code'),'M?M')
    for (const id of ['a','b']) {
      const lane='#route-'+id
      await page.tap(lane+' button')
      await page.waitForSelector(lane+' .traveler[cy="249"]',{timeout:4500})
      assert.equal(await page.getAttribute(lane+' .traveler','cx'),id==='a'?'126':'177')
      await page.tap(lane+' summary')
      await checkWidth()
    }
    await page.tap('a[href="#edit"]')
    await page.tap('#marks :nth-child(7)')
    assert.equal(await text('#route-b code'),'M?V')
    assert.match(await text('#gap'),/^Both/)
    assert.match(await text('#best'),/3 turns/)
    await page.tap('#marks :nth-child(6)')
    await page.tap('#marks :nth-child(1)')
    assert.equal(await text('#route-a code'),'V??')
    await page.tap('#reset')
    assert.equal(await text('#route-a code'),'MM?')
    await page.tap('#plan summary')
    await page.tap('#model summary')
    await checkWidth()
    const states=await page.evaluate(()=>{
      const get=s=>document.querySelector(s)
      const marks=[...document.querySelectorAll('#marks button')]
      const lines=el=>[...el.querySelectorAll('li')].map(e=>e.textContent)
      const results=[]
      for (let k=0;k<27;k++) {
        marks.forEach((b,i)=>{
          const target='MV?'[Math.floor(k/3**i)%3]
          for (let t=0;t<2 && b.dataset.pin!==target;t++) b.click()
        })
        const signs=[...get('#marks').children].map(el=>el.dataset.pin).join('')
        const routes=[...document.querySelectorAll('article')].map(el=>({
          word:el.querySelector('code').textContent,left:el.querySelector('b').textContent,steps:lines(el)
        }))
        results.push({signs,routes,best:get('#best').textContent,plan:lines(get('#plan'))})
      }
      return results
    })
    assert.equal(new Set(states.map(s=>s.signs)).size,27)
    states.forEach(inspect)
    assert.deepEqual(errors,[])
    await page.close()
  }
} finally { await browser.close() }
