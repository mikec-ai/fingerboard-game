// Study 014. Input a is an exponent, never a material length.
// All prices include repaired edges and repeat preparations after resets.
import {pathToFileURL} from 'node:url'
export function envelope(a){
  if(typeof a!=='bigint'||a<2n)throw new RangeError('expected a BigInt exponent >=2')
  let lo=0n,hi=1n
  while(hi**5n<a-1n)hi*=2n
  while(lo+1n<hi){
    const mid=(hi+lo)/2n
    if(mid**5n<a-1n)lo=mid
    else hi=mid
  }
  const K=5n*hi-4n, J=(2n*K+1n)*(2n*(8n*K+4n)**2n+1n)
  const wide=40n*a*a+88n*a-5n+(25n*a-10n)*J+14n*(a-1n)*K
  const adaptive=wide+12n*(a*a-1n)
  const L=a-1n, D=BigInt((L-1n).toString(2).length)*BigInt(L>1n)
  const gains=L+2n*(L*(D+1n)-2n**D)
  const pebble=3n+(4n*a+10n)*gains
  return {K,J,wide,adaptive,pebble,hybrid:pebble<adaptive?pebble:adaptive}
}
if(process.argv[1] && import.meta.url===pathToFileURL(process.argv[1]).href){
  const args=process.argv.slice(2)
  console.log('a,K,J,wide ceiling,adaptive ceiling,pebble ceiling,wide/a²,adaptive/a²,best ceiling/a²')
  for(const a of (args.length?args:['20','50','1000','1000000','100000000000','1000000000000000000']).map(BigInt)){
    const {K,J,wide,adaptive,pebble,hybrid}=envelope(a)
    function ratio(x){const t=(1000n*x+a*a-1n)/(a*a);return t/1000n+'.'+String(t%1000n).padStart(3,'0')}
    console.log([a,K,J,wide,adaptive,pebble,ratio(wide),ratio(adaptive),ratio(hybrid)].join(','))
  }
}
