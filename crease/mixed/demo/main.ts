import './routes.ts'
import './comparison.ts'
import { assignments } from '../assignments.ts'
import { linear } from '../linear.ts'
import type { Move } from '../model.ts'

const examples = [
  {gaps:[2,1,1,2], good:'MV?', bad:'MVM'},
  {gaps:[3,1,1,1,1,3], good:'MVVM?', bad:'MVVMM'},
  {gaps:[3,1,1,2,2,1,1,3], good:'MM?VM??', bad:'MM?VV??'},
]
const el = (id: string) => document.getElementById(id)!
const preset = el('preset') as HTMLSelectElement
const slider = el('time') as HTMLInputElement
const opposite = (c: string) => c === 'V' ? 'M' : 'V'
const colors: Record<string, string> = {M:'#ffb28d',V:'#a4d2ec','?':'#f3e3ad'}
let {gaps, good: signs} = examples[0]
let editor: ReturnType<typeof assignments>
let x: number[], moves: Move[], route: Move[], foldable: boolean
let pos = 0, animation = 0, last = 0, hold = 0

// These presets each have a unique first geometric hinge. The all-unknown
// route also identifies the hinge to illustrate when assignments block it.
function load(s: string) {
  for (let i = 0; i < s.length; i++) editor.set(i+1,s[i])
  const exp = editor.exponent()
  const count = exp === null ? 0 : 2**exp
  el('solutions').textContent = count + (count === 1 ? ' possible M/V labeling' : ' possible M/V labelings')
  signs = s
  const result = linear({signs, gaps})
  moves = result.moves
  foldable = result.foldable
  slider.max = String(moves.length)
  slider.disabled = !moves.length
  el('play').toggleAttribute('disabled', !moves.length)
  el('state').textContent = foldable ? '✓ Foldable' : '× Impossible'
  el('stage').classList.toggle('failed', !foldable)
  el('switch').textContent = foldable ? 'Make it fail' : 'Restore solution'
  el('marks').replaceChildren(...Array.from(s, (c,i) => {
    const b = document.createElement('button')
    b.dataset.sign = c
    b.innerHTML = `<span>${i+1}</span>${c}`
    b.setAttribute('aria-label', `Mark ${i+1}, ${c}`)
    b.onclick = () => {
      load(s.slice(0,i) + ({M:'V',V:'?','?':'M'}[c]) + s.slice(i+1))
      const replacement = el('marks').children[i] as HTMLElement
      replacement.focus()
    }
    return b
  }))
  stop()
  draw(0)
}
function select() {
  const example = examples[preset.selectedIndex]
  gaps = example.gaps
  editor = assignments(gaps)
  x = [0]
  for (const g of gaps) x.push(x.at(-1)! + g)
  route = linear({gaps, signs:'?'.repeat(gaps.length-1)}).moves
  el('gaps').textContent = `Panel widths are ${gaps.join(' · ')}. Only the center lines up all the interior marks on the first turn. Changing a sign keeps these distances and mirror pairs intact.`
  load(example.good)
}

