"""E2. What a layer cap leaves of the 'one operation writes many cells' economy.
Exact strict/carried F for blocks b <= 18 (fold-compress/data).  A block of b sites never has
more than ceil((b+1)/2) sites on one hinge, so tiling a long strip by blocks of b sites is a
legal schedule under layer cap K = ceil((b+1)/2), cost per site F(block)/b.  Naive = 1 per site.
Lower bound for any schedule under cap K: 1/K turns per site (a turn creases <= K sites)."""
import numpy as np, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fold-compress', 'data')
print(' b  K   F(M^b) per-site | F(pleat) per-site | min F  per-site | mean F per-site (random word) | 1/K')
for b in range(2, 19):
    F = np.fromfile(os.path.join(D, f'F_strict_{b}.bin'), dtype=np.uint8)
    assert len(F) == 1 << b and F[0] == F[-1]
    pleat = int(sum(1 << i for i in range(0, b, 2)))
    K = (b + 2) // 2
    print(f'{b:2d} {K:2d}   {F[0]:2d}   {F[0]/b:.3f}     |   {F[pleat]:2d}   {F[pleat]/b:.3f}     |  {F.min():2d}   {F.min()/b:.3f}   |  {F.mean():5.2f}  {F.mean()/b:.3f}                 | {1/K:.3f}')
