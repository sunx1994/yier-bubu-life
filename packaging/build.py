"""Build and verify both offline installers from an isolated source snapshot."""
import fcntl
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile

from tools import TOOLS, digest, ensure

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
DIST = ROOT / 'dist'
NAME = '熊熊的模拟人生'
ICON_SVG = ROOT / 'assets/icon.svg'
GODOT = next((p for p in (Path(os.getenv('GODOT', '')),
                          Path('/Applications/Godot.app/Contents/MacOS/Godot'),
                          Path.home() / 'Applications/Godot.app/Contents/MacOS/Godot',
                          Path.home() / 'Downloads/google download/Godot.app/Contents/MacOS/Godot')
              if p.is_file()), None)
VIDEO = {'.mp4', '.mov', '.mkv', '.webm', '.ogv', '.avi'}


def run(*args, **kwargs):
    subprocess.run(args, check=True, **kwargs)


def engine(work, label, *args, exe=GODOT):
    print(label, flush=True)
    log = DIST / '.logs' / (label + '.log')
    with log.open('wb') as stream:
        result = subprocess.run([exe, '--headless', *args], cwd=work, stdout=stream,
                                stderr=subprocess.STDOUT, timeout=900)
    output = log.read_text(errors='replace')
    errors = [line for line in output.splitlines() if 'ERROR:' in line]
    if result.returncode or errors:
        raise RuntimeError(str(log) + '\n' + ('\n'.join(errors[:12]) or output[-1000:]))
    return output


def snapshot(work):
    game = work / 'game'
    game.mkdir()
    config = (ROOT / 'project.godot').read_text()
    version = re.search(r'^config/version="(\d+\.\d+\.\d+)"', config, re.M)[1]
    config = config.replace('[application]', '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="BearDay"')
    (game / 'project.godot').write_text(config)
    for scene in ROOT.glob('*.tscn'):
        shutil.copy2(scene, game)
    for folder in ('assets', 'scripts'):
        for base, dirs, files in os.walk(ROOT / folder):
            if '.gdignore' in files:
                dirs.clear()
                continue
            dirs[:] = [d for d in dirs if not d.startswith('.')]
            dest = game / Path(base).relative_to(ROOT)
            dest.mkdir(parents=True, exist_ok=True)
            for name in files:
                source = Path(base) / name
                if name.startswith('.') or source.is_symlink():
                    continue
                if source.suffix.lower() in VIDEO or name.lower().endswith(tuple(ext+'.import' for ext in VIDEO)):
                    raise RuntimeError('运行目录中出现视频，请核实 ' + str(source))
                shutil.copy2(source, dest)
    files = sorted('res://' + f.relative_to(game).as_posix() for f in game.rglob('*')
                   if f.is_file() and f.suffix in {'.gd','.gdshader','.tscn','.tres','.glb','.png','.jpg','.svg','.wav','.ogg'})
    (work / 'manifest.txt').write_text('\n'.join(files))
    preset = (HERE / 'presets.cfg').read_text()
    for key, value in [('TOOLS', TOOLS), ('ICON', work/'Bear.icns'), ('WIN', work/'win'), ('VERSION', version)]:
        preset = preset.replace('@'+key+'@', str(value))
    (game / 'export_presets.cfg').write_text(preset)
    return version


def verify_pack(work, pack, platform):
    # Godot 4.8 PCK v4, unencrypted directory. Reject unexpected roots.
    with pack.open('rb') as f:
        if f.read(8) != b'GDPC\x04\0\0\0':
            raise ValueError('未知 PCK 格式')
        f.seek(32)
        f.seek(struct.unpack('<Q', f.read(8))[0])
        files = []
        for _ in range(struct.unpack('<I', f.read(4))[0]):
            name = f.read(struct.unpack('<I', f.read(4))[0]).rstrip(b'\0').decode()
            f.seek(36, 1)
            if not (name.startswith(('assets/', 'scripts/', '.godot/')) or
                    re.fullmatch(r'[^/]+\.tscn\.remap|project\.binary', name)):
                raise ValueError('意外打包文件 ' + name)
            if any(ext+'.' in name.lower()+'.' for ext in VIDEO):
                raise ValueError('发现视频 ' + name)
            files.append(name)
    (DIST/'.logs'/(platform+'.txt')).write_text('\n'.join(files))
    result = engine(work, '核查资源-'+platform, '--main-pack', pack,
                    '--script', HERE/'check.gd', '--', work/'manifest.txt')
    if 'CHECKED ' not in result:
        raise RuntimeError('未完成资源核查')
    print(len(files), '项打包文件，', result.split('CHECKED ')[1].splitlines()[0], '项加载成功', flush=True)


