# Cor 12(c) independent check: homothetic copies a+lam*K (lam any sign) of a triangle with points in closed product cells, labels not all equal.
import itertools, numpy as np
from scipy.optimize import linprog
def feasible(K,cells):
    A=[];b=[]
    for (px,py),(bx,by) in zip(K,cells):
        A+= [[1,0,px],[-1,0,-px],[0,1,py],[0,-1,-py]]; b+=[bx+1,-bx,by+1,-by]
    r=linprog([0,0,0],A_ub=A,b_ub=b,bounds=[(None,None)]*3,method="highs")
    return r.status==0
def count(K,D1):
    D=[(a,b) for a in D1 for b in D1]; f=0;n=0
    for tr in itertools.product(D,repeat=3):
        if tr[0]==tr[1]==tr[2]: continue
        n+=1; f+=feasible(K,tr)
    return f,n
K=[(0,0),(1,2),(3,1)]      # x: 1=(2/3)0+(1/3)3 ; y: 1=(1/2)0+(1/2)2  -> weights (2/3,1/3),(1/2,1/2)
A=[0,1,4,5]
print("generic triangle, D1=4A:",count(K,[4*a for a in A]))
print("control D1=A unscaled:",count(K,A))
print("degenerate triangle (0,0),(1,0),(0,1) (coords repeat), D1=4A:",count([(0,0),(1,0),(0,1)],[4*a for a in A]))
print("3 collinear points (0,0),(1,1),(3,3) D1=4A:",count([(0,0),(1,1),(3,3)],[4*a for a in A]))
