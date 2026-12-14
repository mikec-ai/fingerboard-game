// Print Codex's emitted all-M program, one phase per line: hinges (comma) space senses.
import {compile} from '/Users/collier/projects/fingerboard-game-codex/crease/strict/compile.mjs'
const n=Number(process.argv[2]), motif=process.argv[3]??'M'
let buf=[]
for(const p of compile(n,motif,{policy:'order'})){
  if(p.some(t=>t.left!==true))throw new Error('non-left turn')
  buf.push(p.map(t=>t.h).join(',')+' '+p.map(t=>t.sense).join(''))
  if(buf.length>=4096){process.stdout.write(buf.join('\n')+'\n');buf=[]}
}
if(buf.length)process.stdout.write(buf.join('\n')+'\n')
