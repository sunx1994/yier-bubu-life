#!/usr/bin/env python3
"""Inventory GLB meshes, textures and lab copies. Never rewrites core files.

Reports body AABB, true foot height (BareShoes / Shoes) and overall height
separately. Missing required models, Body, textures or bones fail the run.
"""
from __future__ import annotations

import argparse
import json
import struct
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REQUIRED_MODELS = (
    "assets/bear3d_core/yier.glb",
    "assets/bear3d_core/bubu.glb",
)
REQUIRED_TEXTURES = (
    "assets/bear3d_core/nap.png",
    "assets/bear3d_core/nap_ear.png",
    "assets/bear3d_core/nap_inner.png",
    "assets/bear3d_core/nap_tail.png",
    "assets/bear3d_core/nap_paw.png",
)
REQUIRED_BONES = [
    "Root", "Spine", "Head", "ArmL", "ArmR", "LegL", "LegR", "Tail",
    "GripL", "GripR", "Seat", "PackAnchor", "HatAnchor", "KneeL", "KneeR",
]
REQUIRED_MESHES = ("Body", "BareShoes")
FOOT_MESHES = ("BareShoes", "Shoes")


def read_glb(path: Path) -> dict:
    data = path.read_bytes()
    magic, version, length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF":
        raise ValueError("not a GLB: " + str(path))
    chunk_len, chunk_type = struct.unpack_from("<I4s", data, 12)
    if chunk_type != b"JSON":
        raise ValueError("missing JSON chunk")
    return json.loads(data[20 : 20 + chunk_len])


def mesh_stats(doc: dict) -> list[dict]:
    mats = doc.get("materials", [])
    accessors = doc.get("accessors", [])
    rows = []
    for mesh in doc.get("meshes", []):
        tris = verts = 0
        surfaces = []
        mins = [1e9, 1e9, 1e9]
        maxs = [-1e9, -1e9, -1e9]
        for prim in mesh.get("primitives", []):
            idx = accessors[prim["indices"]]
            pos = accessors[prim["attributes"]["POSITION"]]
            mat_name = mats[prim.get("material", 0)].get("name", "?") if mats else "?"
            t = idx["count"] // 3
            v = pos["count"]
            tris += t
            verts += v
            surfaces.append({"material": mat_name, "triangles": t, "vertices": v})
            pmin = pos.get("min")
            pmax = pos.get("max")
            if pmin and pmax:
                for i in range(3):
                    mins[i] = min(mins[i], pmin[i])
                    maxs[i] = max(maxs[i], pmax[i])
        size = [maxs[i] - mins[i] for i in range(3)]
        volume = abs(size[0] * size[1] * size[2])
        rows.append({
            "name": mesh.get("name", ""),
            "primitives": len(mesh.get("primitives", [])),
            "triangles": tris,
            "vertices": verts,
            "surfaces": surfaces,
            "aabb_min": mins,
            "aabb_max": maxs,
            "size": size,
            "volume": volume,
        })
    return rows


def bones(doc: dict) -> list[str]:
    names = []
    for skin in doc.get("skins", []):
        for node_index in skin.get("joints", []):
            names.append(doc["nodes"][node_index].get("name", "?"))
    return names


def height_stats(meshes: list[dict]) -> dict:
    by_name = {m["name"]: m for m in meshes}
    body = by_name.get("Body")
    feet = [by_name[n] for n in FOOT_MESHES if n in by_name]
    foot_y = min(m["aabb_min"][1] for m in feet) if feet else None
    crown_y = max(m["aabb_max"][1] for m in meshes) if meshes else None
    overall = None
    if foot_y is not None and crown_y is not None:
        overall = crown_y - foot_y
    return {
        "body_height": body["size"][1] if body else None,
        "body_ymin": body["aabb_min"][1] if body else None,
        "body_ymax": body["aabb_max"][1] if body else None,
        "foot_y": foot_y,
        "crown_y": crown_y,
        "overall_height": overall,
        "foot_meshes": [m["name"] for m in feet],
    }


def inspect_model(path: Path) -> dict:
    doc = read_glb(path)
    rows = mesh_stats(doc)
    info = {
        "file": str(path.relative_to(ROOT)),
        "bytes": path.stat().st_size,
        "materials": [m.get("name") for m in doc.get("materials", [])],
        "bones": bones(doc),
        "meshes": rows,
        "triangles": sum(r["triangles"] for r in rows),
        "vertices": sum(r["vertices"] for r in rows),
    }
    info["height"] = height_stats(rows)
    return info


def inspect_png(path: Path) -> dict:
    data = path.read_bytes()
    width, height, bit_depth, color_type = struct.unpack_from(">IIBB", data, 16)
    return {
        "file": str(path.relative_to(ROOT)),
        "bytes": path.stat().st_size,
        "width": width,
        "height": height,
        "bit_depth": bit_depth,
        "color_type": color_type,
    }


