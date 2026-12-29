"""Minimal 8-bit PNG reader/writer. No colour profile, no premultiply."""
from __future__ import annotations

import struct
import zlib
from pathlib import Path


PNG_SIG = b"\x89PNG\r\n\x1a\n"


def _chunk(tag: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)


def write_rgba(path: Path, width: int, height: int, pixels: bytes, filt: int = 1) -> None:
    if len(pixels) != width * height * 4:
        raise ValueError("RGBA byte count mismatch")
    raw = bytearray()
    stride = width * 4
    prev = bytearray(stride)
    for y in range(height):
        row = bytearray(pixels[y * stride : (y + 1) * stride])
        raw.append(filt)
        if filt == 1:
            filtered = bytearray(stride)
            for i in range(stride):
                left = row[i - 4] if i >= 4 else 0
                filtered[i] = (row[i] - left) & 255
            raw.extend(filtered)
        elif filt == 0:
            raw.extend(row)
        else:
            raise ValueError("only filter 0/1 supported for write")
        prev = row
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(PNG_SIG + _chunk(b"IHDR", header) + _chunk(b"IDAT", zlib.compress(bytes(raw), 7)) + _chunk(b"IEND", b""))


def _paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def read_rgba(path: Path) -> tuple[int, int, bytes]:
    data = Path(path).read_bytes()
    if data[:8] != PNG_SIG:
        raise ValueError("not a PNG: " + str(path))
    pos = 8
    width = height = bit_depth = color_type = interlace = None
    idat = bytearray()
    while pos < len(data):
        length, tag = struct.unpack_from(">I4s", data, pos)
        chunk = data[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if tag == b"IHDR":
            width, height, bit_depth, color_type, _comp, _filt, interlace = struct.unpack(">IIBBBBB", chunk)
        elif tag == b"IDAT":
            idat.extend(chunk)
        elif tag == b"IEND":
            break
    if None in (width, height) or bit_depth != 8 or interlace:
        raise ValueError("need 8-bit non-interlaced PNG")
    bpp = {2: 3, 6: 4, 0: 1, 4: 2}[color_type]
    raw = zlib.decompress(bytes(idat))
    stride = width * bpp
    rows = []
    idx = 0
    prev = bytearray(stride)
    for _y in range(height):
        filt = raw[idx]
        idx += 1
        row = bytearray(raw[idx : idx + stride])
        idx += stride
        if filt == 1:
            for i in range(stride):
                row[i] = (row[i] + (row[i - bpp] if i >= bpp else 0)) & 255
        elif filt == 2:
            for i in range(stride):
                row[i] = (row[i] + prev[i]) & 255
        elif filt == 3:
            for i in range(stride):
                left = row[i - bpp] if i >= bpp else 0
                row[i] = (row[i] + ((left + prev[i]) // 2)) & 255
        elif filt == 4:
            for i in range(stride):
                left = row[i - bpp] if i >= bpp else 0
                up = prev[i]
                ul = prev[i - bpp] if i >= bpp else 0
                row[i] = (row[i] + _paeth(left, up, ul)) & 255
        elif filt != 0:
            raise ValueError("unsupported PNG filter %d" % filt)
        rows.append(row)
        prev = row
    if color_type == 6:
        pixels = b"".join(rows)
    elif color_type == 2:
        out = bytearray(width * height * 4)
        i = 0
        for row in rows:
            for x in range(width):
                out[i : i + 3] = row[x * 3 : x * 3 + 3]
                out[i + 3] = 255
                i += 4
        pixels = bytes(out)
    else:
        raise ValueError("unsupported colour type %d" % color_type)
    return width, height, pixels
