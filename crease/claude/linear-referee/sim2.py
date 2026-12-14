import sim
# non-tied variants: s=(.8,.8,.8,.6). Formula: target X1 -> 0.6 (J={1,2}); target X3 -> 0.8 (J={3}); 
import math, numpy as np
def run(target, pred, samples, n=4):
    logs={j:[] for j in range(1,n+1)}; b=32; ks=(16,16,16,8)
    E=[sim.cantor(b,k,n) for k in ks]; size=3*b**n
    I2,I4=sim.indicator(E[1],size),sim.indicator(E[3],size)
    for _ in range(samples):
        x=[sim.rng.choice(e) for e in E]; y1,y2=x[0]+x[1],x[0]+x[2]+x[3]
        c=E[0]; c=c[c<=min(y1,y2)]; c=c[I2[y1-c]]
        g=[];t3=[]
        for x1 in c:
            w=y2-x1; e3=E[2][E[2]<=w]; e3=e3[I4[w-e3]]
            if len(e3): g.append(x1); t3.append(e3)
        vals=np.array(g) if target==1 else np.unique(np.concatenate(t3))
        for j in range(1,n+1): logs[j].append(math.log(len(np.unique(vals//b**(n-j))),b))
    sim.report(f"s=(.8,.8,.8,.6) target X{target} depth {n}",logs,b,pred)
run(1,0.6,60); run(3,0.8,15)
