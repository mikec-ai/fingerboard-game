"""Direct integer counts. The four positions stay ordered throughout."""
from collections import Counter
from itertools import combinations, combinations_with_replacement, product

def inspect(B, N):
    n = len(B)
    triples = [sum(t) for t in combinations_with_replacement(B, 3)]
    assert len(triples) == len(set(triples))
    delta = {a-b for a,b in product(B,repeat=2)}
    assert all(v <= 2 for u,v in Counter(a+b-c for a,b,c in product(B,repeat=3)).items() if u not in B)
    Q = Counter(a+b-c-d for a,b,c,d in product(B,repeat=4))
    for t, count in Q.items():
        if t not in delta:
            assert count*(2*N+abs(t)) <= 4*N*n
            assert count <= 2*n-2
    return Q

def main():
    count = 0
    for n in range(1,7):
        for B in combinations(range(16), n):
            rows = [sum(t) for t in combinations_with_replacement(B,3)]
            if len(set(rows)) == len(rows):
                inspect(B, B[-1])
                count += 1
    print('Shift inequality, B3 sets in [0,15] of sizes 1..6:', count)
    for N in list(range(16,257))+[p**3 for p in (3, 5, 101, 2147483647)]:
        B = (0,1,N-4,N)
        Q = inspect(B,N)
        t = 5-2*N
        assert 2*sum(B)<=4*N and B[-1]>N//24 and abs(t)>N
        assert Q[t] == 4 and Q[t]*(2*N+abs(t)) == (4*N-5)*len(B) > 3*N*len(B)
    print('Coefficient 3 fails. Four-letter family has ratio 4 - 5/N.')
    # Exact cell witnesses for priority.md, in units of 1/(4N).
    cells = 0
    for N in range(2,65):
        for a,b in combinations(range(N),2):
            x,y,u,v = 4*a+1,4*b+3,4*a+3,4*b+1
            assert x+y == u+v and len({x,y,u,v}) == 4
            assert 4*a < x < u < 4*a+4 <= 4*b < v < y < 4*b+4 <= 4*N
            cells += 1
    assert cells == 43680
    print('Distinct two-cell witnesses:',cells)

if __name__ == '__main__':
    main()
