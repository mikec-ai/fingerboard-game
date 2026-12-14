import { ordinal } from './ordinal.ts'
import type { OrderedStrip } from './model.ts'

// A geometry compiles into disjoint trees of opposite-sign constraints.
// Counts are over completed M/V assignments, regardless of route multiplicity.
// Expose log2(count), or null for zero. Materializing the integer can cost n bits.
export function assignments(gaps: OrderedStrip['gaps']) {
  const n = gaps.length - 1
  const plan = ordinal({ gaps, signs: '?'.repeat(Math.max(0,n)) })
  const parent = new Array<number>(n+1)
  const order: number[] = []
  let lo = 0, hi = n+1
  for (const {at, left} of plan.moves) {
    parent[at] = at
    const step = left ? 1 : -1
    const k = left ? at-lo : hi-at
    for (let d = 1; d < k; d++) {
      const child = at-step*d
      parent[child] = at+step*d
      order.push(child)
    }
    if (left) lo = at
    else hi = at
  }

  // Parents retire strictly later. Flatten the forest without path searches.
  const parity = new Uint8Array(n+1)
  if (plan.foldable) for (const child of order.reverse()) {
    const p = parent[child]
    parity[child] = 1 ^ parity[p]
    parent[child] = parent[p]
  }

  const signs = Array<string>(n+1).fill('?')
  const pins = [Array<number>(n+1).fill(0), Array<number>(n+1).fill(0)]
  let free = plan.moves.length
  let conflicts = 0
  function adjust(i: number, sign: string, delta: number) {
    if (sign === '?') return
    const root = parent[i]
    const vote = Number(sign === 'V') ^ parity[i]
    const count = pins[vote][root] += delta
    // Only the first or last pin of this color changes the root's status.
    if (count !== (delta === 1 ? 1 : 0)) return
    if (pins[1-vote][root]) conflicts += delta
    else free -= delta
  }
  function set(i: number, sign: string) {
    if (!Number.isInteger(i) || i < 1 || i > n || !['M','V','?'].includes(sign))
      throw new RangeError('Expected an original hinge index and M, V or ?')
    if (!plan.foldable || signs[i] === sign) return
    adjust(i, signs[i], -1)
    adjust(i, sign, 1)
    signs[i] = sign
  }
  const exponent = () => plan.foldable && !conflicts ? free : null
  // For a feasible target extending the current pins, revealing these
  // additional marks suffices and is minimal. Listing roots costs O(n).
  function minimumPins(): number[] | null {
    if (exponent() === null) return null
    return plan.moves.map(m => m.at).filter(h => !pins[0][h] && !pins[1][h])
  }
  return { set, exponent, minimumPins }
}
