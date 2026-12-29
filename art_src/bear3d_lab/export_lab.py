#!/usr/bin/env python3
"""Batch export for the observation lab.

Copies the core Blender scripts to a temporary tree so default output paths
cannot overwrite assets/bear3d_core. Optional --models writes GLB copies into
assets/bear3d_lab/export and editable rigs into a new timestamped folder under
art_src/bear3d_lab/rigs. Existing blend files are never deleted.
"""
from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
BLENDER = os.environ.get("BLENDER", "/Applications/Blender.app/Contents/MacOS/Blender")
SOURCE_BLEND = ROOT / "art_src/bear_plush/bear_plush_static.blend"
CORE_SCRIPTS = ROOT / "art_src/bear3d_core"
LAB_ASSETS = ROOT / "assets/bear3d_lab"
EXPORT = LAB_ASSETS / "export"
RIGS_ROOT = ROOT / "art_src/bear3d_lab/rigs"


def run(cmd: list[str]) -> None:
    print("+", " ".join(cmd))
    subprocess.check_call(cmd)


def stamp() -> str:
    return datetime.now().strftime("%Y%m%d_%H%M%S")


def bake_nap(temp: Path) -> None:
    blend = temp / "source.blend"
    script = temp / "art_src/bear3d_core/bake_pile.py"
    run([
        BLENDER, "-b", "--factory-startup", "--disable-autoexec", str(blend),
        "--python-exit-code", "1", "-P", str(script),
    ])
    src = temp / "assets/bear3d_core/nap.png"
    dest = LAB_ASSETS / "nap_rebake.png"
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dest)
    print("rebaked nap ->", dest)


def copy_rigs(src: Path, dest_root: Path) -> Path:
    dest_root.mkdir(parents=True, exist_ok=True)
    dest = dest_root / stamp()
    while dest.exists():
        dest = dest_root / (stamp() + "_b")
    dest.mkdir(parents=True)
    for item in src.iterdir():
        target = dest / item.name
        if item.is_dir():
            shutil.copytree(item, target)
        else:
            shutil.copy2(item, target)
    print("copied editable rigs ->", dest)
    return dest


def export_models(temp: Path) -> None:
    blend = temp / "source.blend"
    script = temp / "art_src/bear3d_core/export_pair.py"
    run([
        BLENDER, "-b", "-t", "4", "--factory-startup", "--disable-autoexec",
        str(blend), "--python-exit-code", "1", "-P", str(script),
        "--", "--out", str(temp / "assets/bear3d_core"), "--rigs", str(temp / "rigs"),
    ])
    EXPORT.mkdir(parents=True, exist_ok=True)
    for name in ("yier.glb", "bubu.glb"):
        shutil.copy2(temp / "assets/bear3d_core" / name, EXPORT / name)
        print("copied", name, "->", EXPORT / name)
    if (temp / "rigs").exists():
        copy_rigs(temp / "rigs", RIGS_ROOT)


def prepare_temp() -> Path:
    temp = Path(tempfile.mkdtemp(prefix="bear3d_lab_"))
    (temp / "art_src/bear3d_core").mkdir(parents=True)
    shutil.copy2(SOURCE_BLEND, temp / "source.blend")
    for script in CORE_SCRIPTS.glob("*.py"):
        shutil.copy2(script, temp / "art_src/bear3d_core" / script.name)
    print("temp", temp)
    return temp


def self_test_safe_export() -> None:
    """Repeat exports must not delete handmade files in the rigs root."""
    scratch = Path(tempfile.mkdtemp(prefix="bear3d_lab_safe_"))
    try:
        rigs = scratch / "rigs"
        rigs.mkdir()
        handmade = rigs / "handmade_note.txt"
        handmade.write_text("keep me", encoding="utf-8")
        old = rigs / "older_export"
        old.mkdir()
        (old / "yier.blend").write_text("old", encoding="utf-8")
        src = scratch / "new_rigs"
        src.mkdir()
        (src / "yier.blend").write_text("new", encoding="utf-8")
        (src / "bubu.blend").write_text("new", encoding="utf-8")
        first = copy_rigs(src, rigs)
        second = copy_rigs(src, rigs)
        assert handmade.exists() and handmade.read_text(encoding="utf-8") == "keep me"
        assert (old / "yier.blend").read_text(encoding="utf-8") == "old"
        assert first.exists() and second.exists() and first != second
        assert (first / "yier.blend").read_text(encoding="utf-8") == "new"
        print("SAFE_EXPORT PASS", scratch)
    finally:
        shutil.rmtree(scratch, ignore_errors=True)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--models", action="store_true", help="rebuild GLB copies into the lab export folder")
    parser.add_argument("--rebake-nap", action="store_true", help="rebuild facial nap into the lab folder")
    parser.add_argument("--skip-regions", action="store_true")
    parser.add_argument("--skip-inspect", action="store_true")
    parser.add_argument("--self-test", action="store_true", help="verify repeat export does not delete user files")
    args = parser.parse_args()
    if args.self_test:
        self_test_safe_export()
        return
    if not SOURCE_BLEND.exists():
        raise SystemExit("missing " + str(SOURCE_BLEND))
    LAB_ASSETS.mkdir(parents=True, exist_ok=True)
    temp = None
    try:
        if args.models or args.rebake_nap:
            if not Path(BLENDER).exists():
                raise SystemExit("Blender not found: " + BLENDER)
            temp = prepare_temp()
            if args.rebake_nap:
                bake_nap(temp)
            if args.models:
                export_models(temp)
        if not args.skip_regions:
            run([sys.executable, str(HERE / "bake_regions.py")])
        if not args.skip_inspect:
            run([sys.executable, str(HERE / "inspect_assets.py")])
    finally:
        if temp and temp.exists():
            shutil.rmtree(temp, ignore_errors=True)
            print("removed temp", temp)


if __name__ == "__main__":
    main()
