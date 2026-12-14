"""Same-host, short wall-time check against the published encoding."""

import argparse
import csv
import json
import lzma
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
import time

import verify


def trial(command, seconds):
    start = time.monotonic()
    try:
        p = subprocess.run(
            command,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=seconds,
            text=True,
        )
    except subprocess.TimeoutExpired:
        return "timeout", round(time.monotonic() - start, 3)
    assert p.returncode in (0, 10, 30), p.stdout[-500:]
    return p.stdout, round(time.monotonic() - start, 3)


def run(args):
    v = subprocess.check_output(
        [args.clingo_python, "-m", "clingo", "--version"], text=True
    )
    assert "5.6.2" in v
    instances = sorted((args.source / "306").glob("*.lp"))
    assert len(instances) == 20
    with TemporaryDirectory() as fresh:
        rows = csv.writer(sys.stdout, lineterminator="\n")
        rows.writerow(
            [
                "instance",
                "wall_limit_s",
                "clingo_opt",
                "candidate_opt",
                "clingo_s",
                "candidate_s",
            ]
        )
        for i, path in enumerate(instances):
            asp = [
                args.clingo_python,
                "-m",
                "clingo",
                str(args.source / "cover_clean.lp"),
                str(path),
                "--opt-mode=opt",
            ]
            candidate = [
                sys.executable,
                "-B",
                "-c",
                "from solve import one,Path; import sys; one(tuple(map(Path,sys.argv[1:])))",
                str(path),
                fresh,
            ]
            tasks = [asp, candidate]
            results = [
                trial(task, args.seconds) for task in tasks[:: (-1 if i % 2 else 1)]
            ]
            if i % 2:
                results.reverse()
            (a, t1), (b, t2) = results
            if a != "timeout":
                assert "OPTIMUM FOUND" in a, a[-400:]
                a = int(re.findall(r"Optimization:\s+(\d+)", a)[-1])
            if b != "timeout":
                data = Path(fresh, path.stem + ".json.xz").read_bytes()
                b, _ = verify.check(path, json.loads(lzma.decompress(data)))
            rows.writerow([path.name, args.seconds, a, b, t1, t2])
            sys.stdout.flush()


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions")
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("source", type=Path)
    p.add_argument("clingo_python")
    p.add_argument("--seconds", type=float, default=3.0)
    run(p.parse_args())
