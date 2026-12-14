// n at which a new m first fits for some stage i (2(D+b)+1 = n), from note.tex p.6.
const F=[0,1];while(F.length<90)F.push(F.at(-1)+F.at(-2))
const lim=Number(process.argv[2]??2**22), out=new Set()
for(let i=10;i<60;i++){let D=0;for(let m=i;m<80;m+=2){D+=2*F[m]+F[m+1];const T=2*(D+F[i+1]+2*F[i-8])+1;if(T-1>lim)break;for(const n of [T-1,T,T+1])if(n<=lim)out.add(n)}}
console.log([...out].sort((a,b)=>a-b).join(','))
