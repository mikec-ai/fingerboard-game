import {chromium} from 'playwright'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'

const html = readFileSync(process.argv[2], 'utf8')
const browser = await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',
  args:['--no-sandbox']})
try {
  for (const width of [320,390,1100]) {
    const page = await browser.newPage({viewport:{width,height:830},hasTouch:true})
    const errors = []
    page.on('pageerror', e=>errors.push(e.message))
    await page.setContent(html)
    const shown = id=>page.locator('#'+id).textContent()
    assert.equal(await page.locator('#bars button').count(),63)
    assert.equal(await shown('count'),'8')
    assert.equal(await shown('dim'),'0.5143')
    assert.equal(await shown('margin'),'1/226')
    assert.match(await shown('digits'),/0, 2, 7, 9, 26, 28, 38, 40/)
    await page.tap('#one')
    assert.equal(await shown('count'),'6')
    await page.tap('#two')
    await page.tap('#prev')
    assert.equal(await shown('value'),'Base 56')
    await page.tap('#next')
    await page.locator('#base').press('Home')
    assert.equal(await shown('count'),'1')
    assert.equal(await shown('margin'),'1')
    await page.tap('#bars button:nth-child(3)')
    assert.equal(await shown('value'),'Base 4')
    assert.equal(await shown('margin'),'1/14')
    await page.tap('#reset')
    assert.equal(await page.locator('#strip .on').count(),8)
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    assert.deepEqual(errors,[])
    if(process.env.SHOTS)await page.screenshot({path:process.env.SHOTS+'/survival-'+width+'.png',fullPage:true})
    console.log('Census controls passed at width',width)
    await page.close()
  }
} finally {
  await browser.close()
}
