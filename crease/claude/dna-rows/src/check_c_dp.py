"""Cross-check the C DP (bin/dpcheck) against the Python slot DP on random instances."""
import random, subprocess, sys, os
sys.path.insert(0, os.path.dirname(__file__))
from ref import slot_dp
rnd = random.Random(7); cases = []
for q in (2, 3, 4, 5):
    for _ in range(400):
        L = rnd.randint(1, 80)
        cases.append((q, tuple(rnd.randrange(q) for _ in range(L)), tuple(rnd.randrange(q) for _ in range(L))))
inp = "".join(f"{q} {len(x)} {''.join(map(str,x))} {''.join(map(str,y))}\n" for q, x, y in cases)
out = subprocess.run([os.path.join(os.path.dirname(__file__), "..", "bin", "dpcheck")], input=inp, capture_output=True, text=True).stdout.split()
assert len(out) == len(cases)
for (q, x, y), o in zip(cases, out):
    assert int(o) == slot_dp(x, y, q), (q, x, y, o)
print("check_c_dp.py: C DP agrees with the paper's slot DP on", len(cases), "random instances (q=2..5, L<=80)")
