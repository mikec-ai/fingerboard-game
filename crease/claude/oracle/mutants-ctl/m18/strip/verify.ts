import { MODEL, assertPattern, type Move, type Program } from './program.ts'

export type Frame = Readonly<{ x: readonly number[], made: readonly number[] }>
export type Trace = Program & { readonly frames: readonly Frame[] }

function fields(value: unknown, keys: string): asserts value is Record<string, unknown> {
  if (!value || typeof value !== 'object' || Array.isArray(value) ||
      Object.keys(value).sort().join(' ') !== keys)
    throw new Error('Malformed certificate')
}

// Trust boundary for parsed JSON. The caller supplies the requested instance.
// Replay follows original vertices, independent of interval and policy logic.
// Acceptance proves feasibility only. No partial trace escapes on failure.
export function verify(pattern: string, input: unknown): Trace {
  assertPattern(pattern)
  fields(input, 'model moves pattern')
  if (input.model !== MODEL || input.pattern !== pattern) throw new Error('Wrong model or strip')
  if (!Array.isArray(input.moves) || input.moves.length > pattern.length)
    throw new Error('Invalid move list')

  const moves: Move[] = []
  let x = Array.from({ length: pattern.length + 2 }, (_, i) => i)
  const frames: Frame[] = [{ x, made: [] }]
  let count = 0
  for (const entry of input.moves) {
    fields(entry, 'at left sense')
    const { at, left, sense } = entry
    if (typeof at !== 'number' || !Number.isInteger(at) || typeof left !== 'boolean' ||
        (sense !== 'M' && sense !== 'V') || at <= Math.min(...x) || at >= Math.max(...x))
      throw new Error('Invalid hinge at move ' + (moves.length + 1))
    const made: number[] = []
    for (let i = 1; i < x.length - 1; i++) {
      if (x[i] !== at || x[i - 1] === x[i + 1]) continue
      const forward = x[i - 1] < at
      if (forward !== (pattern[i - 1] === sense))
        throw new Error('Wrong bend at original crease ' + i)
      made.push(i)
    }
    if (!made.length) throw new Error('No new crease')
    count += made.length
    x = x.map(p => (left ? p < at : p > at) ? 2 * at - p : p)
    frames.push({ x, made })
    moves.push({ at, left, sense })
  }
  if (count !== pattern.length || Math.max(...x) - Math.min(...x) !== 1)
    throw new Error('Unfinished strip')
  return { model: MODEL, pattern, moves, frames }
}
