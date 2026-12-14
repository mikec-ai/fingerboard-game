"""Theorem P (carried): F(u^N) <= C p + O(log p log n) + 2 U(n/q),  U = cost of a uniform/pleat word.
Construction: cyclic phases.  p = 2q even.  A phase with centre c, paperfolding stacking hinges
c + q(2^j - 2^(j-i)), i = 1..j, then a unit roll c + q(2^j - 1) + t, t = 1..rho (rho < q) writes, on every
site x with |x - c| < q 2^j:  class (e+t) <- s_t, class (e-t) <- -s_t  (e = c + q mod p), garbage on classes
e, e+q only, nothing else.  Reverse-time doubling on residue classes then needs only 4 garbage classes.
Everything is replayed by the dense referee foldlib.replay (written from the model statement)."""
import sys, os, math, random
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress'))
import numpy as np
from foldlib import replay, half_phase, pf_majority, cost

def plan_classes(q):
    """Reverse-time list of (e, rho): roll centre class e, radius rho. Classes 0,1,q,q+1 are the base."""
    ops = []; L = 1
    while L < q - 1:
        rho = min(L, q - 1 - L)
        ops.append((L, rho)); ops.append((q + L, rho)); L += rho
    return ops           # reverse time; forward order is reversed(ops)

def cyclic_phase(c, q, j, rho, want):
    """want(site) -> desired sign for the roll sites on the right arm at panel offset t (site of class e+t)."""
    hs = [q * (2 ** j - 2 ** (j - i)) for i in range(1, j + 1)] + [q * (2 ** j - 1) + t for t in range(1, rho + 1)]
    return hs

def build(u, n, verbose=False):
    p = len(u)
    if p % 2: u = u + u; p *= 2
    q = p // 2
    w = [u[(x - 1) % p] for x in range(1, n + 1)]          # site x has class x mod p, sign u[(x-1) mod p]
    j = 0
    while 2 * q * 2 ** (j + 1) <= n - p: j += 1
    assert j >= 1, 'need n >= 5p'
    prog = []; nwin = 0
    for (e, rho) in reversed(plan_classes(q)):
        Hmax = q * (2 ** j - 1) + rho
        hs = [q * (2 ** j - 2 ** (j - i)) for i in range(1, j + 1)] + [q * (2 ** j - 1) + t for t in range(1, rho + 1)]
        z = half_phase(hs, [1] * len(hs), Hmax)             # skeleton signs, all senses +
        lo = 1 + Hmax; hi = n - Hmax
        cs = []; c = lo + ((e + q - lo) % p)
        need_hi = n - p - q * 2 ** j + 2
        while True:
            cs.append(c)
            if c >= need_hi: break
            c2 = c + p * (2 ** j - 1)
            if c2 > hi: c2 = hi - ((hi - (e + q)) % p)
            assert c2 > c and c2 <= hi
            c = c2
        for c in cs:
            assert c % p == (e + q) % p
            senses = [1] * j
            for t in range(1, rho + 1):
                d = q * (2 ** j - 1) + t                    # top layer, never moved before its hinge: site c + d
                assert z[d] == 1
                x = c + d                                   # its class is e + t ... or e - t; take the one that is new
                # which of the two classes on this hinge is the new one?  new class = e + t (mod p)
                if x % p == (e + t) % p: senses.append(w[x - 1])
                else: senses.append(-w[x - 1])
            prog.append([(c, 1)] + [(c + h, s) for h, s in zip(hs, senses)])
        nwin = max(nwin, len(cs))
    main = cost(prog)
    # base classes: sites = 0, 1 (mod q): two dilated period-2 words
    base = []
    for r in (0, 1):
        a = r if r >= 1 else q
        m = (n - a) // q + 1
        sub = [w[a + i * q - 1] for i in range(m)]
        for ph in pf_majority(sub):                          # placeholder program for a uniform/pleat word
            base.append([(a + (H - 1) * q, s) for (H, s) in ph])
    ends = []
    m = min(p - 1, n)
    ends += pf_majority(w[:m])
    ends += [[(n - m + H, s) for (H, s) in ph] for ph in pf_majority(w[n - m:])]
    return w, prog, base, ends, dict(p=p, q=q, j=j, windows=nwin, main=main, base=cost(base), ends=cost(ends), ops=len(plan_classes(q)))

if __name__ == '__main__':
    random.seed(1)
    print('   p      n  j win  ops |  main  main/p | ends | base(placeholder) | after main: wrong sites outside base classes and ends')
    tests = [(6, 100), (10, 1000), (16, 4096), (31, 5000), (64, 2 ** 13), (100, 20000), (128, 2 ** 15 + 77), (500, 60000), (1000, 200000), (2000, 250000)]
    if '--long' in sys.argv: tests += [(5000, 10 ** 6)]
    for p, n in tests:
        for trial in range(2):
            u = [random.choice((1, -1)) for _ in range(p)]
            w, prog, base, ends, st = build(u, n)
            ink = replay(n, prog)                              # carried referee
            wa = np.array(w, dtype=np.int8); P, q = st['p'], st['q']
            x = np.arange(1, n + 1)
            inner = (x >= P) & (x <= n - P + 1) & (x % q != 0) & (x % q != 1)
            bad = int(np.sum((ink[1:n + 1] != wa) & inner))
            ink = replay(n, base + ends, ink=ink)
            assert bad == 0 and np.array_equal(ink[1:n + 1], wa), (p, n, bad)
            print('%5d %7d %2d %2d %4d | %6d %6.2f | %5d | %7d | %d   whole word exact after base+ends: True' % (st['p'], n, st['j'], st['windows'], st['ops'], st['main'], st['main'] / st['p'], st['ends'], st['base'], bad))
    print('all periodic programs legal (carried) and exact')
