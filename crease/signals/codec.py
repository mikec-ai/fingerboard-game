"""Blind interleaved-channel codec. Python 3.10+ and NumPy.

python3 -B codec.py c INPUT ARCHIVE [--mode raw|basic|unsigned|full]
python3 -B codec.py d ARCHIVE OUTPUT

Research prototype, in memory, up to 32 MiB per file. No side information.
"""

import argparse
import lzma
from pathlib import Path
from struct import Struct
import zlib

import numpy as np

MODES = ("raw", "basic", "unsigned", "full")
# Magic, original size, crc32, stride, representation, predictor, XZ, alphabet.
HEADER = Struct("<4sIIHBBBBB")
LIMIT = 32 << 20
MAX_WIDTH = 4096
XZ = {"format": lzma.FORMAT_XZ, "preset": 6}
BYTE, MSB, LSB, PAIR = range(4)
PLAIN, DELTA, XOR, SIGNED = range(4)
FIXED = (1, 2, 3, 4, 8, 16)


def _units(data, rep, alphabet):
    v = np.frombuffer(data, dtype=np.uint8)
    if rep == BYTE:
        return v
    if rep == PAIR:
        return (v == alphabet[1]).astype(np.uint8)
    return np.unpackbits(v, bitorder="big" if rep == MSB else "little")


def _pack(v, rep):
    return v.tobytes() if rep == BYTE else np.packbits(v).tobytes()


def _matrix(v, width):
    stop = len(v) // width * width
    return v[:stop].reshape(-1, width), v[stop:]


def _filter(v, rep, width, pred, mask):
    m, tail = _matrix(v, width)
    out = m
    if pred == DELTA:
        out = m.copy()
        np.subtract(m[1:], m[:-1], out=out[1:])
    elif pred == XOR:
        out = m.copy()
        np.bitwise_xor(m[1:], m[:-1], out=out[1:])
    elif pred == SIGNED:
        out = m.copy()
        active = np.unpackbits(np.frombuffer(mask, np.uint8), count=width)
        np.bitwise_xor(
            m[:, 1:], m[:, :-1], out=out[:, 1:], where=active[1:].astype(bool)
        )
    # Keep the final incomplete record verbatim in the unit alphabet.
    return _pack(np.concatenate((out.T.ravel(), tail)), rep)


def _restore(payload, n, rep, width, pred, mask, alphabet):
    if rep == BYTE:
        v = np.frombuffer(payload, np.uint8)
    else:
        v = np.unpackbits(
            np.frombuffer(payload, np.uint8), count=n if rep == PAIR else 8 * n
        )
    stop = len(v) // width * width
    m = v[:stop].reshape(width, -1).T.copy()
    if pred == DELTA:
        np.add.accumulate(m, axis=0, dtype=np.uint8, out=m)
    elif pred == XOR:
        np.bitwise_xor.accumulate(m, axis=0, out=m)
    elif pred == SIGNED:
        # Decode left to right. Every channel's reference has been restored.
        for j in np.flatnonzero(
            np.unpackbits(np.frombuffer(mask, np.uint8), count=width)
        ):
            m[:, j] ^= m[:, j - 1]
    v = np.concatenate((m.ravel(), v[stop:]))
    if rep == BYTE:
        return v.tobytes()
    if rep == PAIR:
        return np.asarray(alphabet, np.uint8)[v].tobytes()
    return np.packbits(v, bitorder="big" if rep == MSB else "little").tobytes()


