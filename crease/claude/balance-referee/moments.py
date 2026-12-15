"""Monte Carlo over tables of E|mu^(xi)|^2 and E|mu^(xi)|^4 versus the bound from the document's conditioning
argument at row j:  2nd moment <= 1/P_{j-1};  4th <= prod_{i<j} (3L_i-2)/L_i^3  (exact 'no index occurs once' prob.)."""
import math, random, numpy as np
from fourier import Cons
L=(2,2,6,6,6,6); t=(0,0,1,2,2,2); C=5
c=Cons(L,t,C,0)
Q=c.Q
for j,xis in ((3,[Q[3]//C, 2*Q[3]//C, 7*Q[2]+12345]),(4,[Q[4]//C, 3*Q[4]//C, 9*Q[3]+777]),(5,[Q[5]//C,2*Q[5]//C,13*Q[4]+31])):
    b2=1/math.prod(L[:j-1]); b4=math.prod((3*l-2)/l**3 for l in L[:j-1])
    for xi in xis:
        v=np.array([abs(Cons(L,t,C,s).muhat(xi)) for s in range(300)])
        v0=abs(Cons(L,t,C,0,'none').muhat(xi))
        print(f"j={j} xi={xi:.3e} xi/((j-1)Q_j)={xi/((j-1)*Q[j-1]):9.1f}  E|mu|^2={np.mean(v**2):.5f} (bound {b2:.5f})  E|mu|^4={np.mean(v**4):.6f} (bound {b4:.6f})  max={v.max():.3f}  T=0:{v0:.3f}",flush=True)
