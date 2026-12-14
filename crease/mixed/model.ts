// Study 007. Boundary i separates gaps i-1 and i in the initial sheet.
// The longer side stays fixed, so surviving hinges retain their indices.
export type Strip = { readonly gaps: readonly number[], readonly signs: string }
export type OrderedStrip = { readonly gaps: readonly number[] | readonly bigint[], readonly signs: string }
export type Move = { at: number, left: boolean, sense: 'M' | 'V' }
export type Answer = { foldable: boolean, moves: Move[] }

export function validateShape(strip: OrderedStrip): void {
  if (typeof strip?.signs !== 'string' || /[^MV?]/.test(strip.signs))
    throw new TypeError('Expected M, V or ? at every hinge')
  if (!Array.isArray(strip.gaps) || strip.gaps.length !== strip.signs.length + 1)
    throw new RangeError('Expected one more gap than hinges')
}

export function validate(strip: Strip): void {
  validateShape(strip)
  let length = 0
  for (const gap of strip.gaps) {
    if (!Number.isSafeInteger(gap) || gap <= 0)
      throw new RangeError('Gaps must be positive safe integers')
    length += gap
    if (!Number.isSafeInteger(length)) throw new RangeError('Strip length exceeds safe integers')
  }
}

export function validateOrdered(strip: OrderedStrip): void {
  validateShape(strip)
  const { gaps } = strip
  // A mixed 1 and 1n would fail the strict equality test in radii().
  const kind = typeof gaps[0]
  for (const g of gaps) {
    if (typeof g !== kind || (typeof g !== 'bigint' && !Number.isSafeInteger(g)) || g <= 0)
      throw new RangeError('Expected positive widths, all safe integers or all bigints')
  }
}
