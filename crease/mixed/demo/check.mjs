import {chromium} from 'playwright'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'

const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',args:['--no-sandbox']})
try {
  for (const width of [320,390,844,1200]) {
    const page = await browser.newPage({viewport:{width,height:width===844?390:900},hasTouch:true})
    const errors = []
    page.on('pageerror', e=>errors.push(e.message))
    await page.setContent(readFileSync(process.argv[2], 'utf8'))
    const read = id=>page.locator('#'+id).textContent()
    assert.equal(await read('solutions'),'1 possible M/V labeling')
    assert.match(await read('why'), /mark 3 must be V/)
    await page.screenshot({path:`/tmp/mirror-${width}.png`, fullPage:true})
    await page.tap('#next')
    assert.match(await read('drawing'), /V/)
    await page.tap('#prev')
    await page.tap('#marks button:last-child')
    assert.match(await read('state'), /Impossible/)
    assert.ok(await page.isDisabled('#play'))
    await page.tap('#marks button:last-child')
    assert.match(await read('state'), /Foldable/)
    for (const index of [0,1,2]) {
      await page.selectOption('#preset',{index})
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
      await page.tap('#switch')
      assert.match(await read('state'), /Impossible/)
      assert.match(await read('solutions'), /^0 possible/)
      if (index===2) {
        await page.tap('#next')
        assert.match(await read('why'), /Marks 5 and 7 are both V/)
      }
      await page.tap('#switch')
      await page.tap('#play')
      await page.waitForTimeout(100)
      await page.tap('#play')
      assert.ok(await page.locator('#time').evaluate(s=>+s.value>0 && +s.value<1))
      while (await page.isEnabled('#next')) await page.tap('#next')
      assert.equal(await read('step'), 'All marks bent')
    }
    assert.equal(await read('direct'),'262,656')
    assert.equal(await read('indexed'),'3,070')
    await page.tap('#uniform')
    assert.equal(await read('direct'),await read('indexed'))
    await page.tap('#uniform')
    await page.locator('#size').press('End')
    assert.equal(await read('direct'),'16,781,312')
    assert.equal(await read('indexed'),'24,574')
    assert.deepEqual(errors,[])
    await page.close()
  }
} finally { await browser.close() }
