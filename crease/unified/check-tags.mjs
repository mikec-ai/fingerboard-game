// Offline browser checks. Run with Node, Playwright and an installed Chromium.
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'
import { chromium } from 'playwright'

const html = readFileSync(new URL('./Tags.html', import.meta.url), 'utf8')

// Independently classify the columns. XOR marks sums of one, AND sums of two.
// Each enabled tag reveals that word’s exact multiplicity in the pair.
function oracle(n) {
  const pairs = [], trials = [], words = 2**n
  for (let x = 0; x < words; ++x) {
    for (let y = 0; y <= x; ++y) {
      const counts = Array.from({length:words}, (_,k) => +(x===k) + +(y===k))
      for (const p of pairs) {
        if ((x^y) !== (p.x^p.y) || (x&y) !== (p.x&p.y)) continue
        const diff = counts.reduce((mask,c,k) => mask | (+(c!==p.counts[k])<<k), 0)
        trials.push({list:[p.y,p.x,y,x],diff})
      }
      pairs.push({x,y,counts})
    }
  }
  return {trials,words,pairs:pairs.length}
}

async function checks(page) {
  for (const n of [2,3,4]) {
    const {trials,words,pairs} = oracle(n)
    await page.locator('[data-n="'+n+'"]').click()
    const totals = await page.evaluate(() => {
      const keys = [...document.querySelectorAll('#keys button')]
      const result = Array(2**keys.length)
      // A Gray code visits every subset by changing one control at a time.
      let last = 0
      for (let i = 0; i < result.length; ++i) {
        const mask = i ^ (i>>>1)
        if (i) keys[Math.log2(last ^ mask)].click()
        result[mask] = Number(document.querySelector('#count').textContent)
        last = mask
      }
      document.querySelector('#clear').click()
      return result
    })
    for (const [mask,count] of totals.entries()) {
      const left = trials.filter(t => !(t.diff & mask)).length
      assert.equal(count, left, 'count, path bits '+n+', selected mask '+mask)
    }

    // Check every displayed rectangle, every corner tag and its removal.
    const samples = await page.evaluate(len => {
      const read = id => document.getElementById(id).textContent
      const corners = [...document.querySelectorAll('.point')]
      return Array.from({length:len}, () => {
        const data = {words:corners.map(b => b.textContent),
          sums:[read('sumA'),read('sumB')], page:read('page'), info:read('caption'),
          pairs:[read('pairA'),read('pairB')], state:read('state')}
        data.cuts = corners.map(b => {
          b.click()
          const values = [read('query'),read('tagA'),read('tagB'),read('state')]
          b.click()
          return values
        })
        document.querySelector('#next').click()
        return data
      })
    },trials.length)
    const normalize = list => [list.slice(0,2),list.slice(2)].sort((a,b) => a[0]-b[0]).flat().join(',')
    const visited = new Set()
    for (const [i,item] of samples.entries()) {
      const values = item.words.map(w => parseInt(w,2))
      assert.ok(item.words.every(w => w.length===n && /^[01]+$/.test(w)))
      visited.add(normalize(values))
      const [a,b,c,d] = item.words
      assert.deepEqual(item.pairs, [a+' + '+b,c+' + '+d])
      assert.equal(item.page, (i+1)+' / '+trials.length)
      assert.ok(item.info.includes('all '+pairs+' possible pairs'))
      const sum = (parseInt(a,3)+parseInt(b,3)).toString(3).padStart(n,'0')
      assert.deepEqual(item.sums,[sum,sum])
      assert.equal(item.state,'=')
      for (const [k,cut] of item.cuts.entries()) {
        assert.deepEqual(cut,['Tag '+item.words[k], k<2?'1':'0', k<2?'0':'1','≠'])
      }
    }
    assert.deepEqual(visited,new Set(trials.map(t=>normalize(t.list))))
    console.log(n+' bits, '+totals.length+' tag subsets, '+samples.length+' original comparisons and all four corner checks passed')
  }
}

async function layout(page,width,height) {
  await page.setViewportSize({width,height})
  const tap = selector => page.locator(selector).tap()
  const read = selector => page.locator(selector).textContent()
  for (const n of [2,3,4]) {
    const {trials} = oracle(n)
    await tap('[data-n="'+n+'"]')
    assert.equal(await read('#count'),String(trials.length))
    await tap('.point:first-of-type')
    assert.equal(await read('#state'),'≠')
    assert.equal(await page.locator('#keys button').first().getAttribute('aria-pressed'),'true')
    if (n>2) {
      await tap('#find')
      assert.equal(await read('#state'),'=')
      assert.equal(await read('#tagA'),'0')
      assert.equal(await read('#tagB'),'0')
      await tap('#prev')
      await tap('#next')
      assert.equal(await read('#state'),'=')
    }
    await tap('#all')
    assert.equal(await read('#count'),'0')
    assert.ok(await page.locator('#find').isDisabled())
    if (n>2) {
      await tap('#prev')
      assert.equal(await read('#state'),'≠')
    }
    const bad = await page.evaluate(() => {
      const errors = []
      if (document.documentElement.scrollWidth > innerWidth) errors.push('page width')
      for (const el of document.querySelectorAll('button,.ledger,.ledger>*,.pager')) {
        const r=el.getBoundingClientRect()
        if (!r.width) continue
        // Selected corners display a check badge 9px outside the button.
        const extra = el.matches('.point[data-tag=true]') ? 9 : 0
        if (r.right+extra>innerWidth+1 || r.left<0 || el.scrollWidth>el.clientWidth+extra+1 ||
            (el.matches('button') && (r.width<43 || r.height<43))) errors.push(el.outerHTML)
      }
      return errors
    })
    assert.deepEqual(bad,[])
    await tap('#clear')
    const key = page.locator('#keys button').last()
    await key.focus()
    await page.keyboard.press('Space')
    assert.equal(await key.getAttribute('aria-pressed'),'true')
    await page.keyboard.press('Enter')
    assert.equal(await key.getAttribute('aria-pressed'),'false')
    assert.equal(await read('#count'),String(trials.length))
  }
  await tap('summary')
  assert.ok(await page.locator('details p').first().isVisible())
  await tap('summary')
  await tap('#reset')
  assert.equal(await read('#pairA'),'00 + 11')
  assert.equal(await read('#pairB'),'01 + 10')
  console.log('Touch, keyboard and layout passed at '+width+'×'+height)
}

const browser = await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium'})
try {
  const problems = []
  const page = await browser.newPage({offline:true,hasTouch:true,reducedMotion:'reduce'})
  page.on('pageerror',e => problems.push(e.message))
  page.on('request',r => problems.push('Network request '+r.url()))
  await page.setContent(html)
  await checks(page)
  for (const size of [[320,740],[390,844],[668,375],[844,390],[1210,880]]) await layout(page,...size)
  assert.deepEqual(problems,[])
} finally {
  await browser.close()
}
