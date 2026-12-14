// A motif may be repeated without changing any expected symbol. Refine
// its period by the odd part of observed strides to put all run lengths
// on one divisibility chain. Refuse an unbounded materialization.
import {auditWrites} from './strides.mjs'
import {foldWrites} from './strides-fold.mjs'

function gcd(a,b){while(b)[a,b]=[b,a%b];return a}
export function checkPattern(n,plan,motif,{strict=true,limit=1000000}={}){
  if(typeof motif!=='string'||!/^[MV]+$/.test(motif))throw new TypeError('invalid motif')
  const writes=foldWrites(plan,{strict})
  let period=BigInt(motif.length)
  for(const {step,count} of writes){
    if(count===1n)continue
    let odd=step
    while(odd%2n===0n)odd/=2n
    period=period/gcd(period,odd)*odd
  }
  if(period>BigInt(limit))throw new RangeError('refined period too large')
  const target=Array.from({length:Number(period)},(_,i)=>motif[i%motif.length]==='M'?1:-1)
  return auditWrites(n,writes,target)
}
