// Exhaustive A1 reference. No interval solver or replay dependencies.
// Keep the graph of one strip length; at most 2^(n+1) unit-step chains
// up to translation. This is for small audits, never long interactive strips.
let cachedRoot

function graph(n) {
  const states = new Map()
  function intern(x) {
    const key = x.join(',')
    if (!states.has(key)) states.set(key, {x, width: Math.max(...x), edges: []})
    return states.get(key)
  }
  const start = intern(Array.from({length: n+2}, (_,i) => i))

  // Iteration visits appended chains too. Ignore assignment values here;
  // label each edge with the original creases crossing its hinge.
  for (const {x, width, edges} of states.values()) {
    for (let h=1; h<width; h++) {
      let forward = 0, backward = 0
      for (let i=1; i<x.length-1; i++) {
        // An already bent joint has coincident neighbors forever.
        if (x[i] !== h || x[i-1] === x[i+1]) continue
        if (x[i+1] > h) forward |= 1 << (i-1)
        else backward |= 1 << (i-1)
      }
      // Turn the left side every time. Turning the other side would
      // mirror this entire chain and invert future world bends, leaving
      // all available costs unchanged. Translation puts the hinge at 0.
      const next = intern(x.map(v => Math.abs(v-h)))
      edges.push({next, forward, backward})
    }
  }
  return start
}

function input(pattern) {
  if (typeof pattern !== 'string' || !/^[MV]{1,16}$/.test(pattern))
    throw new RangeError('Oracle expects 1–16 M/V creases')
  if (cachedRoot?.width !== pattern.length+1) cachedRoot = graph(pattern.length)
  let mountains = 0
  for (let i=0; i<pattern.length; i++) if (pattern[i] === 'M') mountains |= 1 << i
  return {start: cachedRoot, mountains}
}

function possible({forward, backward}, mountains) {
  // All crossed creases must agree in world coordinates. Either world
  // direction works if the original mountain bits match that orientation.
  const crossed = (forward | backward) & mountains
  return crossed === forward || crossed === backward
}

// Breadth first, including moves that might strand incompatible creases.
export function minimum(pattern) {
  const {start, mountains} = input(pattern)
  let frontier = [start]
  const seen = new Set(frontier)
  for (let depth=0; frontier.length; depth++) {
    const next = []
    for (const state of frontier) {
      if (state.width === 1) return depth
      for (const edge of state.edges) {
        if (!possible(edge, mountains) || seen.has(edge.next)) continue
        seen.add(edge.next)
        next.push(edge.next)
      }
    }
    frontier = next
  }
  return Infinity
}

function continuations(pattern, requireMaximum) {
  const {start, mountains} = input(pattern)
  const memo = new Map()
  function cost(state) {
    if (state.width === 1) return 0
    if (memo.has(state)) return memo.get(state)
    let best = Infinity, narrowest = Infinity
    for (const edge of state.edges) {
      if (!possible(edge, mountains)) continue
      // Width strictly decreases. Check viability by actually finding
      // a path to width one. By induction, restricting to the best viable
      // overlap never removes the last path from a completable state.
      const tail = cost(edge.next)
      if (tail === Infinity) continue
      if (requireMaximum) {
        // A narrower result means more overlapping unit positions.
        if (edge.next.width > narrowest) continue
        if (edge.next.width < narrowest) best = Infinity
        narrowest = edge.next.width
      }
      best = Math.min(best, 1+tail)
    }
    memo.set(state, best)
    return best
  }
  return {start, cost}
}

// Entry i includes the fold through original hinge i+1. At the initial
// strip every hinge crosses exactly one crease, so every move starts.
export function firstCosts(pattern) {
  const {start, cost} = continuations(pattern, false)
  return start.edges.map(edge => 1 + cost(edge.next))
}

export function bestMaxOverlap(pattern) {
  const {start, cost} = continuations(pattern, true)
  return cost(start)
}
