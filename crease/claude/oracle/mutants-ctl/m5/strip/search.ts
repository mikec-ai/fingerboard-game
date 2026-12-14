import { MODEL, assertPattern, type Move, type Program } from './program.ts'
import { unrestricted, type Choice, type Policy } from './policies.ts'
import { mirrorLimits, turn } from './interval.ts'

type Path = { cost: number, move: Move, tail: Path | null }
type Branch = Choice & Path

export function search(pattern: string, policy: Policy = unrestricted) {
  assertPattern(pattern)
  const end = pattern.length + 1
  const limit = mirrorLimits(pattern)
  const memo = new Map<number, Path>()

  function best(lo: number, hi: number): Path | null {
    if (hi - lo === 1) return null
    const key = lo * (end + 1) + hi
    const cached = memo.get(key)
    if (cached) return cached
    const path = cheapest(branches(lo, hi))
    memo.set(key, path)
    return path
  }

  function branches(lo: number, hi: number): Branch[] {
    const legal: Choice[] = []
    for (let k = Math.floor((hi - lo) / 2); k >= 1; k--) {
      if (limit[lo + k] >= k) legal.push({ at: lo + k, overlap: k })
      if (lo + k !== hi - k && limit[hi - k] >= k)
        legal.push({ at: hi - k, overlap: k })
    }
    const selected = policy(legal)
    if (!selected.length) throw new Error('Policy rejected every fold')
    return selected.map(({ at, overlap }) => {
      const move = turn(pattern, lo, hi, at)
      const tail = move.left ? best(at, hi) : best(lo, at)
      return { at, overlap, cost: 1 + (tail?.cost ?? 0), move, tail }
    })
  }

  function cheapest(paths: Branch[]) {
    return paths.reduce((a, b) => a.cost <= b.cost ? a : b)
  }

  const roots = branches(0, end)
  // A forced opening is an intervention on the first choice only. To allow
  // every viable opening and optimize the rest, use unrestricted search.
  function program(first?: number): Program {
    const selected = first === undefined ? cheapest(roots) : roots.find(p => p.at === first)
    if (!selected) throw new Error('Unavailable first hinge')
    const moves: Move[] = []
    for (let p: Path | null = selected; p; p = p.tail) moves.push(p.move)
    return { model: MODEL, pattern, moves }
  }

  return { program, openings: roots.map(({ at, overlap, cost }) => ({ at, overlap, cost })) }
}
