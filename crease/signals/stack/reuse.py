"""Strict all-layer trees that reuse a thick region in two separate calls.

A leaf is a signed nonzero integer, or None for +1. A node is
((small, first), (large, second)). Distances use the common parent top.
compile_tree produces a single phase. uniform and periodic build complete
programs by tiling the designated outputs. See reuse.md for the proof.
"""


def _opposite(face):
    if face not in ("M", "V"):
        raise ValueError("face must be M or V")
    return "V" if face == "M" else "M"


def _leaf(tree):
    return tree is None or type(tree) is int


def _tail(tree):
    return 1 if tree is None else tree


def _shape(tree):
    if _leaf(tree):
        if tree == 0:
            raise ValueError("zero terminal distance")
        return 0, abs(_tail(tree))
    (small, first), (large, second) = tree
    d1, s1 = _shape(first)
    d2, s2 = _shape(second)
    if type(small) is not int or type(large) is not int:
        raise TypeError("radii must be integers")
    if d1 != d2 or small < 8 * s1 or large < 8 * s2 or large < 4 * small:
        raise ValueError("expected equal depth and separated positive radii")
    return d2 + 1, large + s2


def depth(tree):
    """Depth zero is one tail after the initial fold."""
    return _shape(tree)[0]


def extent(tree):
    """Largest absolute distance between the first pivot and any bend."""
    return _shape(tree)[1]


def compile_tree(c, tree, face="M"):
    """Emit a list of ordinary (hinge, moving side, sense) triples."""
    if type(c) is not int:
        raise TypeError("the initial pivot must be integral")
    _shape(tree)
    sense = _opposite(face)
    phase = [(c, "R", "M")]

    def emit(top, node):
        if _leaf(node):
            t = _tail(node)
            phase.append((top - abs(t), "R", sense if t > 0 else face))
        else:
            for gap, child in node:
                phase.append((top - gap, "R", "M"))
                emit(top - gap, child)

    emit(c, tree)
    return phase


def targets(c, tree, face="M"):
    """Designated final writes only, in flat material coordinates."""
    if type(c) is not int:
        raise TypeError("the initial pivot must be integral")
    _opposite(face)
    d = depth(tree)
    out = {}

    def collect(center, node):
        if _leaf(node):
            out[center + _tail(node)] = face
        else:
            for gap, child in node:
                collect(center - gap, child)
                collect(center + gap, child)

    collect(c, tree)
    assert len(out) == 4**d
    return out


def example(d):
    """A compact reproducible tree, with all starts on one residue class."""
    if type(d) is not int or d < 0:
        raise ValueError("nonnegative integer depth required")
    tree = None
    for _ in range(d):
        gap = 6 * ((8 * extent(tree) + 5) // 6)
        tree = (gap, tree), (4 * gap, tree)
    return tree


def tile(d):
    """Tree whose selected offsets are a direct summand of the integers."""
    if type(d) is not int or d < 0:
        raise ValueError("nonnegative integer depth required")
    tree = None
    for i in range(d):
        v = 12 * 64**i
        tree = (v, tree), (5 * v, tree)
    return tree


_DIGITS = {
    (a + b) % 64: a
    for a in (-5, -1, 1, 5)
    for j in range(8)
    for b in (8 * j, 8 * j + 1)
}


def tile_center(x, d):
    """Recover the unique center of the tile containing x ≡ 2 mod 3."""
    if x % 3 != 2:
        raise ValueError("expected residue two")
    q = (x - 2) // 12
    c = x - 1
    v = 12
    for _ in range(d):
        a = _DIGITS[q % 64]
        q = (q - a) // 64
        c -= a * v
        v *= 64
    return c


def uniform(n, stack, face="M", *, hinge=None):
    """Full program for a uniform word under a global stack cap and optional straight-load cap."""
    if type(n) is not int or n < 0 or type(stack) is not int or stack < 2:
        raise ValueError("nonnegative integer length and stack >= 2 required")
    if hinge is not None and (type(hinge) is not int or hinge < 1):
        raise ValueError("hinge must be a positive integer")
    _opposite(face)
    program = []

    def fill(m, offset, stride):
        def single(x):
            program.append([(offset + stride * x, "R", face)])

        if m < 128 or stack < 10 or (hinge is not None and hinge < 4):
            for x in range(1, m + 1):
                single(x)
            return
        d = 1
        while (
            128 ** (d + 1) <= m
            and 6 * 2 ** (d + 1) - 2 <= stack
            and (hinge is None or 2 ** (d + 2) <= hinge)
        ):
            d += 1
        tree = tile(d)
        s = extent(tree)
        shape = compile_tree(0, tree, face)
        seen = set()
        for x in range(2, m + 1, 3):
            c = tile_center(x, d)
            if c - s < 1 or c + s > m:
                single(x)
            elif c not in seen:
                seen.add(c)
                program.append(
                    [(offset + stride * (c + h), side, f) for h, side, f in shape]
                )
        fill(m // 3, offset, 3 * stride)
        fill((m + 2) // 3, offset - 2 * stride, 3 * stride)

    fill(n, 0, 1)
    return program


def periodic(n, pattern, stack, *, hinge=None):
    """Apply one uniform program to each arithmetic progression of sites."""
    if (
        type(n) is not int
        or n < 0
        or not isinstance(pattern, str)
        or not pattern
        or set(pattern) - set("MV")
    ):
        raise ValueError("expected a nonnegative length and nonempty M/V period")
    program = []
    p = len(pattern)
    for j, face in enumerate(pattern[:n], start=1):
        for phase in uniform(1 + (n - j) // p, stack, face, hinge=hinge):
            program.append([(j + (h - 1) * p, s, f) for h, s, f in phase])
    return program
