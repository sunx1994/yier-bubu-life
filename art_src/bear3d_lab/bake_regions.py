#!/usr/bin/env python3
"""Bake lab-only nap variants, fabric grain and Bubu star stamps.

Reads the core facial nap as linear data and never writes back to
assets/bear3d_core or original Blender files.
"""
from __future__ import annotations

import math
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(Path(__file__).resolve().parent) not in sys.path:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
import pngutil  # noqa: E402

CORE_NAP = ROOT / "assets/bear3d_core/nap.png"
OUT = ROOT / "assets/bear3d_lab"


def hash21(x: int, y: int, seed: int) -> float:
    n = (x * 374761393 + y * 668265263 + seed * 1013904223) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    return n / 4294967295.0


def vnoise(x: float, y: float, seed: int) -> float:
    x0, y0 = math.floor(x), math.floor(y)
    fx, fy = x - x0, y - y0
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    n00 = hash21(int(x0), int(y0), seed)
    n10 = hash21(int(x0) + 1, int(y0), seed)
    n01 = hash21(int(x0), int(y0) + 1, seed)
    n11 = hash21(int(x0) + 1, int(y0) + 1, seed)
    return n00 * (1 - fx) * (1 - fy) + n10 * fx * (1 - fy) + n01 * (1 - fx) * fy + n11 * fx * fy


def pack_flow(dx: float, dy: float) -> tuple[float, float]:
    length = math.hypot(dx, dy)
    if length < 1e-8:
        return 0.5, 0.0
    return 0.5 + 0.5 * dx / length, 0.5 + 0.5 * dy / length


def u8(v: float) -> int:
    return max(0, min(255, int(round(v * 255.0))))


def write_nap(path: Path, width: int, height: int, sample) -> None:
    buf = bytearray(width * height * 4)
    for y in range(height):
        v = (y + 0.5) / height
        row = y * width
        for x in range(width):
            u = (x + 0.5) / width
            r, g, b, a = sample(u, v)
            i = (row + x) * 4
            buf[i] = u8(r)
            buf[i + 1] = u8(g)
            buf[i + 2] = u8(b)
            buf[i + 3] = u8(a)
    pngutil.write_rgba(path, width, height, bytes(buf))
    print("wrote", path.relative_to(ROOT), width, "x", height, flush=True)


def downsample_nap(src: Path, dst: Path, dw: int, dh: int) -> None:
    sw, sh, pixels = pngutil.read_rgba(src)
    sx = sw // dw
    sy = sh // dh
    out = bytearray(dw * dh * 4)
    for y in range(dh):
        for x in range(dw):
            acc_r = 0
            acc_a = 0
            flow_x = 0.0
            flow_y = 0.0
            count = sx * sy
            for yy in range(y * sy, (y + 1) * sy):
                base = yy * sw
                for xx in range(x * sx, (x + 1) * sx):
                    i = (base + xx) * 4
                    acc_r += pixels[i]
                    acc_a += pixels[i + 3]
                    flow_x += pixels[i + 1] / 255.0 * 2.0 - 1.0
                    flow_y += pixels[i + 2] / 255.0 * 2.0 - 1.0
            g, b = pack_flow(flow_x, flow_y)
            o = (y * dw + x) * 4
            out[o] = acc_r // count
            out[o + 1] = u8(g)
            out[o + 2] = u8(b)
            out[o + 3] = acc_a // count
    pngutil.write_rgba(dst, dw, dh, bytes(out))
    print("downsampled", src.name, "->", dst.relative_to(ROOT), dw, "x", dh, flush=True)


def bake_ears(u: float, v: float) -> tuple[float, float, float, float]:
    dx = u - 0.5
    dy = v - 0.5
    r = math.hypot(dx, dy * 0.86)
    gx, gy = pack_flow(-dy, dx if abs(dx) + abs(dy) > 1e-5 else -1.0)
    grain = 0.5 + 0.10 * (vnoise(u * 36.0, v * 22.0, 11) - 0.5)
    grain += 0.04 * (vnoise(u * 80.0, v * 54.0, 29) - 0.5)
    length = max(0.08, min(1.0, 0.42 + 0.48 * math.exp(-((r - 0.22) ** 2) / 0.05)))
    return grain, gx, gy, length


def bake_paws(u: float, v: float) -> tuple[float, float, float, float]:
    pads = ((0.32, 0.38), (0.68, 0.38), (0.5, 0.68), (0.5, 0.22))
    field = 0.0
    fx = 0.0
    fy = 0.0
    for i, (cx, cy) in enumerate(pads):
        dx, dy = u - cx, v - cy
        fall = math.exp(-(dx * dx * 1.3 + dy * dy) / (0.018 if i < 3 else 0.03))
        field += fall
        fx += -dy * fall
        fy += dx * fall
    grain = 0.5 + 0.09 * (vnoise(u * 28.0, v * 28.0, 7) - 0.5) + 0.08 * field
    gx, gy = pack_flow(fx + 0.12, fy - 0.4)
    length = max(0.08, min(1.0, 0.28 + 0.4 * field))
    return grain, gx, gy, length


def bake_tail(u: float, v: float) -> tuple[float, float, float, float]:
    gx, gy = pack_flow(0.18 * math.sin(v * 18.0), -1.0)
    grain = 0.5 + 0.11 * (vnoise(u * 18.0, v * 48.0, 13) - 0.5)
    length = max(0.12, min(1.0, 0.55 + 0.28 * math.sin(v * math.pi) * (1.0 - abs(u - 0.5) * 1.6)))
    return grain, gx, gy, length


