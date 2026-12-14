"""Exact finite tests for the manuscript's worked phase and change of measure."""

from collections import defaultdict
from fractions import Fraction as F
from itertools import permutations, product


def fold(hinges):
    # Replay the left-moving phase on [0,n+1]. Off the tested interval
    # there can be no hit: x<0 goes beyond 9986, x>n+1 stays fixed.
    pos = list(range(12290))
    forward = []
    for h in hinges:
        sites = [i for i, y in enumerate(pos) if y == h]
        assert sites and all(0 < i < 12289 for i in sites)
        tips = [i for i in sites if pos[i - 1] == pos[i + 1]]
        if tips:
            return tips
        forward.append([i for i in sites if pos[i - 1] < pos[i + 1]])
        pos = [h + abs(y - h) for y in pos]
    return forward


def phase():
    prefix = [4993, 5113, 6073, 6937, 6938, 6944]
    rows = fold(prefix + [6956])
    forward = [i for row in rows[-3:] for i in row]
    assert len(set(forward)) == 18
    assert all(i % 3 == 2 for i in forward)
    assert all(i % 3 == 1 for row in rows[:4] for i in row)
    assert 6938 in (tips := fold(prefix + [6950])) and len(tips) == 12
    print("Tail crossings", *rows[-3:])
    print("Tip contacts with 6950", len(tips))


def weighted_trial(pool, tau, j, folds):
    """A tiny adaptive model with scales sampled without replacement.

    The base law chooses any pair uniformly at each step, including pairs
    from used scales. The tilted walk assigns zero mass to repeated scales.
    """
    threshold = F(1)
    pending = {(0, frozenset()): (F(1), F(1))}
    done = []
    expected_steps = F(0)
    for _ in range(folds):
        following = defaultdict(lambda: (F(0), F(0)))
        for (b, used), (mass, tilted) in pending.items():
            allowed = [(s, v) for s, v in pool if s not in used and v >= 0]
            total = sum(tau**v for _, v in allowed)
            z = total / len(pool)
            assert z >= threshold
            expected_steps += tilted
            for s, v in allowed:
                base = mass / len(pool)
                change = tilted * tau**v / total
                if b + v >= j:
                    done.append((base, change, b + v))
                else:
                    state = (b + v, used | {s})
                    p, q = following[state]
                    following[state] = (p + base, q + change)
        pending = following
    assert sum(v for _, v, _ in done) + sum(v for _, v in pending.values()) == 1
    assert all(q <= p * tau ** (j + 1) for p, q, _ in done)
    return done, expected_steps


def change_of_measure():
    # Catch a false stronger bound after overshooting by one endpoint.
    # Every draw scores two with probability 1/8 and is invalid otherwise.
    # With tau=3 the weighted mass is 9/8. The ratio on success is 8 > 3.
    pool = [(0, 2)] + [(i, -1) for i in range(1, 8)]
    done, _ = weighted_trial(pool, F(3), 1, 1)
    assert done == [(F(1, 8), F(1), 2)]
    count = 0
    for values in permutations((-1, 0, 1, 2)):
        pool = list(enumerate(values)) + [(i, 2) for i in range(4, 8)]
        for tau, j in product([F(5, 2), F(3), F(7, 2)], range(1, 6)):
            weighted_trial(pool, tau, j, 3)
            count += 1
    print("Exact tilted trials", count, "plus one overshoot control")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Use Python without -O.")
    phase()
    change_of_measure()
