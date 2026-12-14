import {shortestIndex} from '../assigned.mjs'
import {cutIndex} from '../cuts.mjs'
import archive from '../timings.json'
import {repair} from '../../mixed/repair.ts'

const byId = id => document.getElementById(id)
const write = (id, text) => { byId(id).textContent = text }
const count = value => value.toLocaleString('en-US')
const methods = ['quadratic','sparse','dyadic']
const title = word => word[0].toUpperCase() + word.slice(1)
const pressed = (button, active) => button.setAttribute('aria-pressed',String(active))

function accordion() {
  const hinges = [[15,182],[85,113],[115,230],[164,83],[191,209],[234,60],[265,191],
    [308,41],[343,166],[393,23],[459,118]]
  const faces = hinges.slice(1).map(([u,v], i) => {
    const [x,y] = hinges[i]
    return `<polygon fill="url(#${i%2 ? 'shade' : 'light'})" stroke="#fff5d3" stroke-opacity=".38"
      stroke-width=".8" points="${x},${y} ${x+103},${y+73} ${u+103},${v+73} ${u},${v}"/>`
  }).join('')
  byId('art').innerHTML = `<defs>
    <linearGradient id="light" x1="0" y1=".75" x2="1" y2=".25">
      <stop stop-color="#be2105"/><stop offset=".45" stop-color="#f64b18"/><stop offset="1" stop-color="#ff9861"/>
    </linearGradient>
    <linearGradient id="shade" x1=".25" y1="1" x2=".75" y2="0">
      <stop stop-color="#501709"/><stop offset=".52" stop-color="#922008"/><stop offset="1" stop-color="#da3007"/>
    </linearGradient>
    <filter id="blur" x="-35%" y="-90%" width="180%" height="280%"><feGaussianBlur stdDeviation="11"/></filter>
    <filter id="grain"><feTurbulence type="fractalNoise" baseFrequency=".76" numOctaves="3" stitchTiles="stitch"/></filter>
    <clipPath id="paper">${faces}</clipPath></defs>
    <g fill="#3b1c0d" filter="url(#blur)" opacity=".27">
      <path d="M39 199 457 115 568 193 196 308Z"/><path d="M126 223 476 126 535 183 211 303Z"/>
    </g>
    ${faces}<rect width="580" height="335" filter="url(#grain)" clip-path="url(#paper)" opacity=".18" style="mix-blend-mode:overlay"/>`
}

const {rows} = archive
let selected = rows.find(r=>r.n===4096 && r.family==='paperfold')
let measure = 'median'

function factor(row,name) {
  const ratio = row.quadratic.median / row[name].median
  const x = Math.max(ratio,1/ratio)
  return {fast:ratio>=1, value:x.toFixed(x>=100 ? 0 : 1)}
}
function matrix() {
  for (const size of new Set(rows.map(r=>r.n))) byId('heads').innerHTML += '<th scope="col">'+count(size)+'</th>'
  for (const family of new Set(rows.map(r=>r.family))) {
    const tr = byId('grid').insertRow()
    tr.innerHTML = '<th scope="row">'+title(family)+'</th>'
    for (const row of rows.filter(r=>r.family===family)) {
      const button = document.createElement('button')
      const label = [family,count(row.n)+' creases']
      for (const name of methods.slice(1)) {
        const {fast,value} = factor(row,name)
        label.push(title(name)+' '+value+' times '+(fast?'faster':'slower'))
        button.innerHTML += `<span class="${fast?'':'loss'}">${fast?'↑':'↓'}${value}×</span>`
      }
      button.setAttribute('aria-label',label.join(', '))
      button.dataset.case = family+'-'+row.n
      button.onclick = () => { selected = row; render() }
      tr.insertCell().append(button)
    }
  }
  write('hardware',`Five timed runs per solver and case after warmup, each case and solver in its own process. Node ${archive.node} on ${archive.platform}, ${archive.cpu}. Timings depend on the machine. The ratios use medians.`)
}

