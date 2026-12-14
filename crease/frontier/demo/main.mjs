import { scaleViewer } from './scale.mjs'
import { mixedIndex } from '../mixed.mjs'
import { repair } from '../../mixed/repair.ts'
import { paperViewer } from './paper.mjs'

const tones = ['#e2edda','#cbe9bd','#abdfa2','#84d397','#66c398','#55bda0','#48b89d']
const gaps = [3,1,1,2,2,1,1,3]
const presets = ['M???V??','M?M????','MMMMMMM']
const $ = id => document.getElementById(id)
const say = (id,s) => { $(id).textContent = s }
const pressed = (b,state) => b.setAttribute('aria-pressed',String(state))
const wordCount = e => 2**e+' pattern'+(e===0?'':'s')
const opposite = c => c==='?' ? '?' : c==='M' ? 'V' : 'M'
const art = paperViewer(gaps,$('paper'),$('fold'),$('caption'))
const edges = [15]
for (const g of gaps) edges.push(edges.at(-1)+25*g)
let signs, index, prices, level = 0, l = 0, r = gaps.length

// Explain the fixed fixture's geometry. The center aligns (1,7), (2,6),
// (3,5). The next hinge aligns 5 with 7. Feasibility comes from the index.
function explain() {
  const pin = i => signs[i-1]
  const inherited = i => pin(i)==='?' ? opposite(pin(8-i)) : pin(i)
  const chip = (i, sign, kind='') => `<b class="${kind}">${i} · ${sign}</b>`
  const first = [1,2,3].find(i => pin(i)!=='?' && pin(i)===pin(8-i))
  const ok = index.possible()
  $('story').classList.toggle('fail', !ok)
  say('state', ok ? '✓ Whole strip folds' : '× Whole strip blocked')
  if (ok) {
    const complete = repair(gaps)
    for (let i=1;i<=7;i++) if (pin(i)!=='?') complete.set(i,pin(i)==='M'?0:null,pin(i)==='V'?0:null)
    say('headline', 'All 36 sections fold.')
    $('logic').innerHTML = `<b class="ok">${complete.target().split('').join(' ')}</b>`
    say('why',`One solution is ${complete.target()}. Fold at 4, then 6, then 7. The full strip allows ${wordCount(index.exponent())} with these signs.`)
  } else if (first) {
    const a=first, b=8-a
    say('headline',`Marks ${a} and ${b} collide.`)
    $('logic').innerHTML = chip(a,pin(a),'hot')+' × '+chip(b,pin(b),'hot')
    say('why',`The first fold has to turn at 4. It puts mark ${a} on top of ${b}. One face flips over, so these two marks need opposite signs. Both are ${pin(a)}.`)
  } else {
    const c = inherited(7)
    say('headline', 'A clash on the second turn.')
    const changes = [7,5].filter(i => pin(i)==='?')
    const cause = changes.map(i=>`mark ${8-i} forces ${i} to be ${c}`).join(' and ')
    const prefix = changes.length ? `Fold at 4 and one face flips. Now ${cause}.` : 'Fold at 4 and the two outer pairs line up.'
    $('logic').innerHTML = changes.length === 1 ?
      chip(8-changes[0],pin(8-changes[0]))+' → '+chip(changes[0],c,'hot')+' × '+chip(changes[0]===7?5:7,c,'hot') :
      chip(5,c,'hot')+' × '+chip(7,c,'hot')
    say('why',`${prefix} The next fold at 6 brings 5 and 7 together. They need opposite signs, but both are ${c}.`)
  }
}

// For a minimal number of changes, charge one per flipped pin and leave
// unknowns unpriced. Preserve all question marks in the suggested edit.
const fixer = repair(gaps)
function edit(next, fresh=false) {
  const old = fresh ? null : index
  signs = next
  index = mixedIndex({gaps, signs}, {counts:true})
  // On the same geometry, price each pin as a preference instead of a
  // constraint. This second index prices edits to the selected section.
  const cost = Array.from(signs,c=>[Number(c==='V'),Number(c==='M')])
  prices = mixedIndex({gaps, signs:'?'.repeat(signs.length)},{prices:cost})
  art(signs)
  const names = {M:'mountain',V:'valley','?':'undecided'}
  signs.split('').forEach((c,i) => {
    const b = $('marks').children[i]
    b.dataset.pin = c
    b.innerHTML = `<small>${i+1}</small>${c}`
    b.setAttribute('aria-label',`Mark ${i+1}, ${names[c]}. Change sign`)
    fixer.set(i+1,...cost[i])
  })
  const target = fixer.target()
  const patch = [...signs].map((c,i)=> c==='?' ? '?' : target[i]).join('')
  const changes = [...signs].flatMap((c,i)=>patch[i]!==c ? [i+1] : [])
  $('fix').disabled = !changes.length
  $('fix').onclick = () => edit(patch)
  say('fix', changes.length ? 'Fix mark'+(changes.length===1?' ':'s ')+changes.join(', ') : 'Solved ✓')
  explain()
  let freed = 0, blocked = 0
  for (const {a,b,button} of cells) {
    const e = index.exponent(a,b)
    const possible = e!==null
    const block = index.blocker(a,b)
    const core = block?.l===a && block?.r===b
    button.style.setProperty('--tone',tones[e] || '')
    button.textContent = possible ? 2**e : '×'
    button.setAttribute('aria-label', `Edges ${a} to ${b}, ${possible?wordCount(e):core?'minimal blocker':'blocked'}`)
    button.className = possible ? '' : core ? 'blocked core' : 'blocked'
    if (old && old.possible(a,b)!==possible) {
      if (possible) { freed++; button.classList.add('changed') }
      else blocked++
    }
  }
  const delta = []
  if (freed) delta.push(freed+' unlocked')
  if (blocked) delta.push(blocked+' newly blocked')
  say('delta',`${index.count} of 36 sections fold` + (delta.length?' · '+delta.join(' · '):''))
  say('score',index.count+'/36')
  select(l,r)
}

