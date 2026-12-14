const $=id=>document.getElementById(id)
const {n,plans}=JSON.parse($('data').textContent)
const flip=sign=>sign==='M'?'V':'M'
const names={M:'mountain',V:'valley'}
const buttons=Array.from({length:6},(_,i)=>{
  const b=document.createElement('button')
  b.onclick=()=>select(word.slice(0,i)+flip(word[i])+word.slice(i+1))
  $('motif').append(b)
  return b
})
const samples=document.querySelectorAll('[data-sample]')
for(const b of samples)b.onclick=()=>select(b.dataset.sample)
let word,goal,frames,guide,cursor,timer

// Direct forward geometry. At a fresh crossing, a reversed material
// neighborhood receives the opposite of the world hinge's sign.
function trace(plan){
  const ink=Array(n).fill('·')
  const frames=[{ink:ink.join(''),writes:[]}]
  plan.forEach((phase,k)=>{
    let pos=Array.from({length:n+2},(_,i)=>i)
    phase.forEach(({h,left,sense},j)=>{
      const writes=[]
      for(let i=1;i<=n;i++){
        if(pos[i]!==h)continue
        if(pos[i-1]===pos[i+1])throw Error('old tip at hinge')
        ink[i-1]=pos[i-1]<h?sense:flip(sense)
        writes.push(i-1)
      }
      pos=pos.map(x=>left===(x<h)?2*h-x:x)
      frames.push({ink:ink.join(''),writes,phase:k+1,reset:j===0&&k>0,h,sense,left})
    })
  })
  return frames
}

// Pick a visible change of sign on the last touch. A site can have
// multiple provisional signs. Use its actual penultimate write.
function findRewrite(){
  const candidates=[]
  for(let i=0;i<n;i++){
    const history=frames.map((f,t)=>f.writes.includes(i)?t:0).filter(Boolean)
    const before=history.at(-2),after=history.at(-1)
    if(!before||frames[before].ink[i]===goal[i])continue
    const f=frames[before]
    // The first fold joins two material points equidistant from its
    // hinge. Each later crossing at one must write the opposite at the other.
    const axis=plans[word][f.phase-1][0].h
    const mirror=2*axis-i-2
    if(mirror===i)continue
    const score=f.ink.replaceAll('·','').length+3*f.writes.length
    candidates.push({i,before,after,score,axis,mirror})
  }
  return candidates.sort((a,b)=>b.score-a.score)[0]
}

function select(motif){
  pause()
  word=motif
  goal=word.repeat(n/word.length)
  frames=trace(plans[word])
  if(frames.at(-1).ink!==goal)throw Error('incorrect schedule')
  guide=findRewrite()
  buttons.forEach((b,i)=>{
    b.dataset.sign=word[i]
    b.innerHTML='<i>'+(i+1)+'</i>'+word[i]
    b.setAttribute('aria-label','Mark '+(i+1)+', '+names[word[i]]+'. Switch to '+names[flip(word[i])])
  })
  for(const b of samples)b.setAttribute('aria-pressed',b.dataset.sample===word)
  const fixed=[]
  const switches=[]
  for(const [r,label] of ['odd','even'].entries()){
    const marks=[r,r+2,r+4]
    const letters=marks.map(i=>word[i])
    const same=new Set(letters).size===1
    if(same)fixed.push(label)
    else switches.push(marks.find(i=>letters.indexOf(word[i])===letters.lastIndexOf(word[i]))+1)
    $(label).textContent=letters.join(' ')+'   '+(same?'fixed':'mixed')
  }
  $('regime').dataset.fast=String(!fixed.length)
  $('regime').textContent=fixed.length?'At least log² growth':'Beats log² growth'
  $('why').textContent=fixed.length===2?
    'Both rows are fixed. Flip one odd mark and one even mark to make both rows mixed.':
    fixed.length?'The '+fixed[0]+' row is fixed. Flip any '+fixed[0]+' mark to make both rows mixed.':
    'Both rows contain M and V. Flip mark '+switches[0]+' to see how one letter changes the long-run cost.'
  $('goal').innerHTML=Array.from(goal,s=>'<b>'+s+'</b>').join('')
  $('cursor').max=frames.length-1
  $('note').textContent='Each of the 64 patterns has a checked '+n+'-mark example. An old fold tip never meets a later hinge in the same phase. The relief shows signs on the opened strip. These programs may use extra turns.'
  seek(guide?guide.before:frames.length-1)
}

