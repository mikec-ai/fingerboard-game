// A1 viable left openings. Signs and hinge positions in the proof are 1-based.
// A hinge h needs room for h panels on each side. Its h-1 mirrored sign
// pairs must be opposite. Deliberately independent of the planner's cache.
export function leftSizes(pattern) {
  const sizes = []
  for (let h = 1; 2*h <= pattern.length + 1; h++) {
    let d = 1
    while (d < h && pattern[h-1-d] !== pattern[h-1+d]) d++
    if (d === h) sizes.push(h)
  }
  return sizes
}

// Saturate c >= a+b with the Fibonacci sizes 1,2,3,5,8,... . A new
// center c=a+b needs signs through 2c-1. Existing pairs c±d, 0<d<b-a,
// reflect about b onto (b-a)∓d, opposite by the earlier hinge b-a.
// Fill the missing suffix by reflection, then take the desired prefix.
export function tightPattern(length) {
  if (!Number.isSafeInteger(length) || length < 1 || length > 64)
    throw new RangeError('Expected 1–64 bends')
  let pattern = 'MMVVV'
  let a = 2, b = 3
  while (pattern.length < length) {
    const c = a + b
    for (let j = pattern.length + 1; j < 2*c; j++)
      pattern += pattern[2*c-j-1] === 'M' ? 'V' : 'M'
    a = b
    b = c
  }
  return pattern.slice(0, length)
}

export function measureSpacing() {
  const maxBends = 16
  let patterns = 0, triples = 0, equalities = 0
  for (let n = 1; n <= maxBends; n++) {
    for (let mask = 0; mask < 2**n; mask++) {
      const pattern = mask.toString(2).padStart(n, '0').replaceAll('0','M').replaceAll('1','V')
      patterns++
      const sizes = leftSizes(pattern)
      // Count every triple, including nonconsecutive sizes. If y=c-b<a,
      // reflecting a+y in a, b and c visits a-y, c+(b-a), then a+y.
      // Three required sign inversions cannot return the original sign.
      for (let i = 0; i < sizes.length; i++)
        for (let j = i+1; j < sizes.length; j++)
          for (let k = j+1; k < sizes.length; k++) {
            const a = sizes[i], b = sizes[j], c = sizes[k]
            if (c < a+b) throw Error(`Spacing violated on ${pattern} at ${a},${b},${c}`)
            triples++
            if (c === a+b) equalities++
          }
    }
  }
  return { maxBends, patterns, triples, equalities }
}

if (import.meta.main) console.log(JSON.stringify(measureSpacing(), null, 2))
