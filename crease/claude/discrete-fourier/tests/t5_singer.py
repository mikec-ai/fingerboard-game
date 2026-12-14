# T5: Singer perfect difference sets S in Z_m, m = q^2+q+1.  Flat spectrum |S^(k)|^2 = q for all k != 0,
# Sidon mod m, but ~m "near-solutions" s1+s4-s2-s3 = +-1.  The dilate 3S (in Z_3m) has no near-solutions
# but has a Fourier coefficient of modulus 1 at k = m (frequency 1/3).
import numpy as np, itertools
def singer(q):
    for c0, c1, c2 in itertools.product(range(q), repeat=3):
        if c0 == 0: continue
        e = (1, 0, 0); D = [0]; ok = True
        for i in range(1, q**3 - 1):
            a0, a1, a2 = e
            e = ((-c0*a2) % q, (a0 - c1*a2) % q, (a1 - c2*a2) % q)
            if e == (1, 0, 0): ok = False; break
            if e[2] == 0: D.append(i)
        if ok:
            m = q*q + q + 1
            return m, sorted(set(d % m for d in D))
print("T5  Singer sets")
for q in (5, 7, 11, 13):
    m, S = singer(q)
    assert len(S) == q + 1
    ind = np.zeros(m); ind[S] = 1
    P = np.abs(np.fft.fft(ind))**2
    flat = np.max(np.abs(P[1:] - q))
    diffs = sorted((a - b) % m for a in S for b in S if a != b)
    assert diffs == list(range(1, m))                       # perfect difference set => Sidon mod m
    # near-solutions as integers in [0,m): nontrivial quadruples with s1+s4-s2-s3 in {+1,-1}
    from collections import Counter
    C = Counter(a - b for a in S for b in S if a != b)
    near = sum(C[d]*C.get(d - 1, 0) for d in C) * 2
    # dilate 3S in Z_{3m}
    A = [3*s for s in S]; C3 = Counter(a - b for a in A for b in A if a != b)
    near3 = sum(C3[d]*C3.get(d - 1, 0) for d in C3) * 2
    ind3 = np.zeros(3*m); ind3[A] = 1; P3 = np.abs(np.fft.fft(ind3))/len(A)
    print(f"    q={q:2d} m={m:3d} |S|={q+1:2d}: max| |S^(k)|^2 - q | = {flat:.1e};  near-solutions(+-1) = {near}  (m = {m});"
          f"  3S: near = {near3}, |(3S)^(m)|/|S| = {P3[m]:.3f}, max other = {max(P3[k] for k in range(1,3*m) if k % m):.3f}")
    assert flat < 1e-8 and near3 == 0 and abs(P3[m] - 1) < 1e-9
