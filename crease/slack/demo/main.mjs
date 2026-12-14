import { partitionTable } from '../count.mjs'
import { within } from '../search.mjs'

// Count truncated hinge sequences, not bend assignments or solver states.
// Stop on first reaching width 1. A midpoint contributes a single child.
const $=id=>document.getElementById(id)
const say=(id,text)=>{ $(id).textContent=text }
const fmt=n=>n.toLocaleString('en-US')
const panelWord=n=>n===1?'panel':'panels'
const maxN=Number($('panels').max), maxK=Number($('turns').max)
const retained=(n,h)=>Math.max(h,n-h)
const counts=[]
for (let t=0;t<=maxK;t++) {
  const row=[]
  for (let n=1;n<=maxN;n++) {
    let all=0n, wins=0n
    if (n===1 || t===0) {
      all=1n
      wins=BigInt(n===1)
    } else {
      for (let h=1;h<n;h++) {
        const child=counts[t-1][retained(n,h)]
        all+=child.all
        wins+=child.wins
      }
    }
    row[n]={all,wins}
  }
  counts.push(row)
}

// Drop an entire subtree the first time its root misses capacity.
// Charge that prefix with ALL its deadline leaves, not just one visit.
function funnel(n,k) {
  const rows=[]
  let paths=new Map([[n,1n]]), alive=counts[k][n].all
  for (let i=0;i<=k;i++) {
    const next=new Map()
    let lost=0n
    for (const [w,multiplicity] of paths) {
      if (w>2**(k-i)) lost+=multiplicity*counts[k-i][w].all
      else if (w===1) next.set(1,(next.get(1)??0n)+multiplicity)
      else if (i<k) for (let h=1;h<w;h++) {
        const r=retained(w,h)
        next.set(r,(next.get(r)??0n)+multiplicity)
      }
    }
    alive-=lost
    rows.push({lost,alive})
    paths=next
  }
  return rows
}

// With a minimum deadline, 2D fits within the next power of two.
const partitions=partitionTable(2**Math.ceil(Math.log2(maxN)))

function encode(history) {
  const parts=[]
  let ones=0
  for (const {right,unmatched,unit} of history) {
    if (right) ones+=2*unit
    for (let j=Number(right);j<unmatched;j++) parts.push(2*unit)
  }
  return [...Array(ones).fill(1),...parts]
}

// Pick a route by rank without generating the other successful scripts.
function winningRoute(n,k,rank) {
  const script=[]
  while (n>1) {
    for (let h=1;h<n;h++) {
      const w=retained(n,h)
      const branch=counts[k-1][w].wins
      if (rank<branch) {
        script.push(h)
        n=w
        k--
        break
      }
      rank-=branch
    }
  }
  return script
}

// Oblique projection of the two rigid sides. Work in flap coordinates,
// mirroring the camera for a right flap. The stack has zero thickness.
function draw(n,h,angle) {
  const left=h<=n-h, moving=Math.min(h,n-h)
  const unit=Math.min(472/n,143)
  const depth=Math.min(132,100+3*(8-Math.min(8,n)))
  function project(i,d) {
    const offset=(i-moving)*unit
    const x=offset<0?offset*Math.cos(angle):offset
    const z=offset<0?-offset*Math.sin(angle):0
    return [x+d*111,x*.15-z*.73-d*depth]
  }
  const ends=[0,moving,n].flatMap(i=>[project(i,0),project(i,1)])
  const extent=j=>[Math.min(...ends.map(p=>p[j])),Math.max(...ends.map(p=>p[j]))]
  const [xmin,xmax]=extent(0), [ymin,ymax]=extent(1)
  const scale=Math.min(1.32,557/(xmax-xmin),214/(ymax-ymin))
  function at(i,d) {
    const [x,y]=project(i,d)
    return [294+(x-(xmin+xmax)/2)*scale,119+(y-(ymin+ymax)/2)*scale]
  }
  const face=(a,b)=>[at(a,0),at(a,1),at(b,1),at(b,0)].join(' ')
  function side(a,b,color) {
    const points=face(a,b)
    let cuts=''
    for (let i=a+1;i<b;i++)
      cuts+=`<line x1="${at(i,0)[0]}" y1="${at(i,0)[1]}" x2="${at(i,1)[0]}" y2="${at(i,1)[1]}"/>`
    return `<polygon points="${points}" stroke="#ffecda" stroke-width="1.3" fill="url(#${color})"/>
      <g stroke="#fff4d7" stroke-opacity=".66" stroke-width="1.2" stroke-dasharray="4 3">${cuts}</g>
      <polyline points="${at(a,0)} ${at(b,0)}" stroke="${color==='back'?'#633699':'#b13214'}" stroke-width="4"/>`
  }
  const [hx,hy]=at(moving,0), [x,y]=at(0,0)
  const reverse=(x-hx)*depth+(y-hy)*111>0
  const fold=moving?`
    ${side(0,moving,reverse?'back':'flap')}
    <polyline points="${at(moving,0)} ${at(moving,1)}" stroke="#eaffe1" stroke-width="3"/>
    <circle cx="${hx}" cy="${hy}" r="5" fill="#d3ffa5" stroke="#243020" stroke-width="2"/>`:''
  $('sheet').setAttribute('transform',left?'':'translate(588 0) scale(-1 1)')
  $('sheet').innerHTML=`
    <polygon points="${face(moving,n)}" fill="#070806" transform="translate(1 10)" opacity=".64" filter="url(#blur)"/>
    ${side(moving,n,'base')}${fold}
    <clipPath id="grain-mask"><polygon points="${face(moving,n)}"/><polygon points="${face(0,moving)}"/></clipPath>
    <rect width="588" height="244" clip-path="url(#grain-mask)" filter="url(#grain)" opacity=".16" style="mix-blend-mode:overlay"/>`
}

