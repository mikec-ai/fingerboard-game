import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {chromium} from 'playwright'

const html = readFileSync(new URL('Spacing.html', import.meta.url), 'utf8')
const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM || '/usr/bin/chromium',
  args: ['--no-sandbox'],
})
try {
  for (const width of [320, 390, 1100]) {
    const page = await browser.newPage({viewport: {width, height: 850}, hasTouch: true})
    const errors = []
    page.on('pageerror', e => errors.push(e.message))
    await page.setContent(html)
    const status = () => page.locator('#status').innerText()
    assert.equal(await status(), 'All three targets touch')
    await page.tap('#second')
    assert.equal(await status(), 'Largest miss · 1/4 of the spacing')
    await page.tap('#tight')
    for (const n of [4, 3, 2]) {
      await page.tap('#stepper button:nth-child(' + n + ')')
      assert.equal(await status(), 'Largest miss · 1/14 of the spacing')
    }
    await page.locator('#gap').press('ArrowRight')
    assert.equal(await page.locator('#gapLabel').textContent(), '15/64')
    await page.locator('#start').press('ArrowLeft')
    assert.equal(await page.locator('#startLabel').textContent(), '1/32')
    await page.tap('#first')
    assert.equal(await status(), 'All three targets touch')
    await page.tap('#tight')
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    assert.deepEqual(errors, [])
    if (process.env.SHOTS) await page.screenshot({path: process.env.SHOTS + '/spacing-' + width + '.png', fullPage:true})
    await page.close()
    console.log('Spacing controls passed at width', width)
  }
} finally {
  await browser.close()
}
