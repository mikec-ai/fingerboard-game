"""Small exact stress tests for Infinite.tex. Run with python3 tests/families.py."""
from fractions import Fraction as Q
from itertools import product

def packing(values, radius):
    pts = []
    for x in sorted(set(values)):
        if not pts or x-pts[-1] >= radius:
            pts.append(x)
    return len(pts)

def check_resolutions():
    # At the coarse scale a generator can masquerade as a rational.
    vals = []
    for p in [10, 40, 120]:
        t = Q(1,2) + Q(1,2**p)
        powers = [1,t,t*t]
        for j in (1,2):
            symbols = {sum(c*y for c,y in zip(cs,powers))
                       for cs in product(range(-2,3),repeat=j+1)}
            coarse = packing(symbols,Q(1,32))
            fine = packing(symbols,Q(1,2**(2*p+1)))
            assert coarse < fine == len(symbols) == 5**(j+1)
            vals.append((p, j, coarse, fine))
    return vals

def check_shell():
    # Coarse alphabet at degree zero, with an exactly occupied shell.
    words = [w for w in product(range(-1,2),repeat=3) if sum(x*x for x in w)==1]
    assert len(words)==6
    samples = 0
    for t in [Q(1,2), Q(33,64), Q(1,2)+Q(1,2**120)]:
        for a,b,c in product(words, repeat=3):
            if a==b==c:
                continue
            g = [x-t*y-(1-t)*z for x,y,z in zip(a,b,c)]
            assert max(map(abs,g)) >= Q(31,64)/12
            samples += 1
    return words,samples

def interval_check(labels, M, lo, hi):
    # Independent exact oracle. In each wrap class residuals translate equally.
    # Closed child choices allow a shift of the residual by exactly [-1,1].
    breaks = sorted({0,M} | {M-d for d in labels})
    count, bad, least = 0,0,None
    for first, stop in zip(breaks, breaks[1:]):
        shifted = [(d+first)%M for d in labels]
        for a,b,c in product(shifted,repeat=3):
            if a==b==c:
                continue
            r,s=sorted((a-c-lo*(b-c), a-c-hi*(b-c)))
            gap = max(0,r,-s)
            least = gap if least is None else min(gap,least)
            count += stop-first
            bad += (gap<=1)*(stop-first)
    return count,bad,least

def check_projections(words):
    def project(v):
        labels = [sum(a*b for a,b in zip(w,v)) for w in words]
        return sorted(d-min(labels) for d in labels)
    # AP-free projection and an entire interval of weights.
    labels = project([32,128,512])
    good = interval_check(labels,8192,Q(1,2),Q(33,64))
    widened = interval_check(labels,8192,Q(1,2),Q(17,32))
    assert good[1] == 0 and widened[1] > 0
    # Negative control. Replacing true weights by a single nearby representative
    # is unsafe if its distance to the true weights exceeds the margin.
    leads = project([1024,2048,4096])
    near = Q(1,2)+Q(1,1024)
    center = interval_check(leads,65536,near,near)
    whole = interval_check(leads,65536,Q(1,2),near)
    assert center[1] == 0 and whole[1] > 0 and whole[2] == 0
    return good,widened,center,whole

if __name__=="__main__":
    print("near-relation bits, degree, coarse, fine",check_resolutions())
    words,count=check_shell()
    print("nonconstant word tests",count)
    for name,result in zip(["good","widened","center","whole"],check_projections(words)):
        print(name,"shifted assignments, violations, min absolute residual",*result)
