import { readFileSync } from 'node:fs'
import { sizes } from './corpus.mjs'
import { comparison, spread } from './protocol.mjs'

const fmt = samples => spread(samples).map(x=>x.toFixed(5)).join(' / ')
export function table({rows}) {
  const out = ['# Study 011 · Measured cut workloads','',
    'Times are milliseconds per complete batch, including one index build for the indexed method. Each timing cell is the lower quartile / median / upper quartile of seven samples. Build alone is measured separately. A sustained win is the first tested prefix for which the index beats all comparators there and at every larger tested prefix. A dash means no such prefix. Ratios above one favor indexing.','',
    '| Strip | Cuts | Task | Build alone | Peak MiB | First sustained win | Best reference / index at 1,024 |',
    '| --- | --- | --- | ---: | ---: | ---: | ---: |']
  for (const [i,r] of comparison(rows).entries()) {
    const {peakKiB,build} = rows[i]
    out.push(`| ${r.name} | ${r.range} | ${r.objective} | ${fmt(build)} | ${(peakKiB/1024).toFixed(1)} | ${r.first ?? '—'} | ${r.ratios.at(-1).toFixed(2)} |`)
  }
  for (const row of rows) {
    out.push('',`## ${row.name} · ${row.range} · ${row.objective}`,'',
      '| Queries | Panels queried | Feasible | Fresh | Guard | Index |',
      '| ---: | ---: | ---: | ---: | ---: | ---: |')
    for (const [i,q] of sizes.entries()) {
      const {totalWidth,successes} = row.prefixes[i]
      const {fresh,guard,index} = row.samples[i]
      out.push(`| ${q} | ${totalWidth} | ${successes} | ${fmt(fresh)} | ${guard ? fmt(guard) : '—'} | ${fmt(index)} |`)
    }
  }
  return out.join('\n')+'\n'
}
if (import.meta.main)
  process.stdout.write(table(JSON.parse(readFileSync(process.argv[2],'utf8'))))
