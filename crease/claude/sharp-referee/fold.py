"""Sharp-referee strict simulator (piecewise affine, written from the model statement).

Material = the whole real line; target sites are the integers 1..n.  A phase starts flat.
State: sorted list of pieces [lo, hi, slope, icpt] meaning material x in [lo,hi] sits at world
slope*x+icpt (slope = +1 forward, -1 reversed).  Piece boundaries are exactly the points
creased earlier in this phase (tips).
turn(h, side, face):
  * every material point at world h is found; a point strictly inside a piece is a straight
    crossing and is creased; a point at a piece boundary is an old tip -> Illegal;
  * a creased point must be an integer in 1..n (end-free rule) -> otherwise Illegal;
  * at least one point must be creased -> otherwise Illegal;
  * the chosen side ("R": world > h, "L": world < h) is reflected, all layers.
Returns (forward_sites, reversed_sites): forward sites receive `face`, reversed the opposite.
Independent of Codex's referee.py (different representation of sides/bookkeeping) and
cross-checked against the point simulator allwords-referee/strict.py in t_geometry.py.
"""
from math import inf


class Illegal(Exception):
    pass


class Phase:
    def __init__(self, n):
        self.n = n
        self.pieces = [(-inf, inf, 1, 0)]
        self.nturns = 0

    def crossings(self, h):
        """(material point, slope, is_tip) for every material point at world h."""
        out = []
        for lo, hi, s, c in self.pieces:
            x = (h - c) * s
            if lo < x < hi:
                out.append((x, s, False))
            elif x == lo or x == hi:
                out.append((x, s, True))
        return out

    def turn(self, h, side):
        fwd, rev = [], []
        new = []
        want = 1 if side == "R" else -1
        for lo, hi, s, c in self.pieces:
            x = (h - c) * s
            if x == lo or x == hi:
                raise Illegal(f"old tip {x} on hinge {h} (turn {self.nturns + 1})")
            if lo < x < hi:
                if not (1 <= x <= self.n) or x != int(x):
                    raise Illegal(f"hinge {h} bends exterior/non-site point {x}")
                (fwd if s == 1 else rev).append(int(x))
                parts = [(lo, x), (x, hi)]
            else:
                parts = [(lo, hi)]
            for a, b in parts:
                # world position of an interior sample decides the side
                if a == -inf:
                    w_side = -s  # world -> -inf*s
                    sgn = w_side
                elif b == inf:
                    sgn = s
                else:
                    mid2 = s * (a + b) + 2 * c - 2 * h  # 2*(world(mid)-h)
                    sgn = (mid2 > 0) - (mid2 < 0)
                    assert sgn != 0
                if sgn == want:
                    new.append((a, b, -s, 2 * h - c))
                else:
                    new.append((a, b, s, c))
        if not fwd and not rev:
            raise Illegal(f"hinge {h} bends nothing")
        self.pieces = new
        self.nturns += 1
        return sorted(fwd), sorted(rev)


def run_phase(n, turns):
    """turns = [(h, side)].  Returns list of (fwd, rev) per turn; raises Illegal."""
    ph = Phase(n)
    return [ph.turn(h, side) for h, side in turns]


# ---------------------------------------------------------------------------------------
# Section 1 / Section 3 phase builder (referee.md), physical coordinates.
# ---------------------------------------------------------------------------------------
def build_batch(radii, gaps, base_offsets, direction, b, f0=2):
    """Physical phase of referee.md Section 3.
    radii: lane-unit r_1<...<r_k; gaps: lane-unit h_1>...>h_d; base_offsets: list of
    nonnegative lane-index distances |b_l-b| (first must be 0), bases lie below b when
    direction=+1 (right-to-left phase) and above b when direction=-1 (reflected phase).
    Returns (turns, info) with info holding apex and the predicted crossing sets."""
    X = lambda i: f0 + 6 * i
    e = 2 if direction == 1 else -1
    H = [6 * h for h in gaps]
    c = X(b) + e + sum(H) // 2
    side = "R" if direction == 1 else "L"
    k = len(radii)
    dist = [0] + [3 * (radii[i] + radii[i + 1]) for i in range(k - 1)] + [6 * radii[-1]]
    for g in H:
        dist.append(dist[-1] + g // 2)
    nsetup = len(dist)
    tails = [abs(e) + 6 * t for t in base_offsets]
    top = dist[-1]
    turns = [(c - direction * z, side) for z in dist] + [(c - direction * (top + t), side) for t in tails]
    # predictions
    pred_setup = [{c}]
    for i in range(k - 1):
        pred_setup.append({c - dist[i + 1], c + dist[i + 1]})
    centers = sorted([c - 6 * r for r in radii] + [c + 6 * r for r in radii])
    pred_setup.append(set(centers))
    for g in H:
        centers = sorted([p - g // 2 for p in centers] + [p + g // 2 for p in centers])
        pred_setup.append(set(centers))
    pred_tail = []
    for t in tails:
        fw = sorted(p - direction * t for p in centers)
        rv = sorted(p + direction * t for p in centers)
        pred_tail.append((fw, rv))
    # lane-index description of the forward sites
    subs = [0]
    for h in gaps:
        subs = subs + [x + h for x in subs]
    lane_fw = []
    for t in base_offsets:
        bl = b - direction * t
        lane_fw.append(sorted(X(bl + sg * r + u) for r in radii for sg in (-1, 1) for u in subs))
    return turns, dict(c=c, nsetup=nsetup, pred_setup=pred_setup, pred_tail=pred_tail,
                       lane_fw=lane_fw, centers=centers, tails=tails, dist=dist)


def check_batch(n, radii, gaps, base_offsets, direction, b, f0=2):
    """Simulate and compare with every prediction.  Returns number of turns."""
    turns, info = build_batch(radii, gaps, base_offsets, direction, b, f0)
    ph = Phase(n)
    for idx, (h, side) in enumerate(turns):
        fw, rv = ph.turn(h, side)
        allx = set(fw) | set(rv)
        if idx < info["nsetup"]:
            assert allx == info["pred_setup"][idx], ("setup crossing set", idx)
            assert all(x % 3 == 1 for x in allx), "setup residue"
        else:
            pf, pr = info["pred_tail"][idx - info["nsetup"]]
            assert fw == pf and rv == pr, ("tail crossing set", idx)
            assert fw == info["lane_fw"][idx - info["nsetup"]], "lane formula"
            assert all(x % 3 == 2 for x in fw) and all(x % 3 == 0 for x in rv), "tail residue"
        if idx > 0:
            assert len(fw) == len(rv), "alternation"
    return len(turns)
