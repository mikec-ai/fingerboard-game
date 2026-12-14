# Dumps a few programs as JSON for lead_cross.mjs (third, lead-written referee).
import sys, json, random
sys.path.insert(0, '../fold-compress')
import foldlib
from t2 import *
random.seed(77); out = []
for n in (1, 2, 50, 999, 6000, 30000):
    for name in ('random', 'uniform', 'tm'):
        w = {'random': [random.choice([1, -1]) for _ in range(n)], 'uniform': [1] * n, 'tm': [1 if bin(i).count('1') % 2 else -1 for i in range(n)]}[name]
        out.append(dict(n=n, name=name + '/t2-fixed(3,3,20)', w=w, prog=t2_program(w, fixed_schedule(3, 3, 20))[0]))
        out.append(dict(n=n, name=name + '/foldlib.universal(G=4)', w=w, prog=foldlib.universal(w, G=4)))
n = 70000; w = [random.choice([1, -1]) for _ in range(n)]
out.append(dict(n=n, name='random/t2-theorem', w=w, prog=t2_program(w)[0]))
json.dump(out, open(sys.argv[1], 'w'))
