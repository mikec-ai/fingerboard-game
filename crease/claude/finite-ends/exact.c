// Exact shortest full-reset programs for the uniform string, all layers at the hinge fold.
//   model A: infinite line (rays modelled as rigid pads longer than any reachable stack)
//   model B: finite strip [0, n+1]; the two paper ends may lie at a hinge
// A phase is a maximal run of turns without unfolding; all phases are enumerated by
// simulation of the position function, deduplicated by their effect (good, bad, cost),
// then Dijkstra over masks of currently-correct sites.  Usage: exact A|B nmin nmax [witness]
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef uint32_t u32;
static int n, PAD, LEN, modelA;
typedef struct { u32 good, bad; int k; } Eff;
static Eff *eff; static size_t neff, ceff;
static u32 *hkey; static int *hval; static size_t hsz;
static int maxImb, maxImbK; static long nphases; static int capOK=1, perTurnOK=1, desiredOK=1, imbKOK=1, transOK=1; static long ntrans;
static void addEff(u32 g, u32 b, int k){
  uint64_t key=((uint64_t)g<<32)|b; size_t h=(key*0x9E3779B97F4A7C15ull)>>40; h%=hsz;
  for(;;){ int v=hval[h]; if(v<0){ if(neff==ceff){ceff*=2; eff=realloc(eff,ceff*sizeof(Eff));}
      eff[neff]=(Eff){g,b,k}; hval[h]=(int)neff++; return; }
    if(eff[v].good==g&&eff[v].bad==b){ if(k<eff[v].k) eff[v].k=k; return; }
    if(++h==hsz) h=0; }
}
// x: positions of material vertices 0..LEN-1 ; site i (1..n) is vertex PAD+i
static void grow(int *x, int k, u32 *ups, u32 *dns, u32 bent){
  // candidate hinges: positions of still-straight sites
  int seen[64]; int ns=0;
  for(int i=1;i<=n;i++){ int j=PAD+i; if(x[j-1]==x[j+1]) continue; int H=x[j]; int dup=0;
    for(int t=0;t<ns;t++) if(seen[t]==H) dup=1; if(!dup) seen[ns++]=H; }
  for(int t=0;t<ns;t++){ int H=seen[t]; u32 up=0,dn=0; int legal=1;
    for(int j=0;j<LEN&&legal;j++){ if(x[j]!=H) continue;
      if(j==0||j==LEN-1){ if(modelA) legal=0; continue; }      // a paper end at the hinge: fine on a finite strip
      if(x[j-1]==x[j+1]) continue;                               // tangent: already bent
      int i=j-PAD; if(i<1||i>n){ legal=0; break; }
      if(x[j-1]<H) up|=1u<<(i-1); else dn|=1u<<(i-1); }
    if(!legal||!(up|dn)) continue;
    int cu=__builtin_popcount(up), cd=__builtin_popcount(dn);
    if(abs(cu-cd)>1) perTurnOK=0;
    if(cu+cd>(1<<k)) capOK=0;
    { int lim = k==0?1:(1<<(k-1)); if(cu>lim||cd>lim) desiredOK=0; }
    int y[160]; for(int j=0;j<LEN;j++) y[j]= x[j]>H ? 2*H-x[j] : x[j];
    ups[k]=up; dns[k]=dn; nphases++;
    // every sense assignment
    int U=0,D=0; for(int q=0;q<=k;q++){U+=__builtin_popcount(ups[q]);D+=__builtin_popcount(dns[q]);}
    for(u32 s=0;s<(1u<<(k+1));s++){ u32 g=0,b=0;
      for(int q=0;q<=k;q++){ if(s>>q&1){g|=ups[q];b|=dns[q];} else {g|=dns[q];b|=ups[q];} }
      int imb=__builtin_popcount(g)-__builtin_popcount(b);
      if(imb>maxImb){maxImb=imb;maxImbK=k+1;}
      if(imb>k+1) imbKOK=0;
      if(__builtin_popcount(g)>(1<<k)) desiredOK=0;
      addEff(g,b,k+1); }
    grow(y,k+1,ups,dns,bent|up|dn);
  }
}
int main(int argc,char**argv){
  modelA = argv[1][0]=='A'; int n0=atoi(argv[2]), n1=atoi(argv[3]); int wit=argc>4;
  for(n=n0;n<=n1;n++){
    PAD = modelA ? 2*n+6 : 0; LEN=n+2*PAD+2; // vertices -PAD..n+1+PAD
    int x[160]; for(int j=0;j<LEN;j++) x[j]=j-PAD;
    ceff=1<<16; neff=0; eff=malloc(ceff*sizeof(Eff)); hsz=(size_t)1<<26; hkey=0; hval=malloc(hsz*sizeof(int)); memset(hval,0xff,hsz*sizeof(int));
    maxImb=0; nphases=0; capOK=perTurnOK=desiredOK=imbKOK=transOK=1; ntrans=0;
    u32 ups[32],dns[32]; grow(x,0,ups,dns,0);
    u32 full=(n==32)?0xffffffffu:((1u<<n)-1);
    unsigned char *dist=malloc((size_t)full+1); memset(dist,255,(size_t)full+1);
    u32 *pred=wit?malloc(((size_t)full+1)*sizeof(u32)):0; int *pe=wit?malloc(((size_t)full+1)*sizeof(int)):0;
    dist[0]=0;
    // the two progress inequalities of the finite-end note, on every transition from every sign mask (n <= 10)
    if(n<=10) for(u32 m=0;m<=full;m++) for(size_t e=0;e<neff;e++){ u32 nm=(m|eff[e].good)&~eff[e].bad; int k=eff[e].k;
      int d=__builtin_popcount(nm)-__builtin_popcount(m), M=n-__builtin_popcount(nm); ntrans++;
      if(d>0 && (d>(1<<(k-1)) || d>M+(modelA?1:k))) transOK=0; }
    // bucketed Dijkstra (costs are small integers)
    int maxc=64; u32 **bk=calloc(maxc,sizeof(u32*)); size_t *bn=calloc(maxc,sizeof(size_t)),*bc=calloc(maxc,sizeof(size_t));
    bk[0]=malloc(sizeof(u32)); bk[0][0]=0; bn[0]=1; bc[0]=1;
    for(int c=0;c<maxc;c++){ if(dist[full]<=c) break;
      for(size_t q=0;q<bn[c];q++){ u32 m=bk[c][q]; if(dist[m]!=c) continue;
        for(size_t e=0;e<neff;e++){ u32 nm=(m|eff[e].good)&~eff[e].bad; int nc=c+eff[e].k;
          if(nc<dist[nm]){ dist[nm]=nc; if(wit){pred[nm]=m;pe[nm]=(int)e;}
            if(bn[nc]==bc[nc]){ bc[nc]=bc[nc]?bc[nc]*2:1024; bk[nc]=realloc(bk[nc],bc[nc]*sizeof(u32)); }
            bk[nc][bn[nc]++]=nm; } } } }
    printf("{\"model\":\"%c\",\"n\":%d,\"optimum\":%d,\"phases\":%ld,\"effects\":%zu,\"maxCorrectMinusWrong\":%d,\"atTurns\":%d,\"perTurnImbalanceAtMost1\":%s,\"turnCapacity\":%s,\"desiredPerTurnAndPhase\":%s,\"correctMinusWrongAtMostTurns\":%s,\"transitionsChecked\":%ld,\"dropInequalitiesHold\":%s}\n",
      argv[1][0],n,dist[full],nphases,neff,maxImb,maxImbK,perTurnOK?"true":"false",capOK?"true":"false",desiredOK?"true":"false",imbKOK?"true":"false",ntrans,transOK?"true":"false");
    if(wit){ u32 m=full; printf("  witness (last phase first; good/bad masks, bit i-1 = site i):\n");
      while(m){ Eff *e=&eff[pe[m]]; printf("   k=%d good=",e->k); for(int i=1;i<=n;i++) putchar(e->good>>(i-1)&1?'M':(e->bad>>(i-1)&1?'v':'.')); printf("\n"); m=pred[m]; } }
    fflush(stdout);
    free(dist); free(eff); free(hval); for(int c=0;c<maxc;c++) free(bk[c]); free(bk);free(bn);free(bc); if(wit){free(pred);free(pe);}
  }
  return 0;
}
