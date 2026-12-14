// Boundaries are numbered in the original, stationary coordinate frame.
// An interval [lo,hi] spans hi-lo panels. Keep the longer side (right on ties).
export function solve(pattern, greedy = false) {
  if (!/^[MV]{1,64}$/.test(pattern)) throw Error('Expected 1–64 M/V creases')
  const memo = new Map()
  function visit(lo, hi) {
    if (hi - lo === 1) return []
    const key = lo * 66 + hi
    if (memo.has(key)) return memo.get(key)
    let best
    // Decreasing overlap, then leftmost hinge. A mirrored layer flips M/V.
    for (let size = (hi - lo) >> 1; size; size--) {
      for (const at of new Set([lo + size, hi - size])) {
        let d = 1
        while (d < size && pattern[at-1-d] !== pattern[at-1+d]) d++
        if (d < size) continue
        const left = at === lo + size
        const tail = left ? visit(at, hi) : visit(lo, at)
        if (!best || tail.length + 1 < best.length)
          best = [{at, left, sense: pattern[at-1]}, ...tail]
        if (greedy || best.length === Math.ceil(Math.log2(hi-lo))) {
          memo.set(key,best)
          return best
        }
      }
    }
    memo.set(key,best)
    return best
  }
  return visit(0,pattern.length+1)
}
