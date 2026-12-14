"""Independent numpy re-implementation of the binary window MDP, allowing unequal windows (wx, wy).
Used (a) as a cross-check of src/mdp.c and (b) to test whether asymmetric look-ahead helps.
Prints the optimal long-run slots per symbol tau (so lim E[T*]/L <= 2*tau)."""
import numpy as np, sys
def solve(wx, wy, iters=20000, tol=1e-12):
    Nx, Ny = 1 << wx, 1 << wy
    Wx = np.arange(Nx)[:, None]; Wy = np.arange(Ny)[None, :]
    ax = Wx >> (wx - 1); ay = Wy >> (wy - 1)
    def shift(W, w, a):  # drop head, re-reference to the new last symbol, low bit left 0
        m = (1 << w) - 1
        return (((W << 1) & m) ^ (a * m)) & ~1
    sx = shift(Wx, wx, ax); sy = shift(Wy, wy, ay)
    fx = Wy ^ (ax * (Ny - 1)); fy = Wx ^ (ay * (Nx - 1))
    cx = np.where(ax == 1, 1.0, 2.0); cy = np.where(ay == 1, 1.0, 2.0)
    h = np.zeros((Nx, Ny))
    for it in range(iters):
        vx = cx + 0.5 * (h[sx, fx] + h[sx | 1, fx])
        vy = cy + 0.5 * (h[fy, sy] + h[fy, sy | 1])
        T = np.minimum(vx, vy); d = T - h
        if d.max() - d.min() < tol: break
        h = 0.5 * (h + T); h -= h[0, 0]
    return d.min(), d.max()
if __name__ == "__main__":
    for wx, wy in [(1,1),(2,2),(3,3),(4,4),(5,5),(6,6),(7,5),(8,4),(9,3),(10,2),(7,7),(8,6),(9,5),(10,4)]:
        lo, hi = solve(wx, wy)
        print(f"wx={wx:2d} wy={wy:2d}: tau in [{lo:.10f}, {hi:.10f}]   2*tau = {lo+hi:.8f}")
