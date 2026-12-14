// Standalone Study 012 audit. The Lean and browser runs are separate.
import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { within, shortest } from './search.mjs'
import { tightProgram } from './register.mjs'
import { sparse } from './sparse.mjs'
import { tightShapes } from './count.mjs'
import { optimum, verify } from '../review/oracle/vertex.mjs'
import { summary, ratio } from './bench/table.mjs'

const cwd=fileURLToPath(new URL('.',import.meta.url))
const run=(...args)=>execFileSync(process.execPath,args,{cwd,stdio:'inherit'})
const read=name=>readFileSync(cwd+name,'utf8')
assert.equal(tightShapes(15),2n)
assert.equal(tightShapes(31),2n)
assert.equal(tightShapes(62),4n)
assert.equal(sparse(2**30,[[1,'M'],[3,'M']]).found,false)
for(const [signs,widths] of [['M????VM'],['M?M'],['M?V'],['MMMMVVVM'],['MMMM'],
    ['MVMV',[2,1,2,1,2]],['MVMV',[1,2,3,2,1]],['???',[1,1,2,1]]]){
  const gaps=widths??Array(signs.length+1).fill(1)
  const x={gaps,signs}, k=Math.ceil(Math.log2(gaps.length))
  const best=optimum(x)
  assert.equal(shortest(x,{fallback:false}).turns,best)
  for(const a of [within(x,k),tightProgram(x)]){
    assert.equal(a.found,best<=k)
    if(a.found) verify(x,a.moves)
  }
}
console.log('Study 012 smoke checks passed including a failed midpoint and a non-contiguous signing.')

if(!process.argv.includes('--quick')){
  run('--test','count.test.mjs','search.test.mjs','register.test.mjs','alignment.test.mjs','sparse.test.mjs')
  for(const audit of ['explore','pins','bench']) run(audit+'/check.mjs')
  const tex=read('paper.tex')
  const first=JSON.parse(read('bench/measurements.json')).rows
  const follow=JSON.parse(read('bench/scale.json')).rows
  for(const group of ['primary','distributed','scale','control','extended']){
    const rows=(group==='extended'?follow:first).filter(r=>r.group===group)
    const n=rows.map(r=>r.n), lo=Math.min(...n), hi=Math.max(...n)
    const size=lo===hi?lo:lo+(group==='scale'?', ':'--')+hi
    const s=summary(rows,group)
    const name=({primary:'Primary',distributed:'Distributed',scale:'Scale',
      control:'Controls',extended:'Follow-up'})[group]
    const values=['previous','plain'].map(m=>summary(rows,group,m).geometricMean?.toFixed(2)??'---')
    const line=[name,size,s.completed+'/'+s.count,...values].join(' & ')
    assert.ok(tex.includes(line),'Missing paper row '+line)
    if(group==='extended'||group==='primary'){
      const ratios=rows.map(r=>ratio(r))
      for(const bound of [Math.min(...ratios),Math.max(...ratios)])
        assert.ok(tex.includes(bound.toFixed(2)+'\\times'))
    }
  }
  console.log('Study 012 verified both timing archives and all five comparison rows in the paper.')
}