def bake_cotton(u: float, v: float) -> tuple[float, float, float, float]:
    weave = 0.5 * (math.sin(u * math.tau * 42.0) + math.sin(v * math.tau * 42.0))
    grain = 0.5 + 0.045 * weave + 0.025 * (vnoise(u * 48.0, v * 48.0, 41) - 0.5)
    gx, gy = pack_flow(0.8, 0.2 * math.sin(v * 30.0))
    return grain, gx, gy, 0.46 + 0.08 * abs(weave)


def bake_leather(u: float, v: float) -> tuple[float, float, float, float]:
    wrinkle = vnoise(u * 14.0, v * 11.0, 23)
    grain = 0.5 + 0.09 * (wrinkle - 0.5) + 0.03 * (vnoise(u * 70.0, v * 70.0, 59) - 0.5)
    gx, gy = pack_flow(0.2 + wrinkle - 0.5, -0.8)
    return grain, gx, gy, 0.2 + 0.15 * wrinkle


def make_star_stamp(radius: int) -> list[tuple[int, int, int]]:
    stamp = []
    r = float(radius)
    for y in range(-radius, radius + 1):
        for x in range(-radius, radius + 1):
            dist = math.hypot(x, y)
            if dist > r:
                continue
            ang = math.atan2(y, x)
            k = math.pi / 5.0
            a = (ang + math.pi * 0.5) % (2.0 * math.pi)
            sector = abs((a % (2.0 * k)) - k)
            inner = r * 0.38
            edge = inner + (r - inner) * (1.0 - sector / k) ** 1.35
            t = (edge - dist) / max(0.6, r * 0.18)
            if t > 0:
                stamp.append((x, y, u8(min(1.0, t) ** 0.85)))
    return stamp


def bake_stars(path: Path, size: int = 512) -> None:
    buf = bytearray(size * size * 4)
    stamps = {
        8: make_star_stamp(8),
        10: make_star_stamp(10),
        12: make_star_stamp(12),
        14: make_star_stamp(14),
    }
    for i in range(42):
        cx = int(hash21(i * 3, 11, 91) * size)
        cy = int(hash21(i * 7, 19, 23) * size)
        radius = 8 + int(hash21(i, 4, 5) * 6)
        stamp = stamps[min(stamps, key=lambda k: abs(k - radius))]
        for dx, dy, alpha in stamp:
            x = (cx + dx) % size
            y = (cy + dy) % size
            idx = (y * size + x) * 4
            if alpha > buf[idx + 3]:
                buf[idx] = 214
                buf[idx + 1] = 236
                buf[idx + 2] = 248
                buf[idx + 3] = alpha
    pngutil.write_rgba(path, size, size, bytes(buf), filt=1)
    print("wrote", path.relative_to(ROOT), size, "x", size, flush=True)


def write_import_data(path: Path, uid: str) -> None:
    rel = "res://" + str(path.relative_to(ROOT)).replace("\\", "/")
    text = f"""[remap]

importer="texture"
type="CompressedTexture2D"
uid="{uid}"
path="res://.godot/imported/{path.name}-lab.ctex"
metadata={{
"vram_texture": false
}}

[deps]

source_file="{rel}"
dest_files=["res://.godot/imported/{path.name}-lab.ctex"]

[params]

compress/mode=0
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=false
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""
    path.with_suffix(path.suffix + ".import").write_text(text)


def write_import_color(path: Path, uid: str) -> None:
    rel = "res://" + str(path.relative_to(ROOT)).replace("\\", "/")
    text = f"""[remap]

importer="texture"
type="CompressedTexture2D"
uid="{uid}"
path="res://.godot/imported/{path.name}-lab.ctex"
metadata={{
"vram_texture": true
}}

[deps]

source_file="{rel}"
dest_files=["res://.godot/imported/{path.name}-lab.ctex"]

[params]

compress/mode=0
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""
    path.with_suffix(path.suffix + ".import").write_text(text)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    if not CORE_NAP.exists():
        raise SystemExit("missing core nap: " + str(CORE_NAP))
    nap_2048 = OUT / "nap_2048.png"
    shutil.copy2(CORE_NAP, nap_2048)
    print("copied facial nap ->", nap_2048.relative_to(ROOT), flush=True)
    downsample_nap(nap_2048, OUT / "nap_1024.png", 1024, 512)
    downsample_nap(nap_2048, OUT / "nap_512.png", 512, 256)
    write_nap(OUT / "nap_ears.png", 512, 512, bake_ears)
    write_nap(OUT / "nap_paws.png", 512, 512, bake_paws)
    write_nap(OUT / "nap_tail.png", 512, 512, bake_tail)
    write_nap(OUT / "nap_cotton.png", 512, 512, bake_cotton)
    write_nap(OUT / "nap_leather.png", 512, 512, bake_leather)
    bake_stars(OUT / "stars.png", 512)
    data_files = {
        "nap_2048.png": "uid://blabnap2048aa1",
        "nap_1024.png": "uid://blabnap1024aa2",
        "nap_512.png": "uid://blabnap512aaa3",
        "nap_ears.png": "uid://blabearsfur001",
        "nap_paws.png": "uid://blabpawstex002",
        "nap_tail.png": "uid://blabtailtex003",
        "nap_cotton.png": "uid://blabcottonx004",
        "nap_leather.png": "uid://blableather005",
    }
    # Godot generates .import files on first scan. Do not invent dest hashes.
    print("lab textures ready in", OUT, flush=True)


if __name__ == "__main__":
    main()
