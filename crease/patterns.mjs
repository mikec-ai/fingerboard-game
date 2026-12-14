// Input order is part of the frozen census. Share only the input stream,
// never the choice of legal folds or the resulting costs.
function checkLength(n) {
  if (!Number.isInteger(n) || n < 1 || n > 64) throw new RangeError('Expected 1–64 bends')
}

export function* patternsOfLength(n) {
  checkLength(n)
  function* visit(prefix) {
    if (prefix.length === n) yield prefix
    else {
      yield* visit(prefix + 'M')
      yield* visit(prefix + 'V')
    }
  }
  yield* visit('')
}

export function* patternsThrough(max) {
  checkLength(max)
  for (let n = 1; n <= max; n++) yield* patternsOfLength(n)
}
