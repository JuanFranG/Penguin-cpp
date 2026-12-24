#!/usr/bin/env python3
"""Copy Manual/ without its pictures: the documentation installed with the IDE.

usage: build-offline-manual.py DESTINATION   (created; replaced if it exists)
"""
import re, shutil, subprocess, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
target = Path(sys.argv[1])
if target.exists():
    shutil.rmtree(target)
# Only what git tracks or will track: no compiled example left beside its source
names = subprocess.run(['git', 'ls-files', '-z', '--cached', '--others', '--exclude-standard', '--', 'Manual'], cwd=root,
                       check=True, capture_output=True).stdout.decode().split('\0')
for name in filter(None, names):
    source = root / name
    if source.suffix == '.png' or source.name in ('.DS_Store', 'captures.tsv') or source.suffix == '.json' or not source.exists():
        continue
    copy = target / Path(name).relative_to('Manual')
    copy.parent.mkdir(parents=True, exist_ok=True)
    if source.suffix != '.html':
        shutil.copyfile(source, copy)
        continue
    page = source.read_text()
    for pattern in (r'<figure\b.*?</figure>', r'<dialog\b.*?</dialog>', r'<(\w+)\b[^>]*\bclass="[^"]*\bweb-only\b[^"]*"[^>]*>.*?</\1>', r'<img\b[^>]*>',
                    r'<link rel="icon"[^>]*>', r'<p class="window-note">[^<]*(?:[Cc]aptur|[Ss]creenshot)[^<]*</p>'):
        page = re.sub(pattern, '', page, flags=re.S)
    copy.write_text(page)
for page in target.rglob('*.html'):
    text = page.read_text()
    assert '<img' not in text and '.png' not in text, f'{page}: a picture remains'
print(f'Offline manual without pictures: {sum(f.stat().st_size for f in target.rglob("*") if f.is_file()) // 1024} KiB')
