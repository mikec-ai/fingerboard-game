import { project, shortestMixed } from '../mixed.mjs'

const $=id=>document.getElementById(id)
const initial='M????VM'
const names={M:'mountain', V:'valley', '?':'free'}
const optimize=signs=>shortestMixed({signs,gaps:Array(signs.length+1).fill(1)})
let signs

// Decorative accordion. A repeated parallelogram for each of eight panels.
const rim=(i,back)=>[21+51*i+(back?113:0),231-108*(i%2)-(back?61:0)+1.4*i]
for (let i=7;i>=0;i--) {
  const color=i%2?'dark':i===4?'plum':'lit'
  const points=[rim(i,false),rim(i,true),rim(i+1,true),rim(i+1,false)].join(' ')
  $('fan').insertAdjacentHTML('beforeend',`
    <polygon points="${points}" fill="url(#${color})" stroke="#fff0db" stroke-width="1.4"/>
    <clipPath id="paper${i}"><polygon points="${points}"/></clipPath>
    <rect width="572" height="326" filter="url(#grain)" opacity=".21" clip-path="url(#paper${i})" style="mix-blend-mode:overlay"/>
    <polyline points="${rim(i,false)} ${rim(i+1,false)}" stroke="${color==='plum'?'#462078':'#861e0d'}" stroke-width="3" fill="none"/>`)
}

function steps(list,moves) {
  list.innerHTML=moves.map(({at,left,sense},i)=>
    `<li><span>0${i+1}</span>${left?'Left':'Right'} at ${at} · ${names[sense]}</li>`).join('')
}

const x=i=>24+i*51, y=i=>39+i*105
function diagram(svg,words,trace,h) {
  let markup=''
  words.forEach((word,r)=>{
    const hinge=[h,4][r], width=word.length+1
    markup+=`<g transform="translate(0 ${y(r)})">
      <rect x="24" y="-19" width="${8*51}" height="38" rx="3" fill="#424840"/>
      <rect x="24" y="-19" width="${width*51}" height="38" rx="3" fill="#f7f3e5"/>
      ${hinge?`<rect x="${x(hinge)}" y="-19" width="${(width-hinge)*51}" height="38" fill="var(--accent)"/>`:''}`
    for (let j=1;j<8;j++) {
      const shown=j<width
      const special=trace[r]===j
      markup+=`<g transform="translate(${x(j)})">
        <path d="M0 -19v38" stroke="${shown?'#a4a195':'#62665e'}" stroke-dasharray="3 3"/>
        ${shown?`<text y="-25" fill="${special?'var(--accent)':'#dbddd4'}" font-size="16">${j}</text>
        <circle r="15.5" fill="${special?'var(--accent)':j===hinge?'#252921':'#f7f3e5'}" stroke="${special?'#26211a':'none'}" stroke-width="2"/>
        <text y="7" font-size="22" fill="${j===hinge?'white':'#252921'}">${word[j-1]}</text>`:''}</g>`
    }
    markup+='</g>'
    if (hinge) markup+=`<text x="84" y="${y(r)+46}" font-size="18" fill="#f7f3e5">Right at ${hinge}</text>`
  })
  for (let i=0;i<2;i++) {
    const u=x(trace[i]), v=x(trace[i+1]), a=y(i)+20, b=y(i+1)-43
    markup+=`<path d="M${u} ${a} C${u} ${a+22} ${v} ${b-22} ${v} ${b}" stroke="var(--accent)" fill="none" stroke-width="3" stroke-dasharray="6 4"/>`
  }
  svg.innerHTML=markup+
    `<circle class="traveler" r="19" fill="none" stroke="var(--accent)" stroke-width="4" visibility="hidden"/>`
  svg.setAttribute('aria-label',`${words[0]}, right at ${h} gives ${words[1]}, right at 4 gives ${words[2]}.`)
  return () => {
    const ring=svg.querySelector('circle.traveler')
    const start=performance.now(), reduce=matchMedia('(prefers-reduced-motion:reduce)').matches
    ring.setAttribute('visibility','visible')
    function tick(t) {
      if (!ring.isConnected) return
      const time=reduce?2.4:Math.max(0,(t-start)/1000)
      const r=Math.min(1,Math.floor(time/1.15))
      const f=Math.min(1,Math.max(0,(time-1.15*r-.25)/.82))
      const ease=Math.max(0,Math.min(1,(f*105-20)/42))
      const horizontal=ease*ease*(3-2*ease)
      ring.setAttribute('cx',x(trace[r])*(1-horizontal)+x(trace[r+1])*horizontal)
      ring.setAttribute('cy',y(r)+105*f)
      if (time<2.4) ring.frame=requestAnimationFrame(tick)
    }
    cancelAnimationFrame(ring.frame)
    tick(start)
  }
}

