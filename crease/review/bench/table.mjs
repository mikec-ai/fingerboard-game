import {readFileSync} from 'node:fs'
import {names} from './methods.mjs'

const number=x=>Number(x.toPrecision(3)).toString()

export function report({rows}) {
  const lines=[
    '# Study 011 · Complete paired measurements','',
    'Seed A is 0x50692a0c and B is 0xc9a7d435. N counts marks. Each time is the median and [minimum, maximum] of seven complete calls in milliseconds. Best uses unrounded medians. All methods share the exact same fast path on certificate hits, so these have no winner.','',
    '| N | Family | Seed | Turns | Quadratic | Threshold | Multiscale | Best or proof |',
    '| --- | --- | --- | --- | --- | --- | --- | --- |'
  ]
  const prefix=r=>[r.n,r.family,r.seed===0x50692a0c?'A':'B']
  const add=cells=>lines.push('| '+cells.join(' | ')+' |')
  const range=({median,min,max})=>number(median)+' ['+number(min)+', '+number(max)+']'
  for (const row of rows) {
    const best=Math.min(...names.map(name=>row[name].summary.ms.median))
    const label=row.quadratic.proof ?? names.filter(name=>row[name].summary.ms.median===best).join(' + ')
    add([...prefix(row),row.quadratic.turns,...names.map(name=>range(row[name].summary.ms)),label])
  }
  lines.push('','## Cost after the probe and memory','',
    'Each triple follows quadratic / threshold / multiscale order. Probe and fallback times are separate medians in milliseconds. A dash indicates that the solver was bypassed. Peak RSS in MiB covers the whole worker process, including the warmup and replay.','',
    '| N | Family | Seed | Probe | Fallback | Peak RSS |',
    '| --- | --- | --- | --- | --- | --- |')
  for (const row of rows) {
    const triple=metric=>names.map(name=>number(metric(row[name]))).join(' / ')
    add([...prefix(row),triple(s=>s.summary.probe.median),row.quadratic.proof?'—':triple(s=>s.summary.fallback.median),
      triple(s=>s.peakKiB/1024)])
  }
  return lines.join('\n')+'\n'
}

if (import.meta.main) process.stdout.write(report(JSON.parse(readFileSync(new URL('timings.json',import.meta.url)))))
