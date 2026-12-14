import {verify} from './strip/verify.ts'
import {chromium} from 'playwright'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
const { rows } = JSON.parse(readFileSync(new URL('studies.json', import.meta.url)))
const total = key => rows.reduce((sum, row) => sum + row[key], 0).toLocaleString('en-US')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',args:['--no-sandbox']})
try{
  for(const width of [320,390,844,1200]){
    const page=await browser.newPage({viewport:{width,height:width===844?390:900},hasTouch:true})
    const errors=[]
    page.on('pageerror',e=>errors.push(e.message))
    await page.setContent(readFileSync(process.argv[2],'utf8'))
    const read=id=>page.locator('#'+id).textContent()
    assert.equal(await read('cost1'),'4 folds')
    const evidence = await page.locator('footer').textContent()
    for (const key of ['cases','greedyLoss','largestLoss']) assert.ok(evidence.includes(total(key)))
    await page.screenshot({path:(process.env.TMPDIR || '/tmp')+'/crease-'+width+'.png',fullPage:true})
    for(let i=0;i<4;i++)await page.tap('#next')
    assert.equal(await read('made1'),'Complete ✓')
    assert.notEqual(await read('made0'),'Complete ✓')
    await page.tap('#next')
    assert.equal(await read('made0'),'Complete ✓')
    await page.tap('#play')
    await page.waitForTimeout(200)
    await page.tap('#play')
    assert.ok(await page.locator('#time').evaluate(s=>+s.value>0 && +s.value<1))
    await page.tap('#prev')
    assert.equal(await read('count'),'0 / 5')
    await page.tap('[aria-label="Start at hinge 1"]')
    assert.equal(await read('cost0'),'4 folds')
    assert.match(await read('result'),/3 moves/)
    await page.tap('[aria-label="Start at hinge 6"]')
    assert.equal(await read('cost0'),'5 folds')
    const download = page.waitForEvent('download')
    await page.tap('#save')
    const program = JSON.parse(readFileSync(await (await download).path(),'utf8'))
    assert.equal(verify('MMMMVVM', program).moves[0].at,6)
    const before = await read('hinges')
    await page.tap('#flip')
    assert.equal(await read('hinges'),before)
    assert.equal(await read('cost1'),'4 folds')
    await page.tap('#flip')
    assert.equal(await read('keys'),'MMMMVVM')
    for(const index of [1,2,3,4,5,6]){
      await page.selectOption('#preset',{index})
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
      if(index===1) {
        assert.equal(await read('cost0'),'5 folds')
        await page.selectOption('#mode','ties')
        assert.equal(await read('cost0'),'4 folds')
        await page.tap('[aria-label="Start at hinge 2"]')
        assert.equal(await read('cost0'),'5 folds')
        await page.tap('[aria-label="Start at hinge 7"]')
        assert.equal(await read('cost0'),'4 folds')
      }
      if(index===4)assert.equal(await read('cost1'),'3 folds')
      await page.tap('#keys button')
      assert.equal(await page.inputValue('#preset'),'')
    }
    assert.deepEqual(errors,[])
    await page.close()
  }
}finally{await browser.close()}
