import { search } from '../strip/search.ts'
import { leftmostLargest, largest } from '../strip/policies.ts'
import { twoEnds } from '../strip/two-ends.ts'
import { verify, type Trace } from '../strip/verify.ts'
import { diagram } from './diagram.ts'

const el = (id: string) => document.getElementById(id)!
const select = (id: string) => el(id) as HTMLSelectElement
const slider = el('time') as HTMLInputElement
const preset = select('preset')
const mode = select('mode')
let runs: Trace[], position = 0, playing = false, last = 0, frame = 0

function seek(t: number) {
  position = Math.min(+slider.max, Math.max(0,t))
  slider.value = String(position)
  runs.forEach((trace,lane) => {
    const {svg, status} = diagram(trace, position, lane)
    el('view'+lane).innerHTML = svg
    el('made'+lane).textContent = status
  })
  el('count').textContent = Math.floor(position)+' / '+slider.max
  ;(el('prev') as HTMLButtonElement).disabled = position === 0
  ;(el('next') as HTMLButtonElement).disabled = position === +slider.max
  if (position === +slider.max) pause()
}
function pause() {
  cancelAnimationFrame(frame)
  playing = false
  el('play').textContent = position === +slider.max ? 'Replay' : 'Play'
}
function tick(now: number) {
  seek(position + Math.min(60,now-last) / 1350)
  last = now
  if (playing) frame = requestAnimationFrame(tick)
}
el('play').onclick = () => {
  if (playing) return pause()
  if (position === +slider.max) seek(0)
  playing = true
  last = performance.now()
  el('play').textContent = 'Pause'
  frame = requestAnimationFrame(tick)
}
function jump(t: number) { seek(t); pause() }
el('prev').onclick = () => jump(Math.ceil(position)-1)
el('next').onclick = () => jump(Math.floor(position)+1)
slider.oninput = () => jump(+slider.value)

function load(s: string) {
  const all = search(s)
  const optimal = verify(s, twoEnds(s))
  const costs = [...all.openings].sort((a,b) => a.at-b.at)
  el('hint').textContent = ({
    MMMMVVM: 'Try hinge 1 instead of 6. Can a smaller first fold save a move?',
    MMVVMVMM: 'Hinges 2 and 7 cover the same distance. Does it matter which one goes first?',
    MMMMVVMMV: 'Hinge 8 is a good start. See what happens if you keep picking the biggest fold.',
    MMVVVMMVVVMMMVV: 'From the left through the center, the possible fold sizes follow the Fibonacci sequence.'
  } as Record<string,string>)[s] ?? 'Pick a first hinge, then let the solver find the shortest way to finish.'

  function compare(at?: number) {
    const tied = mode.value === 'ties'
    const candidate = at === undefined
      ? search(s, tied ? largest : leftmostLargest).program() : all.program(at)
    const trial = verify(s, candidate)
    runs = [trial, optimal]
    const gap = trial.moves.length - optimal.moves.length
    el('label').textContent = at ? 'Your opening' : tied ? 'Best ties' : 'Leftmost tie'
    el('result').textContent = at
      ? `Hinge ${at} leaves ${trial.moves.length-1} moves. ${gap ? gap+' extra '+(gap===1?'fold.':'folds.') : 'That matches the minimum.'}`
      : tied ? 'Orange takes the largest possible fold each time and breaks ties optimally.'
        : 'Orange takes the largest possible fold each time and breaks ties to the left.'
    for (const b of el('hinges').querySelectorAll('button'))
      b.setAttribute('aria-pressed', String(+(b.textContent!) === at))
    runs.forEach((run,i) => el('cost'+i).textContent = run.moves.length+' folds')
    slider.max = String(trial.moves.length)
    jump(matchMedia('(prefers-reduced-motion: reduce)').matches ? 0 : 0.68)
  }

  el('keys').replaceChildren(...Array.from(s, (c,i) => {
    const button = document.createElement('button')
    button.className = c === 'V' ? 'valley' : ''
    button.textContent = c
    button.setAttribute('aria-label','Bend '+(i+1)+', '+(c==='M'?'mountain':'valley'))
    button.onclick = () => {
      preset.value = ''
      load(s.slice(0,i)+(c==='M'?'V':'M')+s.slice(i+1))
      ;(el('keys').children[i] as HTMLButtonElement).focus()
    }
    return button
  }))
  el('hinges').replaceChildren(...costs.map(({at}) => {
    const button = document.createElement('button')
    button.textContent = String(at)
    button.setAttribute('aria-label','Start at hinge '+at)
    button.onclick = () => { mode.value = 'forced'; compare(at) }
    return button
  }))
  el('flip').onclick = () => {
    preset.value = ''
    const transformed = [...s].map((c,i) => i%2 ? c : c === 'M' ? 'V' : 'M').join('')
    load(transformed)
    el('hint').textContent = 'Every odd bend changed direction. The same first hinges and minimum still work.'
  }
  if (mode.value === 'forced') mode.value = 'ties'
  mode.onchange = () => compare()
  compare()
}
preset.onchange = () => {
  mode.value = preset.value === 'MMVVMVMM' ? 'left' : 'ties'
  load(preset.value)
}
el('save').onclick = () => {
  const { model, pattern, moves } = runs[0]
  const link = document.createElement('a')
  link.href = URL.createObjectURL(new Blob([JSON.stringify({ model, pattern, moves }, null, 2)], {type:'application/json'}))
  link.download = 'Crease-'+pattern+'.json'
  link.click()
  setTimeout(() => URL.revokeObjectURL(link.href), 1000)
}
load(preset.value)
