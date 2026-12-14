import {chromium} from 'playwright'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'

const html=readFileSync(new URL('./Fourteenth.html', import.meta.url),'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM||'/usr/bin/chromium',
  args:['--no-sandbox']})
try {
  for(const width of [320,390,1100]){
    const page=await browser.newPage({viewport:{width,height:840},hasTouch:true})
    const errors=[]
    page.on('pageerror',e=>errors.push(e.message))
    await page.setContent(html)
    const value=id=>page.locator('#'+id).textContent()
    const tap=id=>page.tap('#'+id)
    assert.match(await value('status'),/boundary/)
    assert.equal(await value('width'),'0.2476')
    if(process.env.SHOTS)await page.screenshot({path:process.env.SHOTS+'/view-'+width+'.png',fullPage:true})
    await tap('mid')
    assert.match(await value('status'),/Too close/)
    await tap('wide')
    assert.match(await value('status'),/room/)
    await tap('edge')
    assert.match(await value('status'),/boundary/)
    await tap('pair')
    assert.equal(await value('cost'),'1.0000')
    await tap('four')
    assert.ok(Number(await value('cost'))<1)
    assert.equal(await value('dimension'),'0.50034')
    assert.equal(await value('base'),'4,073')
    await tap('before')
    assert.ok(Number(await value('dimension'))<0.5)
    await tap('up')
    assert.equal(await value('count'),'64')
    await tap('far')
    assert.ok(Number(await value('dimension'))>0.56)
    assert.ok(await page.isDisabled('#up'))
    await page.locator('#level').press('Home')
    assert.ok(await page.isDisabled('#down'))
    await tap('cross')
    assert.equal(await value('base'),'4,073')
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    assert.deepEqual(errors,[])
    console.log('Controls and layout passed at width',width)
    await page.close()
  }
} finally {
  await browser.close()
}
