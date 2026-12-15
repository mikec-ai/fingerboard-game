// Standalone browser regression checks. The oracle uses unsorted input pairs
// and fixed-point intervals. No code from the receiver is imported.
import { chromium } from 'playwright'
import assert from 'node:assert/strict'
import { readFileSync, mkdirSync } from 'node:fs'
import { join } from 'node:path'

const html = readFileSync(new URL('./Receiver.html', import.meta.url), 'utf8')
const alphabets = {
  all: Array.from({length: 100}, (_,i) => i+1),
  picked: [1,7,18,24,41,54,71,77,88,94],
  even: [1,17,33,49,65,81,97]
}

// Replace √2 by two consecutive 25-place decimals. Integer separations are
// exact. For others the lower and upper endpoints must give the same verdict.
const scale = 10n**25n
const root = 14142135623730950488016887n
assert.ok(root**2n < 2n*scale**2n && (root+1n)**2n > 2n*scale**2n)
const abs = n => n<0n ? -n : n
function interval(x,y) {
  const a = abs(BigInt(x)*scale + BigInt(y)*root)
  const b = abs(BigInt(x)*scale + BigInt(y)*(root+1n))
  return {lo:a<b?a:b, hi:a<b?b:a}
}
const index = (x,y) => 201*x+y
const gaps = []
for (let x=0; x<=99; x++) {
  for (let y=x===0?0:-99; y<=99; y++) {
    gaps.push({id:index(x,y), ...interval(x,y)})
  }
}
gaps.sort((a,b) => a.lo < b.lo ? -1 : 1)
const rank = new Uint32Array(index(100,100))
gaps.forEach(({id,lo},i) => {
  if (i) assert.ok(gaps[i-1].hi < lo)
  rank[id] = i
})
function oracle(set) {
  const inputs = set.flatMap(x => set.map(y => index(x,y)))
  const nearest = new Uint32Array(inputs.length).fill(gaps.length)
  const cases = []
  let best = gaps.length
  for (let i=0; i<inputs.length; i++) {
    for (let j=0; j<i; j++) {
      const r = rank[inputs[i]-inputs[j]]
      if (r<nearest[i]) nearest[i] = r
      if (r<nearest[j]) nearest[j] = r
      if (r<best) { best = r; cases.length = 0 }
      if (r===best) cases.push([inputs[j],inputs[i]].join('-'))
    }
  }
  return {nearest, min:gaps[best], cases}
}
const expected = Object.fromEntries(Object.entries(alphabets).map(([k,v]) => [k,oracle(v)]))

// Enumerate possible sizes and steps for an equally spaced alphabet in [1,100].
let largest = 1
for (let k=2;k<=100;k++) {
  steps: for (let step=1; (k-1)*step<=99; step++) {
    for (let a=1; a<k; a++) for (let b=1; b<k; b++) {
      if (gaps[rank[index(step*a,-step*b)]].hi < scale) continue steps
    }
    largest = k
  }
}
assert.equal(largest,7)

function clearCount(oracle, threshold) {
  let count = 0
  for (const r of oracle.nearest) {
    if (gaps[r]===threshold || gaps[r].lo>=threshold.hi) count++
    else assert.ok(gaps[r].hi < threshold.lo, 'Increase the oracle precision')
  }
  return count
}
const fmt = n => n.toLocaleString('en-US')
const presets = [0,0.001,0.01,0.1,1,10]
const clean = (n,total) => fmt(n)+' of '+fmt(total)+' clear'
async function checkEverySetting(page) {
  for (const [code, oracle] of Object.entries(expected)) {
    await page.tap('#'+code)
    const {settings,witnesses} = await page.evaluate(n => {
      const text = id => document.getElementById(id).textContent
      const witnesses = []
      for (let i=0; i<n; i++) {
        witnesses.push(['A','B'].map(suffix => ({
          pair:text('pair'+suffix), reading:text('value'+suffix)
        })))
        document.getElementById('next').click()
      }
      const settings = [], dial = document.getElementById('dial')
      for (let p=0; p<=Number(dial.max); p++) {
        dial.value = p
        dial.dispatchEvent(new Event('input'))
        settings.push([text('resolution'),text('clear'),text('compare'),text('status'),
          document.getElementById('limit').disabled])
      }
      return {settings,witnesses}
    },oracle.cases.length)

    const cases = witnesses.map(witness => {
      const pair = witness.map(({pair,reading}) => {
        const [x,y] = pair.match(/[0-9]+/g).map(Number)
        assert.equal(reading,(x+Math.SQRT2*y).toFixed(6))
        return index(x,y)
      })
      return pair.sort((a,b) => a-b).join('-')
    })
    assert.deepEqual(cases.sort(), oracle.cases.slice().sort())
    assert.equal(settings.length,504)
    const total = oracle.nearest.length
    let previous = -1n
    for (const [label,clear,relation,status,limit] of settings) {
      let t
      if (label.startsWith('≈')) {
        const match = Object.values(expected).find(({min}) =>
          '≈ '+(Number(min.lo)/Number(scale)).toFixed(6)===label)
        assert.ok(match)
        t = match.min
      } else if (label==='Exact') {
        t = {lo:0n,hi:0n}
      } else {
        const [whole,frac=''] = label.split('.')
        const exact = BigInt(whole+frac.padEnd(25,'0'))
        t = {lo:exact,hi:exact}
      }
      assert.ok(t.lo>previous)
      previous=t.hi
      const count = clearCount(oracle,t)
      assert.equal(clear,clean(count,total),code+' at '+label)
      assert.equal(relation, t===oracle.min ? '=' : count===total ? '>' : '<')
      assert.equal(limit,t===oracle.min)
      assert.equal(status, count===total ? 'All clear' : fmt(total-count)+' ambiguous')
    }
    console.log(code+': '+settings.length+' settings and '+cases.length+' closest witnesses verified')
  }
}

