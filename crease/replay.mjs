// Independent of interval search. Each original vertex keeps its current position.
// A straight vertex on the hinge gets the world bend, inverted if facing down.
export function replay(pattern, moves) {
  if (!/^[MV]{1,64}$/.test(pattern)) throw Error('Invalid strip')
  let x = Array.from({length:pattern.length+2}, (_,i)=>i)
  const frames = [{x, made:[]}]
  for (const {at,left,sense} of moves) {
    if (!Number.isInteger(at) || typeof left !== 'boolean' ||
        !['M','V'].includes(sense) || at <= Math.min(...x) || at >= Math.max(...x))
      throw Error('Invalid hinge')
    const made = []
    for (let i=1; i<x.length-1; i++) {
      if (x[i] !== at || x[i-1] === x[i+1]) continue
      const forward = x[i-1] < at
      if (forward !== (pattern[i-1] === sense)) throw Error('Wrong bend')
      made.push(i)
    }
    if (!made.length) throw Error('No new crease')
    x = x.map(p => (left ? p < at : p > at) ? 2*at-p : p)
    frames.push({x,made})
  }
  if (frames.flatMap(f=>f.made).length !== pattern.length ||
      Math.max(...x)-Math.min(...x)!==1) throw Error('Unfinished strip')
  return frames
}
