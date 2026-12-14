// Optional stress run. Numbers for comparison were produced by Fable's
// separate symbolic checker at 9eb6506 in grid-referee/out-wide2.txt.
import assert from 'node:assert/strict'
import {grid,gridProgram} from './grid.mjs'
import {auditGridStream} from './grid-stream-audit.mjs'
const expected=new Map([
  [40,[93073404,16169745,'5867913024821','2933948427538']],
  [44,[114164741,19041968,'88301182647690','44150581802861']],
  [47,[126454127,21149274,'715627920473614','357813949662170']],
  [50,[139212613,23219957,'5821515816780425','2910757896780234']],
])
const exponents=process.argv.slice(2).map(Number)
for(const a of exponents.length?exponents:[50]){
  if(!Number.isInteger(a)||a<1||a>50)throw new RangeError('expected an exponent from 1 through 50')
  const n=2**a-1
  const start=performance.now()
  // Exercise the original failing call for very large plans.
  const p=a>=40?grid(n,{wide:true}):gridProgram(n,{wide:true})
  const built=performance.now()
  const result=auditGridStream(n,p.backwards())
  const {cost,phases,writes,wrong}=result
  assert.equal(cost,p.cost)
  assert.equal(phases,p.length)
  if(expected.has(a))assert.deepEqual([cost,phases,writes,wrong],expected.get(a))
  if(a===20)assert.equal(cost,1394005)
  if(a===22)assert.equal(cost,3081736)
  if(a>=44)assert.ok(p.singles>2**24)
  console.log(JSON.stringify({a,n,singles:p.singles,...result,buildMs:built-start,
    auditMs:performance.now()-built,peakKiB:process.resourceUsage().maxRSS}))
}
