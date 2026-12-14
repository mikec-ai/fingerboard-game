import { ordinal } from './ordinal.ts'
import type { OrderedStrip } from './model.ts'

// A geometry compiles into disjoint trees of opposite-sign constraints.
// root[i] names the turn on which i bends. Its sign is the root sign XOR
// parity[i]. Mark indices are one-based and roots are listed in turn order.
export function partition(gaps: OrderedStrip['gaps']) {
  const n = gaps.length - 1
  const plan = ordinal({ gaps, signs: '?'.repeat(Math.max(0,n)) })
  if (!plan.foldable) return null
  const parent = new Array<number>(n+1).fill(0)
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
  for (const child of order.reverse()) {
    const p = parent[child]
    parity[child] = 1 ^ parity[p]
    parent[child] = parent[p]
  }

  return { root: parent, parity, roots: plan.moves.map(m => m.at) }
}
