#!/usr/bin/env python3
"""Lower bounds: Phi (potential) and A (exact optimum of the count-only game)."""
import math, sys
from fractions import Fraction as Fr
def tables(N):
    Phi=[Fr(0)]; 
    for i in range(1,N+1):
        s=i.bit_length()-1; Phi.append(Phi[-1]+Fr(s+1,2**s))
    A=[0]*(N+1)
    for L in range(1,N+1):
        best=L
        for k in range(1,L.bit_length()+2):
            for d in range(1,min(2**(k-1),L)+1):
                if L-d<d-1: break
                best=min(best,k+A[L-d])
        A[L]=best
    return Phi,A
if __name__=='__main__':
    N=int(sys.argv[1]) if len(sys.argv)>1 else 4095
    Phi,A=tables(N)
    assert all(A[i]>=math.ceil(Phi[i]) for i in range(N+1)) and all(A[i]<=A[i+1] for i in range(N))
    print("A(n), n=1..48:",A[1:49])
    for m in range(1,13): print(m,2**m-1,"ceilPhi",math.ceil(Phi[2**m-1]),"A",A[2**m-1])