const resting=Math.PI*.29
let N,K,history=[],hinge,rank,animation,timer,playing=false
const width=()=>history.at(-1)?.after??N
const budget=()=>K-history.length
const choice=()=>{
  const before=width(), after=retained(before,hinge), unit=2**history.length
  const unmatched=2*after-before
  return {before,after,hinge,unmatched,unit,cost:unit*unmatched,right:hinge>before/2}
}

function overview() {
  const {all,wins}=counts[K][N], rows=funnel(N,K)
  say('size',N)
  say('limit',K)
  say('total',fmt(all))
  say('wins',fmt(wins))
  say('verb','routes finish on time.')
  for (const button of $('presets').children)
    button.setAttribute('aria-pressed',String(+button.dataset.n===N && +button.dataset.k===K))
  $('counts').innerHTML=rows.map(({lost,alive},i)=>{
    const prior=i?rows[i-1].alive:all
    const share=prior?100*Number(alive)/Number(prior):0
    return `<tr><th scope="row">${i||'Start'}</th><td>${fmt(lost)}</td>
      <td>${fmt(alive)}<div class="fraction" aria-hidden="true"><i style="width:${share}%"></i></div></td></tr>`
  }).join('')
  $('fallout').innerHTML=wins===0n ?
    `<strong>No route can finish.</strong> Even perfect halvings would start with room for only ${2**K} panels.` :
    wins===all ? '<strong>All routes finish.</strong> Even folding one panel at a time meets the deadline.' :
    `<strong id="losses">${fmt(all-wins)} routes miss the deadline.</strong> ${rows[1].lost?`The first turn alone rules out ${fmt(rows[1].lost)}.`:'Every first hinge leaves at least one way to win.'}`
  const allowance=2**K-N
  say('formula',`2${'⁰¹²³⁴⁵⁶⁷⁸'[K]} − ${N} = ${allowance}`)
  say('budget-note',allowance<0 ? 'A negative allowance rules out this starting width.' :
    allowance===0 ? 'There is no room for an uneven turn. Every fold must halve the width.' :
    allowance===1 ? 'Only one panel can go unmatched on the first turn. Every later turn must be an exact half-fold.' :
    'Stay within this allowance to keep a finish possible. Any turn costing more than the remaining balance is too expensive.')
  const min=Math.ceil(Math.log2(N)), d=2**min-N
  const p=partitions[2*d]
  say('binary',`For ${N} panels the minimum is ${min} turns. At that deadline the allowance is ${d}. There ${p===1n?'is one way':'are '+fmt(p)+' ways'} to write ${2*d} as a sum of powers of two, ignoring order and allowing repeats. ${d===0?'An empty sum counts once. ':''}That counts the minimum routes exactly.`)
  $('playback').disabled=!wins
  $('playback').textContent=wins?'Play a win':'No win'
}

// Section through the two sides of this turn alone. Prior turns may
// have placed many layers in each panel-sized column.
function alignment({before,after,unmatched,right},next) {
  const w=466/after
  const moving=before-after
  const segments=Array.from({length:after},(_,j)=>{
    const x=1+(right?after-j-1:j)*w
    const pair=j<moving
    const lower=`<rect x="${x}" y="30" width="${w-1}" height="23" fill="${pair?'#ff884f':'#ffbf9a'}"/>`
    const upper=`<rect x="${x}" y="3" width="${w-1}" height="23" fill="#bd9cff"/>`
    const gap=`<rect x="${x+.6}" y="3" width="${w-2.2}" height="23" fill="none" stroke="#c1b7a2" stroke-dasharray="4 3"/>`
    return lower+(pair?upper:gap)
  })
  say('caption',`${next?'Preview':'Last turn'} · ${moving} matched · ${unmatched} unmatched`)
  $('cover').innerHTML=segments.join('')
  $('cover').setAttribute('aria-label',`${moving} positions on the moving side land on ${after} stationary positions, leaving ${unmatched} unmatched.`)
}

