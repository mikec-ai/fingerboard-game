"""Independent checks for capped depth-two relay cost. Python 3.10+, stdlib.

Use: python3 -B crease/breadth/distributed.py
Rows are clients, columns records. Pins are charged on BOTH sides of every relay.
The finite checks do not certify an infinite limit or originality.
"""

from collections import defaultdict
from fractions import Fraction as F
from itertools import product
from math import prod
from random import Random


def require(ok):
    if not ok:
        raise AssertionError("relay control failed")


def relay_partition(word, n, k, r, lengths, budget):
    """Group adjacent k-words up to a Kraft fee, across rows at matching starts."""
    groups = defaultdict(set)
    literal = []
    fee = 0
    for row in range(n):
        first = (r - row*n) % k  # global alignment, may differ on every row
        last = first + k*((n-first)//k)
        bits = word[row*n:(row+1)*n]
        for col in (*range(first), *range(last, n)):
            if bits[col] == "1":
                literal.append(({row}, {col}))
        start = first
        used = 0
        for pos in range(first, last, k):
            price = lengths[int(bits[pos:pos+k], 2)]
            fee += price
            if used + price > budget:
                groups[start, bits[start:pos]].add(row)
                used, start = 0, pos
            used += price
        if used:
            groups[start, bits[start:last]].add(row)
    for (start, chunk), rows in groups.items():
        columns = {start+i for i, value in enumerate(chunk) if value == '1'}
        if columns:
            literal.append((rows, columns))
    return literal, fee


def audit(word, n, k, lengths, budget, c):
    # No dependence on internal chunk boundaries.
    cap = int(c*budget)
    require(n >= k >= 1 and len(word) == n*n and len(lengths) == 1 << k)
    require(1 <= min(lengths) <= max(lengths) <= budget and cap >= 1)
    require(sum(1 << (budget-i) for i in lengths) <= 1 << budget)
    require(all(i.bit_count() <= c*x for i, x in enumerate(lengths)))
    sliding = sum(lengths[int(word[i:i+k], 2)] for i in range(n*n-k+1))
    overhead = n*(1+4*(k-1) + k*budget*((1 << (budget+1))-2))
    den = budget-max(lengths)+1
    costs = []
    for r in range(k):
        relays, fee = relay_partition(word, n, k, r, lengths, budget)
        cells = [0]*len(word)
        for rows, cols in relays:
            require(1 <= len(cols) <= cap and rows)
            for u, v in product(rows, cols):
                require(0 <= u < n and 0 <= v < n)
                cells[u*n+v] += 1
        require(cells == list(map(int, word)))  # demands partitioned exactly
        pins = sum(len(a)+len(b) for a, b in relays)
        external_fee = sum(lengths[int(word[i:i+k], 2)]
                           for i in range(r, len(word)-k+1, k) if i % n + k <= n)
        require(fee == external_fee and (pins-overhead)*den <= fee)
        costs.append(pins)
    require((min(costs)-overhead)*den*k <= sliding)
    return min(costs)


def optimum(n, cap, partition):
    """All square 0-1 targets. Shortest paths adding a single nonempty rectangle."""
    count = 1 << (n*n)
    value = [2*n*n + 1]*count
    value[0] = 0
    sides = range(1, 1 << n)
    for rows, cols in product(sides, repeat=2):
        if cols.bit_count() > cap:
            continue
        price = cols.bit_count() + rows.bit_count()
        add = sum(cols << (n*r) for r in range(n) if (rows >> r) & 1)
        for old in range(count):
            if partition and old & add:
                continue
            new = old | add
            # Using the same rectangle twice cannot improve the cost.
            value[new] = min(value[new], value[old] + price)
    return value


def small():
    n = 3
    cover = {d: optimum(n, d, False) for d in range(1, n+1)}
    exact = {d: optimum(n, d, True) for d in range(1, n+1)}
    cases = [(1, [1, 1], 1, F(1)),
             (2, [1, 2, 3, 3], 3, F(2, 3)),
             (3, [3]*8, 3, F(1))]
    for d in range(1, n+1):
        for mask, (s, t) in enumerate(zip(cover[d], exact[d])):
            require(s <= t <= 2*mask.bit_count())
            require(s*d >= mask.bit_count())
            if d == 1:
                columns = sum(bool(mask & (0b001001001 << j)) for j in range(3))
                require(s == t == columns + mask.bit_count())
            if d > 1:
                require(s <= cover[d-1][mask] and t <= exact[d-1][mask])
            word = format(mask, '09b')[::-1]
            require(t <= audit(word, n, *cases[d-1]))
    # With one demand error allowed, directly enumerate every reconstruction.
    for d, opt in cover.items():
        improvement = 0
        for x, original in enumerate(opt):
            changed = min(opt[y] for y in range(512) if (x ^ y).bit_count() <= 1)
            oneflip = min([original]+[opt[x ^ (1 << b)] for b in range(9)])
            require(changed == oneflip)
            improvement += changed < original
        print(f"cap {d} | all-ones cost {opt[-1]} | one error helps {improvement}/512")
    require([cost[-1] for cost in cover.values()] == [12, 9, 6])
    # Removing start columns from the key would turn the diagonal into a full box.
    correct, _ = relay_partition("1001", 2, 1, 0, [1, 1], 1)
    require(len(correct) == 2 and sum(len(r)*len(s) for r, s in correct) == 2)
    require(len(set.union(*(r for r, _ in correct))) *
            len(set.union(*(s for _, s in correct))) == 4)
    print("3,072 aligned partitions. Dropping offsets creates two false edges.")


def memory():
    # A finite input and its complement have identical Shannon entropy.
    # The two fee tables also have the same total charge after relabeling.
    rng = Random(101)
    n = 512
    word = ''.join(rng.choices(('00', '01', '10', '11'), weights=(12, 1, 1, 2),
                               k=n*n//2))
    for favor, lengths in (("00", [1, 3, 3, 2]), ("11", [2, 3, 3, 1])):
        fixed = audit(word, n, 2, [2]*4, 4, F(2))
        variable = audit(word, n, 2, lengths, 4, F(2))
        print(f"512×512, frequent {favor} | uniform {fixed} | variable {variable}")
        require((variable < fixed) == (favor == "11"))
        word = word.translate(str.maketrans('01', '10'))


def ln_range(x):
    # Range-reduced atanh series for natural log with a geometric tail bound.
    require(x >= 1)
    y = (x-1)/(x+1)
    require(0 <= y <= F(1, 3))
    terms = 12
    total = 2*sum(y**(2*i+1)/(2*i+1) for i in range(terms))
    error = 2*y**(2*terms+1)/((2*terms+1)*(1-y*y))
    return total, total+error


def surprise(p):
    """Rigorous rational bounds on -log₂ p."""
    k = 0
    require(0 < p <= 1)
    while p < F(1, 2):
        p *= 2
        k += 1
    lo, hi = ln_range(1/p)
    a, b = ln_range(F(2))
    return k+lo/b, k+hi/a


def crossover():
    p, d, c = F(5, 8), F(1, 4), F(5, 2)

    def information(q):
        # Direct 2×2 joint table. The marginals are p,q and the off-diagonal mass d.
        joint = ((2-p-q-d)/2, (q-p+d)/2, (p-q+d)/2, (p+q-d)/2)
        require(sum(joint) == 1 and joint[1]+joint[2] == d)
        require(joint[2]+joint[3] == p and joint[1]+joint[3] == q)
        lo, hi = F(0), F(0)
        for j, a in zip(joint, product((1-p, p), (1-q, q))):
            if j:
                u, v = surprise(prod(a))
                w, z = surprise(j)
                lo, hi = lo + j*(u-z), hi + j*(v-w)
        return lo, hi

    rlo, rhi = information(F(3, 4))  # minimizer of uncapped information
    require(F("0.143155") < rlo <= rhi < F("0.143156"))
    require(max(rhi, (p-d)/c) == F("0.15"))
    require(information(F(1, 2))[0] > F("0.205434"))
    left, right = F("0.505789"), F("0.505790")
    require(information(left)[0] > left/c and information(right)[1] < right/c)
    require((left/c, right/c) == (F("0.2023156"), F("0.202316")))
    print("separate estimates 0.15 | joint optimum strictly in (0.2023156, 0.202316)")


if __name__ == '__main__':
    small()
    memory()
    crossover()
