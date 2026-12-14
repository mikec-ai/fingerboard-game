import archive from '../timings.json' with {type:'json'}
import { chromium } from 'playwright'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { possible, replay } from '../../mixed/oracle.mjs'

// Audit what a visitor sees. Enumerate every completion of each cut,
// using only the independent vertex-chain search for the physical turns.
function count(gaps,signs) {
  if (!signs.includes('?')) return Number(possible({gaps,signs}))
  return count(gaps,signs.replace('?','M')) + count(gaps,signs.replace('?','V'))
}
function cheapest(gaps,signs) {
  let best=Infinity, ties=0
  for (let mask=0; mask<2**signs.length; mask++) {
    const word=Array.from(signs,(_,i)=>mask & 1<<i ? 'V' : 'M').join('')
    if (!possible({gaps,signs:word})) continue
    const flips=[...signs].filter((c,i)=>c!=='?' && c!==word[i]).length
    if (flips<best) { best=flips; ties=0 }
    if (flips===best) ties++
  }
  return `Best repair · ${best} flip${best===1?'':'s'} · ${ties} pattern${ties===1?'':'s'}`
}
// The explanatory copy is specific to this geometry. Compare every pin
// combination against complete words recovered by the vertex oracle.
async function sweep(page) {
  const gaps=[3,1,1,2,2,1,1,3]
  const valid=Array.from({length:128},(_,mask)=>
    Array.from({length:7},(_,i)=>mask & 1<<i ? 'M' : 'V').join('')
  ).filter(signs=>possible({signs,gaps}))
  assert.equal(valid.length,8)
  const solved=await page.evaluate(words=>{
    const marks=[...document.querySelectorAll('#marks button')]
    const fix=document.querySelector('#fix'), logic=document.querySelector('#logic')
    let n=0
    for (let k=0; k<3**7; k++) {
      const signs=marks.map((_,i)=>'MV?'[Math.floor(k/3**i)%3])
      for (const [i,b] of marks.entries()) {
        for (let t=0;t<2 && b.dataset.pin!==signs[i];t++) b.click()
        if (b.dataset.pin!==signs[i]) throw Error('Sign cycle at '+k)
      }
      const flips=word=>signs.flatMap((c,i)=>c!=='?' && c!==word[i]?[i+1]:[])
      const cost=Math.min(...words.map(word=>flips(word).length))
      if (cost) {
        const patch=fix.textContent.match(/\d+/g)?.map(Number)
        if (fix.disabled || patch?.length!==cost ||
            !words.some(w=>String(flips(w))===String(patch)) || logic.textContent.includes('?'))
          throw Error('Bad repair at '+k)
      } else {
        const word=logic.textContent.replaceAll(' ','')
        if (!fix.disabled || !words.includes(word) || flips(word).length)
          throw Error('Bad completion at '+k)
        n++
      }
    }
    return n
  },valid)
  assert.equal(solved,651)
}
const html = readFileSync(process.argv[2],'utf8')
const browser = await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',args:['--no-sandbox']})
try {
  for (const width of [320,390,844,1280]) {
    const page = await browser.newPage({
      viewport:{width,height:width===844?390:900},
      offline:true, hasTouch:true, reducedMotion:width===1280?'no-preference':'reduce'
    })
    const errors = []
    page.on('pageerror',e=>errors.push(e.message))
    page.on('request',r=>errors.push(r.url()))
    page.setDefaultTimeout(5000)
    await page.setContent(html)
    const text = id=>page.locator('#'+id).textContent()
    const checkWidth = async()=>assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    const audit = async expected=>{
      const signs = await page.locator('#marks button').evaluateAll(bs=>bs.map(b=>b.dataset.pin).join(''))
      if (expected) assert.equal(signs,expected)
      const gaps = [3,1,1,2,2,1,1,3]
      const answers = []
      for (let l=0;l<8;l++) for (let r=l+1;r<=8;r++) {
        const n=count(gaps.slice(l,r),signs.slice(l,r-1))
        answers.push(n?String(n):'×')
      }
      assert.deepEqual(await page.locator('#grid button').allTextContents(),answers)
      assert.equal(await text('score'),answers.filter(n=>n!=='×').length+'/36')
      if (answers.every(n=>n!=='×')) {
        const target = (await text('logic')).replaceAll(' ','')
        assert.match(target,/^[MV]{7}$/)
        assert.ok([...signs].every((c,i)=>c==='?' || c===target[i]))
        const moves = [4,6,7].map(at=>({at,left:true,sense:target[at-1]}))
        assert.ok(replay({gaps,signs:target},{foldable:true,moves}))
      }
      const [a,b] = (await page.locator('#grid [aria-pressed=true]').getAttribute('data-range')).split('-').map(Number)
      if (await text('answer')==='Blocked')
        assert.equal(await text('price'),cheapest(gaps.slice(a,b),signs.slice(a,b-1)))
      else assert.ok(await page.isHidden('#price'))
      await checkWidth()
      return signs
    }
    await audit('M???V??')
    await page.screenshot({path:join(tmpdir(),'crease-010-'+width+'.png'),fullPage:true})
    assert.equal(await text('score'),'35/36')
    assert.match(await text('why'),/mark 1 forces 7 to be V/)
    await page.tap('#fold')
    await page.waitForSelector('#paper[data-landed=true]')
    assert.equal(await page.locator('[data-mark="7"] text').first().textContent(),'V')
    assert.match(await text('caption'),/5 V × 7 V/)
    await page.tap('#fold')
    assert.equal(await page.getAttribute('#paper','data-landed'),'false')
    await page.tap('a[href="#cuts"]')
    assert.equal(await page.locator('#grid .core').count(),1)
    assert.ok(await page.isDisabled('#isolate'))
    await page.tap('#trimR')
    assert.equal(await text('answer'),'8 patterns possible')
    await page.tap('#whole')
    await page.tap('#trimL')
    assert.equal(await text('answer'),'16 patterns possible')
    await page.tap('[data-range="2-3"]')
    assert.equal(await text('answer'),'1 pattern possible')
    assert.ok(await page.isDisabled('#trimR'))
    await page.focus('[data-range="2-3"]')
    await page.keyboard.press('ArrowRight')
    assert.equal(await text('range'),'Edges 2–4')
    await page.keyboard.press('ArrowUp')
    assert.equal(await text('range'),'Edges 1–4')
    await page.tap('#whole')
    await page.tap('#marks button:nth-child(5)')
    await audit('M??????')
    assert.equal(await text('delta'),'36 of 36 sections fold · 1 unlocked')
    await page.tap('#marks button:nth-child(5)')
    await audit('M???M??')
    await page.tap('#marks button:nth-child(5)')
    assert.match(await text('delta'),/1 newly blocked/)
    for (const [i,preset] of ['M???V??','M?M????','MMMMMMM'].entries()) {
      await page.tap('#level button:nth-child('+(i+1)+')')
      await audit(preset)
      assert.equal(await text('score'),[35,31,27][i]+'/36')
      if (i>0) {
        await page.tap('#isolate')
        assert.equal(await text('range'),i===1?'Edges 0–4':'Edges 4–8')
        await audit(preset)
        assert.ok(await page.isDisabled('#isolate'))
        await page.tap('#trimL')
        assert.match(await text('answer'),/possible/)
      }
      await page.tap('#fix')
      const repaired = await audit()
      assert.equal(await text('score'),'36/36')
      assert.equal([...preset].filter((c,j)=>c!==repaired[j]).length,[1,1,3][i])
      assert.ok([...preset].every((c,j)=>c!=='?' || repaired[j]==='?'))
      assert.ok(await page.isDisabled('#fix'))
      await page.tap('#reset')
      await audit(preset)
      assert.equal(await text('range'),'Edges 0–8')
    }
    await page.tap('#cuts summary')
    await checkWidth()
    await page.tap('a[href="#scale"]')
    const checkSize=async n=>{
      const fmt=x=>x.toLocaleString('en-US')
      assert.equal(await text('panels'),fmt(n))
      assert.equal(await text('source'),n<=65536?'Live index':'Exact formula')
      assert.equal(await text('sections'),fmt(n*(n+1)/2))
      assert.equal(await text('pairs'),fmt(n*(n-2)/8))
      assert.equal(await text('joins'),fmt(n/2-1))
      assert.equal(await text('free'),fmt(n/2))
      assert.equal(await text('repeat'),fmt(n/4))
      assert.equal(await page.locator('#arcs path').count(),Math.min(n/2,32)-1)
      assert.ok(await page.locator('#widths').evaluate(el=>el.scrollWidth<=el.clientWidth))
      await checkWidth()
    }
    await checkSize(1_000_000)
    assert.match(await text('trace-note'),/499,999 ↔ 500,001.+499,999 centered spans/)
    await page.tap('#trace button:last-child')
    assert.match(await text('trace-note'),/1 ↔ 999,999.+1 centered span\./)
    for (const n of [8,4096,65536]) {
      await page.tap('[data-n="'+n+'"]')
      await checkSize(n)
      assert.match(await text('trace-note'),/in 1 centered span\./)
    }
    await page.tap('#trace button:nth-child(2)')
    assert.match(await text('trace-note'),/16,384 ↔ 49,152.+16,384 centered spans/)
    await page.focus('#size')
    await page.keyboard.press('ArrowRight')
    await checkSize(131072)
    await page.tap('[data-n="1000000"]')
    await checkSize(1_000_000)
    await page.tap('#archive summary')
    const rows=archive.rows.filter(r=>r.n===4096)
    const best=r=>Math.min(r.adaptive.median,r.baseline.median)
    const losses=rows.filter(r=>r.mixed.median>best(r))
    assert.equal(await page.locator('#times .slower').count(),losses.length)
    assert.deepEqual(await page.locator('#times td').allTextContents(),rows.flatMap(r=>[
      best(r).toFixed(3),r.mixed.median.toFixed(3),
      r.mixed.median>best(r)?'Slower':r.mixed.median===best(r)?'Tied':'Faster'
    ]))
    await checkWidth()
    if (width===1280 && process.argv.includes('--full')) await sweep(page)
    assert.deepEqual(errors,[])
    await page.close()
  }
} finally { await browser.close() }
