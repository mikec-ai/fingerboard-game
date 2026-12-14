// Inputs are generated without importing any planner. Seeds and workload
// prefixes are shared across methods. No rejected or retried strips.
import { createHash } from 'node:crypto'
export const n = 1024
export const sizes = [1,4,16,64,256,1024]
export const repetitions = [32,16,8,4,2,1]
export const rounds = 7
export const methods = {
  decision: ['fresh','guard','index'],
  summary: ['fresh','index']
}
function rng(x) {
  return k => {
    x ^= x<<13
    x ^= x>>>17
    x ^= x<<5
    return Math.floor((x>>>0) / 2**32 * k)
  }
}
function* queries(wide) {
  const draw = rng(wide ? 0xcdab8529 : 0x6b80b7e1)
  const seen = new Set()
  while (seen.size<sizes.at(-1)) {
    const width = wide ? 256+draw(513) : 2+draw(15)
    const l = draw(n-width+1), key = l*n + width
    if (seen.has(key)) continue
    seen.add(key)
    yield [l,l+width]
  }
}
export function corpus() {
  const g = rng(0x5757041d), p = rng(0x17caed82), c = rng(0x7934bc16)
  const prices = Array.from({length:n-1},()=>[c(11),c(11)])
  const gaps = Array.from({length:n},(_,i)=>{
    const j = i + i%2
    return j ? 31-Math.clz32(j & -j) : Math.log2(n)
  })
  const labels = Array.from({length:n-1},(_,j)=>{
    const i = j+1
    return p(3) ? '?' : (i/(i & -i))%4===1 ? 'M' : 'V'
  })
  const conflict = labels.slice()
  for (const start of [256,768]) {
    conflict[start] = 'M'
    conflict[start+64] = 'V'
  }
  const parents = {
    nested:{gaps,signs:labels.join('')},
    punctured:{gaps,signs:conflict.join('')},
    scatter:{
      gaps:Array.from({length:n},()=>1+g(8)),
      signs:Array.from({length:n-1},()=>'??MV'[p(4)]).join('')
    }
  }
  const jobs = []
  for (const [name,strip] of Object.entries(parents)) {
    for (const range of ['local','wide']) {
      jobs.push({name,range,strip,prices,cuts:[...queries(range==='wide')]})
    }
  }
  return jobs
}
export const digest = value => createHash('sha256').update(JSON.stringify(value)).digest('hex')
export const fingerprint = () => digest({n,sizes,repetitions,rounds,methods,jobs:corpus()})
if (import.meta.main) console.log(fingerprint())
