// Keep the measured table tied to the same unrounded archive as the UI.
import { readFileSync } from 'node:fs'

const names={equal:'Uniform',nested:'Nested',repaired:'Repaired',blocked:'Long blocker',islands:'Islands',short:'Short blockers'}
export function table(archive) {
  return archive.rows.map(({n,family,baseline,adaptive,mixed},i)=>{
    const ms=[baseline,adaptive,mixed].map(m=>m.median)
    const speed=Math.min(ms[0],ms[1])/ms[2]
    const cells=[names[family],n,...ms.map(t=>t.toFixed(3)),speed.toFixed(2)]
    return (i && n!==archive.rows[i-1].n ? '\\midrule\n' : '')+cells.join(' & ')+' \\\\\n'
  }).join('')
}
if (import.meta.main) process.stdout.write(table(JSON.parse(readFileSync(new URL('timings.json',import.meta.url)))))
