"""Audit Grid and Lossy in a fresh Study 019 source build, with Lean 4.19.0."""

import argparse
from pathlib import Path
from shutil import copyfile
from subprocess import check_output, run
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
LAB = "0db6b732ba4fa55b91a4c22a721e1abe53f18136"
PACKET = "345f0e377b729ca39ffd2ac99aefe4f2331d1237"


def source_tree(dest):
    """Read from the supplied offline snapshot, or fetch pinned local Git objects."""
    offline = HERE / "study019"
    for folder, names in {
        "reset": [
            "Geometry.lean",
            "Counts.lean",
            "Potential.lean",
            "Scores.lean",
            "Full.lean",
        ],
        "signals": ["AllPacket.lean"],
        "referee": ["Mass.lean", "credit.py"],
        "credits": ["verify.py", "check.py"],
    }.items():
        if folder == "credits":
            if offline.is_dir():
                names.extend(
                    sorted(p.name for p in (offline / "credits").glob("*.lean"))
                )
            else:
                names.extend(
                    x
                    for x in check_output(
                        [
                            "git",
                            "ls-tree",
                            "--full-tree",
                            "--name-only",
                            LAB + ":crease/credits",
                        ],
                        cwd=HERE,
                        text=True,
                    ).splitlines()
                    if x.endswith(".lean")
                )
        d = dest / folder
        d.mkdir(parents=True, exist_ok=True)
        for name in names:
            out = d / name
            if offline.is_dir():
                copyfile(offline / folder / name, out)
            else:
                ref = PACKET if folder == "signals" else LAB
                out.write_bytes(
                    check_output(
                        ["git", "show", f"{ref}:crease/{folder}/{name}"], cwd=HERE
                    )
                )


if __name__ == "__main__":
    arg = argparse.ArgumentParser(description=__doc__)
    arg.add_argument("--lean", default="lean")
    arg.add_argument("--output", type=Path)
    args = arg.parse_args()
    with TemporaryDirectory(prefix="grid-") as d:
        root = Path(d)
        source_tree(root)
        for name in ("Grid.lean", "Lossy.lean"):
            copyfile(HERE / name, root / "credits" / name)
        cmd = [
            sys.executable,
            "-B",
            str(root / "credits/verify.py"),
            "--lean",
            args.lean,
        ]
        if args.output:
            cmd.extend(["--output", str(args.output.resolve())])
        run(cmd, check=True)
