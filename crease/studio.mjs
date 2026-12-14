import { solve } from './solver.mjs'
import { replay } from './replay.mjs'
const el = id=>document.getElementById(id)
const slider = el('time')
let pattern, runs, position, playing=false, last, frame
function diagram({moves,frames}, lane) {
  const k=Math.min(Math.floor(position),moves.length)
  const {x}=frames[k], move=moves[k], n=pattern.length+1
  const angle=Math.PI*(1-Math.cos(Math.PI*(position-k)))/2
  const direction=move?.sense==='M' ? 1 : -1
  const pitch=685/n
  const palette=lane ? ['#2457ac','#729eea','#173671'] : ['#d75a20','#ffac68','#983910']
  const project=p=>{
    const moving=move && (move.left ? p<move.at : p>move.at)
    const distance=moving ? p-move.at : 0
    return [58+(p+distance*(Math.cos(angle)-1))*pitch,
      104+direction*Math.abs(distance)*Math.sin(angle)*Math.min(62,130/n)]
  }
  const quad=([a,b],[c,d])=>`${a-29},${b+32} ${c-29},${d+32} ${c+29},${d-32} ${a+29},${b-32}`
  let svg=`<polygon points="${quad([58,104],[743,104])}" fill="#e7e5db" stroke="#b8b9af" stroke-dasharray="4 4"/>`
  // Draw the exposed interval once. Stacked panels coincide in this model.
  const panels=[]
  for(let i=Math.min(...x);i<Math.max(...x);i++){
    const a=project(i), b=project(i+1)
    const z=(208-a[1]-b[1])
    const color=palette[b[0]<a[0]?1:z===0?0:2]
    const layers=x.slice(1).filter((v,j)=>Math.min(x[j],v)===i).length
    const label=layers>1 && Math.abs(a[0]-b[0])>24 ?
      `<text x="${(a[0]+b[0])/2}" y="${(a[1]+b[1])/2+5}" font-family="monospace" font-size="16" fill="white" text-anchor="middle">×${layers}</text>`:''
    panels.push({z,body:`<polygon points="${quad(a,b)}" fill="${color}" stroke="#fff8ed" stroke-width="1.6"/>${label}`})
  }
  svg+=panels.sort((a,b)=>a.z-b.z).map(p=>p.body).join('')
  if(move){
    const h=58+move.at*pitch
    svg+=`<path d="M${h-29} 136 l58 -64" stroke="#15201d" stroke-width="3" stroke-dasharray="6 3"/><circle cx="${h-29}" cy="136" r="5" fill="#15201d"/>`
  }
  el('view'+lane).innerHTML=svg
  const made=frames.slice(0,k+1).flatMap(f=>f.made).length
  el('made'+lane).textContent=made===n-1?'Complete ✓':made+' / '+(n-1)+' bends'
}
function seek(t){
  position=Math.min(+slider.max,Math.max(0,t))
  slider.value=position
  runs.forEach(diagram)
  el('count').textContent=Math.floor(position)+' / '+slider.max
  el('prev').disabled=position===0
  el('next').disabled=position===+slider.max
  if(position===+slider.max) pause()
}
function pause(){cancelAnimationFrame(frame);playing=false;el('play').textContent=position===+slider.max?'Replay':'Play'}
function tick(now){
  if(!playing)return
  seek(position+Math.min(60,now-last)/1450)
  last=now
  if(playing) frame=requestAnimationFrame(tick)
}
el('play').onclick=()=>{
  if(playing)return pause()
  if(position===+slider.max)seek(0)
  playing=true;last=performance.now();el('play').textContent='Pause'
  frame=requestAnimationFrame(tick)
}
el('prev').onclick=()=>{pause();seek(Math.ceil(position)-1);pause()}
el('next').onclick=()=>{pause();seek(Math.floor(position)+1)}
slider.oninput=()=>{seek(+slider.value);pause()}
function load(s){
  pattern=s
  runs=[true,false].map((greedy,i)=>{
    const moves=solve(s,greedy)
    el('cost'+i).textContent=moves.length+' folds'
    return {moves,frames:replay(s,moves)}
  })
  slider.max=runs[0].moves.length
  const gap=slider.max-runs[1].moves.length
  const first=s==='MMMMVVM'
  el('title').textContent=first?'The smallest shortcut':gap?'A shorter route':'Two routes, same cost'
  el('intro').textContent=first?'Fold eight panels into one. Starting with a single panel saves a whole move. Can you see why?':
    gap?'Looking ahead saves '+gap+' move'+(gap===1?'':'s')+' on this strip. Try changing just one bend.':'The biggest legal fold works here. Flip a bend and see if it still does.'
  el('note').textContent=(first?'Step to fold four. Blue has just made three bends at once. ':'')+
    'The dashed line marks the next hinge. Numbers show how many panels are stacked together. The pale outline is the original strip.'
  el('keys').replaceChildren(...Array.from(s,(c,i)=>{
    const button=document.createElement('button')
    button.className=c==='V'?'valley':''
    button.textContent=c
    button.setAttribute('aria-label','Bend '+(i+1)+', '+(c==='M'?'mountain':'valley'))
    button.onclick=()=>{
      el('preset').value=''
      load(s.slice(0,i)+(c==='M'?'V':'M')+s.slice(i+1))
      el('keys').children[i].focus()
    }
    return button
  }))
  seek(first ? 0.68 : 0);pause()
}
el('preset').onchange=e=>load(e.target.value)
load(el('preset').value)
