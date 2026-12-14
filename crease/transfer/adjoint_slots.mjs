// Consume the original Study 014 traversal, preserving its callback order.
import {slots} from '../construction/slots.mjs'

const traversal=process.argv[3]==='--binomial'
  ? (await import('./adjoint_binomial.mjs')).binomialSlots
  : slots
const trace=[]
traversal(Number(process.argv[2])+1,{
  create(from,to,lo,hi){ trace.push(['create',from,to,lo,hi]) },
  halve(slot,l){ trace.push(['halve',slot,l]) },
  drop(slot){ trace.push(['drop',slot]) }
})
console.log(JSON.stringify(trace))