function pause(){
  clearInterval(timer)
  timer=null
  $('play').textContent=cursor===frames?.length-1?'Replay':'Play'
}
function seek(t){
  cursor=t
  const f=frames[t], last=frames.length-1
  if(t===last)pause()
  const focus=guide&&(t===guide.before||t===guide.after)?guide.i:-1
  $('start').disabled=t===0
  $('prev').disabled=t===0
  $('next').disabled=t===last
  $('play').textContent=timer?'Pause':t===last?'Replay':'Play'
  $('cursor').value=t
  $('time').textContent=t+' / '+last
  let correct=0
  $('ink').innerHTML=Array.from(f.ink,(s,i)=>{
    if(s===goal[i])correct++
    const state=s===goal[i]?'match':s==='·'?'':'error'
    return '<b class="'+state+(f.writes.includes(i)?' write':'')+(focus===i?' focus':'')+'">'+s+'</b>'
  }).join('')
  $('status').textContent=correct+' / '+n+' match'
  $('step').textContent=t?'Phase '+f.phase+' · '+(f.reset?'Reset · ':'')+'Hinge '+f.h+' · '+f.sense:'Flat strip'
  let action='All '+n+' marks are blank. Follow the outlined letters as each fold writes its signs.'
  const again=frames.findIndex((g,j)=>j>t&&g.writes.includes(f.writes[0]))
  if(t)action='This fold writes '+f.writes.length+' '+(f.writes.length===1?'mark':'marks')+'. '+(
    t===last?'Every last sign matches the target.':
    f.writes.length>1?'Reversed layers get the opposite sign.':
    again<0?'No later fold touches this mark.':'Turn '+again+' will write this mark again.')
  if(focus!==-1){
    const k=focus+1, row=k%2?'odd':'even'
    action=t===guide.before?
      'The first fold of this phase at '+guide.axis+' pairs '+row+' marks '+k+' and '+(guide.mirror+1)+'. They get opposite signs. Mark '+k+' needs '+goal[focus]+' instead of '+f.ink[focus]+'.':
      'Turn '+t+' replaces '+frames[guide.before].ink[focus]+' with '+goal[focus]+' at mark '+k+'. No later fold touches it.'
  }
  $('action').textContent=action
  $('jump').hidden=!guide
  if(guide)$('jump').textContent=t===guide.before?'Fix on turn '+guide.after+' →':t===guide.after?'← Before the fix':'Find a rewrite'
  draw(f,focus)
}
function scrub(t){pause();seek(t)}
$('cursor').oninput=e=>scrub(+e.target.value)
$('start').onclick=()=>scrub(0)
$('prev').onclick=()=>scrub(cursor-1)
$('next').onclick=()=>scrub(cursor+1)
$('jump').onclick=()=>scrub(cursor===guide.before?guide.after:guide.before)
$('play').onclick=()=>{
  if(timer)return pause()
  if(cursor===frames.length-1)seek(0)
  timer=setInterval(()=>seek(cursor+1),540)
  $('play').textContent='Pause'
}
document.addEventListener('visibilitychange',()=>{if(document.hidden)pause()})

// A relief glyph per material mark. The raised or recessed center
// encodes the sign. The height is pictorial and has no physical units.
let heights=Array(n).fill(0),animation,first=true
function draw(f,focus){
  cancelAnimationFrame(animation)
  const ends=Array.from(f.ink,s=>s==='M'?28:s==='V'?-28:0)
  const starts=heights
  const time=performance.now()
  const snap=first||matchMedia('(prefers-reduced-motion: reduce)').matches
  first=false
  function render(now){
    const p=snap?1:Math.min(1,Math.max(0,(now-time)/220))
    heights=starts.map((v,i)=>v+(ends[i]-v)*(1-(1-p)**3))
    paint(f,focus)
    if(p<1)animation=requestAnimationFrame(render)
  }
  render(time)
}
function paint(f,focus){
  const step=756/n,dx=21,dy=-86
  const pt=(i,h)=>[32+step*i,187-h-32*i/n]
  const back=([x,y])=>[x+dx,y+dy]
  const edge=(a,b)=>'M'+a+'L'+b
  const panel=(a,b)=>'M'+a+'L'+b+'L'+back(b)+'L'+back(a)+'Z'
  const line=(a,b,color,width)=>'<path d="'+edge(a,b)+'" fill="none" stroke="'+color+'" stroke-width="'+width+'"/>'
  let svg='<path d="'+panel(pt(0,-29),pt(n,-29))+'" fill="#020f0e" opacity=".68" filter="url(#blur)"/>'
  let labels=''
  const paired=guide&&cursor===guide.before
  if(paired){
    const x=back(pt(focus+.5,0))[0],y=back(pt(guide.mirror+.5,0))[0]
    labels='<path d="M'+x+' 0 V-14 H'+y+' V0" fill="none" stroke="#ffb380" stroke-width="2"/>'
    labels+='<circle cx="'+(x+y)/2+'" cy="-14" r="4" fill="#ffb380"/>'
  }
  for(let i=0;i<n;i++){
    const a=pt(i,0),b=pt(i+.5,heights[i]),c=pt(i+1,0)
    const wrong=f.ink[i]!==goal[i]&&f.ink[i]!=='·'
    const selected=paired&&(i===focus||i===guide.mirror)
    const written=f.writes.includes(i)
    const color=selected?'#ff9952':written?'#75cfac':wrong?'#ecba96':'#e6e0c9'
    const strength=Math.abs(heights[i])/28
    for(const [x,y] of [[a,b],[b,c]]){
      const path=panel(x,y)
      const dark=y[1]>x[1]
      svg+='<path d="'+path+'" fill="'+color+'" stroke="'+color+'" stroke-width=".7"/>'
      svg+='<path d="'+path+'" fill="'+(dark?'#092f34':'#fff')+'" opacity="'+strength*(dark ? .46 : .32)+'"/>'
      svg+='<path d="'+path+'" fill="url(#shade)"/>'
      svg+=line(x,y,'#f9f3dc',1.5)+line(back(x),back(y),'#f9f3dc',.9)
    }
    svg+=line(a,back(a),'#36534255',.85)+line(b,back(b),heights[i]>0?'#fffff8':'#314c4c66',1.2)
    if(selected||written){
      const [x,y]=back(b),top=20
      labels+=line([x,y],[x,top+8],selected?'#ffb380':'#9de7c6',1.6)
      labels+='<circle cx="'+x+'" cy="'+y+'" r="3" fill="#fff"/>'
      labels+='<text x="'+x+'" y="'+top+'" fill="'+(selected?'#ffb380':'#9de7c6')+'" text-anchor="middle" font-family="monospace" font-size="21">'+(i+1)+'</text>'
    }
  }
  $('drawing').innerHTML=svg+labels
}
select('MMMVVV')
