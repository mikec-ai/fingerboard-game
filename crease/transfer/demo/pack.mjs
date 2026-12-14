// Refresh portable copies using current checked-in model and displayed data.
import {readFileSync,writeFileSync} from 'node:fs'
import {execFileSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
const here=name=>new URL(name,import.meta.url)
const read=name=>readFileSync(here(name),'utf8')
function replace(html,id,tag,body){
  const re=new RegExp('(<'+tag+' id="'+id+'"[^>]*>)[^]*?(</'+tag+'>)')
  if(!re.test(html)||body.includes('</'+tag))throw Error('Invalid embedded '+id)
  return html.replace(re,(_,open,end)=>open+'\n'+body.trim()+'\n'+end)
}
const theme=read('theme.css')
const science=which=>replace(read(which+'.html'),'theme','style',theme)
const chosen=process.argv[2]
if(!chosen||chosen==='strides'){
  const library=read('../strides.mjs').replace(/^export /gm,'')
  const html=replace(science('strides'),'audit','script',library)
  writeFileSync(here('strides.html'),html)
}
if(!chosen||chosen==='adjoint'){
  const solve=(args=[])=>JSON.parse(execFileSync('python3',[fileURLToPath(here('../adjoint.py')),'--demo','32',...args],{encoding:'utf8'}))
  const demo=solve()
  demo.budgets={}
  for(const k of [2,3,4,8]){
    const variant=solve(['--budget',String(k)])
    if(JSON.stringify(demo.states)!==JSON.stringify(variant.states))throw Error('Different strip')
    demo.budgets[k]=variant.methods.binomial
  }
  const html=replace(science('adjoint'),'experiment','script',JSON.stringify(demo))
  writeFileSync(here('adjoint.html'),html)
}
