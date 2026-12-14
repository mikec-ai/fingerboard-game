# Test the separate conjecture about strictness of the all-layer bound.
# The main theorem does not use this numerical test.
from itertools import product
def check(m):
    n, c = 2**m - 1, 2**(m-1)
    accepted = candidates = 0
    def visit(x, writes):
        nonlocal accepted, candidates
        if len(writes)==m:
            accepted += 1
            assert sorted(i for w in writes for i,s in w)==list(range(1,n+1))
            for choices in product((0,1),repeat=m-1):
                for pleat in (0,1):
                    errors = [i-c for w,b in zip(writes[1:],choices)
                              for i,s in w if s^(pleat*(i%2))^b]
                    size = len(errors)
                    assert size==c-1 and 0 not in errors
                    total=sum(errors)
                    assert total%(c//2)==0
                    assert total%size or total//size not in errors
                    candidates+=1
            return
        limit=min(x[0],x[-1]) if writes else n+1
        for h in range(1,limit):
            active=[(i,int(x[i-1]<h)) for i in range(1,n+1)
                    if x[i]==h and x[i-1]!=x[i+1]]
            if len(active)==1<<len(writes):
                visit([abs(a-h) for a in x],writes+[active])
    visit(list(range(n+2)),[])
    print(m,accepted,candidates)
for m in range(3,7): check(m)
