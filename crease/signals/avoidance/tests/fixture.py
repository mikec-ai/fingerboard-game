from itertools import combinations, product
from collections import Counter
from fractions import Fraction as Q
E = [15,16,18,111,112,114] # in 128ths
S = [16,112]
R,M=512,16384
e,g=Q(1,10),Q(4,10)
T=2+2*e+g
assert 4*R*T <= g*(M-2*R) and R==4*128
assert 2*T <= e*(S[1]-S[0]-2)
assert all(z-1 in E and z+2 in E for z in S)
assert all(3*max(b-a,c-b)>=5*min(b-a,c-b) for a,b,c in combinations(E,3))
C=Counter()
for j in range(-M,0):
    d,f=[(z*4+j)%M for z in S]
    assert abs(d-f)>1
    for a,b in product(range(2),repeat=2):
        # Positive, unwrapped grid size 512 per unit
        y,w=d+a,f+b
        if d>f:
            assert y-w >= M-2*R and abs(y-(j+M))<=2*R and abs(w-j)<=2*R
            C['mixed']+=1
        else:
            t=j if d==64+j else j+M
            for p,z in zip([y,w],S):
                assert 0<=p-t<=2*R and abs(z*4-(p-t))<=1
            assert T*8 <= e*(w-y)
            C['wrapped' if t==j else 'unwrapped']+=1
assert abs(64+2-16*4)>1
print(C)