function receipt() {
  const won=width()===1, allowance=2**K-N
  const balance=allowance-history.reduce((sum,step)=>sum+step.cost,0)
  const items=history.slice()
  if (!won && budget()) items.push(choice())
  $('ledger').innerHTML=items.map(({before,after,unmatched,unit,cost},i)=>{
    const next=i===history.length
    return `<li class="${next?'pending':''}"><span>${next?'Next':i+1} · ${before} → ${after}</span><b>${unmatched} × ${unit} = ${cost}</b></li>`
  }).join('')
  alignment(items.at(-1),items.length>history.length)
  say('balance',balance<0?`Over by ${-balance}`:`${balance} left to spend`)
  say('bill',won ? balance?'You finished early. Some of the allowance went unused.':'You met the deadline exactly and spent the full allowance.' :
    !budget() ? 'The deadline passed before the strip reached one panel.' :
    balance<0 ? 'No more folds can recover that cost. Undo a turn or increase the deadline.' :
    `The next fold would leave ${choice().unmatched} unmatched and cost ${choice().cost}.`)
  if (K!==Math.ceil(Math.log2(N))) say('parts','Select the minimum turn limit to try this correspondence.')
  else if (won) {
    const parts=encode(history)
    say('parts',parts.length?`Your partition · ${parts.join(' + ')} = ${2*allowance}`:'Your partition is the empty sum, worth zero.')
  } else say('parts','Finish a route to see its partition here.')
}

function refresh() {
  const n=width(), t=budget(), won=n===1, stopped=won || !t
  const cap=2**(t-1), possible=n<=2**t
  const {after,right}=choice()
  const fits=after<=cap
  draw(n,stopped?0:hinge,resting)
  $('board').setAttribute('aria-label',stopped ? `${n} ${panelWord(n)} across.` :
    `${n} panels. Fold the ${right?'right':'left'} side at hinge ${hinge}. This leaves ${after} ${panelWord(after)} across.`)
  say('turn',stopped?`${history.length} of ${K} turns used`:`Turn ${history.length+1} of ${K}`)
  say('width',`${n} ${panelWord(n)} across`)
  $('track').innerHTML=[N,...history.map(s=>s.after)].map((w,i)=>i===history.length?
    `<b class="${possible?'':'bad'}">${w}</b>`:`<span>${w}</span>`).join('')
  Array.from($('counts').children).forEach((row,i)=>row.classList.toggle('current',i===history.length))
  $('readout').classList.toggle('blocked',stopped?!won:!fits)
  $('readout').classList.toggle('finished',stopped)
  $('hinge').max=Math.max(1,n-1)
  $('hinge').value=hinge
  $('hinge').setAttribute('aria-valuetext',`Hinge ${hinge} from left`)
  const barCount=n-1
  let good=0
  $('bars').innerHTML=Array.from({length:barCount},(_,j)=>{
    const w=retained(n,j+1)
    if (w<=cap) good++
    return `<i class="${w<=cap?'ok':''} ${j+1===hinge?'selected':''}" style="height:${100*w/barCount}%"></i>`
  }).join('')
  say('position',stopped ? won?'One stack!':'Out of turns' : 'Hinge '+hinge)
  say('fit',stopped ? won?'Finished':'Too wide':`${good} of ${barCount} fit`)
  const guide=good===0 ? history.length?'Undo or add a turn.':'Add more turns.' : good===1 ? 'Only the midpoint fits.' :
    fits ? 'Green bars fit.' : 'Try a green hinge.'
  say('hint',stopped ? won ?
    `You finished in ${history.length} turns. ${K>history.length?'You beat the deadline.':'Right on the deadline.'}` :
    `Still ${n} panels across. Undo or start over to try again.` :
    `Leaves ${after} across. Limit after this turn is ${cap}. ${guide}`)
  $('fold').classList.toggle('risky',!fits && !stopped)
  say('fold',stopped?'Retry':!fits?'Fold anyway':right?'Fold right':'Fold left')
  say('playback',playing?'Stop':counts[K][N].wins?'Play a win':'No win')
  $('prev').disabled=hinge<=1 || playing
  $('next').disabled=hinge>=n-1 || playing
  $('hinge').disabled=playing || stopped
  $('undo').disabled=history.length===0
  $('fold').disabled=playing
  receipt()
}

