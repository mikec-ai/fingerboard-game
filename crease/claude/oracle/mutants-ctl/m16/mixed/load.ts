import { ordinal } from './ordinal.ts'
import { partition } from './partition.ts'
import type { OrderedStrip } from './model.ts'

// Weights index original marks from zero. A load counts each mark on the
// turn where it bends. The empty route has peak zero.
export function minimumPeak(strip: OrderedStrip, weights: readonly (number | bigint)[]) {
  const plan = ordinal(strip)
  if (!Array.isArray(weights) || weights.length !== strip.signs.length)
    throw new RangeError('Expected one weight per mark')
  for (const w of weights) {
    if ((typeof w !== 'bigint' && !Number.isSafeInteger(w)) || w < 0)
      throw new RangeError('Weights must be nonnegative safe integers or bigints')
  }
  if (!plan.foldable) return null

  // The same geometry schedule works for all feasible completions. Every
  // other route merges whole groups, so nonnegative weights cannot reduce
  // the peak or any sum of the k heaviest turns by choosing another route.
  const {root} = partition(strip.gaps)!
  const sums = Array<bigint>(weights.length+1).fill(0n)
  for (let i=0; i<weights.length; i++) sums[root[i+1]] += BigInt(weights[i])
  const loads = plan.moves.map(m => sums[m.at])
  const peak = loads.reduce((best, load) => load > best ? load : best, 0n)
  return {moves:plan.moves, peak, loads}
}