def _lags(v):
    """Vote for lags using raw and polarity-invariant coincidences."""
    limit = min(MAX_WIDTH, len(v) // 20)
    if limit < 2:
        return []
    # Spaced samples avoid constructing an n by limit distance matrix.
    points = np.linspace(
        limit + 1, len(v) - 1, min(1024, len(v) - limit - 1), dtype=int
    )
    leading = []
    for stream in (v, np.bitwise_xor(v[1:], v[:-1])):
        x = points - 1
        target = stream[x]
        hits = np.empty(limit, np.int32)
        for start in range(1, limit + 1, 256):
            lags = np.arange(start, min(limit + 1, start + 256))
            hits[lags - 1] = (stream[x[None, :] - lags[:, None]] == target).sum(axis=1)
        # Large peaks can be harmonics. Include their common divisors.
        med = int(np.median(hits))
        peaks = 1 + np.argsort(-np.abs(hits - med), kind="stable")[:6]
        leading.extend(int(p) for p in peaks)
        leading.extend(int(np.gcd(p, q)) for p in peaks[:3] for q in peaks if p != q)
    return list(dict.fromkeys(w for w in leading if w > 1))


def _mask(m, rep):
    """Select relative polarity by estimated savings in each pilot's neighbor."""
    if len(m) < 16 or m.shape[1] < 2:
        return b""
    previous = m.T.copy()
    flipped = previous[1:] ^ previous[:-1]
    if rep != BYTE:
        previous = np.packbits(previous, axis=1)
        flipped = np.packbits(flipped, axis=1)
    # Shared mask is charged in the final comparison. Retain absolute channels on ties.
    active = [False] + [
        len(zlib.compress(b, 1)) < len(zlib.compress(a, 1))
        for a, b in zip(previous[1:], flipped)
    ]
    return np.packbits(active).tobytes() if any(active) else b""


def _candidates(data, alphabet, stage):
    # Shortlist via cheap estimates, then compare complete archives exactly.
    for rep in (BYTE, MSB, LSB, PAIR):
        if rep == PAIR and alphabet[0] == alphabet[1]:
            continue
        if rep == LSB and stage == 1:
            continue
        v = _units(data[: 65536 if rep in (PAIR, BYTE) else 16384], rep, alphabet)
        widths = [8 * w if rep in (MSB, LSB) else w for w in FIXED]
        if stage == 1:
            choices = widths
        else:
            learned = _lags(v)
            choices = (
                [w for w in learned if w not in widths]
                if stage == 2
                else widths + learned
            )
        for w in dict.fromkeys(choices):
            if w > len(v) // 8:
                continue
            if stage == 3:
                mask = _mask(_matrix(v, w)[0], rep)
                if not mask:
                    continue
                filters = (SIGNED,)
            else:
                mask = b""
                filters = (PLAIN, DELTA, XOR) if rep == BYTE else (PLAIN, XOR)
            for pred in filters:
                if rep == BYTE and pred == PLAIN and w == 1:
                    continue
                sample = _filter(v, rep, w, pred, mask)
                cost = len(zlib.compress(sample, 1)) + len(mask)
                sample_bytes = len(v) // 8 if rep in (MSB, LSB) else len(v)
                yield (cost * 65536 // sample_bytes, rep, w, pred, mask)


def _frame(data, payload, rep, width, pred, mask, alphabet, compressed=True):
    header = HEADER.pack(
        b"APC1",
        len(data),
        zlib.crc32(data),
        width,
        rep,
        pred,
        compressed,
        *(alphabet if rep == PAIR else (0, 0)),
    )
    return header + mask + (lzma.compress(payload, **XZ) if compressed else payload)


def trials(data, mode="full"):
    """Return the best complete archive at each cumulative ablation through mode."""
    if len(data) > LIMIT:
        raise ValueError("file exceeds 32 MiB")
    last = MODES.index(mode)
    winner = _frame(data, data, BYTE, 1, PLAIN, b"", (), False)
    result = {}
    if len(data) >= 64:
        plain = _frame(data, data, BYTE, 1, PLAIN, b"", ())
        if len(plain) < len(winner):
            winner = plain
    result["raw"] = winner
    counts = np.flatnonzero(np.bincount(np.frombuffer(data, np.uint8)))
    alphabet = tuple(int(x) for x in counts) if len(counts) == 2 else (0, 0)
    for stage in range(1, last + 1):
        if len(data) >= 128:
            # Equal final trial budgets per stage. Never remove a prior winner.
            best = sorted(_candidates(data, alphabet, stage))[:2]
            for _, rep, w, pred, mask in best:
                v = _units(data, rep, alphabet)
                payload = _filter(v, rep, w, pred, mask)
                trial = _frame(data, payload, rep, w, pred, mask, alphabet)
                if len(trial) < len(winner):
                    winner = trial
        result[MODES[stage]] = winner
    return result


def encode(data, mode="full"):
    return trials(data, mode)[mode]


def _header(blob):
    if len(blob) < HEADER.size:
        raise ValueError("short archive")
    magic, n, crc, w, rep, pred, xz, a, b = HEADER.unpack_from(blob)
    if (
        magic != b"APC1"
        or n > LIMIT
        or not 1 <= w <= MAX_WIDTH
        or rep > PAIR
        or pred > SIGNED
        or xz > 1
        or (pred == DELTA and rep != BYTE)
        or (rep == PAIR and a >= b)
        or (rep != PAIR and (a or b))
    ):
        raise ValueError("invalid header")
    end = HEADER.size + ((w + 7) // 8 if pred == SIGNED else 0)
    mask = blob[HEADER.size : end]
    if pred == SIGNED and (len(blob) < end or not any(mask) or mask[0] & 128):
        raise ValueError("invalid polarity references")
    return n, crc, w, rep, pred, xz, (a, b), mask, end


def describe(blob):
    n, crc, w, rep, pred, xz, alphabet, mask, end = _header(blob)
    label = ("byte", "msb", "lsb", "alphabet")[rep]
    how = ("transpose", "delta", "xor", "polarity")[pred]
    return f"{label}/{w}/{how}/{sum(b.bit_count() for b in mask)}/{'xz' if xz else 'store'}"


def matched(data, blob):
    """Audit the selected layout with every applicable unmasked predictor.

    This is a separate post-selection ablation, outside the search budget.
    """
    n, crc, w, rep, pred, xz, alphabet, mask, end = _header(blob)
    if decode(blob) != data:
        raise ValueError("archive belongs to different data")
    if pred != SIGNED:
        return blob
    v = _units(data, rep, alphabet)
    tests = (PLAIN, DELTA, XOR) if rep == BYTE else (PLAIN, XOR)
    return min(
        (
            _frame(data, _filter(v, rep, w, p, b""), rep, w, p, b"", alphabet)
            for p in tests
        ),
        key=len,
    )


def decode(blob):
    n, crc, w, rep, pred, xz, alphabet, mask, end = _header(blob)
    expected = (n + 7) // 8 if rep == PAIR else n
    payload = blob[end:]
    if xz:
        obj = lzma.LZMADecompressor(format=lzma.FORMAT_XZ, memlimit=64 << 20)
        try:
            payload = obj.decompress(payload, max_length=expected + 1)
        except lzma.LZMAError as err:
            raise ValueError("invalid XZ payload") from err
        if not obj.eof or obj.unused_data:
            raise ValueError("truncated, oversized or trailing XZ payload")
    if len(payload) != expected:
        raise ValueError("incorrect payload length")
    data = _restore(payload, n, rep, w, pred, mask, alphabet)
    if len(data) != n or zlib.crc32(data) != crc:
        raise ValueError("bad reconstruction")
    return data


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("operation", choices=["c", "d"])
    p.add_argument("input", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--mode", choices=MODES, default="full")
    args = p.parse_args()
    data = args.input.read_bytes()
    out = encode(data, args.mode) if args.operation == "c" else decode(data)
    args.output.write_bytes(out)


if __name__ == "__main__":
    main()
