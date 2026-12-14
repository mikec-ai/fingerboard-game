import { baseline } from '../baseline.ts'
import { linear } from '../linear.ts'

// Execute both solvers, including index construction, on a separate strip.
// Operation counts are deterministic. Browser timings would mix in rendering.
const el = (id: string) => document.getElementById(id)!
const size = el('size') as HTMLInputElement
const uniform = el('uniform') as HTMLInputElement
function compare() {
  const n = 2 ** Number(size.value)
  const gaps = Array<number>(n+1).fill(1)
  if (!uniform.checked) gaps[0] = gaps[n] = 2
  const strip = {gaps, signs:'M'+'?'.repeat(n-2)+'V'}
  const a = {trials:0, comparisons:0}, b = {...a}
  const direct = baseline(strip,a)
  const indexed = linear(strip,b)
  if (direct.foldable !== indexed.foldable) throw Error('Unexpected disagreement')
  el('size-value').textContent = n.toLocaleString('en-US')+' marks'
  for (const [key,amount] of [['direct',a.comparisons], ['indexed',b.comparisons]] as const) {
    el(key).textContent = amount.toLocaleString('en-US')
    el(key+'-bar').style.width = (amount / Math.max(a.comparisons,b.comparisons)*100)+'%'
  }
  el('effect').textContent = uniform.checked
    ? 'Both finish. Direct search handles each end immediately. The index takes extra work to build and saves no gap comparisons.'
    : 'Both reject this strip. The direct scan repeats almost the same checks at each hinge. It compares gaps '+
      (a.comparisons/b.comparisons).toFixed(1)+' times as often as the indexed search.'
}
size.oninput = compare
uniform.onchange = compare
compare()
