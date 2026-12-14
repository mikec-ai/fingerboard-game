import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {chromium} from 'playwright'
import {replaySelective} from '../selective.mjs'
import {replay} from '../verify.mjs'

const html=readFileSync(process.argv[2]??new URL('crimp.html',import.meta.url),'utf8')

// Get top-to-bottom order independently from each panel's rotation
// history. After a whole-side fold, moved layers have reversed order and
// lie strictly on one face. A signed power of three dominates all earlier
// depth contributions. Use this only before the selective turn.
function stack(frame,prefix){
  const {before:x,h}=frame
  function incident(left){
    const list=[]
    for(let i=0;i<x.length-1;i++){
      if(x[i]+x[i+1]!==2*h+(left?-1:1))continue
      let height=0
      for(const [j,t] of prefix.entries()){
        const center=t.before[i]+t.before[i+1]
        if((center<2*t.h)===t.left)height=(t.sense==='V'?1:-1)*3**j-height
      }
      list.push({height,site:x[i]===h?i:i+1})
    }
    return list.sort((a,b)=>b.height-a.height).map(p=>p.site)
  }
  const sites=incident(true)
  assert.deepEqual(sites,incident(false))
  return sites.map(site=>({
    site,dir:x[site+1]-x[site],
    sign:frame.sites.includes(site)?frame.word[site-1]:'',
    left:frame.left&&frame.sites.includes(site),
    right:!frame.left&&frame.sites.includes(site)
  }))
}
function expected(first,all,step){
  const phase=[
    {h:20,left:true,sense:'M'},
    {h:23,left:true,sense:first},
    {h:24,left:false,sense:first==='M'?'V':'M',...(all?{}:{layers:2})}
  ]
  const {trace}=replaySelective(32,[phase],{trace:true})
  if(all)assert.deepEqual(trace,replay(32,[phase],{trace:true,effective:true}).trace)
  assert.deepEqual(trace[2].sites,all?[16,18,22,24]:[16,24])
  const f=trace[step]
  const prefix=trace.slice(0,step)
  const rows=stack(f,prefix)
  const bends=prefix.flatMap(t=>t.sites).sort((a,b)=>a-b)
  return {
    marks:f.word.slice(15,24),rows,bends,
    phase:'Hinge '+f.h+' · '+f.sense,
    active:f.sites,status:f.sites.length+' creases',
    action:'Swing '+(f.sense==='V'?'above':'below')+' '+(f.left?'→':'←')
  }
}

function rendered(){
  const $=id=>document.getElementById(id)
  if(document.documentElement.scrollWidth>innerWidth)throw Error('Page overflow')
  for(const el of document.querySelectorAll('button')){
    if(el.clientWidth+1<el.scrollWidth||el.offsetWidth<44||el.offsetHeight<44)throw Error('Bad target '+el.id)
  }
  const signs=[]
  const moving=path=>['#b8ffc6','#ffab86'].includes(path.getAttribute('stroke'))
  const groups=Array.from($('stack').querySelectorAll('[data-site]'))
  const y=el=>el.querySelector('path').getPointAtLength(0).y
  const rows=groups.sort((a,b)=>y(a)-y(b)).map(group=>{
    const site=+group.querySelector('text').textContent
    const [left,right]=group.querySelectorAll('path')
    const sign=group.querySelector('.sign')?.textContent??''
    const arrow=group.querySelector('path:last-of-type')
    const dir=Math.sign(arrow.getPointAtLength(arrow.getTotalLength()/2).x-arrow.getPointAtLength(0).x)
    if(sign)signs.push(site)
    return {site,dir,sign,left:moving(left),right:moving(right)}
  })
  // Each curved return connects the two adjacent pieces of the same
  // material around an old bend. Check the actual path endpoints.
  const bends=Array.from($('stack').querySelectorAll('[data-bend]'),bend=>{
    const path=bend.querySelector('path')
    const sites=[0,path.getTotalLength()].map(s=>{
      const v=path.getPointAtLength(s).y
      return +groups.find(g=>Math.abs(y(g)-v)<.05).dataset.site
    })
    if((sites[0]+sites[1])/2!==+bend.dataset.bend)throw Error('Disconnected stack')
    return +bend.dataset.bend
  }).sort((a,b)=>a-b)
  const marks=Array.from($('marks').children,(cell,j)=>{
    if(+cell.firstChild.textContent!==16+j)throw Error('Wrong site')
    const ink=cell.lastChild.dataset.ink
    if(['new','extra'].includes(ink)!==signs.includes(16+j))throw Error('Wrong highlight')
    return cell.lastChild.textContent.replace('·','?')
  }).join('')
  return {marks,rows,bends,active:signs.sort((a,b)=>a-b),phase:$('phase').textContent,
    action:$('action').textContent,status:$('status').textContent}
}

const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',args:['--no-sandbox']})
try{
  for(const [width,height] of [[320,720],[390,844],[844,390],[1280,880]]){
    const page=await browser.newPage({viewport:{width,height},offline:true,hasTouch:true,reducedMotion:'reduce'})
    page.setDefaultTimeout(5000)
    const errors=[]
    page.on('request',r=>errors.push(r.url()))
    page.on('pageerror',e=>errors.push(e.message))
    await page.setContent(html)
    const tap=id=>page.locator('#'+id).tap()
    assert.deepEqual(await page.evaluate(rendered),expected('M',false,2))
    for(const first of ['M','V'])for(const all of [false,true]){
      await tap(first==='M'?'mountain':'valley')
      await tap(all?'all':'select')
      assert.deepEqual(await page.evaluate(rendered),expected(first,all,2))
      await tap('one')
      assert.deepEqual(await page.evaluate(rendered),expected(first,all,1))
      await page.locator('#switch').press('Enter')
      assert.deepEqual(await page.evaluate(rendered),expected(first,all,2))
      assert.equal(await page.locator('#two').getAttribute('aria-pressed'),'true')
    }
    assert.deepEqual(errors,[])
    console.log(width+'×'+height+' offline, both signs, both turns and both layer choices matched.')
    await page.close()
  }
}finally{await browser.close()}
