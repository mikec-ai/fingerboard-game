// Recreate the paper table from the same measurements as the viewer.
import {readFileSync} from 'node:fs'

export function table(archive) {
  const labels={equal:'Equal',random:'Random',alternating:'Alternating',
    fibonacci:'Fibonacci',paperfold:'Paperfold'}
  const format=n=>n.toLocaleString('en-US')
  const rows=archive.rows.map(({family,n,quadratic:q,sparse:s,dyadic:d})=>
    [labels[family],format(n),format(q.turns),...[q,s,d].map(m=>m.median.toFixed(3)),
      (q.median/s.median).toFixed(1),(q.median/d.median).toFixed(1)].join(' & ')+' '+String.raw`\\`)
  return rows.map((row,i)=>i && i%5===0 ? '\\midrule\n'+row : row).join('\n')+'\n'
}
if (import.meta.main)
  process.stdout.write(table(JSON.parse(readFileSync(new URL('timings.json',import.meta.url)))))
