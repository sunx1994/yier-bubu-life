from pathlib import Path
exec(Path(__file__).with_name('deliver.py').read_text())
exec(Path(__file__).with_name('verify.py').read_text())
