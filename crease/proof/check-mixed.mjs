import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'
import { fits, radii } from '../mixed/linear.ts'

const cwd = fileURLToPath(new URL('.', import.meta.url))
function check(args, expected) {
  const lines = execFileSync(process.env.LEAN ?? 'lean', args, {cwd,encoding:'utf8'}).trim().split('\n')
  for (const name of expected) {
    const line = lines.shift()
    assert.ok(line.startsWith("'Crease."+name+"' "))
    assert.match(line, / (does not depend on any axioms|depends on axioms: \[propext, (Classical.choice, )?Quot.sound\])$/)
    console.log(line)
  }
  return lines
}
assert.deepEqual(check(['Scan.lean'],['Scan.scan_bound']),[])
const lines = check(['--run','Gap.lean'],
  ['lookup','seed','center','preprocess','persists','query_correct'].map(t => 'Gap.'+t))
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
