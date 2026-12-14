# T1: exact extremal sizes on {1..N} for three notions of "no solution":
#   const : only constant solutions allowed          (r_const)
#   ruzsa : only Ruzsa-trivial solutions allowed     (r)   [level sets have zero coefficient sum]
#   dist  : no solution with pairwise distinct entries (R)
import itertools, sys
def trivial_ruzsa(c, x):
    s = {}
    for ci, xi in zip(c, x): s[xi] = s.get(xi, 0) + ci
    return all(v == 0 for v in s.values())
def bad(c, x, mode):
    if sum(ci*xi for ci, xi in zip(c, x)) != 0: return False
    if mode == 'const': return len(set(x)) > 1
    if mode == 'dist':  return len(set(x)) == len(x)
    return not trivial_ruzsa(c, x)
def extremal(c, N, mode):
    k = len(c); best = [0]
    def ok(A, new):
        # any bad solution using `new` at least once
        for x in itertools.product(A, repeat=k):
            if new in x and bad(c, x, mode): return False
        return True
    def rec(start, A):
        if len(A) + (N - start + 1) <= best[0]: return
        if len(A) > best[0]: best[0] = len(A)
        for a in range(start, N+1):
            B = A + [a]
            if ok(B, a): rec(a+1, B)
            if len(A) + (N - a) <= best[0]: return
    rec(1, []); return best[0]
eqs = {'3AP  x+y=2z          (genus 1, one-sided)': (1,1,-2),
       'Sidon x+y=u+v        (genus 2)': (1,1,-1,-1),
       'x+2y=u+2v            (genus 2)': (1,2,-1,-2),
       'x+3y=2z+2w           (genus 1, two-sided)': (1,3,-2,-2)}
N = 14
print(f"T1  extremal sizes on [1..{N}]  (const, ruzsa, distinct)")
for name, c in eqs.items():
    v = [extremal(c, N, m) for m in ('const','ruzsa','dist')]
    print(f"  {name:45s} {v}")
    assert v[0] <= v[1] <= v[2]
# genus>=2: the constant notion is degenerate (any two points give a nonconstant solution)
assert extremal((1,1,-1,-1), N, 'const') == 1 and extremal((1,2,-1,-2), N, 'const') == 1
# genus 1: const == ruzsa
for c in [(1,1,-2),(1,3,-2,-2)]:
    assert extremal(c, N, 'const') == extremal(c, N, 'ruzsa')
print("  checks: const<=ruzsa<=distinct; genus>=2 => const=1; genus 1 => const=ruzsa   OK")
