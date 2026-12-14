// For four unit panels both routes move the left flap. Enumerate all choices
// of world sense. A turned-over layer receives the opposite original sign.
function route(hinges: number[]) {
  const words = new Set<string>()
  const turns = [0,0,0]
  for (let mask = 0; mask < 2**hinges.length; mask++) {
    let x = [0,1,2,3,4]
    const signs = ['','','']
    hinges.forEach((h,t) => {
      const valley = Boolean(mask & (1 << t))
      for (let i = 1; i < x.length-1; i++) {
        if (x[i] !== h || x[i-1] === x[i+1]) continue
        signs[i-1] = valley === (x[i-1] < h) ? 'V' : 'M'
        turns[i-1] = t+1
      }
      x = x.map(v => v < h ? h + (h-v) : v)
    })
    words.add(signs.join(''))
  }
  return {words, turns, moves: hinges.length}
}

const end = route([1,2,3]), center = route([2,3])
const patterns = [...end.words].sort()
const el = (id: string) => document.getElementById(id)!
let current = end
let selected = 'MVM'

function update() {
  const { words, turns, moves } = current
  const works = words.has(selected)
  const paired = turns[0] === turns[2]
  el('end-first').setAttribute('aria-pressed', String(!paired))
  el('center-first').setAttribute('aria-pressed', String(paired))
  el('pattern-count').textContent = `${moves} turns · ${words.size} of ${patterns.length} patterns`
  for (const [i, button] of tiles.entries()) {
    const word = patterns[i]
    button.setAttribute('aria-pressed', String(word === selected))
    button.setAttribute('aria-label', word + (words.has(word) ? ', works' : ', blocked'))
    button.classList.toggle('blocked', !words.has(word))
  }

  const stroke = works ? '#9cf4cd' : '#ffae94'
  const link = paired ? `<path d="M136 54 Q236 -12 336 54" fill="none" stroke="${stroke}" stroke-width="2.5" stroke-dasharray="6 4"/>` : ''
  const panels = Array.from({length:4},(_,i) =>
    `<path d="M${12+i*100} 118 l24 -64 h100 l-24 64 Z" fill="url(#front)" stroke="#c2beac"/>`).join('')
  const creases = [...selected].map((s,i) => `
    <g transform="translate(${124+i*100} 86)">
      <path d="M-12 32 l24 -64" stroke="#173438" stroke-width="2" stroke-dasharray="4 3"/>
      <circle r="18" stroke="#173438" stroke-width="2" fill="${s==='M' ? '#ffb28d' : '#a4d2ec'}"/>
      <text y="7" font-size="22" font-weight="bold" fill="#173438">${s}</text>
      <text x="-12" y="58" font-size="17" fill="${paired && i!==1 ? stroke : '#fffdf3'}">Turn ${turns[i]}</text>
    </g>`).join('')
  el('route-paper').innerHTML = link+panels+creases
  el('route-diagram').setAttribute('aria-label',
    [...selected].map((sign,i) => `Mark ${i+1}, ${sign} on turn ${turns[i]}`).join('. '))
  el('route-result').textContent = `${selected} ${works ? 'works' : 'is blocked'}`
  el('route-explanation').textContent = !paired
    ? 'Each mark gets its own turn. Try Center first to see which patterns disappear.'
    : works
      ? 'Turn 1 stacks the outer marks and flips one over. Their opposite signs let them bend together on turn 2.'
      : `Both outer marks say ${selected[0]}. The first turn flips one over, so they disagree when they meet. Try folding the end first.`
}
const tiles = patterns.map(word => {
  const button = document.createElement('button')
  button.textContent = word
  button.onclick = () => { selected = word; update() }
  return button
})
el('route-patterns').replaceChildren(...tiles)
el('end-first').onclick = () => { current = end; update() }
el('center-first').onclick = () => { current = center; update() }
update()
