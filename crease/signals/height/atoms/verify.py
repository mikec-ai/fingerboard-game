"""Check AOD-Cover optimality via direct integer witnesses. No solver import."""

from __future__ import annotations
import argparse
from collections import Counter
import csv
import hashlib
import json
import lzma
from pathlib import Path
import re

import numpy as np
from scipy.sparse import csr_matrix

PIN = "2b395db866e8517cf50a978849065cb9cdb01e87"


def cells(path):
    """Use only numeric facts. Reject duplicate or missing coordinates."""
    lines = path.read_text().splitlines()
    facts = "".join("".join(line.split("%")[0].split()) for line in lines)
    chunks = facts.rstrip(".").split(".")
    n, m = map(int, re.fullmatch(r"dim\((\d+),(\d+)\)", chunks[0]).groups())
    assert 1 <= n <= 20 and 1 <= m <= 20
    a = [[None] * m for _ in range(n)]
    for clause in chunks[1:]:
        i, j, v = map(
            int, re.fullmatch(r"cell\((\d+),(\d+),(-?\d+)\)", clause).groups()
        )
        assert v in (-1, 0, 1) and a[i][j] is None
        a[i][j] = v
    assert all(None not in row for row in a)
    return a


def upper(a, blocks):
    n, m = len(a), len(a[0])
    hit = set()
    assert 0 < len(blocks) <= min(n, m)
    for rows, cols in blocks:
        assert (
            type(rows) is type(cols) is int and 0 < rows < 1 << n and 0 < cols < 1 << m
        )
        for i in range(n):
            if (rows >> i) & 1:
                for j in range(m):
                    if (cols >> j) & 1:
                        assert a[i][j] != 0
                        hit.add((i, j))
    assert all(a[i][j] != 1 or (i, j) in hit for i in range(n) for j in range(m))


def possibilities(a, points):
    """For each subset of columns collect all forbidden rows as a union.
    Saturate both shores and project onto the requested lower-bound points.
    This uses the opposite orientation from the optimizer.
    """
    n, m = len(a), len(a[0])
    assert 1 <= len(points) <= n * m and len({tuple(p) for p in points}) == len(points)
    for i, j in points:
        assert type(i) is type(j) is int and 0 <= i < n and 0 <= j < m and a[i][j] == 1
    bad = [sum(1 << i for i in range(n) if a[i][j] == 0) for j in range(m)]
    forbidden = [0]
    for col in bad:
        forbidden += [prev | col for prev in forbidden]
    patterns = set()
    for absent in set(forbidden):
        mask = 0
        for v, (i, j) in enumerate(points):
            if not (absent >> i) & 1 and bad[j] | absent == absent:
                mask |= 1 << v
        if mask:
            patterns.add(mask)
    maxima = []
    for mask in sorted(patterns, key=lambda x: (-x.bit_count(), x)):
        if all(mask | sup != sup for sup in maxima):
            maxima.append(mask)
    return maxima


def lower(a, points, tree, k):
    masks = possibilities(a, points)
    valid = set(masks)
    d = len(points)
    incidence = csr_matrix(
        np.array(
            [[(mask >> i) & 1 for i in range(d)] for mask in masks], dtype=np.int64
        )
    )
    support = [np.array([bool((x >> i) & 1) for x in masks]) for i in range(d)]
    count = 0

    def visit(node, remaining, budget):
        nonlocal count
        count += 1
        assert len(node) in (1, 3) and budget >= 0
        y = node[0]
        # Integer arithmetic. There are at most 400 terms, each <=10^8.
        assert len(y) == d and all(type(v) is int and 0 <= v <= 100_000_000 for v in y)
        assert all(not v or ((remaining >> i) & 1) for i, v in enumerate(y))
        costs = incidence @ np.asarray(y, dtype=np.int64)
        cap = int(costs.max())
        total = sum(y)
        if len(node) == 1:
            assert total > budget * cap
            return
        pivot, children = node[1:]
        assert (
            type(pivot) is int
            and 0 <= pivot < d
            and (remaining >> pivot) & 1
            and budget > 0
        )
        threshold = total - (budget - 1) * cap
        accepted = []
        for mask, child in children:
            assert type(mask) is int and mask in valid and (mask >> pivot) & 1
            visit(child, remaining & ~mask, budget - 1)
            accepted.append(remaining & mask)
        for j in np.flatnonzero(support[pivot] & (costs >= threshold)):
            paid = masks[j] & remaining
            assert any(paid & child == paid for child in accepted)

    visit(tree, (1 << d) - 1, k)
    return count


def check(path, packet):
    assert packet["sha256"] == hashlib.sha256(path.read_bytes()).hexdigest()
    a = cells(path)
    blocks = packet["activations"]
    upper(a, blocks)
    visits = lower(a, packet["points"], packet["tree"], len(blocks) - 1)
    return len(blocks), visits


def run(source, proofs, case=None):
    rows = list(csv.DictReader((source / "results_all.csv").open()))
    assert len(rows) == len({x["instance"] for x in rows}) == 180
    totals = Counter()
    count = 0
    for row in rows:
        path = source / row["folder"] / row["instance"]
        if case and path.stem != case:
            continue
        if not path.exists():
            assert row["folder"] == "255"
            totals["missing"] += 1
            continue
        data = lzma.decompress((proofs / (path.stem + ".json.xz")).read_bytes())
        optimum, nodes = check(path, json.loads(data))
        old = int(row["optimum"])
        if row["status"] == "optimal":
            assert old == optimum, (path, old, optimum)
        if row["status"] == "timeout":
            assert optimum <= old
        totals[row["status"]] += 1
        totals["lower than incumbent"] += int(optimum < old)
        totals["verified"] += 1
        count += nodes
        print(path.name, optimum, nodes, flush=True)
    assert totals["verified"]
    if case is None:
        assert totals["verified"] == 161 and totals["missing"] == 19
    print("Verified counts", dict(totals), "proof nodes", count)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Do not disable assertions.")
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source", type=Path)
    p.add_argument("proofs", type=Path)
    p.add_argument("--case")
    args = p.parse_args()
    run(args.source, args.proofs, args.case)
