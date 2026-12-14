# Pure arithmetic: the cost recurrence of Theorem 2 with the proof's own bounds, no folding.
#   U(m) <= min( m ,  (m / 4G^2)(16G+14) + 8^G (G-1) + 3G + (G+1) U(m/4G + 1) + U(m/2) ),   G = floor(log2 m / 4) >= 2
# (8^G (G-1) is the exact leftover bound behind the report's m^(3/4) log m.)
# E(t) := sup of the bound over all m <= 2^t is computed on a grid t = i*delta, rounding every
# sub-instance size UP to the grid, so every printed number is a valid upper bound for the recurrence
# (rounding inflates the limit constant from 64 to 16/(1/2 - 2^delta/4): 64.18 for delta = 1/256).
# Normalised: e(t) = E(t)/2^t, V(t) = e(t)*t  (the quantity claimed to tend to 64).
import math, sys
def solve(tmax, inv_delta, use_min=True):
    N = tmax * inv_delta; e = [1.0] * (N + 1); d = 1.0 / inv_delta
    shrink = 2.0 ** (-d)
    for i in range(1, N + 1):
        t = i * d; best = 0.0
        for G in {int(math.floor((t - d / 2) / 4)), int(math.floor(t / 4))}:
            if G < 2: val = 1.0
            else:
                t1 = math.log2(2.0 ** (t - math.log2(4 * G)) + 1) if t < 900 else t - math.log2(4 * G)
                i1 = min(i - 1, int(math.ceil(t1 * inv_delta - 1e-12)))
                val = (16 * G + 14) / (4.0 * G * G) + (G + 1) * e[i1] * 2.0 ** (i1 * d - t) + e[i - inv_delta] / 2
                val += (math.exp((3 * G - t) * math.log(2)) * (G - 1) + 3 * G * 2.0 ** (-t)) if t < 1000 else 0.0   # leftovers + boundary
                if use_min: val = min(1.0, val)
            best = max(best, val)
        e[i] = max(best, e[i - 1] * shrink)          # E is a sup over m <= 2^t, hence nondecreasing
    return e
inv = 256; tmax = 4096 if '--long' not in sys.argv else 16384
e = solve(tmax, inv)
first = {}
for i in range(len(e)):
    t = i / inv
    for name, thr in (('< m (construction does anything at all)', 1.0), ('< 0.95 m', 0.95), ('< m/2 (beats Ito et al. n/2)', 0.5), ('< m/4', 0.25), ('< m/10', 0.1)):
        if name not in first and e[i] < thr: first[name] = t
print('bound first drops', '; '.join(f'{k}: m = 2^{v:.2f}' for k, v in first.items()))
print('   t=log2 m   bound/m      V = bound*log2(m)/m')
for t in [16, 32, 48, 64, 72, 80, 96, 128, 160, 200, 256, 384, 512, 768, 1024, 2048, 4096, 8192, 16384]:
    if t <= tmax: print(f'   {t:6d}   {e[t * inv]:.6f}   {e[t * inv] * t:9.3f}')
# is V monotone decreasing to its limit from some point on?
V = [e[i] * i / inv for i in range(len(e))]
imax = max(range(16 * inv, len(V)), key=lambda i: V[i])
print(f'max of V over t >= 16 is {V[imax]:.2f} at t = {imax / inv:.2f}; V at t = {tmax}: {V[-1]:.3f}; limit of this (rounded-up) recurrence is 16/(1/2 - 2^(1/{inv})/4) = {16 / (0.5 - 2 ** (1 / inv) / 4):.3f}')
# heuristic extrapolation without rounding: V(t) ~ 64 * (1 + a/t) ; print the implied a
for t in [1024, 2048, 4096]:
    if t <= tmax: print(f'   implied (V/64 - 1)*t at t={t}: {(e[t * inv] * t / 64 - 1) * t:.1f}   (log2 t = {math.log2(t):.1f})')
# (vi) non-vacuity, exact integers: number of candidate centres vs. what the pools can hold back
print('non-vacuity at the top level (m = 2^t): centres, pools*(4^G - 1) that can stay unstamped, fraction of right-arm sites surely stamped, proof cost of a stamp phase vs sites it finishes')
firstforced = None
for t in list(range(8, 41)) + [48, 64, 72, 76, 100, 200]:
    m = 2 ** t; G = t // 4
    if G < 2: continue
    c = (m + 2) // 2; R = m - c; centres = (R - G + 1) // (2 * G); held = 2 ** G * (4 ** G - 1)
    if firstforced is None and centres > held: firstforced = t
    if t in (16, 17, 18, 20, 24, 32, 40, 48, 64, 72, 76, 100, 200):
        print(f'   t={t:3d} G={G:2d}: centres {centres:.3e}, can stay unstamped {held:.3e}, stamped fraction >= {max(0, 1 - held / centres):.4f}; phase <= {16 * G + 14} turns for {G * (G - 1)} sites ({(16 * G + 14) / (G * (G - 1)):.2f} turns/site)')
print(f'   pigeonhole forces at least one stamp phase at the top level from m = 2^{firstforced} on; a stamp phase is provably cheaper than single folds only when 16G+14 < G(G-1), i.e. G >= 18, m >= 2^72')
