const $=id=>document.getElementById(id)
const {n,i,d,phases,targets}=JSON.parse($('data').textContent)
const phi=(1+Math.sqrt(5))/2
const unit=phi**i
const q=x=>(x*phi-Math.round(x*phi))*unit
const known=x=>Math.abs(q(x))<=56
const integer=x=>x.toLocaleString('en-US')
const color=['#b7c9ec','#91ecd0','#ffd482']
let start=1,half=false,extra=0,goal=1,focus=false
const selected=()=>phases[2*start+Number(half)]
function buttons(id,pick){
  Array.from($(id).children).forEach((b,j)=>b.onclick=()=>pick(j))
}
function press(id,value){
  Array.from($(id).children).forEach((b,j)=>b.setAttribute('aria-pressed',j===value))
}
buttons('start',j=>{start=j;resetTip()})
buttons('goal',j=>{goal=j;render()})
buttons('delta',j=>{extra=j;render()})
$('tip').oninput=()=>render()
$('half').onclick=()=>{half=!half;resetTip()}
$('focus').onclick=()=>{focus=!focus;render()}
function resetTip(){
  const tips=selected().tips
  $('tip').max=tips.length
  $('tip').value=1+tips.length/2
  render()
}
function render(){
  press('start',start)
  press('goal',goal)
  press('delta',extra)
  $('half').setAttribute('aria-pressed',half)
  $('focus').setAttribute('aria-pressed',focus)
  $('focus').textContent=focus?'Show all marks':'Isolate pair'
  const {D,tips,clearance,prep,gaps}=selected()
  const r=tips[+$('tip').value-1],x=targets[goal]
  // The final sense V writes M on the left arm. Keep H fixed when
  // moving the final gap, so the failure is a single edited hinge.
  const H=x-r+d,t=H+r,gap=d+extra
  const points=[prep.map(z=>H+z),tips.map(z=>H+z+gap),tips.map(z=>H+z-gap)]
  const a=H-D-gap,b=H+D+gap
  const wrong=points[1].filter(z=>!known(z)).length
  const newM=points[2].filter(z=>!known(z)).length
  const badPrep=points[0].filter(z=>!known(z)).length
  if(a<1||b>n||badPrep)throw Error('out of bounds or unprotected preparation')
  $('earned').textContent=extra?wrong:newM
  $('metric').innerHTML=extra?'valleys outside <br>the green band':'mountains outside <br>the green band'
  $('extent').textContent=integer(a)+' – '+integer(b)
  $('band').textContent='56 → '+(56*phi).toFixed(2)
  $('target').textContent=integer(x)
  $('index').textContent=$('tip').value+' / '+tips.length
  $('story').textContent=extra?
    'The fold still clears every tip. But it misses mark '+integer(x)+' and leaves '+wrong+' valleys outside the protected band.':
    'Mark '+integer(x)+' gets a mountain. All '+tips.length+' valleys and all '+prep.length+' preparation marks fall inside the green band.'
  $('program').textContent='Start at hinge '+integer(H)+'. Move the left side every time. Use M for the first turn and for gaps '+gaps.join(', ')+'. Finish with V at gap '+gap+'.'
  $('geometry').textContent='The gap pairs are 2Fⱼ and Fⱼ₊₁ for j = '+selected().m+', descending by two to 12.'+(half?' The last pair stops after its first gap.':'')+' The smallest positive tip height is '+clearance+'.'
  $('local').textContent='Selected tip '+integer(t)+' gives mountain '+integer(t-gap)+' at coordinate '+q(t-gap).toFixed(2)+' and valley '+integer(t+gap)+' at coordinate '+q(t+gap).toFixed(2)+'. Target coordinate '+q(x).toFixed(2)+'.'
  $('numbers').textContent='Outside the green band from −56 to 56 are '+badPrep+' preparation marks, '+wrong+' valleys and '+newM+' mountains. The target lies in the positive extension. Some additional mountains can fall beyond it.'
  paint(points,[t,t+gap,t-gap],x,a,b)
}
const canvas=document.querySelector('canvas')
function paint(groups,chosen,x,a,b){
  const w=canvas.clientWidth,h=canvas.clientHeight,dpr=Math.min(2,devicePixelRatio)
  canvas.width=Math.round(w*dpr)
  canvas.height=Math.round(h*dpr)
  const c=canvas.getContext('2d')
  c.scale(dpr,dpr)
  const top=40,base=h-28
  const raw=z=>12+(z-a)/(b-a)*(w-24)
  const scale=s=>12+(s/unit+.5)*(w-24)
  const gold=z=>scale(q(z))
  const path=(x0,y0,x1,y1,stroke,width=1)=>{
    c.strokeStyle=stroke
    c.lineWidth=width
    c.beginPath();c.moveTo(x0,y0);c.lineTo(x1,y1);c.stroke()
  }
  const point=(x,y,r,fill)=>{
    c.fillStyle=fill
    c.beginPath();c.arc(x,y,r,0,Math.PI*2);c.fill()
  }
  const label=(txt,x,y,fill,align='center')=>{
    c.fillStyle=fill;c.font=(w<400?10:12)+'px monospace';c.textAlign=align;c.fillText(txt,x,y)
  }
  for(let j=0;j<=24;j++){
    const p=12+(w-24)*j/24
    path(p,top+16,p,base,'#b2cbc611')
  }
  for(const [start,end,fill] of [[-56,56,'#8fe7c81f'],[56,56*phi,'#ffd48227']]){
    c.fillStyle=fill
    c.fillRect(scale(start),base-48,scale(end)-scale(start),48)
    path(scale(start),base,scale(end),base,fill.slice(0,7),3)
  }
  for(const s of [-56,0,56,56*phi]){
    path(scale(s),base+3,scale(s),base+7,'#b6d7d0')
    label(s>90?'90.6':String(s),scale(s),base+21,s>56?color[2]:color[1])
  }
  const strand=(z,j,hot)=>{
    const u=raw(z),v=gold(z)
    const y=top+(j-1)*8
    c.lineWidth=hot?2:1
    c.strokeStyle=color[j]
    c.globalAlpha=hot?1:Math.min(.16,14/groups[2].length)
    c.beginPath();c.moveTo(u,y)
    c.bezierCurveTo(u,h*.48,v,h*.55,v,base-7)
    c.stroke()
    c.globalAlpha=hot?1:.75
    point(u,y,hot?4:1.3,color[j])
    point(v,base-7,hot?4:1.3,color[j])
    c.globalAlpha=1
  }
  if(!focus)for(const [j,marks] of groups.entries())for(const z of marks)if(z!==chosen[j])strand(z,j,false)
  for(const [j,z] of chosen.entries())strand(z,j,true)
  const u=raw(x)
  path(u,16,u,top-14,'white')
  label('x = '+integer(x),Math.max(45,Math.min(w-45,u)),12,'#fff')
  const g=gold(x)
  path(g,base-43,g,base,'#fff',1.5)
  label('x',g,base-49,'#fff')

}
resetTip()
new ResizeObserver(()=>render()).observe(canvas)
