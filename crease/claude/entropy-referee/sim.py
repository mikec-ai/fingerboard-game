"""Entropy-referee simulator: whole integer line, all-layer turns, carried or strict tips.

Written from the model statement.  State = list of straight pieces (lo, hi, s, c): material x in
[lo, hi] sits at world s*x + c (s=+1 forward, s=-1 reversed).  Piece ends are exactly the points
creased earlier in this phase (tips).  turn(h, side):
  - a material point strictly inside a piece at world h is a straight crossing: it is creased; it
    must be an integer site in 1..n, else Illegal (end-free rule);
  - a material point at a piece end at world h is an old tip: carried (no write) or Illegal (strict);
  - at least one new crease is required;
  - side 'R': everything at world > h is reflected (x -> 2h - x), all layers; 'L' the mirror.
Returns (fresh, tips): fresh = {site: slope of its layer}, tips = set of old-tip sites on the hinge.
A sense z written by the turn gives site x the sign z*slope (flipped on reversed layers).
"""
from math import inf


class Illegal(Exception):
    pass


class Phase:
    def __init__(self, n, strict=False):
        self.n, self.strict = n, strict
        self.pieces = [(-inf, inf, 1, 0)]
        self.turns = 0

    def turn(self, h, side='R'):
        fresh, tips, new = {}, set(), []
        want = 1 if side == 'R' else -1
        for lo, hi, s, c in self.pieces:
            x = (h - c) * s
            if x == lo or x == hi:
                tips.add(x)
                parts = ((lo, hi),)
            elif lo < x < hi:
                if x != int(x) or not 1 <= x <= self.n:
                    raise Illegal(f'turn {self.turns+1}: hinge {h} bends non-site {x}')
                fresh[int(x)] = s
                parts = ((lo, x), (x, hi))
            else:
                parts = ((lo, hi),)
            for a, b in parts:
                if a == -inf:
                    sg = -s
                elif b == inf:
                    sg = s
                else:
                    m2 = s * (a + b) + 2 * c - 2 * h
                    sg = (m2 > 0) - (m2 < 0)
                if sg == want:
                    new.append((a, b, -s, 2 * h - c))
                else:
                    new.append((a, b, s, c))
        if tips and self.strict:
            raise Illegal(f'turn {self.turns+1}: old tips on hinge {h}: {sorted(tips)[:6]}')
        if not fresh:
            raise Illegal(f'turn {self.turns+1}: hinge {h} bends nothing')
        self.pieces = new
        self.turns += 1
        return fresh, tips


def run(n, program, strict=False):
    """program: list of phases; phase: list of (h, side, sense).  Returns final ink dict."""
    ink = {}
    for phase in program:
        ph = Phase(n, strict)
        for h, side, z in phase:
            fresh, _ = ph.turn(h, side)
            for x, s in fresh.items():
                ink[x] = z * s
    return ink
