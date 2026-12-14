import assert from 'node:assert/strict'
import {existsSync,readFileSync} from 'node:fs'
import {chromium} from 'playwright'
import {auditTips} from '../../transfer/tips.mjs'

if(!process.argv[2])throw Error('Usage: node check.mjs <output.html>')
const html=readFileSync(process.argv[2],'utf8')
const {n,i,d,targets,phases}=JSON.parse(html.match(/id="data">(.+?)<\/script>/)[1])
assert.deepEqual([n,i,d,targets.length,phases.length],[262143,12,3,3,6])

// Exact comparison of a + b*phi with zero by squaring opposite
// signs. The floating estimate of the nearest integer is checked.
function sign(a,b){
  const c=2n*a+b
  const positive=c>=0n?b>=0n||c*c>5n*b*b:b>=0n&&5n*b*b>c*c
  return c===0n&&b===0n?0:positive?1:-1
}
function coordinate(site){
  const x=BigInt(site),y=BigInt(Math.round(site*1.618033988749895))
  assert.ok(sign(1n-2n*y,2n*x)>0&&sign(1n+2n*y,-2n*x)>0)
  // (x*phi - y) * phi^12
  return [144n*x-89n*y,233n*x-144n*y]
}
const known=new Uint8Array(n+1)
for(let x=1;x<=n;x++){
  const [a,b]=coordinate(x)
  known[x]=Number(sign(a+56n,b)>=0&&sign(a-56n,b)<=0)
}
for(const x of targets){
  const [a,b]=coordinate(x)
  assert.ok(sign(a-56n,b)>0&&sign(a,b-56n)<=0)
}
const expected=[]
for(const [j,{m,half,gaps,prep,tips,D,clearance}] of phases.entries()){
  assert.equal(m,16+2*Math.floor(j/2))
  assert.equal(half,Boolean(j%2))
  const f=[0,1],required=[]
  while(f.length<=21)f.push(f.at(-1)+f.at(-2))
  for(let h=m;h>=12;h-=2)required.push(2*f[h],f[h+1])
  if(half)required.pop()
  assert.deepEqual(gaps,required)
  assert.equal(D,required.reduce((a,b)=>a+b))
  // A translated copy of the entire phase on a tight material box.
  // Ordered stacks independently identify every affected material site.
  const H=D+5,turn=(h,sense='M')=>({h,left:true,sense})
  let at=H
  const base=[turn(H),...gaps.map(g=>turn(at+=g))]
  const audit=p=>auditTips(2*H-1,[p],{strict:true,visibility:'swing'}).word
  const start=audit(base)
  const offsets=predicate=>Array.from(start,(s,j)=>predicate(s,j)?j+1-H:null).filter(x=>x!==null)
  assert.deepEqual(offsets(s=>s!=='?'),prep.slice().sort((a,b)=>a-b))
  const heights=prep.map(z=>base.reduce((x,t)=>x<t.h?2*t.h-x:x,H+z)-at)
  assert.equal(clearance,Math.min(...heights.filter(Boolean)))
  assert.ok(clearance>=55)
  for(const gap of [3,4]){
    const end=audit([...base,turn(at+gap,'V')])
    for(const [s,dir] of [['M',-1],['V',1]]){
      assert.deepEqual(offsets((old,j)=>old==='?'&&end[j]===s),tips.map(r=>r+dir*gap))
    }
  }
  for(const [g,x] of targets.entries())for(const [t,r] of tips.entries()){
    const origin=x-r+d
    assert.ok(origin-D-4>=1&&origin+D+4<=n)
    assert.ok(prep.every(z=>known[origin+z]))
    for(const delta of [0,1]){
      const gap=d+delta
      const wrong=tips.filter(z=>!known[origin+z+gap]).length
      const fresh=tips.filter(z=>!known[origin+z-gap]).length
      assert.equal(wrong,delta?tips.length:0)
      assert.equal(tips.some(z=>origin+z-gap===x),!delta)
      expected.push({j,g,t:t+1,delta,wrong,fresh,origin})
    }
  }
}
console.log(expected.length,'exact checks with ordered stacks and quadratic integers')
function layout(){
  if(document.documentElement.scrollWidth>innerWidth)throw Error('Horizontal overflow')
  for(const el of document.querySelectorAll('button,input,summary')){
    if(el.offsetWidth<44||el.offsetHeight<44||el.scrollWidth>el.clientWidth+1)
      throw Error('Control dimensions '+el.outerHTML)
  }
  const canvas=document.querySelector('canvas'),ctx=canvas.getContext('2d')
  const pixels=ctx.getImageData(0,0,canvas.width,canvas.height).data
  if(!pixels.some((p,j)=>j%4===3&&p))throw Error('Empty plot')
}
function exercise(expected){
  const $=id=>document.getElementById(id)
  const check=(ok,msg)=>{if(!ok)throw Error(msg)}
  const raw=window.paint
  let graph
  // Check every numerical input to the canvas without redrawing 3,612
  // plots in one browser frame. Touch tests exercise the actual plots.
  window.paint=(...args)=>{graph=args}
  const data=JSON.parse($('data').textContent)
  let last=-1,goal=-1
  for(const c of expected){
    const {j,g,t,delta,wrong,fresh,origin}=c,p=data.phases[j]
    if(j!==last){
      $('start').children[Math.floor(j/2)].click()
      if($('half').getAttribute('aria-pressed')!==String(p.half))$('half').click()
      last=j
    }
    if(g!==goal){$('goal').children[g].click();goal=g}
    if(+$('tip').value!==t){
      $('tip').value=t
      $('tip').dispatchEvent(new Event('input'))
    }
    $('delta').children[delta].click()
    check(+$('earned').textContent===(delta?wrong:fresh),'Wrong total')
    check($('program').textContent.includes(origin.toLocaleString('en-US')),'First hinge')
    check($('numbers').textContent.includes(wrong+' valleys and '+fresh+' mountains'),'Outside count')
    const [groups,selected,x,lo,hi]=graph
    check(x===data.targets[g]&&lo===origin-p.D-3-delta&&hi===origin+p.D+3+delta,'Plotted interval')
    check(selected[0]===x+3&&selected[1]===x+6+delta&&selected[2]===x-delta,'Marked pair')
    check(groups[0].length===p.prep.length&&groups[1].length===p.tips.length&&groups[2].length===p.tips.length,'Batch sizes')
    check(groups[0].every((z,i)=>z===origin+p.prep[i]),'Plotted preparation')
    check(groups[1].every((z,i)=>z===origin+p.tips[i]+3+delta&&groups[2][i]===origin+p.tips[i]-3-delta),'Plotted arms')
  }
  window.paint=raw
  raw(...graph)
}
const system='/usr/bin/chromium'
const executablePath=process.env.CHROMIUM||(existsSync(system)?system:undefined)
const browser=await chromium.launch({executablePath,args:['--no-sandbox']})
try{
  for(const [width,height] of [[320,720],[390,844],[768,1024],[844,390],[1280,880]]){
    const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true})
    const errors=[]
    page.on('request',r=>errors.push(r.url()))
    page.on('pageerror',e=>errors.push(e.message))
    page.setDefaultTimeout(5000)
    await page.setContent(html)
    await page.evaluate(layout)
    assert.equal(await page.textContent('#earned'),'114')
    const pixels=()=>page.locator('canvas').evaluate(c=>c.toDataURL())
    const before=await pixels()
    await page.tap('#delta button:last-child')
    assert.match(await page.textContent('#story'),/114 valleys outside/)
    assert.notEqual(before,await pixels())
    const all=await pixels()
    await page.tap('#focus')
    assert.notEqual(all,await pixels())
    await page.tap('#focus')
    await page.tap('#goal button:last-child')
    await page.tap('#start button:last-child')
    await page.press('#tip','End')
    assert.equal(await page.inputValue('#tip'),'302')
    await page.tap('#half')
    assert.equal(await page.getAttribute('#tip','max'),'94')
    await page.tap('summary')
    if(width===1280)await page.evaluate(exercise,expected)
    await page.evaluate(layout)
    assert.deepEqual(errors,[])
    console.log(width+'×'+height,'offline golden window passed')
    await page.close()
  }
}finally{await browser.close()}
