"""Bake the static Blender groom to linear RGBA data, without saving the scene.

blender -b --factory-startup --disable-autoexec art_src/bear_plush/bear_plush_static.blend \
    --python-exit-code 1 -P art_src/bear3d_core/bake_pile.py

R = individual yarn relief around 0.5. GB = signed unit direction in Blender UV
(+U right, +V up), packed to [0,1]. A = normalized nap length, not opacity.
Use unpremultiplied, non-sRGB sampling. glTF uses the opposite vertical axis.
"""
from pathlib import Path
import sys
from struct import pack
import zlib

import bpy
import numpy as np

OUTPUT = Path(__file__).resolve().parents[2] / "assets/bear3d_core/nap.png"
W, H = 2048, 1024


def read_groom(parent="Creamy cheeks"):
    groom = bpy.data.objects["Velour | " + parent]
    assert groom.parent.name == parent and np.allclose(groom.matrix_local, np.eye(4), atol=1e-6)
    data = groom.data
    count = len(data.curves)
    assert len(data.position_data) == 3 * count
    points = np.empty((count, 3, 3), np.float32)
    radii = np.empty((count, 3), np.float32)
    data.position_data.foreach_get("vector", points.ravel())
    data.attributes["radius"].data.foreach_get("value", radii.ravel())
    print(f"Groom: {count} fibers, {len(data.position_data)} control points")
    return points, radii


def project(xyz):
    # Match the original, unscaled head's local coordinates in the GLB exporter.
    x, y, z = xyz.T
    return 0.5 + np.arctan2(x, -y) / (2 * np.pi), 0.5 + np.arctan2(z, np.hypot(x, y)) / np.pi


def splat(u, v, values, w, h):
    """Bilinear deposition, periodic in longitude. Internal rows run south to north."""
    x, y = u * w - 0.5, v * h - 0.5
    i, j = np.floor(x).astype(np.int32), np.floor(y).astype(np.int32)
    fx, fy = x - i, y - j
    out = np.zeros((h, w))
    for dx, wx in ((0, 1 - fx), (1, fx)):
        for dy, wy in ((0, 1 - fy), (1, fy)):
            keys = (j + dy).clip(0, h - 1) * w + (i + dx) % w
            out += np.bincount(keys, values * wx * wy, minlength=h*w).reshape(h, w)
    return out


def smooth(field):
    # Reconstruct the lower-frequency comb/length fields from scattered follicles.
    for axis in (0, 1):
        for _ in range(4):
            out = (2 * field + np.roll(field, -1, axis) + np.roll(field, 1, axis)) * 0.25
            if axis == 0:
                out[0] += (field[0] - field[-1]) * 0.25
                out[-1] += (field[-1] - field[0]) * 0.25
            field = out
    return field


def upsample(field, w, h):
    for axis, size in ((1, w), (0, h)):
        n = field.shape[axis]
        pos = (np.arange(size) + 0.5) * n / size - 0.5
        left = np.floor(pos).astype(np.int32)
        weight = (pos - left).reshape((-1, 1) if axis == 0 else (1, -1))
        mode = "clip" if axis == 0 else "wrap"
        field = (1 - weight) * field.take(left, axis=axis, mode=mode) + weight * field.take(left + 1, axis=axis, mode=mode)
    return field


