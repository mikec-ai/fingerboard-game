"""Secondary comparison with XZ's built-in delta filter, after unblinding."""

from pathlib import Path
from runpy import run_path
import csv
import sys
from hashlib import sha256

utils = run_path(str(Path(__file__).with_name("all-bench.py")))
compress = utils["compress"]
# Give XZ exact known record distances, including the widths seen by APC1.
widths = {"kennedy.xls": 13, "ptt5": 216, "text": 16, "9 channels": 36}
log = csv.writer(sys.stdout, lineterminator="\n")
log.writerow(["suite", "file", "deltaWidth", "delta6", "delta9e", "sha256"])
for suite, name, data in utils["samples"](Path(sys.argv[1])):
    if suite == "control":
        break
    width = widths.get(name, 3 if suite == "MIT-BIH" else 1)
    sizes = []
    for level in ("6", "9e"):
        z = compress(
            data, "xz", f"--delta=dist={width}", f"--lzma2=preset={level}", "-T1"
        )
        assert compress(z, "xz", "-dc") == data
        sizes.append(len(z))
    log.writerow([suite, name, width, *sizes, sha256(data).hexdigest()])
    sys.stdout.flush()
