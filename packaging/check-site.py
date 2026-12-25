#!/usr/bin/env python3
"""Check the static page and the resources copied into the APT website."""
from html.parser import HTMLParser
from pathlib import Path
import re
from urllib.parse import urlsplit, unquote

root = Path(__file__).resolve().parent
class Page(HTMLParser):
    def __init__(self):
        super().__init__(); self.ids = set(); self.refs = []; self.tabs = []; self.images = 0; self.current_text = ""; self.current_href = ""; self.in_current = False
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if 'id' in a:
            assert a['id'] not in self.ids, 'Duplicate id: ' + a['id']
            self.ids.add(a['id'])
        for attr in ('src', 'href'):
            if attr in a: self.refs.append(a[attr])
        if a.get('id') == 'release-current':
            self.in_current = True; self.current_href = a.get('href', '')
        if a.get('role') == 'tab': self.tabs.append(a['aria-controls'])
        if tag == 'img':
            assert 'alt' in a and a.get('width') and a.get('height'), 'Image lacks alt or dimensions'
            self.images += 1
    def handle_data(self, data):
        if self.in_current: self.current_text += data
    def handle_endtag(self, tag):
        if tag == 'a': self.in_current = False
page = Page(); page.feed((root/'apt-repo-index.html').read_text())
version = re.search(r"DEVCPP_VERSION\s*=\s*'([^']+)'", (root.parent/'Source/Version.pas').read_text()).group(1)
assert page.current_text.strip() == 'Versión ' + version, 'Website release badge is stale'
assert page.current_href == 'https://github.com/JuanFranG/Penguin-cpp/releases/tag/v' + version, 'Website release link is stale'
assert '<h3>' + version + '</h3>' in (root/'apt-repo-index.html').read_text(), 'Latest release missing from history'
for ref in page.refs:
    u = urlsplit(ref)
    if u.scheme or u.netloc: continue
    if not u.path:
        assert unquote(u.fragment) in page.ids, 'Missing anchor: ' + ref
    else:
        target = root/'site'/u.path
        if u.path.startswith('manual/'): target = root.parent/'Manual'/u.path.removeprefix('manual/')
        assert target.exists(), 'Missing resource: ' + ref
for panel in page.tabs: assert panel in page.ids, 'Missing tab panel: ' + panel
assert page.images >= 4
css = (root/'site/site.css').read_text()
assert 'prefers-reduced-motion' in css and 'prefers-color-scheme' in css
assert ':focus-visible' in css
assert 'localStorage' not in (root/'site/site.js').read_text()
assert 'data-theme' not in (root/'apt-repo-index.html').read_text()
assert 'cp -R "$HERE/site/." ./' in (root/'update-apt-repo.sh').read_text()
assert f'Current version: {version}.' in (root/'site/llms.txt').read_text() and f'"softwareVersion":"{version}"' in (root/'apt-repo-index.html').read_text(), 'The version for assistants is stale'
print('OK: page anchors, images, tab panels, themes and deployment resources')

# The manual is also bundled locally and copied into the APT website.
import runpy
runpy.run_path(str(root / "check-manual.py"), run_name="__main__")
