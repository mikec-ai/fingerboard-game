import { MODEL, assertPattern, type Move, type Program } from './program.ts'

// Flip each parity class independently so the first sign of each is M.
// Mirroring is separate: it swaps the end chosen for the first move.
function normalize(s: string) {
  return Array.from(s, (c,i) => c === s[i%2] ? 'M' : 'V').join('')
}

export function canonical(s: string) {
  const front = normalize(s)
  const back = normalize([...s].reverse().join(''))
  return { key: back < front ? back : front, mirrored: back < front }
}

// Largest viable prefix. A one-panel fold always works.
function deepest(s: string) {
  for (let h = Math.floor((s.length+1)/2); h > 1; h--) {
    let d = 1
    while (d < h && s[h-1-d] !== s[h-1+d]) d++
    if (d === h) return h
  }
  return 1
}

// A batch owns its cache. Store cost and one signed overlap per representative.
// A positive step peels the left and a negative step peels the right.
export function batch(represent = canonical) {
  const memo = new Map<string, { cost: number, step: number }>()
  function choose(s: string): { cost: number, step: number } {
    if (!s) return { cost: 0, step: 0 }
    const { key, mirrored } = represent(s)
    let answer = memo.get(key)
    if (!answer) {
      const a = deepest(key), b = deepest([...key].reverse().join(''))
      const x = choose(key.slice(a)).cost, y = choose(key.slice(0,-b)).cost
      answer = { cost: 1 + Math.min(x,y), step: x <= y ? a : -b }
      memo.set(key, answer)
    }
    return mirrored ? { cost: answer.cost, step: -answer.step } : answer
  }

  function solve(pattern: string): Program {
    assertPattern(pattern)
    const moves: Move[] = []
    let lo = 0, hi = pattern.length + 1
    while (hi-lo > 1) {
      const { step } = choose(pattern.slice(lo,hi-1))
      const at = step > 0 ? lo + step : hi + step
      moves.push({ at, left: step > 0, sense: pattern[at-1] as Move['sense'] })
      if (step > 0) lo = at
      else hi = at
    }
    return { model: MODEL, pattern, moves }
  }
  return { solve, size: () => memo.size }
}