function render() {
  const r = selected
  for (const b of document.querySelectorAll('[data-case]')) pressed(b,b.dataset.case===r.family+'-'+r.n)
  for (const b of document.querySelectorAll('[data-measure]')) pressed(b,b.dataset.measure===measure)
  write('selected',title(r.family)+' · '+count(r.n)+' creases')
  write('turns',count(r.quadratic.turns)+' turns in all three solutions')
  const largest = Math.max(...methods.map(name=>r[name][measure]))
  const format = value => measure==='median' ? value.toFixed(3)+' ms' :
    measure==='states' ? count(value) : (value/1024).toFixed(1)+' MiB'
  byId('bars').innerHTML = methods.map(name=>{
    const v = r[name][measure]
    return `<article><div class="row"><span>${title(name)}</span><strong>${format(v)}</strong></div>
      <div class="track"><div style="width:${v/largest*100}%"></div></div></article>`
  }).join('')
  const best = methods.reduce((a,b)=>r[a][measure]<r[b][measure]?a:b)
  const comparisons = methods.slice(1).map(name=>{
    const {fast,value} = factor(r,name)
    return title(name)+' was '+value+'× '+(fast?'faster':'slower')
  })
  const detail = {
    median:`Compared with Quadratic, ${comparisons.join(' and ')}. Median of five runs, excluding replay.`,
    states:`${title(best)} recorded the fewest states. Each state stores an answer for a smaller folding problem.`,
    peakKiB:`${title(best)} used the least memory. Peak resident memory includes Node, warmup and verification.`
  }
  write('detail',detail[measure])
  write('samples','Selected case, individual runs in milliseconds. '+methods.map(name=>
    title(name)+' '+r[name].ms.map(v=>v.toFixed(3)).join(', ')).join('. ')+'.')
}
for (const button of document.querySelectorAll('[data-measure]'))
  button.onclick = () => { measure = button.dataset.measure; render() }

const gaps = [3,1,1,2,2,1,1,3]
const marks = [1,3,7]
const planner = repair(gaps)
let price = 3
const locked = new Set()
const prices = document.querySelectorAll('#price button')
const pins = document.querySelectorAll('#pins button:not(#reset)')

function update() {
  prices.forEach((b,i)=>pressed(b,i+1===price))
  pins.forEach((b,i)=>pressed(b,locked.has(marks[i])))
  for (const mark of marks) planner.set(mark,0,locked.has(mark)?null:mark===1?price:1)
  const optimum = planner.optimum()
  const target = planner.target()
  write('strip-label',target?'One cheapest pattern':'Requests in conflict')
  let x = 12
  byId('strip').innerHTML = gaps.map((g,i)=>{
    const panel = `<rect class="panel" x="${x}" y="48" width="${g*24}" height="44"/>`
    x += g*24
    if (i===gaps.length-1) return panel
    const active = marks.includes(i+1)
    const sign = target?.[i] ?? (active?'M':'?')
    const fill = !active ? '#eae7dc' : sign==='V' || !target ? '#c73715' : '#21221f'
    return panel+`<g transform="translate(${x})">
      <text y="24" class="label">${i+1}</text>
      <path d="M0 34v65" stroke="${active?'#21221f':'#888677'}" stroke-dasharray="3 3"/>
      <circle cy="110" r="11.5" fill="${fill}"/>
      <text y="115" fill="${active?'white':'#56584e'}">${sign}</text></g>`
  }).join('')
  byId('strip').setAttribute('aria-label',target?'One cheapest label sequence '+target:'Conflicting requirements')
  if (!optimum) {
    const pair = planner.conflict().marks.sort()
    write('optimal','No solution')
    write('repair-note',`Marks ${pair.join(' and ')} must be opposite. Unlock one of these mountains to allow a change.`)
    return
  }
  write('optimal',`${optimum.cost} point${optimum.cost===1n?'':'s'} · ${2**optimum.exponent} best patterns`)
  const change = target[0]==='V' ? 'Switch mark 1' : 'Switch marks 3 and 7'
  write('repair-note',planner.at(1)==='?' ? 'A tie! Switching mark 1 costs exactly as much as switching both 3 and 7.' :
    change+' to valley. Other marks are free to take either direction when the geometry permits.')
}

