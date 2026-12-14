"""Execute the finite controls in the two notes and replay standalone programs."""

from pathlib import Path
import subprocess
import sys


def run():
    if not __debug__:
        raise SystemExit("Use Python without -O to retain the checks.")
    here = Path(__file__).resolve().parent
    for name in ("code.md", "cover.md"):
        code = (here / name).read_text().split("```python\n")[1].split("```")[0]
        print(name, flush=True)
        subprocess.run([sys.executable, "-B", "-c", code], cwd=here, check=True)
    for name in (
        "guards.py",
        "modes.py",
        "hard.py",
        "precision.py",
        "review_real.py",
        "review_relu.py",
    ):
        extra = ["--full"] if name == "review_real.py" else []
        print(name, flush=True)
        subprocess.run([sys.executable, "-B", name, *extra], cwd=here, check=True)


if __name__ == "__main__":
    run()
