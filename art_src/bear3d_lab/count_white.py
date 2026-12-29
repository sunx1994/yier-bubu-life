#!/usr/bin/env python3
"""Count clipped white pixels in a PNG, matching the Codex forehead window."""
from __future__ import annotations

import argparse
import json
import struct
import zlib
from pathlib import Path

# Inclusive window used in the review: x=510..769, y=100..219.
RECT = (510, 100, 769, 219)


def paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def read_png_rgba(path: Path) -> tuple[int, int, bytes]:
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a PNG: " + str(path))
    pos = 8
    width = height = 0
    bit_depth = color_type = 0
    chunks: list[bytes] = []
    while pos < len(data):
        length = struct.unpack_from(">I", data, pos)[0]
        kind = data[pos + 4 : pos + 8]
        payload = data[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if kind == b"IHDR":
            width, height, bit_depth, color_type = struct.unpack(">IIBB", payload[:10])
        elif kind == b"IDAT":
            chunks.append(payload)
        elif kind == b"IEND":
            break
    raw = zlib.decompress(b"".join(chunks))
    if bit_depth != 8:
        raise ValueError("need 8-bit PNG")
    channels = {2: 3, 6: 4}[color_type]
    stride = width * channels
    rows = []
    i = 0
    prev = bytes(stride)
    for _y in range(height):
        f = raw[i]
        i += 1
        row = bytearray(raw[i : i + stride])
        i += stride
        if f == 1:
            for x in range(stride):
                left = row[x - channels] if x >= channels else 0
                row[x] = (row[x] + left) & 255
        elif f == 2:
            for x in range(stride):
                row[x] = (row[x] + prev[x]) & 255
        elif f == 3:
            for x in range(stride):
                left = row[x - channels] if x >= channels else 0
                row[x] = (row[x] + ((left + prev[x]) // 2)) & 255
        elif f == 4:
            for x in range(stride):
                left = row[x - channels] if x >= channels else 0
                up = prev[x]
                ul = prev[x - channels] if x >= channels else 0
                row[x] = (row[x] + paeth(left, up, ul)) & 255
        elif f != 0:
            raise ValueError("filter %d" % f)
        prev = bytes(row)
        rows.append(prev)
    pixels = bytearray()
    for row in rows:
        if channels == 4:
            pixels.extend(row)
        else:
            for x in range(0, stride, 3):
                pixels.extend(row[x : x + 3])
                pixels.append(255)
    return width, height, bytes(pixels)


def count_white(path: Path, rect: tuple[int, int, int, int] = RECT, threshold: int = 254) -> dict:
    width, height, pixels = read_png_rgba(path)
    x0, y0, x1, y1 = rect
    x0 = max(0, x0)
    y0 = max(0, y0)
    x1 = min(width - 1, x1)
    y1 = min(height - 1, y1)
    n = 0
    total = 0
    for y in range(y0, y1 + 1):
        row = y * width * 4
        for x in range(x0, x1 + 1):
            i = row + x * 4
            total += 1
            if pixels[i] >= threshold and pixels[i + 1] >= threshold and pixels[i + 2] >= threshold:
                n += 1
    return {
        "file": str(path),
        "width": width,
        "height": height,
        "rect": {"x0": x0, "y0": y0, "x1": x1, "y1": y1},
        "pixels": total,
        "white": n,
        "ratio": (n / total) if total else 0.0,
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("images", nargs="+")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    rows = [count_white(Path(p)) for p in args.images]
    if args.json:
        print(json.dumps(rows, indent=2, ensure_ascii=False))
    else:
        for row in rows:
            print("%s white %d / %d (%.2f%%)" % (
                Path(row["file"]).name, row["white"], row["pixels"], row["ratio"] * 100.0
            ))


if __name__ == "__main__":
    main()
