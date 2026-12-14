"""Exhaustive signed checks, a slow tiling control and finite proof-path tests."""

from itertools import product
from functools import lru_cache
from pathlib import Path
from random import Random
from runpy import run_path
from unittest.mock import patch

import capfold
from allfold import baseline

ROOT = Path(__file__).parent
audit = run_path(str(ROOT / "all-audit.py"))
C = (1, 2, 3, 4, 7, 8, 16, 32)


@lru_cache(None)
def tiling(word, cap):
    """Slow reference, construct every first block and count repairs directly."""
    if not word:
        return 0
    return min(
        sum(map(len, baseline(word[:m]))) + tiling(word[m:], cap)
        for j in range(cap.bit_length())
        if (m := (2 << j) - 1) <= len(word)
    )


def exhaustive():
    total = 0
    for n in range(11):
        for bits in product("MV", repeat=n):
            word = "".join(bits)
            for cap in C:
                costs = {}
                for mode in ("base", "fast", "segments", "proof", "auto"):
                    program = capfold.compile_word(word, cap, policy=mode)
                    costs[mode] = audit["replay"](word, program)
                    for phase in program:
                        trace = []
                        assert audit["_literal"](n, phase, trace) is not None
                        assert max(map(len, trace)) <= cap
                assert costs["auto"] == min(v for k, v in costs.items() if k != "auto")
                assert costs["segments"] == tiling(word, cap)
                if cap < 4 and len(set(word)) == 1:
                    assert costs["auto"] == n
                total += 1
    print("word/cap combinations through n=10", total, "programs", 5 * total)


def boundaries():
    rng = Random(181)
    for n in (767, 768, 769, 1259, 4129, 9000):
        for word in ("".join(rng.choices("MV", k=n)), "V" * n):
            for k in (3, 4, 5, 8, 16, 32, 63, 64, 10**40):
                p = capfold.compile_word(word, k, policy="fast")
                assert audit["replay"](word, p) <= n
    for word, cap in [("MX", 1), ("", True), (1, 8), ("M", 1.5), ("V", 0)]:
        try:
            capfold.compile_word(word, cap)
        except ValueError:
            pass
        else:
            raise AssertionError("invalid input accepted")
    print("108 boundary programs and 5 invalid inputs")


def lowered_threshold():
    # The asymptotic policy returns singletons at the measured lengths.
    # Exercise assembly separately with artificial L=4, s=2 and P=2.
    # Only the reserve parameter denominator is forced.
    for face in "MV":
        for first in (2, 5):
            word = face * 49152
            with patch.object(capfold, "isqrt", return_value=2):
                phases = list(capfold._proof_lane(word, first, 1, 4, 2))
            assert any(len(p) > 1 for p in phases)
            ink, _, _ = audit["_apply"](len(word), phases)
            assert ink[first - 1 :: 6] == word[first - 1 :: 6]
            other = 7 - first
            assert set(ink[other - 1 :: 6]) == {"?"}
            trace = []
            phase = next(p for p in phases if len(p) > 1)
            assert audit["_literal"](len(word), phase, trace) is not None
            assert max(map(len, trace)) == 4
    print("4 artificial-parameter lanes reached multi-turn packets")


if __name__ == "__main__":
    exhaustive()
    boundaries()
    lowered_threshold()