def make_icons(work):
    preview = work / 'icon-preview'
    preview.mkdir()
    run('qlmanage', '-t', '-s', '1024', '-o', preview, ICON_SVG,
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    png = work / 'icon.png'
    (preview / 'icon.svg.png').replace(png)
    iconset = work / 'Bear.iconset'
    iconset.mkdir()
    for name, size in (
        ('icon_16x16.png', 16), ('icon_16x16@2x.png', 32),
        ('icon_32x32.png', 32), ('icon_32x32@2x.png', 64),
        ('icon_128x128.png', 128), ('icon_128x128@2x.png', 256),
        ('icon_256x256.png', 256), ('icon_256x256@2x.png', 512),
        ('icon_512x512.png', 512), ('icon_512x512@2x.png', 1024),
    ):
        run('sips', '-z', str(size), str(size), png, '--out', iconset / name,
            stdout=subprocess.DEVNULL)
    run('iconutil', '-c', 'icns', iconset, '-o', work / 'Bear.icns')
    return png


def win_icon(work, png):
    # ICO directory followed by the PNG payloads for each Windows icon size.
    sizes = (16, 32, 48, 64, 128, 256)
    header = struct.pack('<HHH', 0, 1, len(sizes))
    images = bytearray()
    sized = work/'icon-size.png'
    for size in sizes:
        run('sips', '-s', 'format', 'png', '-z', str(size), str(size), png,
            '--out', sized, stdout=subprocess.DEVNULL)
        data = sized.read_bytes()
        header += struct.pack('<BBBBHHII', size % 256, size % 256, 0, 0, 1, 32,
                              len(data), 6 + 16 * len(sizes) + len(images))
        images.extend(data)
    (work/'win/Bear.ico').write_bytes(header + images)


def prepare(work):
    (work/'win').mkdir()
    (work/'mac').mkdir()
    png = make_icons(work)
    version = snapshot(work)
    win_icon(work, png)
    engine(work, '导入游戏', '--path', work/'game', '--import')
    notice = work/'win/Licenses.txt'
    engine(work, '生成许可', '--path', work/'game', '--script', HERE/'licenses.gd', '--', notice)
    notice.write_text((ROOT/'LICENSE').read_text()+'\n'+(ROOT/'NOTICE').read_text()+'\n'+notice.read_text())
    return version


def export(work):
    engine(work, '导出Windows', '--path', work/'game', '--export-release', 'Win', work/'win/BearDay.exe')
    engine(work, '导出macOS', '--path', work/'game', '--export-release', 'Mac', work/'mac'/(NAME+'.app'))


def windows(work, version, setup):
    win = work/'win'
    run(TOOLS/'nsis/mac/makensis', '-V2', '-INPUTCHARSET', 'UTF8', '-DVERSION='+version,
        '-DOUTPUT='+str(setup), '-DPAYLOAD='+str(win), HERE/'Windows.nsi',
        env=dict(os.environ, NSISDIR=str(TOOLS/'nsis')))
    unpack = work/'unpacked'
    run(TOOLS/'7zz', 'x', '-y', '-o'+str(unpack), setup, stdout=subprocess.DEVNULL)
    for src in win.iterdir():
        if digest(src) != digest(unpack/src.name):
            raise RuntimeError('安装包校验失败 ' + src.name)
    verify_pack(work, unpack/'BearDay.pck', 'Windows')


def macos(work, dmg):
    mac = work/'mac'
    app = mac/(NAME+'.app')
    shutil.copy2(work/'win/Licenses.txt', app/'Contents/Resources')
    run('xattr', '-cr', app)
    run('codesign', '--force', '--sign', '-', '--timestamp=none', app)
    if not (mac/'Applications').exists():
        (mac/'Applications').symlink_to('/Applications')
    run('hdiutil', 'create', '-ov', '-fs', 'HFS+', '-volname', NAME,
        '-srcfolder', mac, '-format', 'UDZO', dmg)
    volume = work/'volume'
    volume.mkdir(exist_ok=True)
    run('hdiutil', 'attach', '-readonly', '-nobrowse', '-mountpoint', volume, dmg)
    try:
        installed = volume/app.name
        run('codesign', '--verify', '--strict', '--deep', installed)
        binary, = (installed/'Contents/MacOS').iterdir()
        run('lipo', binary, '-verify_arch', 'arm64', 'x86_64')
        pack, = (installed/'Contents/Resources').glob('*.pck')
        verify_pack(work, pack, 'macOS')
        engine(work, '启动独立应用', '--quit-after', '15', exe=binary)
    finally:
        run('hdiutil', 'detach', volume)


def finish(work, version):
    setup = work/f'{NAME}-v{version}-Windows-x64.exe'
    dmg = work/f'{NAME}-v{version}-macOS.dmg'
    windows(work, version, setup)
    macos(work, dmg)
    for item in (setup, dmg):
        item.replace(DIST/item.name)
        print('已生成', DIST/item.name)
    keep = {setup.name, dmg.name}
    for item in DIST.iterdir():
        if item.suffix.lower() in {'.exe', '.dmg'} and item.name not in keep:
            item.unlink()


def main():
    (DIST/'.logs').mkdir(parents=True, exist_ok=True)
    (DIST/'.gdignore').touch()
    with (DIST/'.lock').open('w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if not GODOT or not subprocess.check_output([GODOT, '--version']).startswith(b'4.8.stable.'):
            raise RuntimeError('请安装 Godot 4.8 stable 或设置 GODOT 环境变量指定其可执行文件')
        ensure()
        with tempfile.TemporaryDirectory(dir=DIST) as folder:
            work = Path(folder)
            version = prepare(work)
            export(work)
            finish(work, version)


if __name__ == '__main__':
    main()
