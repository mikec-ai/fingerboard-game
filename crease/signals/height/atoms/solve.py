"""Generate an AOD-Cover certificate. Verification is a separate program."""

from __future__ import annotations

import csv
import hashlib
import json
import lzma
import re
import time
import argparse
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor

import numpy as np
import highspy
from scipy.sparse import csr_matrix
from scipy.optimize import milp, LinearConstraint


def read(path):
    text = path.read_text()
    n, m = map(int, re.search(r"dim\((\d+),(\d+)\)", text).groups())
    mat = np.full((n, m), 9, dtype=np.int32)
    for i, j, x in re.findall(r"cell\((\d+),(\d+),\s*(-?\d+)\)", text):
        assert mat[int(i), int(j)] == 9
        mat[int(i), int(j)] = int(x)
    assert np.all(abs(mat) <= 1)
    return mat


def reduction(mat):
    n, m = mat.shape
    allowed = [sum((int(x) != 0) << j for j, x in enumerate(row)) for row in mat]
    cols = {(1 << m) - 1}
    for mask in allowed:
        cols.update([x & mask for x in cols])
    blocks = []
    for c in sorted(cols):
        if c:
            r = sum((x & c == c) << i for i, x in enumerate(allowed))
            if r:
                blocks.append((r, c))
    rect = np.array(blocks, dtype=np.int64)
    i, j = np.where(mat == 1)
    a = (rect[:, 0] >> i[:, None]) & (rect[:, 1] >> j[:, None]) & 1
    points = np.array([i, j]).T
    initial = len(rect)
    while True:
        h, w = a.shape
        overlap = a @ a.T
        degree = np.diag(overlap)
        contained = overlap == degree[:, None]
        ties = np.arange(h)[:, None] < np.arange(h)
        drop = (contained & ((overlap < degree[None, :]) | ties)).any(axis=0)
        a = a[~drop]
        points = points[~drop]
        masks = [
            int.from_bytes(np.packbits(col, bitorder="little"), "little") for col in a.T
        ]
        chosen = []
        for j in sorted(range(w), key=lambda j: -masks[j].bit_count()):
            if not any(masks[j] & masks[old] == masks[j] for old in chosen):
                chosen.append(j)
        rect = rect[chosen]
        a = a[:, chosen]
        if a.shape == (h, w):
            return points.tolist(), rect, a, initial


class Tree:
    """LP weights accelerate the search. Only their rounded integers are trusted."""

    def __init__(self, a):
        m, n = a.shape
        h = highspy.Highs()
        self.h = h
        for x, y in [
            ("output_flag", False),
            ("threads", 1),
            ("presolve", "off"),
            ("solver", "simplex"),
        ]:
            h.setOptionValue(x, y)
        h.addVars(n, np.zeros(n), np.full(n, np.inf))
        h.changeColsCost(n, np.arange(n, dtype=np.int32), np.ones(n))
        f = csr_matrix(a)
        h.addRows(m, np.ones(m), np.full(m, np.inf), f.nnz, f.indptr, f.indices, f.data)
        self.a = a
        self.m = m
        self.indices = np.arange(m, dtype=np.int32)
        self.ub = np.full(m, np.inf)
        self.calls = 0
        self.choices = f
        self.costs = f.T.tocsr()
        self.masks = [
            int.from_bytes(np.packbits(col, bitorder="little"), "little") for col in a.T
        ]

    def exclude(self, pending, budget):
        self.calls += 1
        assert pending.any()
        h = self.h
        h.changeRowsBounds(self.m, self.indices, pending, self.ub)
        h.run()
        sol = h.getSolution()
        y = np.rint(np.maximum(sol.row_dual, 0.0) * 100000 * pending).astype(np.int64)
        cost = self.costs @ y
        t = cost.max()
        if y.sum() > budget * t:
            return [y.tolist()]
        assert budget > 0
        live = cost >= y.sum() - (budget - 1) * t
        pivot = int(np.argmin(np.where(pending, self.choices @ live, 1e10)))
        children = []
        visited = []
        remain = int.from_bytes(np.packbits(pending, bitorder="little"), "little")
        for j in np.flatnonzero(self.a[pivot] & live):
            hit = self.masks[j] & remain
            if any(hit & old == hit for old in visited):
                continue
            visited.append(hit)
            children.append(
                [self.masks[j], self.exclude(pending & (1 - self.a[:, j]), budget - 1)]
            )
        return [y.tolist(), pivot, children]


def one(args):
    path, output = args
    start = time.monotonic()
    mat = read(path)
    p, rect, a, initial = reduction(mat)
    preprocess = time.monotonic() - start
    bound = milp(
        np.ones(len(rect)),
        constraints=LinearConstraint(a, 1, np.inf),
        integrality=1,
        options={"mip_rel_gap": 0, "time_limit": 300},
    )
    assert bound.x is not None
    witness = rect[bound.x > 0.5].tolist()
    milp_time = time.monotonic() - start - preprocess
    tree = Tree(a)
    proof = tree.exclude(np.ones(len(p), dtype=np.int32), len(witness) - 1)
    total = time.monotonic() - start
    packet = {
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
        "activations": witness,
        "points": p,
        "tree": proof,
    }
    data = lzma.compress(json.dumps(packet, separators=(",", ":")).encode(), preset=1)
    (output / (path.stem + ".json.xz")).write_bytes(data)
    row = [
        path.name,
        len(witness),
        initial,
        len(p),
        len(rect),
        tree.calls,
        round(preprocess, 4),
        round(milp_time, 4),
        round(total, 4),
        len(data),
    ]
    print(*row, flush=True)
    return row


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--jobs", type=int, default=1)
    p.add_argument("--group", type=int)
    p.add_argument("--case", type=str)
    args = p.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    paths = [
        x
        for x in args.source.glob("[0-9]*/*.lp")
        if (args.group is None or x.parent.name == str(args.group))
        and (args.case is None or x.stem == args.case)
    ]
    assert paths
    paths.sort(key=lambda x: (-int(x.parent.name), x.stem))
    with ProcessPoolExecutor(args.jobs) as pool:
        rows = list(pool.map(one, [(x, args.output) for x in paths]))
    with (args.output / "run.csv").open("w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(
            [
                "instance",
                "count",
                "closures",
                "active_ones",
                "choices",
                "nodes",
                "setup_s",
                "milp_s",
                "total_s",
                "bytes",
            ]
        )
        w.writerows(rows)


if __name__ == "__main__":
    main()
