// Count turns of Codex's planner in forced-wide mode (materialises the transcript).
const dir='/Users/collier/projects/fingerboard-game-codex/crease/construction'
const {grid}=await import(dir+'/grid.mjs')
for (const a of process.argv.slice(2).map(Number)) {
  const n=2**a-1, t=Date.now()
  const p=grid(n,{wide:true})
  let c=0,mx=0; for(const ph of p){c+=ph.length; if(ph.length>mx)mx=ph.length}
  console.log(a,n,'phases',p.length,'turns',c,'longest',mx,'ratio',(c/n).toFixed(4),'per a^2',(c/a/a).toFixed(1),(Date.now()-t)+'ms')
}
