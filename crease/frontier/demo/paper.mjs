// Alignment view for the symmetric first turn. Rotate a whole half around
// the center and project obliquely. Distances use panel widths, not indices.
export function paperViewer(gaps, svg, button, caption) {
  const points = [0]
  for (const g of gaps) points.push(points.at(-1)+g)
  const resting = 0.32
  let labels, frame, landed = false

  function paint(t) {
    const angle = Math.PI*t
    // Moving edge in front, stationary edge behind. Screen y increases down.
    function project(i, depth) {
      const offset = points[i]-points[4]
      const x = offset<0 ? offset*Math.cos(angle) : offset
      const z = offset<0 ? -offset*Math.sin(angle) : 0
      return [x*37 + depth*117, x*5 - z*32 - depth*101]
    }
    const vertices = [0,4,8].flatMap(i=>[project(i,0),project(i,1)])
    const xs = vertices.map(p=>p[0]), ys = vertices.map(p=>p[1])
    const left = Math.min(...xs), top = Math.min(...ys)
    const w = Math.max(...xs)-left, h = Math.max(...ys)-top
    const scale = Math.min(1.35,580/w,266/h)
    function point(i, depth) {
      const [x,y] = project(i,depth)
      return [320+(x-left-w/2)*scale,156+(y-top-h/2)*scale]
    }
    const quad = (a,b) => [point(a,0),point(a,1),point(b,1),point(b,0)].join(' ')
    const side = (a,b) => [point(a,0),point(b,0)].join(' ')
    // The upper face changes as the camera crosses the sheet's tangent.
    const [x0,y0]=point(0,0), [x4,y4]=point(4,0), [x8,y8]=point(8,0)
    const reverse = (x0-x4)*101 + (y0-y4)*117 > 0
    const faces = [
      `<polygon points="${quad(4,8)}" fill="url(#sun)"/>`,
      `<polygon points="${quad(0,4)}" fill="url(#${reverse?'reverse':'shade'})"/>`
    ]
    const lines = (a,b) => {
      let marks = ''
      for (let i=a;i<=b;i++)
        marks += `<polyline points="${point(i,0)} ${point(i,1)}" stroke="#fff4c7" stroke-width="1.3" stroke-opacity=".72" stroke-dasharray="5 5"/>`
      return marks
    }
    const floor = point(8,0)
    let body = `<g transform="translate(0 9)" fill="#301b0a" filter="url(#blur)" opacity=".26">
      <polygon points="${quad(4,8)}"/><ellipse cx="${(x4+floor[0])/2}" cy="${(y4+y8)/2}" rx="${(x8-x4)/2}" ry="7"/></g>
      <g stroke-linejoin="round" stroke="#ffefe3" stroke-width="1.3">
      ${faces[0]}${lines(5,7)}
      <polyline points="${side(4,8)}" stroke="#8e230f" stroke-width="3"/>
      ${faces[1]}${lines(1,3)}
      <polyline points="${side(0,4)}" stroke="${reverse?'#512770':'#621608'}" stroke-width="3"/></g>
      <clipPath id="texture">${faces.join('')}</clipPath>
      <rect width="640" height="324" filter="url(#grain)" clip-path="url(#texture)" opacity=".21" style="mix-blend-mode:overlay"/>`
    // Label the three mirrored pairs at their exact positions. Keep the
    // stationary mark IDs after landing so the sign transfer is explicit.
    const visibility = Math.max(0,Math.min(1,(.58-t)*7))
    const arriving = t>.90
    function label(i,c,fill,opacity) {
      const [x,y]=point(i,i%2 ? .70 : .21)
      const [u,v]=point(i,0)
      return `<g data-mark="${i}" opacity="${opacity}" text-anchor="middle" font-family="monospace" font-weight="bold">
        <circle cx="${x}" cy="${y}" r="16.8" fill="${fill}" stroke="#211e25" stroke-width="1.8"/>
        <text x="${x}" y="${y+7}" font-size="22" fill="#201e24">${c}</text>
        <text x="${u-(i<4?16:0)}" y="${v+(i<4?9:22)}" fill="#231018" stroke="#f6f4ed" stroke-width="4" paint-order="stroke" font-size="18">${i}</text></g>`
    }
    const aligned = []
    let conflict = false
    for (let i=5;i<=7;i++) {
      const from = labels[7-i], to = labels[i-1]
      const inherit = arriving && from!=='?' && to==='?'
      const match = arriving && from!=='?' && from===to
      const c = inherit ? (from==='V' ? 'M' : 'V') : to
      aligned[i] = c
      conflict ||= match
      body += label(i,c,match?'#ffab78':inherit?'#bffc97':'#fff8e5',arriving?1:visibility)
    }
    if (visibility) for (let i=1;i<=3;i++)
      body += label(i,labels[i-1],'#fff8e5',visibility)
    svg.innerHTML = body
    if (t===1 || t===resting) {
      svg.dataset.landed = String(t===1)
      const clash = aligned[5]!=='?' && aligned[5]===aligned[7]
      caption.textContent = t===resting ? 'Hinge at mark 4' : conflict ? 'Conflicting signs' :
        clash ? `Next · 5 ${aligned[5]} × 7 ${aligned[7]}` : 'Next · hinge at 6'
      if (t===1 && clash && !conflict) {
        const [x,y]=point(6,.70)
        svg.insertAdjacentHTML('beforeend',`<g transform="translate(${x} ${y})">
          <circle r="14" fill="#ffe0ce"/><path d="M-5 -5L5 5M5 -5L-5 5" stroke="#b63311" stroke-width="3" stroke-linecap="round"/></g>`)
      }
      const marks = [...svg.querySelectorAll('[data-mark]')].map(g=>g.dataset.mark+' '+g.querySelector('text').textContent)
      svg.parentElement.setAttribute('aria-label',(t===1 ? 'After alignment at 4. ' : 'Before alignment at 4. ')+marks.join(', '))
    }
  }

  function reset(signs) {
    cancelAnimationFrame(frame)
    labels = signs
    landed = false
    paint(resting)
    button.textContent = 'Watch the fold'
  }
  button.onclick = () => {
    cancelAnimationFrame(frame)
    if (landed) return reset(labels)
    landed = true
    button.textContent = 'Open again'
    const start = performance.now()
    if (matchMedia('(prefers-reduced-motion:reduce)').matches) return paint(1)
    function tick(now) {
      const t = Math.max(0,Math.min(1,(now-start)/1300))
      paint(t===1 ? 1 : resting+(1-resting)*(1-Math.cos(Math.PI*t))/2)
      if (t<1) frame = requestAnimationFrame(tick)
    }
    frame = requestAnimationFrame(tick)
  }
  return reset
}
