// Route the adjoint's equal-capacity binomial controller back to the
// unmodified Study 014 callback contract. Count the working top slot
// separately from saved checkpoints. Keep the original physical slot IDs.
import {slots as foldingSlots} from '../construction/slots.mjs'
export {slotCount} from '../construction/slots.mjs'
export {binomialSlots as slots}

function choose(n, k) {
  if (k>n) return 0n
  let value=1n
  for (let i=1; i<=Math.min(k,n-k); i++) {
    value=value*BigInt(n+1-i)/BigInt(i)
  }
  return value
}

function leftLength(n,b) {
  if (b>=n-1) return 1
  if (b===1) return n-1
  let t=2
  while (choose(b+t,b)<BigInt(n)) t++
  // The upper child's capacity can exceed Number's exact range.
  const lower=choose(b+t-2,b), needed=BigInt(n)-choose(b+t-1,b-1)
  return Number(lower>needed ? lower : needed)
}

export function binomialSlots(m, {create,halve,drop}) {
  // Match the attained capacity, even on incomplete fifth powers.
  let capacity=0
  foldingSlots(m,{
    create(){},
    halve(slot){capacity=Math.max(capacity,slot-1)},
    drop(){}
  })
  const work=[{lo:0,n:m-1,slot:1}]
  while (work.length) {
    const {lo,n,slot}=work.pop()
    if (n===1) {
      halve(slot,lo+2)
      drop(slot)
      continue
    }
    const k=leftLength(n,capacity+1-slot)
    create(slot,slot+1,lo,lo+k)
    work.push({lo,n:k,slot},{lo:lo+k,n:n-k,slot:slot+1})
  }
}
