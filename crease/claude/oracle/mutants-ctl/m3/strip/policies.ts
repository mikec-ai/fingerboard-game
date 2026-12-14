// Choices are in decreasing order of overlap, leftmost hinge first on ties.
// A policy restricts the alternatives at EVERY interval. The search minimizes
// total moves over the retained alternatives, preserving order on equal costs.
export type Choice = Readonly<{ at: number, overlap: number }>
export type Policy = (choices: readonly Choice[]) => readonly Choice[]

export const unrestricted: Policy = choices => choices
export const leftmostLargest: Policy = choices => choices.slice(0, 1)
export const largest: Policy = choices =>
  choices.filter(c => c.overlap === choices[0].overlap)
