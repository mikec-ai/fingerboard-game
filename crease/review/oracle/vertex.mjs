// Small exact reference. Keep every material vertex, including bent joints.
// There are no interval states, gap comparisons or planner imports.
function coordinates(gaps) {
  if (!Array.isArray(gaps) || gaps.length < 1 || gaps.length > 17)
    throw new RangeError('Expected one through seventeen panels')
  const x = [0]
  for (const g of gaps) {
    const next = x.at(-1) + g
    if (!(g>0) || !Number.isSafeInteger(g) || !Number.isSafeInteger(next))
      throw new RangeError('Expected positive integer widths with safe total')
    x.push(next)
  }
  return x
}

// A world M turn imposes M at each forward crossing, V at each backward
// crossing. A V turn reverses these requirements. Coincident bends with
// neighbors on the same side are already finished and stay bent forever.
function crossings(x) {
  const at = new Map()
  for (let i=1; i<x.length-1; i++) {
    const h = x[i]
    if ((x[i-1]<h) === (x[i+1]<h)) continue
    if (!at.has(h)) at.set(h,[0,0])
    const pair = at.get(h)
    pair[Number(x[i-1]>h)] |= 1 << (i-1)
  }
  return at
}

function canTurn(x,h) {
  for (let i=1; i<x.length; i++) {
    const a=x[i-1], b=x[i]
    if ((a<h && h<b) || (b<h && h<a)) return false
  }
  return true
}

// Hold the first panel fixed. Choosing the other side would reflect the
// entire successor and invert every future world sense, preserving all
// feasible material signs and turn counts. If x[0] = h, panel 1 faces right.
function graph(initial) {
  const ids = new Map(), nodes = []
  function visit(x) {
    const key = x.join(',')
    if (ids.has(key)) return ids.get(key)
    const hinges = crossings(x)
    const edges = []
    for (const [h,[f,b]] of hinges) {
      if (!canTurn(x,h)) continue
      const y = x.map(v => (h>0 ? v>h : v<h) ? h+(h-v) : v)
      edges.push({f,b,next:visit(y)})
    }
    // At least one additional original joint bends on every edge. Thus
    // postorder always places the complete child before any parent.
    const id = nodes.length
    nodes.push({done:hinges.size===0,edges})
    ids.set(key,id)
    return id
  }
  visit(initial)
  return nodes
}

// Only consecutive inputs with identical geometry share the graph.
let cached
export function optimum({gaps,signs}) {
  if (typeof signs!=='string' || /[^MV?]/.test(signs) ||
      !Array.isArray(gaps) || signs.length+1!==gaps.length)
    throw new RangeError('Expected one M, V or ? at every interior vertex')
  if (!cached || gaps.length!==cached.gaps.length || !cached.gaps.every((g,i)=>g===gaps[i]))
    cached = {gaps:[...gaps],nodes:graph(coordinates(gaps))}
  return minimum(cached.nodes,signs)
}

function minimum(nodes,signs) {
  let m=0,v=0
  for (let i=0; i<signs.length; i++) {
    if (signs[i]==='M') m |= 1 << i
    if (signs[i]==='V') v |= 1 << i
  }
  const distance = []
  for (const {done,edges} of nodes) {
    let best = done ? 0 : Infinity
    for (const {f,b,next} of edges) {
      const noM = (m&b) | (v&f), noV = (m&f) | (v&b)
      if (!noM || !noV) best=Math.min(best,1+distance[next])
    }
    distance.push(best)
  }
  return distance.at(-1)
}

// Replay in the actual original coordinate frame. The longer side stays
// put in submitted traces. Prefix turns also retain their chosen side.
function execute({gaps,signs},moves) {
  const origin=coordinates(gaps)
  let x=origin
  for (const {at,left,sense} of moves) {
    const h=origin[at]
    if (!Number.isInteger(at) || at<1 || at>signs.length ||
        typeof left!=='boolean' || (sense!=='M' && sense!=='V') || !canTurn(x,h))
      throw Error('Invalid turn')
    const diff=(h-Math.min(...x))-(Math.max(...x)-h)
    if (left ? diff>0 : diff<0) throw Error('Moving side too long')
    let crossed=false
    for (let i=1; i<x.length-1; i++) {
      if (x[i]!==h || (x[i-1]<h)===(x[i+1]<h)) continue
      crossed=true
      const mountain=(sense==='M')===(x[i-1]<h)
      if (signs[i-1]!== '?' && (signs[i-1]==='M')!==mountain)
        throw Error('Conflicting turn')
    }
    if (!crossed) throw Error('Empty turn')
    x=x.map(v=>(left ? v<h : v>h) ? h+(h-v) : v)
  }
  return x
}

export function verify(strip,moves) {
  if (crossings(execute(strip,moves)).size) throw Error('Incomplete program')
}

export function remaining(strip,moves) {
  const x=execute(strip,moves)
  const orientation=Math.sign(x[1]-x[0])
  return minimum(graph(x.map(v=>orientation*(v-x[0]))),strip.signs)
}

// The stress audit also needs every attainable length per full signing.
// Each bit denotes a full word. Mark i is M iff its bit i-1 in the word is 1.
// At each length, union paths instead of counting multiple routes twice.
export function catalogue(gaps) {
  const n=gaps.length-1
  if (n>12) throw new RangeError('Catalogue limited to twelve marks')
  const count=2**n, all=(1n<<BigInt(count))-1n
  const mountains=Array.from({length:n},(_,i)=>all ^ (all / ((1n<<BigInt(2**i))+1n)))
  const reach=[]
  for (const {done,edges} of graph(coordinates(gaps))) {
    const lengths=Array(n+1).fill(0n)
    if (done) lengths[0]=all
    for (const {f,b,next} of edges) {
      let m=all, v=all
      for (let i=0; i<n; i++) if ((f|b)&(1<<i)) {
        const req=f&(1<<i) ? mountains[i] : all^mountains[i]
        m &= req
        v &= all^req
      }
      const legal=m|v
      for (let d=1; d<=n; d++) lengths[d] |= legal & reach[next][d-1]
    }
    reach.push(lengths)
  }
  const result=[]
  for (let w=0; w<count; w++) {
    const bit=1n<<BigInt(w)
    let min=Infinity, max=-1
    for (const [d,set] of reach.at(-1).entries()) if (set&bit) {
      min=Math.min(min,d)
      max=d
    }
    result.push({min,max})
  }
  return result
}
