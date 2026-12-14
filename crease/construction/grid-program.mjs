// Keep the original order of edge repairs without a giant insertion-ordered
// Set. Bulk repairs on the S grid have the form 2^k times small or nearby
// consecutive odd numbers. Store one bit per odd part in each occupied
// page, independently for each k. Any integer site in 1..2^50 works.
import {centers} from './rays.mjs'
import {retarget} from './sweep.mjs'

function siteIndex(){
  const pages=new Map()
  return x=>{
    // Isolate the lowest bit in the low or high word. JavaScript binary
    // operators act on signed 32-bit words, Math.clz32 reads them unsigned.
    const low=x|0, word=low || (x/2**32)|0
    const k=(low?31:63)-Math.clz32(word & -word)
    const i=(x/2**k-1)/2
    const id=Math.floor(i/4096)*64+k
    let page=pages.get(id)
    if(!page)pages.set(id,page=new Uint32Array(128))
    const j=(i>>>5)&127, bit=1<<(i&31)
    if(page[j]&bit)return false
    page[j]|=bit
    return true
  }
}

// The same paths serve up to four blocks, and contain long constant
// strides. Store runs of addresses when a sweep has multiple stops.
function compress(stops){
  const runs=[]
  for(let i=0;i<stops.length;){
    const start=Number(stops[i++])
    const step=i===stops.length?0:Number(stops[i])-start
    let end=start
    while(i<stops.length && Number(stops[i])===end+step)end=Number(stops[i++])
    runs.push({start,step,end})
  }
  return runs
}

const block=4096
// Keep hinge positions as exact doubles. A record in the backward tape
// is (first hinge, dyadic count, pitch, stop or negative path id).
export function gridBuilder(n,goal){
  retarget([],goal) // validate before scheduling, even on an empty strip
  const plain=(goal.first??'M')==='M' && !goal.pleat
  const unseen=siteIndex(), saved=[], tape=[], paths=[]
  let singles=0, size=0, turns=0
  function save(h){
    if(h<1n || h>n)return
    const x=Number(h)
    if(!unseen(x))return
    const i=singles++%block
    if(!i)saved.push(new Float64Array(block))
    saved.at(-1)[i]=x
  }
  function path(ds){
    return ds.length===1 ? Number(ds[0]) : -paths.push(compress(ds))
  }
  function pack(h,q,pitch,stop,count){
    const i=4*(size++%block)
    if(!i)tape.push(new Float64Array(4*block))
    const page=tape.at(-1)
    page[i]=h
    page[i+1]=q
    page[i+2]=pitch
    page[i+3]=stop
    turns+=1+Math.log2(q)+count
  }
  function finish(){
    return program(tape,paths,size,saved,singles,turns+singles,plain?null:goal)
  }
  return {save,path,pack,finish}
}

// Every iteration returns fresh arrays. The builder's deduplication
// index is no longer needed, so do not capture it in this closure.
function program(tape,paths,size,saved,singles,cost,goal){
  const length=size+singles
  function phase(index){
    let p
    if(index>=size){
      const i=index-size
      p=[{h:saved[Math.floor(i/block)][i%block],left:true,sense:'M'}]
    }else{
      const i=size-index-1, page=tape[Math.floor(i/block)], j=4*(i%block)
      p=centers(page[j],page[j+1],page[j+2])
      const B=p.at(-1).h, id=page[j+3]
      if(id>0)p.push({h:B+id,left:true,sense:'M'})
      else for(const {start,step,end} of paths[-id-1]){
        for(let x=start;;x+=step){
          p.push({h:B+x,left:true,sense:'M'})
          if(x===end)break
        }
      }
    }
    return goal ? retarget([p],goal)[0] : p
  }
  return Object.freeze({
    length, singles, cost,
    at(i){if(i<0)i+=length;return Number.isInteger(i)&&i>=0&&i<length?phase(i):undefined},
    *[Symbol.iterator](){for(let i=0;i<length;i++)yield phase(i)},
    *backwards(){for(let i=length-1;i>=0;i--)yield phase(i)},
    reduce(fn,value){
      if(!length && arguments.length<2)throw new TypeError('reduce of empty program')
      let i=0
      if(arguments.length<2)value=phase(i++)
      for(;i<length;i++)value=fn(value,phase(i),i,this)
      return value
    }
  })
}
