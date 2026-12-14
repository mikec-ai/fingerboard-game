const $=id=>document.getElementById(id)
const data=JSON.parse($('data').textContent)
const names=['Packet','Chunks']
let selected=16,k=2
const cards=names.map(name=>{
  const card=$('panel').content.firstElementChild.cloneNode(true)
  card.id=name
  document.querySelector('.boards').append(card)
  const el=sel=>card.querySelector(sel)
  const {snapshots,cost}=data[name]
  const slider=el('input'),prev=el('.prev'),next=el('.next')
  slider.max=snapshots.length-1
  el('h2').textContent=name
  slider.setAttribute('aria-label',name+' phases read backwards')
  prev.setAttribute('aria-label',name+', remove a phase')
  next.setAttribute('aria-label',name+', add a phase')
  const cells=Array.from({length:data.n},(_,i)=>{
    const b=document.createElement('span')
    b.textContent=i+1
    el('.map').append(b)
    return b
  })
  let cursor=0
  function move(index){selected=0;cursor=index;update()}
  prev.onclick=()=>move(cursor-1)
  next.onclick=()=>move(cursor+1)
  slider.oninput=()=>move(+slider.value)
  return ()=>{
    if(selected)cursor=snapshots.findIndex(s=>s.count>=selected)
    const state=snapshots[cursor]
    const {phase,count,gain,U,hinges,fresh,touched}=state
    const fit=state.fits?.[Math.log2(k)]
    const outside=fit?.exceptions??0
    const marks=new Set(snapshots.slice(0,cursor+1).flatMap(s=>s.fresh))
    const pattern=fit?.top.map(([r])=>r)??[]
    const residues=pattern.join(', ')
    const period=fit?.period
    cells.forEach((b,i)=>{
      const x=i+1
      const active=marks.has(x),now=fresh.includes(x)
      const inside=active&&pattern.includes(x%period)
      b.className=active?(inside?'hit':'miss')+(now?' fresh':''):''
      b.title='Site '+x+(active?(inside?' in pattern':' outside')+(now?', newly exposed':''):', unseen')
    })
    slider.value=cursor
    prev.disabled=!cursor
    next.disabled=cursor===snapshots.length-1
    el('.cost').textContent=state.cost+' / '+cost+' turns'
    el('.number').textContent=count+' exposed'
    el('.fit').textContent=outside+' outside'
    el('.map').setAttribute('aria-label',name+' exposed sites, '+count+' total, '+outside+' outside the pattern')
    el('.meter span').style.width=count?100*(count-outside)/count+'%':'0'
    el('.meter').style.visibility=count?'visible':'hidden'
    el('.progress').textContent='Back '+cursor+' / '+slider.max+' phases'
    el('.gain').textContent='+'+gain+' new'
    el('.phase').textContent=count?
      'Period '+period+' captures '+(count-outside)+' sites in '+(pattern.length===1?'class ':'classes ')+residues+'.':
      'Empty suffix. Add the last phase with the right arrow.'
    el('.rule').textContent=count?
      'Forward phase '+phase+' of '+slider.max+'. Move the left side at '+hinges.join(', ')+'. M means mountain and V means valley. At U = '+U+' the minimum period is '+fit.minimum+'.':
      'The strip starts blank. Each phase is drawn in forward order, then we add it to the front of the known ending.'
    el('.touch').textContent=count?'This phase bends '+touched.length+' sites. '+(touched.length-gain)+' will be touched again later in forward order.':''
    el('p.fresh').textContent=count?'New sites in this step are '+[...fresh].sort((a,b)=>a-b).join(', ')+'.':''
    return {count,outside}
  }
})
function update(){
  for(const b of $('jump').children)b.setAttribute('aria-pressed',selected===+b.textContent)
  for(const b of $('classes').children)b.setAttribute('aria-pressed',k===+b.textContent)
  const [a,b]=cards.map(draw=>draw())
  $('summary').textContent=a.count===b.count?
    'At '+a.count+' exposed sites, the best pattern misses '+a.outside+' in Packet and '+b.outside+' in Chunks.':
    'Packet has exposed '+a.count+' sites and Chunks '+b.count+'. A single phase can jump past the requested size.'
}
for(const b of $('jump').children)b.onclick=()=>{selected=+b.textContent;update()}
for(const b of $('classes').children)b.onclick=()=>{k=+b.textContent;update()}
update()
