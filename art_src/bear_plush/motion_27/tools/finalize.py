from pathlib import Path
exec(Path(__file__).with_name('animate.py').read_text())
export('png',['sit','type'],48)
