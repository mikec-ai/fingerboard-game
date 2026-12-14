import { readFileSync } from 'node:fs'
import { methods } from './corpus.mjs'
import { spread } from './protocol.mjs'

const groups=['primary','distributed','scale','control']
const median=r=>spread(r.ms)[1]

export function ratio(row,method='previous') {
  return row[method].status==='ok' && row.rollback.status==='ok'
    ? median(row[method])/median(row.rollback) : null
}

export function summary(rows,group,method='previous') {
  const selected=rows.filter(r=>r.group===group)
  const ratios=selected.map(r=>ratio(r,method))
  const valid=ratios.filter(x=>x!==null)
  const mean=valid.length===selected.length ?
    Math.exp(valid.reduce((a,b)=>a+Math.log(b),0)/valid.length) : null
  return {group,method,count:selected.length,completed:valid.length,
    wins:valid.filter(x=>x>1).length,losses:valid.filter(x=>x<1).length,
    ties:valid.filter(x=>x===1).length,geometricMean:mean}
}

const factor=x=>x===null ? '—' : x.toFixed(2)+'×'
const times=r=>r.status==='ok' ? spread(r.ms).map(x=>x.toFixed(5)).join(' / ') : r.status
const memory=r=>r.status==='ok' ? (r.peakKiB/1024).toFixed(1) : '—'

export function table({rows}) {
  const extended=rows[0].group==='extended'
  const out=[extended?'# Study 012 · Follow-up at seven turns':'# Study 012 · Planted budgets and controls','',
    'A ratio above one favors rollback. Each comparison uses the median total time for one solve and original-vertex replay. The aggregate is the geometric mean of ratios across the complete named group. A missing pair suppresses its aggregate. Only the primary group versus previous tests the 100× target.','',
    '| Group | Reference | Completed | Wins | Losses | Ties | Ratio |',
    '| --- | --- | ---: | ---: | ---: | ---: | ---: |']
  for(const g of extended?['extended']:groups) for(const m of ['previous','plain']) {
    const s=summary(rows,g,m)
    out.push(`| ${g} | ${m} | ${s.completed}/${s.count} | ${s.wins} | ${s.losses} | ${s.ties} | ${factor(s.geometricMean)} |`)
  }
  out.push('','## Which probes settled the problem?','',
    extended?'Every method now pays for both power-of-two probes first. Neither that test nor the previous common probes settle any of these six cases. The rows were declared after seeing the first benchmark.':'The timed probe column shows the common shortcuts applied first. The separate power probe peels to a power of two then halves, in either consistent direction. That probe is outside timing. A dash under turns denotes a proven rejection.','',
    '| Case | Panels | Pins | Turns | Timed probe | Power probe | Previous / rollback | Plain / rollback |',
    '| --- | ---: | ---: | ---: | --- | --- | ---: | ---: |')
  for(const r of rows) {
    out.push(`| ${r.id} | ${r.n} | ${r.pins} | ${r.turns??'—'} | ${r.probe??'—'} | ${r.power?'yes':'—'} | ${factor(ratio(r))} | ${factor(ratio(r,'plain'))} |`)
  }
  out.push('','## Total milliseconds per request','',
    'Timing cells show lower quartile / median / upper quartile. The last column shows peak process MiB in method order, including warmup.','',
    '| Case | Previous | Plain | Rollback | Peak MiB |',
    '| --- | ---: | ---: | ---: | ---: |')
  for(const r of rows)
    out.push(`| ${r.id} | ${methods.map(m=>times(r[m])).join(' | ')} | ${methods.map(m=>memory(r[m])).join(' / ')} |`)
  return out.join('\n')+'\n'
}

if(import.meta.main) process.stdout.write(table(JSON.parse(readFileSync(process.argv[2],'utf8'))))