const browser = await chromium.launch({
  executablePath:process.env.CHROMIUM || '/usr/bin/chromium', args:['--no-sandbox']
})
try {
  if (process.env.SHOTS) mkdirSync(process.env.SHOTS,{recursive:true})
  for (const [width,height] of [[320,740],[390,844],[668,375],[844,390],[1180,840]]) {
    const page = await browser.newPage({viewport:{width,height},hasTouch:true})
    const errors = []
    page.on('pageerror',e=>errors.push(e.message))
    page.on('console',msg=>{if(msg.type()==='error') errors.push(msg.text())})
    page.on('request',r=>errors.push('unexpected request '+r.url()))
    await page.setContent(html)
    const get = id => page.locator('#'+id).textContent()
    const tap = id => page.tap('#'+id)
    const key = key => page.locator('#dial').press(key)
    const shot = async state => {
      if (!process.env.SHOTS) return
      await page.waitForTimeout(250)
      await page.screenshot({path:join(process.env.SHOTS,state+'-'+width+'.png'),fullPage:true})
    }
    const checkWidth = async () => {
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
      assert.ok(await page.locator('#chart').getAttribute('aria-label'))
      if (width>height && height<500) {
        const lab = await page.locator('#lab').boundingBox()
        assert.ok(lab.height<=height, 'Landscape instrument is taller than the viewport by '+(lab.height-height))
      }
    }
    assert.equal(await get('clear'),clean(9940,10000))
    assert.equal(await get('pairA'),'(1, 71)')
    assert.equal(await get('pairB'),'(100, 1)')
    assert.equal(await get('distance'),'0.005051')
    await checkWidth()
    await shot('view')
    await page.locator('#dial').scrollIntoViewIfNeeded()
    const dial = await page.locator('#dial').boundingBox()
    await page.touchscreen.tap(dial.x+dial.width-4,dial.y+dial.height/2)
    assert.equal(await get('resolution'),'10')
    await tap('prev')
    assert.equal(await get('cursor'),'30 / 30')
    await tap('next')
    assert.equal(await get('cursor'),'1 / 30')
    for (const [i,r] of presets.entries()) {
      await page.tap('[data-pos="'+i*100+'"]')
      assert.equal(await get('resolution'),r?String(r):'Exact')
      assert.equal(await get('clear'),clean([10000,10000,9940,70,2,0][i],10000))
    }
    for (const [code,n] of [['All',2],['Picked',100],['Even',49]]) {
      await tap('unit'+code)
      const total = expected[code.toLowerCase()].nearest.length
      assert.equal(await get('clear'),clean(n,total))
      assert.equal(await get('resolution'),'1')
      await checkWidth()
      if (code==='Picked') {
        assert.equal(await get('distance'),'1.041631')
        assert.equal(await get('radical'),'17√2 − 23')
        assert.equal(await get('cursor'),'1 / 24')
        await shot('unit')
      }
      await tap('limit')
      assert.equal(await get('compare'),'=')
      assert.equal(await get('clear'),clean(total,total))
      await key('ArrowRight')
      assert.equal(await get('compare'),'<')
      await key('ArrowLeft')
      assert.equal(await get('compare'),'=')
      await key('ArrowLeft')
      assert.equal(await get('compare'),'>')
      await checkWidth()
    }
    await key('Home')
    assert.equal(await get('resolution'),'Exact')
    await key('End')
    assert.equal(await get('resolution'),'10')
    await tap('reset')
    assert.equal(await get('clear'),clean(9940,10000))
    await page.tap('summary')
    await checkWidth()
    assert.equal(await get('radical'),'99 − 70√2')
    if (width===1180) await checkEverySetting(page)
    assert.deepEqual(errors,[])
    console.log('Touch, keyboard, offline layout and controls passed',width,height)
    await page.close()
  }
} finally {
  await browser.close()
}