function route(id,h) {
  const lane=$('route-'+id), label=id.toUpperCase()
  lane.innerHTML=`<div class="row"><div><small>Route ${label}</small><h3>Right at ${h}, then 4</h3></div>
    <button aria-label="Trace route ${label}">Trace</button></div>
    <svg viewBox="0 -5 456 289" role="img" font-family="monospace" font-weight="bold" text-anchor="middle"></svg>
    <div class="path"></div><p class="transfer"></p>
    <div class="row result"><code></code><b></b></div>
    <p class="reason"></p>
    <details><summary></summary><ol></ol></details>`
  const el=s=>lane.querySelector(s)
  const trace=h===7?[6,6,2]:[7,5,3]
  return ()=>{
    const after=project(signs,h,false).signs
    const rest=project(after,4,false).signs
    const {turns,moves}=optimize(rest)
    const words=[signs,after,rest]
    el('button').onclick=diagram(el('svg'),words,trace,h)
    el('.path').textContent=trace.map((j,i)=>j+' '+words[i][j-1]).join(' → ')
    el('.transfer').textContent=signs[trace[0]-1]==='?' ?
      `Mark ${trace[0]} is free. It leaves no requirement at ${trace[2]}.` :
      h===7 ? `Mark 6 stays put, then flips once onto mark 2. Its ${signs[5]} becomes ${rest[1]}.` :
      `Mark 7 flips onto 5, then again onto 3. Two flips restore the original ${signs[6]}.`
    el('code').textContent=rest
    el('b').textContent=turns+' turns left'
    const half=project(rest,2,true)
    el('.reason').textContent=!half ?
      `Marks 1 and 3 both say ${rest[0]}. They clash if we fold in half. We have to start with a smaller turn.` :
      'Marks 1 and 3 can take opposite signs. Fold in half at 2, then in half again.'
    const prefix=[h,4].map(at=>({at,left:false,sense:signs[at-1]==='V'?'V':'M'}))
    el('summary').textContent='See all '+(turns+2)+' turns'
    steps(el('ol'),[...prefix,...moves])
    const score=$('score-'+id)
    score.textContent=label+' · '+rest
    return {turns,rest}
  }
}

const a=route('a',7), b=route('b',6)
function render(next) {
  signs=next
  for (const [j,box] of Array.from($('marks').children).entries()) {
    const c=signs[j]
    box.dataset.pin=c
    box.innerHTML=`<small>${j+1}</small>${c}`
    box.setAttribute('aria-label',`Mark ${j+1}, ${names[c]}${box.onclick?', change sign':''}`)
  }
  const one=a(), two=b()
  const fresh=optimize(signs)
  $('score-a').classList.toggle('wins',one.turns<two.turns)
  $('score-b').classList.toggle('wins',two.turns<one.turns)
  $('gap').textContent=one.turns===two.turns?'Both routes need two more turns.':'Route A saves one turn.'
  $('best').textContent='Best from the start · '+fresh.turns+' turns'
  const comparison=signs===initial ?
    'Both routes leave two mountains and a free mark. Only route B puts those mountains at opposite ends. Remembering just the sign counts would lose that difference.' :
    one.turns<two.turns ?
      'Route B puts two matching signs at opposite ends. Route A leaves one end free.' :
      'These routes tie. Give marks 1 and 7 the same fixed sign to block the half-fold on route B.'
  $('lesson').textContent=comparison+
    (fresh.turns<4?' Another opening beats both routes.':' Route A is optimal from the start.')
  steps($('plan').querySelector('ol'),fresh.moves)
}
for (let j=0;j<7;j++) {
  const active=[0,5,6].includes(j)
  const box=document.createElement(active?'button':'div')
  if (active) box.onclick=()=>render(signs.slice(0,j)+({M:'V',V:'?','?':'M'})[signs[j]]+signs.slice(j+1))
  $('marks').append(box)
}
$('reset').onclick=()=>render(initial)
render(initial)
