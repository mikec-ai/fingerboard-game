import type { Move } from './program.ts'

// The shorter side turns onto the longer. At overlap k, exactly k-1
// pairs of interior creases must be opposites. Cache each hinge's limit.
export function mirrorLimits(pattern: string) {
  const limit = [0]
  for (let at = 1; at <= pattern.length; at++) {
    let k = 1
    while (at > k && at + k <= pattern.length &&
           pattern[at - 1 - k] !== pattern[at - 1 + k]) k++
    limit.push(k)
  }
  return limit
}

// Use the same coordinate convention in both interval planners.
export function turn(pattern: string, lo: number, hi: number, at: number): Move {
  return { at, left: at - lo <= hi - at, sense: pattern[at - 1] as Move['sense'] }
}
