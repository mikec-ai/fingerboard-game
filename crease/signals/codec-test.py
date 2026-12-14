"""Independent scalar reader and development checks for codec.py.

Use python3 -B codec-test.py. The two files suffice. No datasets required.
"""

import itertools
import lzma
import random
import struct
import zlib

import numpy as np

import codec


def scalar(blob):
    """Independent reader for the exact bit ordering, tail and recurrence."""
    tag, n, crc, width, kind, predictor, xz, a, b = struct.unpack_from(
        "<4sIIHBBBBB", blob
    )
    assert tag == b"APC1"
    nmask = (width + 7) // 8 if predictor == 3 else 0
    mask = blob[19 : 19 + nmask]
    payload = blob[19 + nmask :]
    if xz:
        payload = lzma.decompress(payload)
    if kind == 0:
        seq = payload
    else:
        seq = [byte >> k & 1 for byte in payload for k in range(7, -1, -1)]
        if kind == 3:
            seq = seq[:n]
    rows, rem = divmod(len(seq), width)
    out = bytearray()
    for i in range(rows):
        for j in range(width):
            value = seq[j * rows + i]
            if predictor == 1 and i:
                value = (value + out[-width]) % 256
            elif predictor == 2 and i:
                value ^= out[-width]
            elif predictor == 3 and (mask[j // 8] >> (7 - j % 8)) & 1:
                value ^= out[-1]
            out.append(value)
    if rem:
        out.extend(seq[-rem:])
    if kind == 3:
        out = bytes((a, b)[x] for x in out)
    elif kind in (1, 2):
        out = bytes(
            sum(out[i + k] << (k if kind == 2 else 7 - k) for k in range(8))
            for i in range(0, len(out), 8)
        )
    assert len(out) == n and zlib.crc32(out) == crc
    return bytes(out)


def check(blob, expected):
    assert scalar(blob) == expected
    assert codec.decode(blob) == expected


def reject(blob):
    try:
        codec.decode(blob)
    except ValueError:
        return
    raise AssertionError("corruption accepted")


def filters():
    rng = random.Random(2009)
    count = 0
    for n, w, kind, p in itertools.product(
        (0, 1, 2, 5, 8, 13, 21, 127, 257, 1007),
        (1, 2, 3, 5, 8, 13, 31, 257),
        range(4),
        range(4),
    ):
        if (p == 1 and kind != 0) or (p == 3 and w == 1):
            continue
        alpha = (29, 219)
        d = rng.randbytes(n) if kind != 3 else bytes(rng.choices(alpha, k=n))
        v = codec._units(d, kind, alpha)
        groups = [b""]
        if p == 3:
            groups = [
                np.packbits([0] + bits).tobytes()
                for bits in ([1] * (w - 1), [1] + rng.choices([0, 1], k=w - 2))
            ]
        for mask in groups:
            payload = codec._filter(v, kind, w, p, mask)
            blob = codec._frame(d, payload, kind, w, p, mask, alpha, False)
            check(blob, d)
            count += 1
    return count


def collisions():
    # Dropping the pilot maps complementary groups to the very same string.
    def differences(x):
        return tuple(a ^ b for a, b in zip(x, x[1:]))

    for width in range(1, 10):
        words = list(itertools.product([0, 1], repeat=width))
        assert len(set(map(differences, words))) == len(words) // 2
        assert len({(w[0],) + differences(w) for w in words}) == len(words)


def noisy_groups(n=10000, width=37):
    """Six independent orientation bits per row hide periodic columns."""
    rng = np.random.default_rng(17)
    flips = rng.integers(0, 2, (n, 6), dtype=np.uint8)
    payload = np.stack(
        [np.arange(n) % period >= period // 2 for period in range(2, width + 2)], axis=1
    )
    return np.packbits(flips[:, np.arange(width) * 6 // width] ^ payload).tobytes()


def records():
    x = np.arange(4096, dtype=np.uint32)
    return (
        np.stack([((x // k) % 251) for k in range(1, 32)], axis=1)
        .astype(np.uint8)
        .tobytes()
    )


def public_api():
    rng = random.Random(89)
    cases = {
        "empty": b"",
        "tiny": b"ab",
        "edge": b"j" * 127,
        "reset": b"jk" * 64,
        "modular": bytes(range(256)) * 256,
        "noise": rng.randbytes(65536),
        "regular": records(),
        "oriented": noisy_groups(),
        "broken-prefix": rng.randbytes(65536) + noisy_groups(),
    }
    for name, data in cases.items():
        report = codec.trials(data)
        assert tuple(report) == codec.MODES
        sizes = [len(b) for b in report.values()]
        assert sizes == sorted(sizes, reverse=True) and max(sizes) <= len(data) + 19
        for blob in report.values():
            check(blob, data)
        best = report["full"]
        control = codec.matched(data, best)
        check(control, data)
        reject(best[:18])
        reject(best[:-1])
        reject(best + b"!")
        reject(best[:8] + bytes([best[8] ^ 1]) + best[9:])
        reject(best[:12] + b"\0\0" + best[14:])
        print(name, len(data), *sizes, len(control), codec.describe(best))
        if name == "oriented":
            assert len(best) < min(len(control), len(report["unsigned"]))
            assert codec.encode(data) == best
            assert "/polarity/" in codec.describe(best)
            reject(best[:19] + bytes([best[19] | 128]) + best[20:])
        if name == "regular":
            assert len(report["unsigned"]) < len(report["basic"])


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O for the test assertions.")
    print("forced filter cases", filters())
    collisions()
    print("case input raw basic unsigned full matched selected")
    public_api()