prices.forEach((b,i)=>b.onclick=()=>{price=i+1; update()})
pins.forEach((b,i)=>b.onclick=()=>{
  const m=marks[i]
  if (locked.has(m)) locked.delete(m)
  else locked.add(m)
  update()
})
byId('reset').onclick=()=>{locked.clear(); price=3; update()}
// Compile the fixed strip once for both planning and obstruction queries.
const signs = 'MVVMMMM'
const strip = {gaps,signs}
const index = shortestIndex(strip)
const report = cutIndex(strip)
write('coverage',`${report.count} of ${gaps.length*(gaps.length+1)/2} sections can fold.`)
const edges = [12]
for (const gap of gaps) edges.push(edges.at(-1)+gap*24)
let left = 0, right = gaps.length

function cut() {
  const cost = index.cost(left,right)
  const plan = index.plan(left,right)
  const block = report.blocker(left,right)
  const isolated = block && left===block.l && right===block.r
  const span = block ? `${block.l}–${block.r}` : ''
  write('isolate',!block?'No blocker':isolated?'Isolated '+span:'Isolate '+span)
  byId('isolate').disabled = !block || isolated
  byId('isolate').onclick = block ? () => {left=block.l; right=block.r; cut()} : null
  write('left',left)
  write('right',right)
  byId('left-minus').disabled = left===0
  byId('right-plus').disabled = right===gaps.length
  byId('left-plus').disabled = byId('right-minus').disabled = right-left===1
  write('range',`Edges ${left} to ${right} · ${right-left} panel${right-left===1?'':'s'}`)
  byId('piece').setAttribute('aria-label','Remaining creases '+(signs.slice(left,right-1)||'none')+
    (block ? '. Blocked from edge '+block.l+' to '+block.r : ''))
  const highlight = block ? `<defs><pattern id="stripes" width="9" height="9" patternUnits="userSpaceOnUse" patternTransform="rotate(35)">
      <rect width="9" height="9" fill="#ffb595"/><rect width="3" height="9" fill="#ff8c60"/></pattern></defs>
    <rect id="blocker" x="${edges[block.l]}" y="42" width="${edges[block.r]-edges[block.l]}" height="42" fill="url(#stripes)"/>` : ''
  byId('piece').innerHTML = `<rect x="12" y="42" width="336" height="42" fill="#464941"/>
    <rect x="${edges[left]}" y="42" width="${edges[right]-edges[left]}" height="42" fill="#f6f4ed"/>`+highlight+
    edges.map((x,i)=>{
      const endpoint = left===i || right===i
      const active = i>left && i<right
      const striped = block && i>=block.l && i<=block.r
      const color = endpoint?'#bffc97':striped?'#ffae87':active?'#f6f4ed':'#a9aba6'
      return `<g transform="translate(${x})" fill="${color}">
        <text y="26">${i}</text>
        <path d="M0 35v56" stroke="${endpoint?color:striped?'#873719':'#999b92'}" stroke-width="${endpoint?3:1}" stroke-dasharray="${endpoint?'none':'3 3'}"/>
        <text y="110">${active?signs[i-1]:''}</text></g>`
    }).join('')
  write('cut-cost',!plan?'Impossible':cost===0?'Already done':`${cost} turn${cost===1?'':'s'} minimum`)
  write('steps',block?`Edges ${span} enclose a section that can’t fold. Every shorter section within it can.`:
    !cost?'A single panel has no creases left to fold.':
    plan.moves.map(m=>(m.left?'Left':'Right')+' at '+m.at+' ('+m.sense+')').join(' → '))
}
byId('left-minus').onclick=()=>{left--; cut()}
byId('left-plus').onclick=()=>{left++; cut()}
byId('right-minus').onclick=()=>{right--; cut()}
byId('right-plus').onclick=()=>{right++; cut()}
byId('whole').onclick=()=>{left=0; right=gaps.length; cut()}

accordion()
matrix()
render()
update()
cut()