function cancel() {
  playing=false
  cancelAnimationFrame(animation)
  clearTimeout(timer)
}
function restart() {
  cancel()
  history=[]
  hinge=Math.floor(N/2)
  refresh()
}
function configure(n,k) {
  N=n
  K=k
  rank=0n
  $('panels').value=n
  $('turns').value=k
  overview()
  restart()
}
function choose(h) {
  cancel()
  hinge=h
  refresh()
}
function turn(done) {
  const step=choice(), start=performance.now()
  const reduce=matchMedia('(prefers-reduced-motion: reduce)').matches
  $('fold').disabled=true
  function tick(now) {
    const t=reduce?1:Math.min(1,Math.max(0,(now-start)/830))
    if (t<1) {
      const landing=Math.min(1,t/.72)
      const angle=resting+(Math.PI-resting)*(1-Math.cos(Math.PI*landing))/2
      if (t<.82) draw(step.before,step.hinge,angle)
      else {
        const next=budget()>1 && step.after>1 ? Math.floor(step.after/2) : 0
        draw(step.after,next,resting*(t-.82)/.18)
      }
      animation=requestAnimationFrame(tick)
    } else {
      history.push(step)
      hinge=Math.max(1,Math.floor(step.after/2))
      refresh()
      done?.()
    }
  }
  tick(start)
}
$('prev').onclick=()=>choose(hinge-1)
$('next').onclick=()=>choose(hinge+1)
$('hinge').oninput=()=>choose(+$('hinge').value)
$('clear').onclick=restart
$('fold').onclick=()=>width()===1 || budget()===0 ? restart():turn()
$('undo').onclick=()=>{
  cancel()
  hinge=history.pop().hinge
  refresh()
}
$('playback').onclick=()=>{
  if (playing) {
    cancel()
    refresh()
    return
  }
  restart()
  playing=true
  const script=winningRoute(N,K,rank)
  rank=(rank+1n)%counts[K][N].wins
  function follow() {
    if (!script.length) {
      playing=false
      refresh()
      return
    }
    hinge=script.shift()
    refresh()
    timer=setTimeout(()=>turn(follow),matchMedia('(prefers-reduced-motion: reduce)').matches?120:370)
  }
  follow()
}
for (const b of $('presets').children)
  b.onclick=()=>configure(+b.dataset.n,+b.dataset.k)
$('panels').oninput=$('turns').oninput=()=>configure(+$('panels').value,+$('turns').value)
configure(31,5)

// A separate solver query. Four panels fit the width bound, but a
// prescribed sign or a panel boundary can obstruct the only half-fold.
function example(i) {
  const gaps=i===2?[1,1,2,1]:[1,1,1,1]
  const signs=i===1?'M?M':'M?V'
  const result=within({gaps,signs},2)
  const unit=384/gaps.reduce((a,b)=>a+b)
  let x=8, body=''
  for (const [j,w] of gaps.entries()) {
    if (j>0) body+=`<text x="${x}" y="24" fill="#fff8ec" font-size="24">${signs[j-1]}</text>`
    body+=`<rect x="${x+1}" y="35" width="${unit*w-2}" height="48" rx="2" fill="${j<2?'#ff9862':'#c9adfc'}"/>
      <text x="${x+unit*w/2}" y="66" fill="#211c23" font-size="21">${w}</text>`
    x+=unit*w
  }
  $('example').innerHTML=`<g font-family="monospace" font-weight="bold" text-anchor="middle">${body}</g>`
  $('example').setAttribute('aria-label',`Panel widths ${gaps.join(', ')}. Creases ${signs}.`)
  Array.from($('cases').children).forEach((b,j)=>b.setAttribute('aria-pressed',String(i===j)))
  say('case-result',result.found?'Fits in two turns':'Cannot finish in two')
  say('case-why',[
    'The middle hinge is the only possible start. The two outer marks line up. Mountain and valley agree once one face flips. A question mark can take either sign.',
    'The middle hinge lines up two mountains. One turns upside down, so their required signs clash.',
    'The left two panels span two units. Turning them at the middle hinge would place the first mark inside a rigid panel twice as wide. That mark still needs to bend.'
  ][i])
  say('case-plan',result.moves.map(m=>(m.left?'Left':'Right')+' at '+m.at+' '+m.sense).join(' → '))
}
Array.from($('cases').children).forEach((b,i)=>b.onclick=()=>example(i))
example(0)
