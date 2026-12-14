// Small exhaustive reference for fully signed, uneven strips. No imports.
// One bit per joint records a permanent bend. Up to translation and a
// global reflection, this set determines the entire projected vertex chain:
// fix the first panel facing right and reverse direction at every set bit.
// This quotient is valid only when future turns ignore stack order.
function geometry(gaps) {
  const n = gaps.length-1
  const complete = (1 << n)-1
  const graph = new Array(complete+1)
  const queue = [0]
  graph[0] = []
  for (const mask of queue) {
    const x = [0]
    let direction = 1
    const hinges = new Map()
    for (let p=0; p<=n; p++) {
      const h = x[p] + direction*gaps[p]
      x.push(h)
      if (p === n) break
      if (mask & (1 << p)) {
        direction *= -1
        continue
      }
      let turn = hinges.get(h)
      if (!turn) {
        turn = {forward:0, backward:0}
        hinges.set(h,turn)
      }
      if (direction === 1) turn.forward |= 1 << p
      else turn.backward |= 1 << p
    }
    candidate: for (const [h,{forward, backward}] of hinges) {
      // Even a panel unrelated to the candidate joint may block this fold.
      for (let p=0; p<=n; p++) {
        if (Math.min(x[p],x[p+1]) < h && h < Math.max(x[p],x[p+1]))
          continue candidate
      }
      const bends = forward | backward
      const next = mask | bends
      graph[mask].push({next, bends, forward, backward})
      if (!graph[next]) {
        graph[next] = []
        queue.push(next)
      }
    }
  }
  return {complete, graph}
}

// Build once per distinct consecutive geometry for the sign census.
let last
export function minimumAssigned({gaps, signs}) {
  if (typeof signs !== 'string' || /[^MV]/.test(signs) || signs.length > 12 ||
      !Array.isArray(gaps) || gaps.length !== signs.length+1)
    throw new RangeError('Expected 0–12 fixed M/V marks and one more panel')
  let width = 0
  for (const g of gaps) {
    if (!Number.isSafeInteger(g) || g <= 0 || !Number.isSafeInteger(width + g))
      throw new RangeError('Expected positive safe gaps with safe total width')
    width += g
  }
  const key = gaps.join(',')
  if (last?.key !== key) last = { key, ...geometry(gaps) }
  const {complete, graph} = last
  let mountains = 0
  for (let i=0; i<signs.length; i++) if (signs[i] === 'M') mountains |= 1 << i

  const distance = new Uint8Array(complete+1)
  const queue = [0]
  for (const mask of queue) {
    if (mask === complete) return distance[mask]
    for (const {next, bends, forward, backward} of graph[mask]) {
      if (distance[next]) continue
      // A world bend makes all forward-facing crossings M and backward
      // ones V, or vice versa. Earlier signs are already discharged.
      const m = bends & mountains
      if (m !== forward && m !== backward) continue
      distance[next] = distance[mask]+1
      queue.push(next)
    }
  }
  return Infinity
}
