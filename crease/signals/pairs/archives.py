"""Per-file compressed lengths in bytes. No access to labels or neighboring files."""

from concurrent.futures import ProcessPoolExecutor
import csv
import gzip
import lzma
from pathlib import Path
import sys
import zstandard as zstd

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import codec


def one(b):
    g = gzip.compress(b, compresslevel=9, mtime=0)
    assert gzip.decompress(g) == b
    x = lzma.compress(b, preset=6)
    assert lzma.decompress(x) == b
    z = zstd.ZstdCompressor(level=9).compress(b)
    assert zstd.ZstdDecompressor().decompress(z) == b
    outputs = codec.trials(b)
    for v in outputs.values():
        assert codec.decode(v) == b
    return (
        len(g),
        len(x),
        len(z),
        len(outputs["basic"]),
        len(outputs["unsigned"]),
        len(outputs["full"]),
    )


def main(folder, workers):
    data = (folder / "pairs.bin").read_bytes()
    assert len(data) == 3072 * 1024
    files = [data[i : i + 1024] for i in range(0, len(data), 1024)]
    with (
        ProcessPoolExecutor(max_workers=workers) as pool,
        (folder / "archives.csv").open("w") as f,
    ):
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["file", "gzip9", "xz6", "zstd9", "basic", "unsigned", "apc1"])
        for i, row in enumerate(pool.map(one, files, chunksize=6)):
            w.writerow([i, *row])
            if i % 512 == 511:
                print(i + 1, "archives checked per method", flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required")
    main(Path(sys.argv[1]), int(sys.argv[2]) if len(sys.argv) > 2 else 3)
