import type { Trace } from '../strip/verify.ts'

// Pose is sampled from a checked snapshot, so seeking never mutates the strip.
export function sample(trace: Trace, position: number) {
  const step = Math.min(trace.moves.length, Math.max(0, position))
  const index = Math.floor(step)
  const move = trace.moves[index]
  const { x } = trace.frames[index]
  const angle = Math.PI * (1 - Math.cos(Math.PI * (step - index))) / 2
  function point(p: number) {
    if (!move || !(move.left ? p < move.at : p > move.at)) return [p, 0]
    const d = p - move.at
    return [move.at + d * Math.cos(angle),
      (move.sense === 'M' ? -1 : 1) * Math.abs(d) * Math.sin(angle)]
  }
  return { index, x, move, point }
}

// Oblique projection. Coincident panels are drawn once with a stack count.
// Height is compressed for wide turns to keep both lanes in the same view.
export function diagram(trace: Trace, position: number, lane: number) {
  const { index, x, move, point } = sample(trace, position)
  const n = trace.pattern.length + 1
  const pitch = 690 / n
  const palette = lane ? ['#255fc6','#88b5ff','#143776'] : ['#d9581d','#ffb67c','#9e3014']
  const project = (p: number) => {
    const [u,v] = point(p)
    return [55 + u * pitch, 101 - v * Math.min(57,118 / n)]
  }
  const quad = ([a,b]: number[], [c,d]: number[]) =>
    `${a-28},${b+33} ${c-28},${d+33} ${c+28},${d-33} ${a+28},${b-33}`
  let svg = `<polygon points="${quad([55,101],[745,101])}" fill="#e5e1d5" stroke="#adae9f" stroke-dasharray="4 4"/>`
  const panels = []
  const layers = Array(n).fill(0)
  for (let i = 0; i < n; i++) layers[Math.min(x[i], x[i+1])]++
  for (let i = Math.min(...x); i < Math.max(...x); i++) {
    const a = project(i), b = project(i+1)
    const z = 202 - a[1] - b[1]
    const color = palette[b[0] < a[0] ? 1 : z === 0 ? 0 : 2]
    const label = layers[i] > 1 && Math.abs(a[0]-b[0]) > 24 ?
      `<text x="${(a[0]+b[0])/2}" y="${(a[1]+b[1])/2+6}" font-family="monospace" font-size="19" fill="white" text-anchor="middle">×${layers[i]}</text>` : ''
    panels.push({z, body: `<polygon points="${quad(a,b)}" fill="${color}" stroke="#fff8ed" stroke-width="1.5"/>${label}`})
  }
  svg += panels.sort((a,b) => a.z - b.z).map(p => p.body).join('')
  if (move) {
    const h = 55 + move.at * pitch
    svg += `<path d="M${h-28} 134 l56 -66" stroke="#17231f" stroke-width="3" stroke-dasharray="6 3"/>
      <circle cx="${h-28}" cy="134" r="5" fill="#17231f"/>
      <text x="${h-28}" y="163" font-family="monospace" font-size="22" font-weight="bold" text-anchor="middle">${move.at}</text>`
  }
  const made = trace.frames.slice(0,index+1).reduce((v, f) => v + f.made.length, 0)
  return { svg, status: made === n-1 ? 'Complete ✓' : made + ' / ' + (n-1) + ' bends' }
}
