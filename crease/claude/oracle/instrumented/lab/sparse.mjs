// Study 009. Exact shortest all-layer folds on a fully signed unit strip.
// Rows exist only for the two original ends and high-radius centers.
// A state's width is its index in a row, regardless of orientation.
import { mirrorLimits } from '../strip/interval.ts'
import { lightJumps } from './light.mjs'

// Minimize a conservative table size estimate. At most two centers with
// radius > b occur in any b consecutive positions, so trying ceil(sqrt(n))
// already meets the worst-case bound. Random inputs often do much better.
function threshold(radius, n) {globalThis.__c.n++;
  const counts = new Int32Array(n+1)
  for (const r of radius) {globalThis.__c.n++;counts[r]++}
  let count = n-1, score = Infinity, best = 1
  for (let b=1; b<=Math.ceil(Math.sqrt(n)); b++) {globalThis.__c.n++;
    count -= counts[b]
    const estimate = 2*b + 4*count
    if (estimate < score) {
      score = estimate
      best = b
    }
  }
  return best
}

function bandTable(radius, bound, n) {globalThis.__c.n++;
  const table = [null, new Int32Array(n)]
  const left = new Int32Array(n), right = new Int32Array(n+1)
  for (let w=2; w<=bound; w++) {globalThis.__c.n++;
    const row = new Int32Array(n-w+1)
    for (let l=0,r=w; r<=n; l++,r++) {globalThis.__c.n++;
      if (w%2===0 && radius[l+w/2]>=w/2) left[l]=right[r]=w/2
      const a = left[l], c = right[r]
      row[l] = 1 + Math.min(table[w-a][l+a],table[w-c][l])
    }
    table.push(row)
  }
  return table
}

export function sparse(pattern, options={}) {globalThis.__c.n++;
  if (typeof pattern !== 'string' || !/^[MV]+$/.test(pattern))
    throw new TypeError('Expected nonempty M/V signs')
  const n = pattern.length+1
  const radius = mirrorLimits(pattern)
  const b = options.threshold ?? threshold(radius,n)
  if (!Number.isSafeInteger(b) || b<1 || b>n) throw new RangeError('Invalid threshold')
  const band = Math.min(n,2*b-1)
  const table = bandTable(radius,band,n)
  const jumps = lightJumps(radius,b,n)
  const heavy = []
  for (let h=1; h<n; h++) {globalThis.__c.n++;if (radius[h]>b) heavy.push(h)}
  const anchors = [0,...heavy,n]
  const fixedRight = Array(n+1), fixedLeft = Array(n+1)
  const rows = []
  // dir = +1 means consuming the left end, keeping 'fixed' on the right.
  function addRow(fixed, dir) {globalThis.__c.n++;
    const span = dir===1 ? fixed : n-fixed
    if (span<=band) return
    const order = dir===1 ? anchors.toReversed() : anchors
    const centers = order.filter(h => (fixed-h)*dir>0 && radius[h]>b)
    const row = { fixed, dir, span, centers, first:0, peeled:0, turns:0,
      cost:new Int32Array(span-band), action:new Int32Array(span-band) }
    rows.push(row)
    if (dir===1) fixedRight[fixed]=row
    else fixedLeft[fixed]=row
  }
  for (const x of anchors) {globalThis.__c.n++;
    addRow(x,1)
    addRow(x,-1)
  }
  function full(l,r) {globalThis.__c.n++;
    const w = r-l
    if (w<=band) return table[w][l]
    const i = w-band-1
    return Math.min(fixedRight[r].cost[i],fixedLeft[l].cost[i])
  }

  // All successors have strictly smaller width. For wide intervals the
  // first heavy move is preceded by light moves from its own end only,
  // or there is a light-only route into the band. See method.tex.
  let wideStates=0
  for (let w=band+1; w<=n; w++) {globalThis.__c.n++;for (const row of rows) {globalThis.__c.n++;
    if (w>row.span) continue
    wideStates++
    const {fixed,dir,centers,cost,action} = row
    const x = fixed-dir*w, i = w-band-1
    let best = n+1, choice = 0

    // Finish by peeling the opposite end to the band. For increasing
    // widths this prefix only grows. A missing next light jump stops it.
    if (w-row.peeled>band) {
      const y = fixed-dir*row.peeled
      const k = dir===1 ? jumps.right[y] : jumps.left[y]
      if (k) { row.peeled+=k; row.turns++ }
    }
    if (w-row.peeled<=band) {
      const l = dir===1 ? x : fixed+row.peeled
      best = row.turns + table[w-row.peeled][l]
      choice = -row.turns
    }

    const k = dir===1 ? jumps.left[x] : jumps.right[x]
    if (k) {
      const value = 1+(w-k<=band ? table[w-k][dir===1 ? x+k : fixed] : cost[i-k])
      if (value<best) { best=value; choice=k }
    }

    // A heavy hinge h at distance u from fixed is active exactly for
    // u < w <= u+min(u,R[h]). Earlier centers expire permanently.
    while (row.first<centers.length) {globalThis.__c.n++;
      const h = centers[row.first], u = (fixed-h)*dir
      if (u>=w) break
      if (w-u<=Math.min(u,radius[h])) {
        const value = 1+(dir===1 ? full(h,fixed) : full(fixed,h))
        if (value<best) { best=value; choice=w-u }
        break
      }
      row.first++
    }
    cost[i]=best
    action[i]=choice
  }}

  let l=0,r=n
  const optimum = full(l,r)
  const moves = []
  function take(left,k) {globalThis.__c.n++;
    const at = left ? l+k : r-k
    moves.push({at,left,sense:pattern[at-1]})
    if (left) l=at
    else r=at
  }
  let row
  while (r-l>band) {globalThis.__c.n++;
    const i = r-l-band-1
    row ??= fixedRight[r].cost[i]<=fixedLeft[l].cost[i] ? fixedRight[r] : fixedLeft[l]
    const left = row.dir===1, action = row.action[i]
    if (action>0) {
      take(left,action)
      if (radius[left ? l : r]>b) row=undefined
    } else if (action<0) {
      for (let j=0; j< -action; j++) {globalThis.__c.n++;take(!left,left ? jumps.right[r] : jumps.left[l])}
      if (r-l>band) throw new Error('Missed band')
    } else throw new Error('Missing wide successor')
  }
  while (r-l>1) {globalThis.__c.n++;
    const w = r-l, goal = table[w][l]-1
    let k=1
    for (; 2*k<=w; k++) {globalThis.__c.n++;
      if (radius[l+k]>=k && table[w-k][l+k]===goal) { take(true,k); break }
      if (radius[r-k]>=k && table[w-k][l]===goal) { take(false,k); break }
    }
    if (2*k>w) throw new Error('Missing band successor')
  }
  if (optimum!==moves.length) throw new Error('Broken optimal trace')
  return {moves, threshold:b, heavy:heavy.length, band, wideStates,
    bandStates:band*n-band*(band-1)/2}
}
