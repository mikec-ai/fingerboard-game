import { chromium } from 'playwright'
import { strict as assert } from 'node:assert'
import { readFileSync } from 'node:fs'

// Independent span check by exact interpolation. Try every possible pair
// of vertical guides, with each intermediate point forced onto a guide.
function longest(Q,q){
  let best=0
  for(let a=0;a<Q;a++)for(let b=a+1;b<=Q;b++){
    let aligned=true
    for(let j=1;j<q;j++)
      if(((q-j)*a+j*b)%q!==0)aligned=false
    if(aligned)best=Math.max(best,b-a)
  }
  return best
}
function near(x,y){assert.ok(Math.abs(x-y)<1e-8,x+' vs '+y)}
function audit({k,q,marks,grid,ticks,ratio,title,parts,adjacent,trimmedFit}){
  const Q=2**k
  const span=longest(Q,q)
  assert.equal(trimmedFit,16*span**2>=7*Q**2)
  assert.equal(parts,q)
  assert.equal(marks.length,q+1)
  assert.equal(ticks.length,q+1)
  assert.equal(grid.length,Q+1)
  assert.equal(ratio,'Span '+span+' / '+Q)
  assert.ok(title=== (span===Q?'Lay AB along the base.':'Tilt B to line '+span+'.'))
  assert.ok(adjacent)
  const scale=grid.at(-1)-grid[0]
  const [ax,ay]=marks[0], [bx,by]=marks.at(-1)
  near(ax,grid[0])
  near(bx,grid[span])
  near(Math.hypot(bx-ax,by-ay),scale)
  assert.ok(ay>=by)
  for(const [j,x] of grid.entries())near(x-grid[0],j*scale/Q)
  for(const [j,[x,y]] of marks.entries()){
    near(x,grid[j*span/q])
    near(Math.hypot(x-ax,y-ay),j*scale/q)
    near(ticks[j]-ax,j*scale/q)
    if(j)near(Math.hypot(x-marks[j-1][0],y-marks[j-1][1]),scale/q)
  }
}
const html=readFileSync(process.argv[2]??new URL('guide.html',import.meta.url),'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--no-sandbox']})
try{
  for(const [width,height] of [[320,720],[390,844],[844,390],[1280,880]]){
    const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true})
    const issues=[]
    page.on('pageerror',e=>issues.push(e.message))
    page.on('request',request=>issues.push(request.url()))
    await page.setContent(html)
    const tap=s=>page.locator(s).tap()
    const parts=()=>page.locator('#parts').textContent()
    assert.equal(await parts(),'5')
    await tap('#height')
    assert.equal(await page.locator('#fit').getAttribute('data-fits'),'false')
    await tap('#height')
    await tap('#more')
    assert.equal(await parts(),'6')
    await tap('#less')
    assert.equal(await parts(),'5')
    await tap('.tabs button:first-child')
    assert.equal(await parts(),'4')
    assert.ok(await page.locator('#more').isDisabled())
    await page.locator('#q').focus()
    await page.keyboard.press('Home')
    assert.equal(await parts(),'2')
    assert.ok(await page.locator('#less').isDisabled())
    const rows=await page.evaluate(()=>{
      const rows=[]
      const $=s=>document.querySelector(s)
      const numbers=selector=>Array.from(document.querySelectorAll(selector),p=>{
        // The browser exposes SVGPoint coordinates as float32. Check the
        // rendered sample separately from the full decimal in the path.
        const x=Number(p.getAttribute('d').slice(1).split(' ')[0])
        if(Math.abs(x-p.getPointAtLength(0).x)>0.00002)throw Error('Path mismatch')
        return x
      })
      for(const b of document.querySelectorAll('.tabs button')){
        b.click()
        const k=Number(b.textContent)
        if(+$('#q').max!==2**k)throw Error('Wrong range')
        for(let q=2;q<=2**k;q++){
          $('#q').value=q
          $('#q').dispatchEvent(new Event('input'))
          if(document.documentElement.scrollWidth>innerWidth)throw Error('Overflow')
          const labels=Array.from(document.querySelectorAll('#plot text[y="445"]'),el=>el.getBoundingClientRect())
          rows.push({k,q,marks:Array.from(document.querySelectorAll('[data-mark]'),p=>[+p.getAttribute('cx'),+p.getAttribute('cy')]),
            grid:numbers('[data-guide]'),ticks:numbers('[data-tick]'),ratio:$('#ratio').textContent,title:$('#title').textContent,
            parts:+$('#parts').value,adjacent:labels.every((r,i)=>!i||labels[i-1].right<r.left)})
          $('#height').click()
          rows.at(-1).trimmedFit=$('#fit').dataset.fits==='true'
          if(!$('#cut') || document.documentElement.scrollWidth>innerWidth)throw Error('Cut display')
          $('#height').click()
        }
      }
      return rows
    })
    rows.forEach(audit)
    assert.equal(rows.length,56)
    assert.deepEqual(issues,[])
    console.log(width+'×'+height,rows.length+' placements agree with exact span search.')
    await page.close()
  }
} finally {await browser.close()}
