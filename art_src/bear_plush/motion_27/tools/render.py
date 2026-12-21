from pathlib import Path
exec(Path(__file__).with_name('runtime.py').read_text())
export(argv[0],argv[2:] or labels,int(argv[1]))