function select(a,b) {
  l = a
  r = b
  const block = index.blocker(l,r)
  const isolated = block?.l===l && block?.r===r
  for (const cell of cells) {
    const selected = l===cell.a && r===cell.b
    pressed(cell.button,selected)
    cell.button.tabIndex = selected ? 0 : -1
  }
  say('range',`Edges ${l}–${r}`)
  $('whole').disabled = l===0 && r===8
  $('isolate').disabled = !block || isolated
  $('isolate').onclick = block ? () => select(block.l,block.r) : null
  $('trimL').disabled = $('trimR').disabled = l+1===r
  say('isolate',isolated?'Isolated':block?`Isolate ${block.l}–${block.r}`:'Isolate')
  say('answer',block ? 'Blocked' : wordCount(index.exponent(l,r))+' possible')
  $('price').hidden = !block
  if (block) {
    const {cost,exponent} = prices.optimum(l,r)
    say('price',`Best repair · ${cost} flip${cost===1n?'':'s'} · ${wordCount(exponent)}`)
  }
  say('info',block ?
    (isolated ? 'Every shorter section inside this one folds. Trim just one panel from either end to see it work.' :
    `Edges ${block.l}–${block.r} enclose a blocker. Isolate the striped section to see why a single trim matters.`) :
    (r-l===1 ? 'This is one unbroken panel. Doing nothing is the only solution.' :
    'These marks can all bend. The count includes every valid way of assigning the remaining question marks.'))
  const stripe = block ? `<defs><pattern id="hatch" width="10" height="10" patternTransform="rotate(30)" patternUnits="userSpaceOnUse">
    <rect width="10" height="10" fill="#ffb99b"/><rect width="4" height="10" fill="#f8865d"/></pattern></defs>
    <rect x="${edges[block.l]}" y="40" width="${edges[block.r]-edges[block.l]}" height="40" fill="url(#hatch)"/>` : ''
  $('piece').setAttribute('aria-label',`Section ${l} to ${r}. Marks ${signs.slice(l,r-1)||'none'}.`)
  $('piece').innerHTML = `<rect x="15" y="40" width="350" height="40" fill="#50554c"/>
    <rect x="${edges[l]}" y="40" width="${edges[r]-edges[l]}" height="40" fill="#f6f4ed"/>${stripe}`+
    edges.map((x,i) => {
      const end = i===l || i===r
      const active = i>l && i<r
      const color = end?'#c3f5a2':active?'#fffdf1':'#babcb2'
      return `<g transform="translate(${x})" fill="${color}">
      <text y="23">${i}</text>
      <path d="M0 33v54" stroke="${end?color:active?'#957f69':'#b4b2a7'}" stroke-width="${end?3:1}" stroke-dasharray="${end?'none':'3 3'}"/>
      <text y="106">${active?signs[i-1]:''}</text></g>`
    }).join('')
}
$('whole').onclick = () => select(0,8)
$('trimL').onclick = () => select(l+1,r)
$('trimR').onclick = () => select(l,r-1)
const cells = []
for (let a=0; a<8; a++) {
  for (const row of [true,false]) {
    const axis = document.createElement('span')
    axis.style.gridArea = row ? `${a+2}/1` : `1/${a+2}`
    axis.textContent = row ? a : a+1
    axis.setAttribute('aria-hidden','true')
    $('grid').append(axis)
  }
  for (let b=a+1; b<=8; b++) {
    const button = document.createElement('button')
    button.dataset.range = a+'-'+b
    button.style.gridArea = `${a+2}/${b+1}`
    button.onclick = () => select(a,b)
    $('grid').append(button)
    cells.push({a,b,button})
  }
}
$('grid').onkeydown = event => {
  const step = {ArrowLeft:[0,-1], ArrowRight:[0,1], ArrowUp:[-1,0], ArrowDown:[1,0]}[event.key]
  if (!step) return
  event.preventDefault()
  const [a,b] = [l+step[0],r+step[1]]
  if (a<0 || a>=b || b>8) return
  select(a,b)
  $('grid').querySelector('[aria-pressed=true]').focus()
}
for (let i=0; i<7; i++) {
  const b = document.createElement('button')
  b.onclick = () => edit(signs.slice(0,i)+({M:'V',V:'?','?':'M'})[signs[i]]+signs.slice(i+1))
  $('marks').append(b)
}
function puzzle(i) {
  level = i
  l = 0
  r = 8
  Array.from($('level').children).forEach((b,j)=>pressed(b,i===j))
  edit(presets[i],true)
}
Array.from($('level').children).forEach((b,i)=>b.onclick=()=>puzzle(i))
$('reset').onclick = () => puzzle(level)
puzzle(0)
scaleViewer()
