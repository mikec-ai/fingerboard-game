import { validateOrdered } from '../mixed/model.ts'
import { radii } from '../mixed/linear.ts'
import { frontier } from '../lab/windows.mjs'
import { losses } from './rank.mjs'

// Strict horizontal visibility. Report intervals [i,j+1] in increasing
// right boundary, innermost first on ties. Adjacent panels are leaves.
// An equal panel ends this search. Taller predecessors stay for later panels.
export function visible(gaps,visit) {
  const stack=new Int32Array(gaps.length)
  let top=0
  for (let j=0; j<gaps.length; j++) {
    while (top) {
      const i=stack[top-1]
      if (j>i+1) visit(i,j+1)
      if (gaps[i]>gaps[j]) break
      top--
      if (gaps[i]===gaps[j]) break
    }
    stack[top++]=j
  }
}

// Nodes own the marks strictly inside their boundaries. At a node the
// direct children partition those marks. Reflected children have matching
// sign classes. Zip the left classes in order of minimum position to
// right classes in decreasing order of maximum. Each comparison reduces
// the total class count by one. The middle child already reflects itself.
export function mixedIndex(strip,{counts=false,prices}={}) {
  validateOrdered(strip)
  const {gaps,signs}=strip, n=gaps.length
  const radius=radii(gaps), start=new Int32Array(n+1).fill(-1)
  const pin=new Int8Array(n)
  const nextMin=new Int32Array(n), nextMax=new Int32Array(n)
  const ends=new Int32Array(n)
  let top=0, last=0, blocked=-1, windows=0, joins=0, pairs=0
  for (let i=1; i<n; i++) pin[i]=signs[i-1]==='?' ? 0 : signs[i-1]==='M' ? 1 : -1

  const rank=counts || prices!==undefined ? losses(pin,prices) : null
  visible(gaps,(s,t)=>{
    windows++
    // Push new singleton leaves, then reduce the suffix of direct children.
    while (last<t-1) ends[++top]=++last
    let base=top
    while (ends[base-1]>s) base--
    if (s>blocked) {
      const h=(s+t)/2
      if (!Number.isInteger(h) || radius[h]<h-s-1) blocked=s
      else {
        pairs+=h-s-1
        for (let i=base,j=top; i<j && s>blocked; i++,j--) {
          let x=ends[i-1]+1, y=ends[j]
          while (x && y) {
            if (x+y!==2*h) throw Error('Classes do not reflect')
            joins++
            if (pin[x] && pin[y]) {
              if (pin[x]===pin[y] && t-s<12) { blocked=s; break }
            } else rank?.join(x,y,s,t)
            pin[x]=pin[x] || -pin[y]
            pin[y]=-pin[x]
            const a=nextMin[x], b=nextMax[y]
            // Retain left minima and right maxima. At each tail splice
            // in the neighboring list, stopping at the central child.
            if (!a) nextMin[x]=ends[i]+1
            if (!b) nextMax[y]=ends[j-1]
            x=a
            y=b
          }
          if (s>blocked && (x || y)) throw Error('Class counts differ')
        }
      }
      start[t]=blocked
    }
    ends[base]=t-1
    top=base
  })
  for (let r=1; r<=n; r++) start[r]=Math.max(start[r-1],start[r])
  const result=frontier(start)
  result.stats={windows,pairs,joins}
  rank?.finish(result)
  return result
}
