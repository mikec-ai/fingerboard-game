"""Referee's strict simulator, written from the model statement only.

Integer line. Target sites 1..n. Sites 0 and n+1 stand for the start of the two
infinite rays (the ray continues rigidly beyond them).  A phase starts flat.
turn(h, side, face): reflect every material point whose world coordinate is on
the chosen side of h.  Every material point lying on h is creased; it must be
a site in 1..n (end-free), must not have been creased earlier in this phase
(strict tip rule), and at least one site must be creased.  Sign written =
face on forward layers, the opposite on reversed layers.  Last write wins.
"""
import numpy as np

FLIP = {"M": "V", "V": "M"}


class Illegal(Exception):
    pass


class Strip:
    def __init__(self, n):
        self.n = n
        self.sign = np.zeros(n + 2, dtype=np.int8)  # 0 none, 1 M, 2 V
        self.turns = 0
        self.reset()

    def reset(self):
        self.f = np.arange(self.n + 2, dtype=np.int64)
        self.folded = np.zeros(self.n + 2, dtype=bool)

    def turn(self, h, side, face, want=None):
        """Returns (forward_sites, reversed_sites) creased by this turn."""
        f, n = self.f, self.n
        # rays: left ray = material x<=0, world f[0]+j*(f[0]-f[1]), j>=0
        if (h - f[0]) * (f[0] - f[1]) >= 0:
            raise Illegal(f"hinge {h} creases the left exterior ray")
        if (h - f[n + 1]) * (f[n + 1] - f[n]) >= 0:
            raise Illegal(f"hinge {h} creases the right exterior ray")
        at = np.nonzero(f == h)[0]
        if at.size == 0:
            raise Illegal(f"hinge {h} bends nothing")
        if self.folded[at].any():
            bad = at[self.folded[at]]
            raise Illegal(f"old tip(s) {bad[:5].tolist()} on hinge {h}")
        lo, hi = f[at - 1], f[at + 1]
        # a never-creased site has its two neighbours on opposite sides
        if not (np.abs(hi - lo) == 2).all():
            raise AssertionError("simulator invariant: straight site with equal neighbours")
        fwd = hi > lo
        code = 1 if face == "M" else 2
        self.sign[at[fwd]] = code
        self.sign[at[~fwd]] = 3 - code
        self.folded[at] = True
        if side == "R":
            m = f > h
        elif side == "L":
            m = f < h
        else:
            raise ValueError(side)
        f[m] = 2 * h - f[m]
        self.turns += 1
        return at[fwd], at[~fwd]

    def run(self, program):
        """program = list of phases, each a list of (hinge, side, face)."""
        for phase in program:
            self.reset()
            for h, side, face in phase:
                self.turn(h, side, face)
        return self.turns

    def phase_windowed(self, phase):
        """Same semantics as reset()+turn()..., but only the material window that the
        phase can touch is simulated; everything outside is a rigid ray.  If the phase is
        legal in the window it is legal on the full strip with identical creases (a window
        end is either the true strip end or interior material that the ray test protects).
        Returns list of (forward_sites, reversed_sites) in global coordinates."""
        hs = [h for h, _, _ in phase]
        span = max(hs) - min(hs)
        a = max(1, min(hs) - span - 2)
        b = min(self.n, max(hs) + span + 2)
        sub = Strip.__new__(Strip)
        sub.n = b - a + 1
        sub.sign = np.zeros(sub.n + 2, dtype=np.int8)
        sub.turns = 0
        sub.reset()
        out = []
        for h, side, face in phase:
            fw, rv = sub.turn(h - (a - 1), side, face)
            out.append((fw + (a - 1), rv + (a - 1)))
        w = sub.sign[1:-1]
        seg = self.sign[a:b + 1]
        seg[w != 0] = w[w != 0]
        self.turns += sub.turns
        return out

    def word(self):
        return "".join("?MV"[c] for c in self.sign[1 : self.n + 1])


def replay(word, program):
    s = Strip(len(word))
    s.run(program)
    got = s.word()
    if got != word:
        bad = [i + 1 for i, (a, b) in enumerate(zip(got, word)) if a != b]
        raise Illegal(f"final word differs at {len(bad)} sites, first {bad[:5]}")
    return s.turns
