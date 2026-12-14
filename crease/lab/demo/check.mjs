import { chromium } from 'playwright'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import archive from '../timings.json' with {type:'json'}

const { rows } = archive
const html = readFileSync(process.argv[2],'utf8')
const browser = await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium', args:['--no-sandbox']})
try {
  for (const width of [320,390,844,1280]) {
    const page = await browser.newPage({viewport:{width,height:width===844?390:900},hasTouch:true,offline:true})
    const errors = []
    page.on('pageerror', e=>errors.push(e.message))
    page.on('request', r=>errors.push(r.url()))
    await page.setContent(html)
    const text = id=>page.locator('#'+id).textContent()
    const bars = ()=>page.locator('#bars strong').allTextContents()
    const checkWidth = async()=>assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    await checkWidth()
    await page.screenshot({path:join(tmpdir(),'lab-'+width+'.png'), fullPage:true})
    assert.equal(await page.locator('#grid button').count(),rows.length)
    assert.equal(await page.locator('#grid .loss').count(),rows.reduce((n,r)=>
      n+Number(r.sparse.median>r.quadratic.median)+Number(r.dyadic.median>r.quadratic.median),0))
    await page.tap('a[href="#race"]')
    for (const r of rows) {
      await page.tap(`[data-case="${r.family}-${r.n}"]`)
      const data = [r.quadratic,r.sparse,r.dyadic]
      assert.deepEqual(await bars(),data.map(m=>m.median.toFixed(3)+' ms'))
      assert.equal(await text('turns'),r.quadratic.turns.toLocaleString('en-US')+' turns in all three solutions')
    }
    const last = rows.at(-1)
    const data = [last.quadratic,last.sparse,last.dyadic]
    await page.tap('[data-measure=states]')
    assert.deepEqual(await bars(),data.map(m=>m.states.toLocaleString('en-US')))
    await page.tap('[data-measure=peakKiB]')
    assert.deepEqual(await bars(),data.map(m=>(m.peakKiB/1024).toFixed(1)+' MiB'))
    await page.tap('summary')
    assert.ok((await text('samples')).includes(last.sparse.ms[0].toFixed(3)))
    await checkWidth()
    await page.tap('a[href="#repair"]')
    assert.equal(await text('optimal'),'2 points · 4 best patterns')
    assert.match(await text('repair-note'),/3 and 7/)
    await page.tap('#price button:first-child')
    assert.equal(await text('optimal'),'1 point · 4 best patterns')
    assert.match(await text('repair-note'),/Switch mark 1/)
    await page.tap('#price button:nth-child(2)')
    assert.equal(await text('optimal'),'2 points · 8 best patterns')
    await page.tap('#pins button:first-child')
    await page.tap('#pins button:nth-child(2)')
    assert.equal(await text('optimal'),'No solution')
    assert.match(await text('repair-note'),/1 and 3/)
    await page.tap('#reset')
    assert.equal(await text('optimal'),'2 points · 4 best patterns')
    assert.equal(await page.locator('#pins [aria-pressed=true]').count(),0)
    await checkWidth()
    await page.tap('a[href="#cuts"]')
    assert.equal(await text('cut-cost'),'Impossible')
    await page.tap('#right-minus')
    assert.equal(await text('cut-cost'),'3 turns minimum')
    assert.match(await text('steps'),/Right at 4 .+Right at 2 .+Right at 1/)
    for (let i=0; i<6; i++) await page.tap('#left-plus')
    assert.equal(await text('cut-cost'),'Already done')
    assert.ok(await page.isDisabled('#right-minus'))
    assert.ok(await page.isDisabled('#left-plus'))
    await page.tap('#right-plus')
    assert.equal(await text('cut-cost'),'1 turn minimum')
    await page.tap('#left-minus')
    assert.equal(await text('cut-cost'),'2 turns minimum')
    await page.tap('#whole')
    assert.equal(await text('cut-cost'),'Impossible')
    await checkWidth()
    assert.deepEqual(errors,[])
    await page.close()
  }
} finally { await browser.close() }
