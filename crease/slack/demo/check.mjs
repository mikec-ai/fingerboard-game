import { optimum, verify } from '../../review/oracle/vertex.mjs'
import { chromium } from 'playwright'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const fmt=n=>n.toLocaleString('en-US')

// Independent counts. Try retained widths instead of hinge positions.
// Repeatedly halving tests deadlines without using the budget identity.
function canFinish(w,t) {
  for (let i=0;i<t;i++) w=Math.ceil(w/2)
  return w===1
}

// Visit every leaf, including those below already impossible prefixes.
function literal(n,k) {
  let all=0, wins=0
  const losses=Array(k+1).fill(0)
  function visit(width,depth,dead) {
    if (dead===null && !canFinish(width,k-depth)) dead=depth
    if (depth===k || width===1) {
      all++
      if (width===1) wins++
      else losses[dead]++
      return
    }
    for (let flap=1;2*flap<=width;flap++) {
      visit(width-flap,depth+1,dead)
      if (2*flap!==width) visit(width-flap,depth+1,dead)
    }
  }
  visit(n,0,null)
  return {all,wins,losses}
}

// At larger inputs propagate multiplicities forward, retaining the first
// missed deadline through the leaves. The tested range satisfies 63^8 < 2^53.
function forward(n,k) {
  const fresh=()=>Array.from({length:k+2},()=>new Float64Array(n+1))
  let paths=fresh()
  const live=k+1
  paths[canFinish(n,k)?live:0][n]=1
  for (let depth=1;depth<=k;depth++) {
    const next=fresh()
    for (let d=0;d<=live;d++) for (let w=1;w<=n;w++) {
      const multiplicity=paths[d][w]
      if (!multiplicity) continue
      if (w===1) next[d][w]+=multiplicity
      for (let after=Math.ceil(w/2);after<w;after++) {
        const dead=d===live && !canFinish(after,k-depth)?depth:d
        next[dead][after]+=multiplicity*(2*after===w?1:2)
      }
    }
    paths=next
  }
  const tally=paths.map(row=>row.reduce((a,b)=>a+b,0))
  return {all:tally.reduce((a,b)=>a+b),wins:tally[live],losses:tally.slice(0,live)}
}

function audit(row) {
  const {n,k,all,wins,table,binary,valid}=row
  const ref=forward(n,k)
  if (n<=12 || n===15 && k===4 || n===31 && k===5)
    assert.deepEqual(ref,literal(n,k))
  assert.equal(all,fmt(ref.all))
  assert.equal(wins,fmt(ref.wins))
  let alive=ref.all
  assert.deepEqual(table,ref.losses.flatMap(lost=>[fmt(lost),fmt(alive-=lost)]))
  let choices=0
  for (let flap=1;2*flap<=n;flap++)
    if (canFinish(n-flap,k-1)) choices+=2*flap===n?1:2
  assert.equal(valid,choices)
  if (canFinish(n,k) && !canFinish(n,k-1)) {
    const phrase=ref.wins===1?'one way':fmt(ref.wins)+' ways'
    assert.ok(binary.includes(phrase+' to write '+(2*(2**k-n))+' as a sum'))
  }
}