function draw(t: number) {
  pos = Math.min(moves.length, Math.max(0,t))
  slider.value = String(pos)
  const i = Math.floor(pos), move = moves[i]
  const blocked = !move && !foldable
  const h = (move ?? route[i])?.at
  let lo = 0, hi = gaps.length
  const marks = [' ', ...signs]
  for (const {at,left} of moves.slice(0,i)) {
    const step = left ? 1 : -1
    for (let d=1; d<Math.min(at-lo, hi-at); d++) {
      const from = marks[at-step*d]
      if (from !== '?') marks[at+step*d] = opposite(from)
    }
    if (left) lo = at
    else hi = at
  }
  const pitch = 676 / x.at(-1)!
  const u = (j: number) => 62 + x[j]*pitch
  const angle = Math.PI * (1 - Math.cos(Math.PI*(pos-i))) / 2
  function sample(j: number) {
    if (!move || !(move.left ? j<h : j>h)) return [u(j), 168]
    const d = u(j)-u(h)
    return [u(h) + d*Math.cos(angle), 168 + (move.sense === 'M' ? 1 : -1)*Math.abs(d)*Math.sin(angle)*0.31]
  }
  const shape = ([a,b]:number[],[c,d]:number[]) =>
    `${a-30},${b+42} ${c-30},${d+42} ${c+30},${d-42} ${a+30},${b-42}`
  const panels = []
  for (let j=lo; j<hi; j++) {
    const a = sample(j), b = sample(j+1)
    const z = 336-a[1]-b[1]
    const face = b[0]<a[0] || z ? 'back' : 'front'
    panels.push({z, svg:`<polygon points="${shape(a,b)}" fill="url(#${face})" stroke="#afa894" stroke-width="1.5"/>`})
  }
  let svg = `<polygon points="${shape([62,168],[738,168])}" fill="#ffffff08" stroke="#ffffff42" stroke-dasharray="6 5"/>`
  const progress = pos-i
  const pairs = []
  // Arcs describe the flat starting pose. Fade them before the marks move.
  svg += `<g opacity="${Math.max(0,1-progress*4)}">`
  for (let d=1; d<Math.min(h-lo,hi-h); d++) {
    const a = h-d, b = h+d
    const conflict = marks[a] !== '?' && marks[a] === marks[b]
    const y = 105-57*d
    svg += `<path d="M${u(a)+30} 126 Q${u(h)+30} ${y} ${u(b)+30} 126" stroke="${conflict?'#ff9575':'#9cf4cd'}" stroke-width="3" stroke-dasharray="6 4" fill="none"/>`
    pairs.push({a,b,conflict})
  }
  if (pairs.length === 1) {
    const {a,b,conflict} = pairs[0]
    const caption = conflict ? 'Conflicting pair' : marks[a] === '?' && marks[b] === '?' ? 'Opposite signs'
      : marks[a] === '?' ? `Mark ${a} → ${opposite(marks[b])}`
      : marks[b] === '?' ? `Mark ${b} → ${opposite(marks[a])}` : 'Matching pair'
    svg += `<text x="${u(h)+30}" y="58" font-weight="600" font-size="24" fill="${conflict?'#ffb28d':'#9cf4cd'}" text-anchor="middle">${caption}</text>`
  }
  svg += '</g>'
  svg += panels.sort((a,b)=>a.z-b.z).map(p=>p.svg).join('')
  if (h) svg += `<path d="M${u(h)-30} 210 l60 -84" stroke="${blocked?'#b83820':'#1c3732'}" stroke-width="4" stroke-dasharray="6 4"/>`
  for (let j=lo+1; j<hi; j++) {
    const [a,b] = sample(j)
    const m = marks[j]
    const opacity = !move || (move.left ? j>h : j<h) ? 1 : Math.max(0,1-1.8*progress)
    svg += `<g opacity="${opacity}" transform="translate(${a} ${b})" text-anchor="middle" font-family="monospace">
      <circle r="20" stroke="#173438" stroke-width="2" fill="${colors[m]}"/>
      <text y="9" font-weight="bold" font-size="27" fill="#173438">${m}</text>
      <text x="-30" y="73" font-size="23" fill="#fff9e8">${j}</text></g>`
  }
  el('drawing').innerHTML = svg
  el('prev').toggleAttribute('disabled',pos===0)
  el('next').toggleAttribute('disabled',!move)
  el('step').textContent = h ? `${blocked ? 'Blocked' : 'Turn'} at mark ${h}` : 'All marks bent'
  el('count').textContent = i+' / '+moves.length
  const inherited = pairs.find(({a,b})=>(marks[a]==='?')!==(marks[b]==='?'))
  const conflict = pairs.find(p=>p.conflict)
  let why = ''
  if (conflict) {
    const {a,b} = conflict
    const cause = i === 1 && signs[b-1] === '?' ? `Mark 1 forced mark 7 to ${marks[b]}. ` : ''
    why = cause + `Marks ${a} and ${b} are both ${marks[a]}. One turns over, so the pair would demand opposite bends from the same stack.`
  } else if (inherited) {
    const {a,b} = inherited
    const [src,dest] = marks[a]==='?' ? [b,a] : [a,b]
    why = `Mark ${src} is ${marks[src]}, so mark ${dest} must be ${opposite(marks[src])}. One face turns over. Opposite signs on the flat strip let both layers bend together.`
  } else if (pairs.length) {
    why = 'The arcs connect marks that meet. One face flips over, so each pair needs opposite signs on the original paper. Two unknowns can still take either opposite pairing.'
  } else if (move) {
    why = `Mark ${h} takes a ${move.sense === 'V' ? 'valley' : 'mountain'} fold. The end turns freely because no other straight marks need to line up under it.`
  } else {
    why = `One possible route bends at marks ${moves.map(m=>m.at).join(' → ')}. Several original marks can bend at once after their layers meet.`
  }
  el('headline').textContent = blocked ? 'Two signs collide' : !move ? 'One complete route' :
    !foldable ? 'One turn before the conflict' : pairs.length ? 'Follow the arcs' : 'Turn the end'
  el('why').textContent = why
  if (!move) stop()
  if (!animation) el('play').textContent = !move && moves.length ? 'Replay' : 'Play'
}

function stop() {
  cancelAnimationFrame(animation)
  animation = 0
  el('play').textContent = 'Play'
}
function tick(now:number) {
  const dt = Math.min(60, now-last)
  last = now
  if (hold>0) hold -= dt
  else {
    const end = Math.floor(pos)+1
    draw(Math.min(end,pos+dt/1450))
    if (pos === end) hold = 820
  }
  if (animation) animation = requestAnimationFrame(tick)
}
el('play').onclick = () => {
  if (animation) return stop()
  if (pos===moves.length) draw(0)
  hold = 0
  last = performance.now()
  el('play').textContent = 'Pause'
  animation = requestAnimationFrame(tick)
}
el('prev').onclick = () => { stop(); draw(Math.ceil(pos)-1) }
el('next').onclick = () => { stop(); draw(Math.floor(pos)+1) }
slider.oninput = () => { stop(); draw(+slider.value) }
preset.onchange = select
el('switch').onclick = () => {
  const ex = examples[preset.selectedIndex]
  load(foldable ? ex.bad : ex.good)
}
select()
