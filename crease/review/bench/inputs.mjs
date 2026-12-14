// Frozen before invoking the methods. No solver or selector dependencies.
import { createHash } from 'node:crypto'

export const sizes=[383,1535,6143] // M/V marks, one more panel
export const seeds=[0x50692a0c,0xc9a7d435]
const families=['iid','bursts','motif','blocks','halves','scar']
const flip = x=>x==='M'?'V':'M'
const sha = data=>createHash('sha256').update(data).digest()

export function input(family,n,seed) {
  // Scar and halves deliberately form one related pair. All other streams
  // are domain separated, even across sizes, so no row is a prefix by design.
  const source=family==='scar'?'halves':family
  let state=sha(JSON.stringify([source,n,seed])).readUInt32LE()
  function draw(k) {
    state=(Math.imul(1664525,state)+1013904223)>>>0
    return Math.floor(state/2**32*k)
  }
  const sign=()=>draw(2)?'V':'M'
  if (family==='bursts') {
    let x=sign()
    return Array.from({length:n},()=>draw(24)?x:(x=flip(x))).join('')
  }
  if (family==='motif') {
    const motif=Array.from({length:17+draw(16)},sign).join('')
    return motif.repeat(Math.ceil(n/motif.length)).slice(0,n)
  }
  const word=Array.from({length:n},sign)
  function reflect(l,r) {
    const h=(l+r)>>1
    for (let d=1;d<h-l;d++) word[h-d-1]=flip(word[h+d-1])
    return h
  }
  if (family==='blocks') {
    for (let l=0;l<n;) {
      const r=Math.min(n+1,l+2**(4+draw(5)))
      reflect(l,r)
      l=r
    }
  } else if (source==='halves') {
    // Build the suffix before mirroring it onto the discarded prefix.
    const starts=[]
    for (let l=0;l<n;l=(l+n+1)>>1) starts.push(l)
    for (const l of starts.reverse()) reflect(l,n+1)
    if (family==='scar') {
      const i=draw(Math.floor(n/4))
      word[i]=flip(word[i])
    }
  } else if (source!=='iid') throw Error('Unknown family')
  return word.join('')
}

export function corpus() {
  return sizes.flatMap(n=>seeds.flatMap(seed=>families.map(family=>
    ({n,seed,family,word:input(family,n,seed)}))))
}

export const digest = data=>sha(data).toString('hex')
export const fingerprint = rows=>digest(rows.map(({family,n,seed,word})=>
  JSON.stringify([family,n,seed,word])+'\n').join(''))
