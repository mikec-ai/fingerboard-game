// Reverse checkpoint traversal. Level l needs a checkpoint for 2^(l−2).
// The caller initially has just slot 1, representing 1. At every callback
// the occupied slots form a stack with strictly increasing exponents.

function radix(m) {
  if (!Number.isSafeInteger(m) || m<2) throw new RangeError('expected at least two levels')
  // Use integer products at perfect fifth powers.
  let b=1
  while (b*b*b*b*b<m-1) b++
  return b
}

export function slotCount(m) {
  return 1+5*(radix(m)-1)
}

export function slots(m, {create, halve, drop}) {
  const b=radix(m)

  // Entry: top is the exponent lo. Exit: that slot and every new
  // one has been popped. Lower slots are never moved or overwritten.
  function visit(lo, hi, top) {
    if (hi-lo===1) {
      halve(top,lo+2)
      drop(top)
      return
    }

    // Prepare all child starts from left to right, always doubling
    // from the most recent. Visit right to left to reuse their slots.
    const width=Math.ceil((hi-lo)/b)
    const count=Math.ceil((hi-lo)/width)
    for (let i=1; i<count; i++) {
      const start=lo+i*width
      create(top+i-1,top+i,start-width,start)
    }
    for (let i=count-1; i>=0; i--) {
      const start=lo+i*width
      visit(start,Math.min(hi,start+width),top+i)
    }
  }
  visit(0,m-1,1)
}
