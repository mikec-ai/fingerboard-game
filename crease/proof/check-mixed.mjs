import assert from 'node:assert/strict'
import { fits, radii } from '../mixed/linear.ts'
import { fixtures } from './check-modules.mjs'

const lines = fixtures({
  Scan: ['Scan.scan_bound'],
  Gap: ['lookup','seed','center','preprocess','persists','query_correct'].map(t => 'Gap.'+t),
  Index: ['Gap.index_exact','Gap.comparison_bound'],
}, 'GapFixtures')
let row = 0
for (let n=2; n<=7; n++) {
  for (let code=0; code<3**n; code++) {
    const g = Array.from({length:n}, (_,i) => 1+Math.floor(code/3**i)%3)
    const rs = radii(g)
    for (let h=1; h<n; h++) {
      let mask = 0
      for (let k=1; k<n; k++) {
        if (k<=h && fits(g,rs,h,true,k,n-h)) mask += 2**(2*k)
        if (k<=n-h && fits(g,rs,h,false,k,h)) mask += 2**(2*k+1)
      }
      assert.equal(lines[row++], rs[h]+','+mask, JSON.stringify({g,h}))
    }
  }
}
assert.equal(lines.length,row)
console.log('Lean and TypeScript agree on', row, 'radii and directional query masks.')