const html=readFileSync(process.argv[2],'utf8')
const browser=await chromium.launch({executablePath:process.env.CHROMIUM || '/usr/bin/chromium',args:['--no-sandbox']})
try {
  for (const width of [320,390,844,1280]) {
    const page=await browser.newPage({
      viewport:{width,height:width===844?390:900},
      hasTouch:true,offline:true,reducedMotion:width===1280?'no-preference':'reduce'
    })
    page.setDefaultTimeout(5000)
    const errors=[]
    page.on('pageerror',e=>errors.push(e.message))
    page.on('request',r=>errors.push(r.url()))
    await page.setContent(html)
    const text=id=>page.locator('#'+id).textContent()
    const checkWidth=async()=>assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    const waitWidth=w=>page.waitForFunction(n=>document.querySelector('#track b').textContent===String(n),w)
    await checkWidth()
    assert.equal(await text('total'),'1,461,494')
    assert.equal(await text('wins'),'2')
    assert.equal(await text('fit'),'2 of 30 fit')
    assert.equal(await text('position'),'Hinge 15')
    await page.screenshot({path:join(tmpdir(),'crease-012-'+width+'.png'),fullPage:true})
    assert.equal(await text('caption'),'Preview · 15 matched · 1 unmatched')
    assert.equal(await page.locator('#bars i.selected.ok').count(),1)
    await page.tap('#prev')
    assert.equal(await text('position'),'Hinge 14')
    assert.equal(await text('fold'),'Fold anyway')
    assert.equal(await text('caption'),'Preview · 14 matched · 3 unmatched')
    assert.equal(await page.locator('#bars i.selected.ok').count(),0)
    assert.match(await text('hint'),/Leaves 17.+16/)
    await page.tap('#fold')
    await waitWidth(17)
    assert.equal(await text('balance'),'Over by 2')
    assert.equal(await text('fit'),'0 of 16 fit')
    await page.tap('#undo')
    await page.tap('#next')
    await page.tap('#next')
    assert.equal(await text('fold'),'Fold right')
    await page.tap('#fold')
    await waitWidth(16)
    assert.equal(await text('fit'),'1 of 15 fit')
    await page.tap('#clear')
    await page.tap('[data-n="15"]')
    assert.equal(await text('total'),'5,518')
    for (const n of [8,4,2,1]) {
      await page.tap('#fold')
      await waitWidth(n)
    }
    assert.match(await text('hint'),/finished in 4 turns/)
    await page.tap('#math summary')
    assert.match(await text('parts'),/2 = 2/)
    await page.tap('#scope summary')
    await page.tap('#examples summary')
    for (const [i,strip] of [
      {gaps:[1,1,1,1],signs:'M?V'},
      {gaps:[1,1,1,1],signs:'M?M'},
      {gaps:[1,1,2,1],signs:'M?V'}
    ].entries()) {
      await page.tap('#cases button:nth-child('+(i+1)+')')
      const ok=optimum(strip)<=2
      assert.equal(await text('case-result'),ok?'Fits in two turns':'Cannot finish in two')
      const plan=await text('case-plan')
      if (ok) {
        const moves=plan.split(' → ').map(step=>{
          const [,side,h,sense]=step.match(/^(Left|Right) at (\d+) ([MV])$/)
          return {left:side==='Left',at:Number(h),sense}
        })
        assert.equal(moves.length,2)
        verify(strip,moves)
      } else assert.equal(plan,'')
      await checkWidth()
    }
    await checkWidth()
    await page.tap('#undo')
    assert.equal(await text('width'),'2 panels across')
    await page.tap('#playback')
    await page.tap('#clear')
    await page.tap('[data-n="31"][data-k="6"]')
    assert.equal(await text('wins'),'2,006')
    await page.focus('#turns')
    await page.keyboard.press('ArrowLeft')
    assert.equal(await text('wins'),'2')
    if (width===390) {
      await page.tap('#playback')
      await waitWidth(1)
      assert.match(await text('parts'),/2 = 2/)
      await page.tap('#playback')
      await waitWidth(1)
      assert.match(await text('parts'),/1 \+ 1 = 2/)
    }
    await page.tap('[data-n="63"]')
    assert.equal(await text('total'),'1,206,893,070')
    await page.focus('#panels')
    await page.keyboard.press('ArrowRight')
    assert.equal(await text('wins'),'1')
    await page.focus('#turns')
    await page.keyboard.press('End')
    await checkWidth()
    await page.keyboard.press('Home')
    assert.equal(await text('wins'),'0')
    assert.ok(await page.isDisabled('#playback'))
    await page.tap('#fold')
    await waitWidth(32)
    assert.equal(await text('position'),'Out of turns')
    await checkWidth()

    if (width===320) {
      // Exhaust every configuration through the page controls.
      const rows=await page.evaluate(()=>{
        const $=id=>document.getElementById(id)
        const rows=[]
        for (let n=3;n<=64;n++) for (let k=1;k<=8;k++) {
          $('panels').value=n
          $('turns').value=k
          $('turns').dispatchEvent(new Event('input'))
          rows.push({
            n,k,all:$('total').textContent,wins:$('wins').textContent,
            table:[...$('counts').querySelectorAll('td')].map(td=>td.textContent),
            binary:$('binary').textContent,
            valid:$('bars').querySelectorAll('.ok').length
          })
        }
        return rows
      })
      assert.equal(rows.length,496)
      rows.forEach(audit)
      // Exhaust the minimum-turn histories for N=23. The partition
      // fingerprints must all differ and consist of powers summing to 18.
      const partitions=await page.evaluate(()=>{
        const $=id=>document.getElementById(id)
        $('panels').value=23
        $('turns').value=5
        $('panels').dispatchEvent(new Event('input'))
        const wins=[]
        function follow(n,t) {
          if (n===1) {
            wins.push($('parts').textContent)
            return
          }
          for (let h=1;h<n;h++) {
            const w=Math.max(h,n-h)
            if (w>2**(t-1)) continue
            $('hinge').value=h
            $('hinge').dispatchEvent(new Event('input'))
            $('fold').click()
            follow(w,t-1)
            $('undo').click()
          }
        }
        follow(23,5)
        return wins
      })
      assert.equal(partitions.length,46)
      assert.equal(new Set(partitions).size,46)
      for (const partition of partitions) {
        const parts=partition.split(' = ')[0].match(/\d+/g).map(Number)
        assert.equal(parts.reduce((a,b)=>a+b),18)
        assert.ok(parts.every(n=>Number.isInteger(Math.log2(n))))
      }
    }
    assert.deepEqual(errors,[])
    await page.close()
  }
} finally { await browser.close() }
