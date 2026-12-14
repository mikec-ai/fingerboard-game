// Rebuild the table in note.tex, counting every actual turn in a plan.
import {rays} from './rays.mjs'
import {sweep} from './sweep.mjs'
import {pebble} from './pebble.mjs'
import {grid} from './grid.mjs'
import {pleat} from './pleat.mjs'
console.log('j,Tj,Rays,Sweep,Pebble,Grid,Crimp')
for(const j of [5,8,10,14,20,30,50]){
  const costs=[rays,sweep,pebble,grid,pleat].map(make=>
    make(2**j-1).reduce((s,p)=>s+p.length,0))
  console.log([j,j*(j+1)/2,...costs].join(','))
}