def validate(report: dict) -> list[str]:
    errors: list[str] = []
    files = {m["file"] for m in report.get("models", [])}
    for rel in REQUIRED_MODELS:
        if rel not in files:
            errors.append("missing required model %s" % rel)
    tex_files = {t["file"] for t in report.get("textures", [])}
    for rel in REQUIRED_TEXTURES:
        if rel not in tex_files:
            errors.append("missing required texture %s" % rel)
    for model in report.get("models", []):
        label = model.get("file", "?")
        names = {m["name"] for m in model.get("meshes", [])}
        for mesh_name in REQUIRED_MESHES:
            if mesh_name not in names:
                errors.append("%s missing mesh %s" % (label, mesh_name))
        missing = [name for name in REQUIRED_BONES if name not in model.get("bones", [])]
        if missing:
            errors.append("%s missing bones: %s" % (label, ", ".join(missing)))
        height = model.get("height") or height_stats(model.get("meshes", []))
        if height.get("foot_y") is None:
            errors.append("%s missing foot mesh (BareShoes/Shoes)" % label)
    return errors


def markdown(report: dict) -> str:
    lines = [
        "# 观察室资源清单",
        "",
        "由 `art_src/bear3d_lab/inspect_assets.py` 生成。核心 GLB 只读，lab 贴图在 `assets/bear3d_lab/`。",
        "",
        "身体包围盒、真实脚底（BareShoes / Shoes 最低点）和整体身高分开统计，不再把 Body 下缘当成脚底。",
        "",
        "生成时间：%s" % report["generated"],
        "",
        "## 模型",
        "",
        "| 文件 | 体积 | 三角面 | 顶点 | 材质 | 骨骼 |",
        "| --- | ---: | ---: | ---: | --- | ---: |",
    ]
    for model in report["models"]:
        lines.append("| `%s` | %s | %s | %s | %s | %d |" % (
            model["file"],
            _size(model["bytes"]),
            model["triangles"],
            model["vertices"],
            ", ".join(model["materials"]),
            len(model["bones"]),
        ))
    lines.extend(["", "## 分件", ""])
    for model in report["models"]:
        lines.append("### %s" % model["file"])
        lines.append("")
        lines.append("| 分件 | 三角面 | 顶点 | 包围盒 (m) | 体积 | 表面 |")
        lines.append("| --- | ---: | ---: | --- | ---: | --- |")
        for mesh in model["meshes"]:
            size = " × ".join("%.3f" % v for v in mesh["size"])
            surfaces = ", ".join("%s %d" % (s["material"], s["triangles"]) for s in mesh["surfaces"])
            lines.append("| %s | %d | %d | %s | %.3f | %s |" % (
                mesh["name"], mesh["triangles"], mesh["vertices"], size, mesh["volume"], surfaces
            ))
        lines.append("")
        expected = REQUIRED_BONES
        missing = [name for name in expected if name not in model["bones"]]
        extra = [name for name in model["bones"] if name not in expected]
        lines.append("骨骼：%s" % ", ".join(model["bones"]))
        lines.append("")
        lines.append("缺失挂点：%s" % (", ".join(missing) if missing else "无"))
        lines.append("")
        if extra:
            lines.append("额外骨骼：%s" % ", ".join(extra))
            lines.append("")
        y_up = all(mesh["aabb_max"][1] > mesh["aabb_max"][2] for mesh in model["meshes"] if mesh["name"] == "Body")
        lines.append("轴向：glTF Y-up，Body 最高点在 Y。检查结果：%s" % ("通过" if y_up else "异常"))
        lines.append("")
        height = model.get("height") or height_stats(model["meshes"])
        lines.append(
            "身高：Body 高 %.3f m（Y min %.3f，不是脚底）；脚底 Y %.3f（%s）；头顶 Y %.3f；整体身高 %.3f m。"
            % (
                height["body_height"] or 0.0,
                height["body_ymin"] or 0.0,
                height["foot_y"] if height["foot_y"] is not None else 0.0,
                ", ".join(height.get("foot_meshes") or []),
                height["crown_y"] or 0.0,
                height["overall_height"] or 0.0,
            )
        )
        lines.append("")
    lines.extend(["## 贴图", "", "| 文件 | 体积 | 尺寸 | 色型 |", "| --- | ---: | --- | ---: |"])
    for tex in report["textures"]:
        lines.append("| `%s` | %s | %d × %d | %d |" % (
            tex["file"], _size(tex["bytes"]), tex["width"], tex["height"], tex["color_type"]
        ))
    lines.extend(["", "## 比例", ""])
    for model in report["models"]:
        height = model.get("height") or height_stats(model["meshes"])
        lines.append(
            "- `%s` Body 高 %.3f m，Body Y min %.3f，脚底 Y %.3f，整体身高 %.3f m"
            % (
                model["file"],
                height["body_height"] or 0.0,
                height["body_ymin"] or 0.0,
                height["foot_y"] if height["foot_y"] is not None else 0.0,
                height["overall_height"] or 0.0,
            )
        )
    errors = report.get("errors") or []
    lines.extend(["", "## 检查结果", ""])
    if errors:
        lines.append("**未通过**")
        lines.append("")
        for err in errors:
            lines.append("- %s" % err)
    else:
        lines.append(f"全部必要模型、Body、BareShoes、必要贴图和 {len(REQUIRED_BONES)} 根骨骼均存在。")
    lines.append("")
    return "\n".join(lines) + "\n"


