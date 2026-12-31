"""Download pinned build inputs once. Nothing is installed system-wide."""
from pathlib import Path
import hashlib
import shutil
import subprocess
import zipfile

TOOLS = Path(__file__).resolve().parents[1] / 'dist/.tools'
TPZ = 'Godot_v4.8-stable_export_templates.tpz'
GODOT_HASH = '1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307'


def digest(path, algorithm='sha256'):
    h = hashlib.new(algorithm)
    with open(path, 'rb') as src:
        for data in iter(lambda: src.read(1024 * 1024), b''):
            h.update(data)
    return h.hexdigest()


def fetch(name, url, checksum):
    path = TOOLS / name
    if not path.exists():
        print('下载', name, flush=True)
        temp = path.with_suffix('.part')
        subprocess.run(['curl', '-fLSs', '--retry', '3', '-o', temp, url], check=True)
        temp.replace(path)
    if digest(path, 'sha512' if len(checksum) == 128 else 'sha256') != checksum:
        raise RuntimeError('下载文件校验失败，请移除后重试 ' + str(path))
    return path


def ensure():
    TOOLS.mkdir(parents=True, exist_ok=True)
    files = ['templates/windows_release_x86_64.exe', 'templates/macos.zip']
    if not all((TOOLS / f).is_file() for f in files):
        archive = fetch(TPZ, 'https://github.com/godotengine/godot-builds/releases/download/4.8-stable/' + TPZ, GODOT_HASH)
        with zipfile.ZipFile(archive) as z:
            z.extractall(TOOLS, files)
    if not (TOOLS / '7zz').exists():
        archive = fetch('7z.tar.xz', 'https://www.7-zip.org/a/7z2501-mac.tar.xz',
                        '26aa75bc262bb10bf0805617b95569c3035c2c590a99f7db55c7e9607b2685e0')
        subprocess.run(['tar', '-xf', archive, '7zz'], cwd=TOOLS, check=True)
    if not (TOOLS / 'nsis/mac/makensis').exists():
        archive = fetch('nsis.7z', 'https://github.com/electron-userland/electron-builder-binaries/releases/download/nsis-3.0.4.1/nsis-3.0.4.1.7z',
                        '9877df902530f96357d13a7a31ae2b9df67f48b11ffc9a1700a7c961574ec5fa')
        subprocess.run([TOOLS / '7zz', 'x', '-y', '-onsis', archive], cwd=TOOLS, check=True)
