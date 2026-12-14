# Coordinates scaled by Q. Exhaustive over both moving sides, either
# bend sense suppressed, optional flat reset. A reset only retains marks.
def reach(k):
    q = 1 << k
    flat = tuple(range(q+1))
    states = {(flat, frozenset())}
    for step in range(k):
        new = set()
        for bent, done in states:
            for x in {flat, bent}:
                for h in set(x[1:-1]):
                    fresh = {i for i in range(1,q)
                             if x[i] == h and x[i-1] != x[i+1]}
                    if not fresh: continue
                    for side in [-1,1]:
                        y = tuple(side*abs(t-h) for t in x)
                        new.add((y,done|fresh))
        states = new
        assert max(len(done) for x,done in states) == (1 << (step+1))-1
    full = [(x,d) for x,d in states if len(d)==q-1]
    assert full and all(max(x)-min(x)==1 for x,d in full)
    return len(states)

# Given all the guides, enumerate pairs of endpoints. At interpolation
# points require exact coincidence with another guide, by cross-products.
def height_squared(k):
    q = 1 << k
    lower = []
    for n in range(2,q+1):
        longest = max(b-a for a in range(q)
                      for b in range(a+1,q+1)
                      if all(((n-j)*a+j*b)%n==0 for j in range(1,n)))
        assert longest == n*(q//n)
        lower.append(q*q-longest*longest)
    assert max(lower)==q*q-(q//2+1)**2
    return max(lower), q*q, [i+2 for i,x in enumerate(lower) if x==max(lower)]

for k in range(1,9):
    print(k, height_squared(k), reach(k) if k<=4 else '-')
