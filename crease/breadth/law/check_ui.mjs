// npm ci in the repository, then CHROMIUM=/path/to/chromium node check_ui.mjs
import {chromium} from 'playwright';
import {readFile} from 'node:fs/promises';
import assert from 'node:assert/strict';

const browser = await chromium.launch({executablePath: process.env.CHROMIUM});
try {
  for (const [width,height] of [[360,740],[844,390],[1280,900]]) {
    const page = await browser.newPage({viewport:{width,height}, hasTouch:true});
    const errors = [];
    page.on('pageerror', e=>errors.push(String(e)));
    await page.setContent(await readFile(new URL('Placement.html',import.meta.url),'utf8'));
    assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth), width);
    await page.locator('#low').tap();
    assert.equal(await page.locator('#ce').textContent(),'80');
    await page.getByRole('button',{name:'Bit 1',exact:true}).tap();
    assert.equal(await page.locator('#ce').textContent(),'81');
    await page.locator('#high').tap();
    assert.equal(await page.locator('#ce').textContent(),'89');
    await page.locator('#reset').tap();
    if (process.env.SCREEN_DIR) {
      await page.screenshot({path:process.env.SCREEN_DIR+'/strip-'+width+'.png',fullPage:true});
    }
    const tested = await page.evaluate(()=>{
      const get = id=>document.getElementById(id);
      const buttons = Array.from(get('bits').children);
      const words = new Set();
      get('low').click();
      for(let i=0;i<512;i++) {
        if(i)buttons[31-Math.clz32(i&-i)].click();
        const word = buttons.map(b=>b.textContent).join('');
        const hits = Array.from(word).filter((v,j)=>+v===j%2).length;
        words.add(word);
        if(+get('cm').textContent!==64 || +get('ce').textContent!==80+hits ||
           !get('check').textContent.includes('counts match'))throw Error(word);
      }
      for(let i=0;i<=96;i++) {
        get('cut').value=i;
        get('cut').dispatchEvent(new Event('input'));
        if(parseInt(get('cost').value)!==Math.max(64,i,96-i))throw Error(String(i));
      }
      return words.size;
    });
    assert.equal(tested,512);
    assert.deepEqual(errors,[]);
    await page.close();
    console.log(width, 'passed 512 payloads and 97 seam positions');
  }
} finally {
  await browser.close();
}