def _size(n: int) -> str:
    if n < 1024:
        return "%d B" % n
    if n < 1024 * 1024:
        return "%.1f KB" % (n / 1024)
    return "%.2f MB" % (n / 1024 / 1024)


def self_test() -> None:
    fake_missing = {
        "models": [{
            "file": "assets/missing/x.glb",
            "bones": ["Root"],
            "meshes": [{
                "name": "Hat",
                "aabb_min": [0.0, 0.328, 0.0],
                "aabb_max": [1.0, 1.0, 1.0],
                "size": [1.0, 0.672, 1.0],
            }],
        }],
        "textures": [],
    }
    errs = validate(fake_missing)
    assert any("yier.glb" in e for e in errs), errs
    assert any("bubu.glb" in e for e in errs), errs
    assert any("nap.png" in e for e in errs), errs
    assert any("Body" in e for e in errs), errs
    assert any("BareShoes" in e for e in errs), errs
    assert any("bones" in e for e in errs), errs
    assert any("foot" in e for e in errs), errs

    meshes = [
        {
            "name": "Body",
            "aabb_min": [-1.0, 0.328, -1.0],
            "aabb_max": [1.183, 2.866, 0.865],
            "size": [2.183, 2.538, 1.865],
        },
        {
            "name": "BareShoes",
            "aabb_min": [-0.4, 0.0, -0.2],
            "aabb_max": [0.5, 0.286, 0.3],
            "size": [0.9, 0.286, 0.5],
        },
        {
            "name": "Shoes",
            "aabb_min": [-0.4, 0.002, -0.2],
            "aabb_max": [0.5, 0.218, 0.4],
            "size": [0.9, 0.216, 0.6],
        },
        {
            "name": "Pack",
            "aabb_min": [-0.5, 0.9, -0.8],
            "aabb_max": [0.5, 1.58, 0.3],
            "size": [1.0, 0.68, 1.1],
        },
    ]
    height = height_stats(meshes)
    assert abs(height["body_ymin"] - 0.328) < 1e-6
    assert abs(height["foot_y"] - 0.0) < 1e-6
    assert abs(height["body_height"] - 2.538) < 1e-6
    assert height["foot_y"] != height["body_ymin"]
    assert height["overall_height"] > height["body_height"]
    print("INSPECT_SELF_TEST PASS")


def collect_report() -> dict:
    models = []
    missing_files = []
    for rel in REQUIRED_MODELS:
        path = ROOT / rel
        if path.exists():
            models.append(inspect_model(path))
        else:
            missing_files.append(rel)
    export_dir = ROOT / "assets/bear3d_lab/export"
    if export_dir.exists():
        for path in sorted(export_dir.glob("*.glb")):
            models.append(inspect_model(path))
    textures = []
    for folder in (ROOT / "assets/bear3d_core", ROOT / "assets/bear3d_lab"):
        if not folder.exists():
            continue
        for path in sorted(folder.glob("*.png")):
            textures.append(inspect_png(path))
    report = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC"),
        "models": models,
        "textures": textures,
    }
    report["errors"] = validate(report)
    for rel in missing_files:
        if ("missing required model %s" % rel) not in report["errors"]:
            report["errors"].append("missing required model %s" % rel)
    return report


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        self_test()
        return
    report = collect_report()
    out_json = ROOT / "docs/bear3d_lab/asset_inventory.json"
    out_md = ROOT / "docs/bear3d_lab/asset_inventory.md"
    out_json.parent.mkdir(parents=True, exist_ok=True)
    out_json.write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    out_md.write_text(markdown(report), encoding="utf-8")
    print("wrote", out_md.relative_to(ROOT))
    print("wrote", out_json.relative_to(ROOT))
    for model in report["models"]:
        height = model.get("height") or {}
        print(
            model["file"], "tris", model["triangles"], "bones", len(model["bones"]),
            "foot", height.get("foot_y"), "body_ymin", height.get("body_ymin"),
            "overall", height.get("overall_height"),
        )
    if report["errors"]:
        print("INSPECT FAIL")
        for err in report["errors"]:
            print(" -", err)
        raise SystemExit(1)
    print("INSPECT PASS")


if __name__ == "__main__":
    main()