def bake(points, radii, w=W, h=H, projection=project):
    u, v = projection(points[:, 0])
    tip_u, tip_v = projection(points[:, 2])
    du = (tip_u - u + 0.5) % 1 - 0.5
    dv = tip_v - v
    projected_length = np.maximum(np.hypot(du, dv), 1e-8)
    lengths = np.linalg.norm(np.diff(points, axis=1), axis=2).sum(axis=1)

    def filtered(samples):
        return smooth(splat(u, v, samples, w // 4, h // 4))

    flow_u = upsample(filtered(du / projected_length), w, h)
    flow_v = upsample(filtered(dv / projected_length), w, h)
    norm = np.hypot(flow_u, flow_v)
    flow_v[norm < 1e-8] = -1
    norm[norm < 1e-8] = 1
    mask = filtered(lengths) / np.maximum(filtered(1.0), 1e-12)
    mask = upsample(mask / np.percentile(lengths, 76), w, h).clip(0.04, 1.0)

    # Rasterize each measured fiber as two tapered segments. A fixed per-fiber
    # tint stands in for the source's Blender Hair Info / Random dye variation.
    dye = np.random.default_rng(1345).uniform(-1, 1, len(u))
    relief = np.zeros((h, w))
    for k in (0, 1):
        for step in range(5):
            t = (step + 0.5) / 5
            xyz = points[:, k] * (1-t) + points[:, k+1] * t
            radius = radii[:, k] * (1-t) + radii[:, k+1] * t
            relief += splat(*projection(xyz), dye * radius, w, h)
    # Blend fine grain and broader, directionally correlated tufts. At the
    # poles sparse deposits gradually give way to the local mean pile.
    relief = 0.135 * np.tanh(relief / relief.std()) + 0.45 * (mask - mask.mean())
    return np.stack((0.5 + relief, 0.5 + 0.5 * flow_u/norm,
                     0.5 + 0.5 * flow_v/norm, mask), axis=-1)


def write_data(path, rgba):
    # Use the untagged PNG byte stream directly to keep data out of Blender's
    # display transform and to avoid multiplying RGB values by the length mask.
    def chunk(tag, data):
        return pack(">I", len(data)) + tag + data + pack(">I", zlib.crc32(tag + data))

    pixels = np.rint(rgba[::-1].clip(0, 1) * 255).astype(np.uint8)
    # Sub-filter each scanline with the preceding pixel to reduce storage.
    pixels[:, 1:] -= pixels[:, :-1]
    raw = b"".join(b"\x01" + row.tobytes() for row in pixels)
    header = pack(">IIBBBBB", pixels.shape[1], pixels.shape[0], 8, 6, 0, 0, 0)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
                     + chunk(b"IDAT", zlib.compress(raw, 7)) + chunk(b"IEND", b""))


def bake_regions(out):
    # Use the same projections and local coordinates as export_pair.py.
    # Only the front of the ear contributes to the recessed planar patch.
    def inner_ear(xyz):
        x, _, z = xyz.T
        return .5 + x/.48, .5 + z/.46

    for part, parent in (("ear", "Chocolate ear"), ("inner", "Chocolate ear"),
                         ("tail", "Tail"), ("paw", "Paw")):
        points, radii = read_groom(parent)
        if part == "inner":
            face = points[:, 0, 1] < 0
            texture = bake(points[face], radii[face], 256, 256, inner_ear)
        else:
            texture = bake(points, radii, 512, 256)
        assert np.isfinite(texture).all()
        write_data(out / ("nap_" + part + ".png"), texture)
        print(part, "relief std", round(texture[:,:,0].std(), 4))


if __name__ == "__main__" and "--regions" in sys.argv:
    bake_regions(Path(sys.argv[sys.argv.index("--regions") + 1]))
elif __name__ == "__main__":
    texture = bake(*read_groom())
    assert np.isfinite(texture).all()
    assert np.allclose(np.linalg.norm(2 * texture[:, :, 1:3] - 1, axis=-1), 1.0)
    print("RGBA mean", texture.mean(axis=(0, 1)), "std", texture.std(axis=(0, 1)))
    for name, sample in (("mouth", (0, -0.93, -0.29)), ("eye", (0.516, -0.82, -0.234)),
                         ("crown", (0, -0.8, 0.45))):
        x, y = project(np.array(sample))
        length = texture[int(y * H), int(x * W), 3]
        print(name, "length mask", round(length, 4))
        assert length > 0.55 if name == "crown" else length < 0.4
    write_data(OUTPUT, texture)
    print(f"Wrote {OUTPUT}, {W}x{H}")
