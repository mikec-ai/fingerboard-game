import {chromium} from 'playwright'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',args:['--no-sandbox']})
try{
  for(const width of [390,1200]){
    const page=await browser.newPage({viewport:{width,height:900},hasTouch:true})
    const errors=[]
    page.on('pageerror',e=>errors.push(e.message))
    await page.setContent(readFileSync(process.argv[2],'utf8'))
    const read=id=>page.locator('#'+id).textContent()
    assert.equal(await read('cost1'),'4 folds')
    await page.screenshot({path:'/tmp/crease-'+width+'.png',fullPage:true})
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
    for(const index of [1,2,3]){
      await page.selectOption('#preset',{index})
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
      if(index===1)assert.equal(await read('cost1'),'3 folds')
      await page.tap('#keys button')
      assert.equal(await page.inputValue('#preset'),'')
    }
    assert.deepEqual(errors,[])
  }
}finally{await browser.close()}
