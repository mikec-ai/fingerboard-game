import { mixedIndex } from '../mixed.mjs'
import archive from '../timings.json'

const $ = id=>document.getElementById(id)
const fmt = n=>n.toLocaleString('en-US')
const sizes = [...Array.from({length:17},(_,i)=>2**(i+3)),1_000_000]
const cap = 65_536

// Each visible nested interval adds one new outer pair to the previous
// interval. For k panels per side these intervals cover 1+...+(k-1) pairs.
function counts(n) {
  const k=n/2
  if (n>cap) return {count:n*(n+1)/2, pairs:k*(k-1)/2, joins:k-1, free:k}
  const gaps=Array.from({length:n},(_,i)=>i<k ? k-i : i-k+1)
  const index=mixedIndex({gaps,signs:'?'.repeat(n-1)},{counts:true})
  return {count:index.count, ...index.stats, free:index.exponent()}
}

// Bars are panel widths. Every arc links a newly visible pair of marks.
// At large sizes downsample symmetrically instead of filling the plot.
let chosen = 0
function draw(k) {
  const m=Math.min(32,k), w=208/m
  const depth = [1,k/2,k-1][chosen]
  const selected = [1,m/2,m-1][chosen]
  let chart='', highlight=''

  for (let j=1;j<=m;j++) {
    const height=84*j/m
    for (const x of [222-j*w,222+(j-1)*w])
      chart+=`<rect x="${x+w*.08}" y="${188-height}" width="${w*.84}" height="${height}" rx="${Math.min(2,w*.2)}" fill="#c3f5a2"/>`
    if (j<m) {
      const x=j*w
      const path=`M${222-x} 188V${188-height}q${x} ${-210*j/m} ${2*x} 0V188`
      if (j===selected) {
        highlight=`<path d="${path}" fill="none" stroke="#ff8958" stroke-width="4.5"/>
          <circle cx="${222-x}" cy="189" r="5" fill="#ff8958"/>
          <circle cx="${222+x}" cy="189" r="5" fill="#ff8958"/>`
      } else {
        chart+=`<path d="${path}" fill="none" stroke="#ffc5a7" stroke-width="1.4" stroke-opacity="${.5+.36*j/m}"/>`
      }
    }
  }
  $('arcs').innerHTML=chart+highlight
  const checked=k-depth
  $('trace-note').innerHTML=`Marks <strong>${fmt(k-depth)} ↔ ${fmt(k+depth)}</strong> appear together in ${fmt(checked)} centered span${checked===1?'':'s'}.`
  Array.from($('trace').children).forEach((b,i)=>b.setAttribute('aria-pressed',String(chosen===i)))
  $('arcs').setAttribute('aria-label','Nested pairs over the panel widths, tallest at both ends.'+(k>m?' Schematic.':''))
  $('widths').textContent=k===4 ? '4  3  2  1  1  2  3  4' : fmt(k)+' … 2 1 1 2 … '+fmt(k)
  $('legend').textContent=k>m ? 'Panel widths · schematic' : 'Panel widths'
}

function show(i) {
  const n=sizes[i]
  const {count,pairs,joins,free}=counts(n)
  $('panels').textContent=fmt(n)
  $('size').value=i
  $('size').setAttribute('aria-valuetext',fmt(n)+' panels')
  $('source').textContent=n>cap ? 'Exact formula' : 'Live index'
  $('sections').textContent=fmt(count)
  $('pairs').textContent=fmt(pairs)
  $('joins').textContent=fmt(joins)
  $('free').textContent=fmt(free)
  $('power').setAttribute('aria-label','2 to the power of '+fmt(free))
  $('repeat').textContent=fmt(pairs/joins)
  for (const b of $('sizes').children)
    b.setAttribute('aria-pressed',String(Number(b.dataset.n)===n))
  draw(n/2)
}

function archiveRows() {
  const rows=archive.rows.filter(r=>r.n===4096)
  let losses=0
  for (const r of rows) {
    const ms=r.mixed.median
    const best=Math.min(r.baseline.median,r.adaptive.median)
    const result=ms>best ? 'Slower' : ms<best ? 'Faster' : 'Tied'
    if (ms>best) losses++
    const tr=document.createElement('tr')
    tr.className=result.toLowerCase()
    tr.innerHTML=`<th scope="row">${r.family}</th><td>${best.toFixed(3)}</td><td>${ms.toFixed(3)}</td><td>${result}</td>`
    $('times').append(tr)
  }
  $('losses').textContent=`The index was slower on ${losses} of ${rows.length} inputs. Each value is a median of five runs on ${archive.cpu}, ${archive.platform}, Node ${archive.node}.`
}

export function scaleViewer() {
  $('size').max=sizes.length-1
  $('size').oninput=()=>show(Number($('size').value))
  for (const b of $('sizes').children)
    b.onclick=()=>show(sizes.indexOf(Number(b.dataset.n)))
  Array.from($('trace').children).forEach((b,i)=>b.onclick=()=>{
    chosen=i
    draw(sizes[Number($('size').value)]/2)
  })
  show(sizes.length-1)
  archiveRows()
}
