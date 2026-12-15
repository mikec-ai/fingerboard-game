"""Fixed shifts versus the actual difference set in the Erdős 241 relaxation."""
from collections import Counter
from itertools import combinations_with_replacement, product
from math import comb


def check(B):
    n = len(B)
    differences = {x-y for x in B for y in B if x != y}
    Q = Counter(a+b-c-d for a, b, c, d in product(B, repeat=4))
    R = Counter(a+b-c for a, b, c in product(B, repeat=3))
    assert Q[0] == 2*n*n-n and len(differences) == n*(n-1)
    assert all(R[x] == 2*n-1 for x in B)

    # Does the one test set detect precisely the excess ordered energy?
    excess = sum(Q[t] - (4*n-4) for t in differences)
    triples = Counter(a+b+c for a, b, c in product(B, repeat=3))
    assert excess == sum(v*v for v in triples.values()) - (6*n**3-9*n*n+4*n)
    unique = len({sum(row) for row in combinations_with_replacement(B, 3)}) == comb(n+2, 3)
    assert unique == (excess == 0) == all(v <= 2 for u, v in R.items() if u not in B)
    return Q, R, excess


def main():
    # Four triples in the infinite construction survive as a modular tie.
    seed = [(0, 16, 17), (1, 12, 20), (2, 10, 21), (5, 6, 22)]
    assert {(sum(row), sum(x*x for x in row)) for row in seed} == {(33, 545)}
    assert check([0, 1, 4])[2] == 0
    assert check([0, 1, 3])[2] > 0

    p, q, P = 7, 11, 311
    N, n = p**3, 6*p//5
    A = [i + 2*q*(i*i % q) for i in range(n)]
    assert len({(a+b) % P for a, b in combinations_with_replacement(A, 2)}) == comb(n+1, 2)
    quad, mixed, excesses = Counter(), Counter(), []
    drift_failures = 0
    for d in range(1, P):
        B = [d*a % P for a in A]
        if max(B) <= N//24 or 2*sum(B) > n*N:
            continue
        assert 0 in B and len(set(B)) == n and max(B) <= N
        Q, R, excess = check(B)
        delta = {a-b for a, b in product(B, repeat=2)}
        drift_failures += any((2*N+abs(t))*v > 4*n*N for t, v in Q.items() if t not in delta)
        quad.update(Q)
        mixed.update(R)
        excesses.append(excess)

    count = len(excesses)
    assert (count, min(excesses), max(excesses)) == (276, 36, 414)
    assert quad.pop(0) == count*(2*n*n-n)
    assert mixed.pop(0) == count*(2*n-1)
    qmax, rmax = max(quad.values()), max(mixed.values())
    assert (qmax, rmax) == (2503, 370)
    assert qmax <= count*(2*n-2) and rmax <= count*2
    assert max((2*N+abs(t))*v for t, v in quad.items()) == 1809416 < 4*n*N*count
    assert drift_failures == 192
    print(f"{count} of {P-1} dilations retained, n={n}, p={p}")
    print(f"Maximum nonzero means Q={qmax}/{count}, R={rmax}/{count}")
    print(f"All {count} fail on their own nonzero differences, excess {min(excesses)}..{max(excesses)}")
    print(f"The averaged drift bound passes, {drift_failures} individual sets violate it")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization so assertions execute")
    main()
