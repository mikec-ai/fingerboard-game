// Physical flat-folding simulator for a strip with unit cells and optional
// infinite end rays.  Layer order is tracked: the state is, for every unit
// column [x,x+1], the list of cells lying there from top to bottom.
//
// Cells 0..n.  Joint i (1..n) joins cell i-1 and cell i and starts at world
// position i.  With rays, cell 0 = (-inf,1] and cell n = [n,+inf).  Without
// rays they are unit cells.  Cell 0 is kept fixed (global isometries are
// quotiented out): it points left / sits in column 0 with its top face up.
//
// A simple fold: pick a world position p, a side (+1: right of p moves, -1:
// left of p moves), a direction (top: over the top; bottom: under), and a
// prefix of j layers of the column adjacent to p on the moving side, counted
// from the top (resp. bottom).  The moving set is the closure of that prefix
// under "attached without passing through a flat joint at p".  Legal iff
//  (1) no moving cell straddles p (a ray through p would be creased inside),
//  (2) in every column on the moving side the moving cells are exactly a
//      prefix from the top (resp. bottom) -- nothing stationary is in the way,
//  (3) at least one flat joint at p separates moving from stationary, and all
//      such joints are foldable.  These joints are the creases written.
// mode 'all': only the fold taking every layer at p.  mode 'some': any j.
export function makeSim(n, {rays = true, foldable = null} = {}) {
  const C = n + 1, W = n + 2, NC = 2 * W + 1
  const fold = foldable || Array(n + 1).fill(true)
  const CH = i => String.fromCharCode(65 + i)
  const flat = () => {
    const st = Array.from({length: NC}, () => [])
    for (let c = -W; c <= W; c++) {
      if (rays) { if (c <= 0) st[c + W].push(0); if (c >= n) st[c + W].push(n) }
    }
    if (!rays) { st[0 + W].push(0); st[n + W].push(n) }
    for (let i = 1; i < n; i++) st[i + W].push(i)
    return st
  }
  const keyOf = st => st.map(s => s.map(CH).join('')).join('|')
  const parse = key => key.split('|').map(s => Array.from(s, ch => ch.charCodeAt(0) - 65))
  // geometry derived from stacks
  function geom(st) {
    const col = new Int32Array(C).fill(-9999)
    for (let ci = 0; ci < NC; ci++) for (const c of st[ci]) {
      if (rays && (c === 0 || c === n)) continue
      col[c] = ci - W
    }
    let rdir = 0, rbase = 0
    if (rays) {
      if (st[NC - 1].includes(n)) { rdir = 1; for (let ci = 0; ci < NC; ci++) if (st[ci].includes(n)) { rbase = ci - W; break } }
      else { rdir = -1; for (let ci = NC - 1; ci >= 0; ci--) if (st[ci].includes(n)) { rbase = ci - W + 1; break } }
    }
    const jpos = new Int32Array(C + 1)
    const ori = new Int8Array(C)
    jpos[1] = 1; ori[0] = 1
    for (let i = 1; i <= n; i++) {
      if (rays && i === n) { ori[i] = rdir; if (rbase !== jpos[n]) throw new Error('ray base mismatch'); break }
      if (col[i] === jpos[i]) { ori[i] = 1; jpos[i + 1] = jpos[i] + 1 }
      else if (col[i] === jpos[i] - 1) { ori[i] = -1; jpos[i + 1] = jpos[i] - 1 }
      else throw new Error('broken chain')
    }
    return {col, jpos, ori, rdir, rbase}
  }
  // side of cell c relative to p: +1 right, -1 left, 0 straddles
  function sideOf(g, c, p) {
    if (rays && c === 0) return p >= 1 ? -1 : 0
    if (rays && c === n) return g.rdir === 1 ? (g.rbase >= p ? 1 : 0) : (g.rbase <= p ? -1 : 0)
    return g.col[c] >= p ? 1 : -1
  }
  // enumerate legal folds; returns list of {key, M, V} (bitmasks of creases written)
  function folds(key, mode) {
    const st = parse(key), g = geom(st), out = []
    const seenP = new Set()
    for (let i = 1; i <= n; i++) {
      const p = g.jpos[i]
      if (seenP.has(p)) continue
      seenP.add(p)
      const side = new Int8Array(C)
      for (let c = 0; c < C; c++) side[c] = sideOf(g, c, p)
      // joints at p that are flat (crossing)
      const cross = []
      for (let q = 1; q <= n; q++) if (g.jpos[q] === p && side[q - 1] * side[q] === -1) cross.push(q)
      if (!cross.length) continue
      for (const sd of [1, -1]) for (const top of [true, false]) {
        const cA = (sd === 1 ? p : p - 1) + W
        const S = top ? st[cA] : st[cA].slice().reverse()
        let j = (mode === 'all') ? S.length : 1
        while (j <= S.length && j >= 1) {
          const inM = new Uint8Array(C), stack = []
          let bad = false
          for (let t = 0; t < j; t++) { inM[S[t]] = 1; stack.push(S[t]) }
          while (stack.length) {
            const c = stack.pop()
            if (side[c] !== sd) { bad = true; break }
            for (const [q, d] of [[c, c - 1], [c + 1, c + 1]]) {
              if (q < 1 || q > n || inM[d]) continue
              if (g.jpos[q] === p && side[q - 1] * side[q] === -1) continue   // flat joint at p: hinge candidate
              if (g.jpos[q] === p && side[d] === 0) continue  // cannot happen
              inM[d] = 1; stack.push(d)
            }
          }
          if (bad) break   // a straddling ray is in the prefix: larger prefixes also fail
          // prefix condition in all columns of the moving side
          let ok = true, jj = 0
          for (let ci = 0; ci < NC && ok; ci++) {
            const x = ci - W
            if (sd === 1 ? x < p : x > p - 1) continue
            const s = st[ci]; let seenStat = false
            for (let t = 0; t < s.length; t++) {
              const c = top ? s[t] : s[s.length - 1 - t]
              if (inM[c]) { if (seenStat) { ok = false; break } } else seenStat = true
            }
          }
          for (const c of S) if (inM[c]) jj++
          if (!ok) { j++; continue }
          // hinges
          let M = 0, V = 0, legal = true, cnt = 0
          const ccw = (sd === 1) === top
          for (const q of cross) {
            if (inM[q - 1] === inM[q]) continue
            if (!fold[q]) { legal = false; break }
            cnt++
            const incMoves = inM[q] === 1
            if (ccw === incMoves) V |= 1 << (q - 1); else M |= 1 << (q - 1)
          }
          if (legal && cnt) {
            // apply (normalise so that cell 0 stays)
            let mv = inM
            if (inM[0]) { mv = new Uint8Array(C); for (let c = 0; c < C; c++) mv[c] = inM[c] ? 0 : 1 }
            const ns = new Array(NC)
            for (let ci = 0; ci < NC; ci++) {
              const y = ci - W, src = 2 * p - 1 - y
              const sidx = src < -W ? 0 : src > W ? NC - 1 : src + W
              const stay = st[ci].filter(c => !mv[c])
              const moved = st[sidx].filter(c => mv[c]).reverse()
              ns[ci] = top ? moved.concat(stay) : stay.concat(moved)
            }
            out.push({key: keyOf(ns), M, V, p, sd, top, j: jj, cnt})
          }
          j = jj + 1
        }
      }
    }
    return out
  }
  // breadth-first enumeration of all folded states reachable from flat (one phase)
  function phases(mode, maxDepth = Infinity, maxStates = Infinity) {
    const start = keyOf(flat())
    const index = new Map([[start, 0]])
    const keys = [start], depth = [0], MM = [0], VV = [0]
    let complete = true
    for (let a = 0; a < keys.length; a++) {
      if (depth[a] >= maxDepth) { continue }
      for (const f of folds(keys[a], mode)) {
        if ((MM[a] | VV[a]) & (f.M | f.V)) throw new Error('crease written twice in a phase')
        const m = MM[a] | f.M, v = VV[a] | f.V
        const id = index.get(f.key)
        if (id !== undefined) {
          if (MM[id] !== m || VV[id] !== v) throw new Error('state does not determine its creases')
          continue
        }
        if (keys.length >= maxStates) { complete = false; continue }
        index.set(f.key, keys.length)
        keys.push(f.key); depth.push(depth[a] + 1); MM.push(m); VV.push(v)
      }
    }
    return {keys, depth, MM, VV, complete}
  }
  return {flat, keyOf, parse, geom, folds, phases, n, C}
}
export const pop = x => { let k = 0; for (; x; x &= x - 1) k++; return k }
