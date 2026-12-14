# Fourier decay experiment, size-biased truncated translates, k=1, d=1 and d=2.
import numpy as np, itertools, sys
rng=np.random.default_rng(12345)
def build(D,M,d,levels,mode):
    D=np.array(D).reshape(len(D),d); L=len(D)
    lo=D.min(0); hi=D.max(0)
    ts=np.array(list(itertools.product(*[range(-hi[i],M-lo[i]) for i in range(d)])))
    cnt=np.array([np.all((D+t>=0)&(D+t<M),axis=1).sum() for t in ts])
    ts=ts[cnt>0]; cnt=cnt[cnt>0]; p=cnt/cnt.sum()
    assert cnt.sum()==L*M**d
    pos=np.zeros((1,d)); mass=np.ones(1); P=1; S=[1.0]; out=[]
    for n in range(levels):
        P*=M; newp=[]; newm=[]
        shared=rng.choice(len(ts),p=p)
        for a,m in zip(pos,mass):
            if mode=='indep': i=rng.choice(len(ts),p=p)
            elif mode=='shared': i=shared
            else: i=int(np.where((ts==0).all(1))[0][0])
            c=D+ts[i]; c=c[np.all((c>=0)&(c<M),axis=1)]
            newp.append(a+c/P); newm.append(np.full(len(c),m/len(c)))
        pos=np.concatenate(newp); mass=np.concatenate(newm); S.append((mass**2).sum())
        out.append((pos.copy(),mass.copy(),P))
    return out,S,len(ts)
def ft(pos,mass,xi):
    res=np.empty(len(xi),complex)
    for i in range(0,len(xi),200):
        ph=np.exp(-2j*np.pi*(xi[i:i+200]@pos.T))
        res[i:i+200]=ph@mass
    return res
def run(D,M,d,levels,label):
    L=len(D)
    for mode in ('indep','shared','fixed'):
        out,S,nt=build(D,M,d,levels,mode)
        q=nt/(L*M**d); tau=np.log(1/q)/np.log(M)
        pos,mass,P=out[-1]
        # frequencies: log-spaced blocks, random integer vectors + axis + resonant M^j
        blocks=[]
        edges=np.geomspace(4,P/4,9)
        for a,b in zip(edges[:-1],edges[1:]):
            r=np.exp(rng.uniform(np.log(a),np.log(b),300))
            if d==1: xi=np.round(r).reshape(-1,1)
            else:
                th=rng.uniform(0,2*np.pi,300); xi=np.round(np.c_[r*np.cos(th),r*np.sin(th)])
                xi[:60,1]=0   # axis directions
            F=ft(pos,mass,xi)*np.prod(np.sinc(xi/P),axis=1)
            blocks.append((np.sqrt(a*b),np.abs(F).max()))
        x=np.log([b[0] for b in blocks]); y=np.log([b[1] for b in blocks])
        slope=-np.polyfit(x,y,1)[0]
        res=[abs(ft(pos,mass,np.eye(d)[:1]*M**j)[0]*np.sinc(M**j/P)) for j in range(1,levels)]
        # increments A_n sup over sampled frequencies
        ratios=[]
        for n in range(levels-1):
            p0,m0,P0=out[n]; p1,m1,P1=out[n+1]
            xi=rng.integers(0,P1,size=(1500,d)).astype(float)
            G=np.prod(np.where(np.abs(np.sin(np.pi*xi/P1))<1e-12,1,np.sin(np.pi*xi*M/P1)/(M*np.sin(np.pi*xi/P1)+1e-300))*np.exp(-1j*np.pi*xi*(M-1)/P1),axis=1)
            A=ft(p1,m1,xi)-ft(p0,m0,xi)*G
            ratios.append(np.abs(A).max()/np.sqrt(S[n+1-1+0]*np.log(P1)) if False else np.abs(A).max()/np.sqrt(S[n+1]*0+S[n+1-1]*np.log(P1)))
        print(f"{label} mode={mode}: q={q:.4f} tau/2={tau/2:.3f} dim/2={np.log(L)/np.log(M)/2:.3f} | S_n/q^n={[round(S[n]/q**n,3) for n in range(1,levels+1)]} | fitted decay exp={slope:.3f} | |mu^(M^j e1)|={[round(v,4) for v in res]} | sup|A_n|/sqrt(S_n logP_(n+1))={[round(v,3) for v in ratios]}")
A=[0,1,3,4,9,10,12,13]
D1=[3*a for a in A]              # 1-cell avoider for 3-APs, M=40; NOT cyclically safe (0 and 39 adjacent mod 40)
run(D1,40,1,5,"d=1 D=3*{0,1,3,4,9,10,12,13} M=40")
D2=[(a,b) for a in (0,3,9,12) for b in (0,3,9,12)]
run(D2,13,2,4,"d=2 D={0,3,9,12}^2 M=13")
