import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {chromium} from 'playwright'

// Partition each client's record set separately. Identical relay input sets
// on different clients can always merge. This oracle never cuts a rectangle.
const bits = n => n.toString(2).replaceAll('0', '').length
function rowPartitions(mask, limit) {
  if (mask === 0) return [[]]
  const out = []
  for (let group = mask; group; group = (group - 1) & mask)
    if (group & (mask & -mask) && bits(group) <= limit)
      for (const tail of rowPartitions(mask ^ group, limit)) out.push([group, ...tail])
  return out
}
function oracle(word, cap) {
  const parts = word.match(/..../g).map(row=>rowPartitions(parseInt(row,2),cap))
  let best = 40
  function visit(i, used, cost) {
    if (cost >= best) return
    if (i === parts.length) { best = cost; return }
    for (const groups of parts[i]) {
      let more = 0, next = used
      for (const group of groups) {
        if (!(used & (1 << group))) more += bits(group)
        next |= 1 << group
      }
      visit(i+1, next, cost+more+groups.length)
    }
  }
  visit(0, 0, 0)
  return best
}
const html=readFileSync(new URL('Layout.html',import.meta.url),'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium'})
try {
  const page=await browser.newPage({hasTouch:true})
  const errors=[]
  page.on('pageerror',e=>errors.push(e.message))
  await page.context().setOffline(true)
  await page.setContent(html)
  const all=await page.evaluate(()=>{
    const out=[]
    for(let m=0;m<256;m++) for(let c=1;c<=4;c++) {
      const bits=m.toString(2).padStart(8,'0')
      out.push([bits,c,...[2,1].map(g=>evaluate(bits,c,g))])
    }
    return out
  })
  let ties=0,spaced=0,packed=0
  for(const [message,cap,a,b] of all) {
    const chunks=message.match(/../g)
    assert.equal(a.word,'1'+chunks.join('11')+'1')
    assert.equal(b.word,'1'+chunks.join('1')+'1111')
    const pairs = s => Array.from({length:15},(_,i)=>s.slice(i,i+2)).sort()
    assert.deepEqual(pairs(a.word),pairs(b.word))
    for(const x of [a,b]) {
      assert.equal(x.total,oracle(x.word,cap))
      assert.equal(x.mask,parseInt([...x.word].reverse().join(''),2))
      let spent=0, built=0
      for(const t of x.parts) {
        const rows=Array.from({length:4},(_,i)=> (t.mask >> (4*i)) & 15).filter(Boolean)
        assert.equal(new Set(rows).size,1)
        assert.equal(t.clients,rows.length)
        assert.equal(t.records,bits(rows[0]))
        assert.ok(t.records<=cap)
        assert.equal(t.pins,t.clients+t.records)
        assert.equal(built&t.mask,0)
        built|=t.mask; spent+=t.pins
      }
      assert.equal(x.mask,built); assert.equal(x.total,spent)
    }
    if(cap===3) { if(a.total<b.total)spaced++;else if(a.total===b.total)ties++;else packed++ }
  }
  console.log(all.length*2,'exact plans replayed. Cap three, spaced/tied/packed',spaced,ties,packed)
  for(const [width,height] of [[320,740],[390,844],[740,360],[1180,920]]) {
    await page.setViewportSize({width,height})
    await page.locator('[data-sample]').first().tap()
    assert.equal(await page.locator('#fine strong').textContent(),'9 pins')
    assert.equal(await page.locator('#packed strong').textContent(),'15 pins')
    if(process.env.LAYOUT_QA) await page.screenshot({path:process.env.LAYOUT_QA+'/layout-'+width+'.png',fullPage:true})
    await page.locator('[data-sample]').nth(1).tap()
    assert.equal(await page.locator('#verdict').textContent(),'Packed saves 3 pins.')
    const bit=page.getByRole('button',{name:'Bit 1',exact:true})
    await bit.tap();assert.equal(await bit.textContent(),'1')
    await bit.press('Space');assert.equal(await bit.textContent(),'0')
    await page.locator('#cap').selectOption('2')
    await page.locator('#lanes').press('End')
    assert.equal(await page.locator('#packprice').textContent(),'1.998×')
    await page.locator('#lanes').press('Home')
    assert.equal(await page.locator('#packprice').textContent(),'1.667×')
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    console.log('Touch, keyboard, viewport and ratios passed',width,height)
  }
  assert.deepEqual(errors,[])
} finally {await browser.close()}
