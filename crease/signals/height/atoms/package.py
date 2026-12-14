"""Package or verify the AOD-Cover experiments at the pinned input revision."""

from __future__ import annotations
import argparse
from collections import Counter
import csv
from hashlib import sha256
import json
import lzma
from pathlib import Path
from zipfile import ZipFile

import verify


def encode(a):
    return " ".join(str(sum((v + 1) * 3**j for j, v in enumerate(row))) for row in a)


def matrices():
    with open("results.csv") as f:
        return {
            r["instance"]: [
                [int(x) // 3**j % 3 - 1 for j in range(int(r["cols"]))]
                for x in r["ternary_rows"].split()
            ]
            for r in csv.DictReader(f)
        }


def make(source, proofs):
    original = {
        r["instance"]: r
        for r in csv.DictReader((source / "results_all.csv").read_text().splitlines())
    }
    with (
        (proofs / "run.csv").open() as f,
        open("results.csv", "w", newline="") as dest,
        ZipFile("evidence.zip", "w") as z,
    ):
        rows = list(csv.DictReader(f))
        assert len(rows) == 161
        out = csv.writer(dest, lineterminator="\n")
        out.writerow(
            [
                "instance",
                "published_status",
                "last_reported",
                "optimum",
                "rows",
                "cols",
                "must_move",
                "closures",
                "active_ones",
                "choices",
                "nodes",
                "prep_s",
                "mip_s",
                "total_s",
                "ternary_rows",
            ]
        )
        for r in rows:
            name = r["instance"]
            x = original[name]
            file = source / x["folder"] / name
            a = verify.cells(file)
            out.writerow(
                [
                    name,
                    x["status"],
                    x["optimum"],
                    r["count"],
                    len(a),
                    len(a[0]),
                    sum(v == 1 for row in a for v in row),
                    r["closures"],
                    r["active_ones"],
                    r["choices"],
                    r["nodes"],
                    r["setup_s"],
                    r["milp_s"],
                    r["total_s"],
                    encode(a),
                ]
            )
            cert = proofs / (Path(name).stem + ".json.xz")
            z.writestr(cert.name, cert.read_bytes())


def replay(source):
    if source is not None:
        records = list(
            csv.DictReader((source / "results_all.csv").read_text().splitlines())
        )
        assert len(records) == 180
        original = {
            r["instance"]: r
            for r in records
            if (source / r["folder"] / r["instance"]).is_file()
        }
    m = matrices()
    totals = Counter()
    nodes = 0
    with open("results.csv") as f, ZipFile("evidence.zip") as z:
        table = list(csv.DictReader(f))
        assert len(m) == len(table) == len(z.namelist()) == 161
        if source is not None:
            assert set(original) == set(m)
        for r in table:
            name = r["instance"]
            a = m[name]
            assert len(a) == int(r["rows"]) and len(a[0]) == int(r["cols"])
            assert encode(a) == r["ternary_rows"]
            packet = json.loads(lzma.decompress(z.read(Path(name).stem + ".json.xz")))
            if source is not None:
                x = original[name]
                file = source / x["folder"] / name
                assert packet["sha256"] == sha256(file.read_bytes()).hexdigest()
                assert a == verify.cells(file)
                assert (
                    x["status"] == r["published_status"]
                    and x["optimum"] == r["last_reported"]
                )
            k = int(r["optimum"])
            assert len(packet["activations"]) == k
            verify.upper(a, packet["activations"])
            visited = verify.lower(a, packet["points"], packet["tree"], k - 1)
            assert visited == int(r["nodes"])
            nodes += visited
            assert k == int(r["last_reported"])
            totals[r["published_status"]] += 1
    assert totals == {"timeout": 32, "optimal": 129}
    print(
        "Verified",
        len(m),
        "matrices. Published status",
        dict(totals),
        "proof nodes",
        nodes,
    )
    if source is not None:
        print("Public input files and CSV matched")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions.")
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--source", type=Path)
    p.add_argument("--build", type=Path, help="freshly generated proofs to package")
    args = p.parse_args()
    if args.build:
        assert args.source
        make(args.source, args.build)
    replay(args.source)
