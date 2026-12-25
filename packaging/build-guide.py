#!/usr/bin/env python3
"""Render the step-by-step guide (packaging/guide/*.md) as Manual/guide/{es,en}/.

Each file holds a chapter in both languages after `=== es` and `=== en`: a line
`Title | Summary`, then a small Markdown: ## headings, lists, > notes, ``` code,
**bold**, *italic*, `code`, {{key}}, [text](url), and two lines of our own:
  @shot folder/name | caption | 1:x,y 2:x,y   screenshot, with optional numbers
                                              at a percentage of its width/height
  @check text                                 how the reader can confirm it works
"""
import html, re, struct
from pathlib import Path

root = Path(__file__).resolve().parent.parent
out = root / 'Manual/guide'
version = re.search(r"DEVCPP_VERSION\s*=\s*'([^']+)'", (root / 'Source/Version.pas').read_text(encoding='latin-1')).group(1)
SITE = 'https://juanfrang.github.io/Penguin-cpp/'
UI = {
    'es': dict(name='Documentación', skip='Ir al contenido', home='Proyecto', windows='Referencia de ventanas', compat='Programas Windows',
               help='Pedir ayuda', other='English', chapters='Capítulos', check='Cómo comprobarlo', prev='Anterior', next='Siguiente',
               open='Ampliar la imagen', close='Cerrar', original='Abrir la imagen original', start='Empezar', levels=['Empieza aquí', 'El día a día', 'Avanzado'],
               lead='Un recorrido paso a paso, desde la instalación hasta las opciones avanzadas. Cada capítulo termina con una forma de comprobar que todo funciona.',
               note='Las capturas son de Penguin cpp %s en macOS, con los menús en inglés. En Linux las ventanas son casi iguales; donde aquí dice ⌘, usa Ctrl.'),
    'en': dict(name='Documentation', skip='Skip to content', home='Project', windows='Window reference', compat='Windows programs (Spanish)',
               help='Ask for help', other='Español', chapters='Chapters', check='How to check it', prev='Previous', next='Next',
               open='Enlarge the picture', close='Close', original='Open the original picture', start='Start', levels=['Start here', 'Every day', 'Advanced'],
               lead='A step-by-step tour, from installation to the advanced options. Each chapter ends with a way to check that everything works.',
               note='The pictures show Penguin cpp %s on macOS, with English menus. On Linux the windows are nearly the same; where it says ⌘ here, use Ctrl.'),
}
LEVEL_STARTS = [1, 6, 9]  # chapter numbers


def inline(text):
    codes = []

    def keep(match):
        codes.append('<code>' + html.escape(match[1]) + '</code>')
        return '\0%d\0' % (len(codes) - 1)
    text = html.escape(re.sub(r'`([^`]+)`', keep, text), quote=False)
    text = re.sub(r'\{\{(.+?)\}\}', r'<kbd>\1</kbd>', text)
    text = re.sub(r'\[([^\]]+)\]\(([^)]+)\)', r'<a href="\2">\1</a>', text)
    text = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', text)
    text = re.sub(r'\*(.+?)\*', r'<em>\1</em>', text)
    return re.sub('\0(\\d+)\0', lambda m: codes[int(m[1])], text)


def plain(text):
    return html.escape(html.unescape(re.sub(r'<[^>]+>', '', inline(text))))


def shot(line, ui):
    parts = [part.strip() for part in line.split(' | ')]
    name, caption, pins = parts[0], parts[1], parts[2] if len(parts) > 2 else ''
    data = (root / 'Manual/assets' / (name + '.png')).read_bytes()
    width, height = struct.unpack('>II', data[16:24])
    src = f'../../assets/{name}.png'
    marks = ''.join('<span class="pin" style="left:%s%%;top:%s%%" aria-hidden="true">%s</span>' % (x, y, n)
                    for n, x, y in re.findall(r'(\d+):([\d.]+),([\d.]+)', pins))
    return (f'<figure class="screenshot" style="max-width:{width}px"><a href="{src}" data-viewer title="{ui["open"]}">'
            f'<img src="{src}" width="{width}" height="{height}" loading="lazy" decoding="async" alt="{plain(caption)}">{marks}</a>'
            f'<figcaption>{inline(caption)}</figcaption></figure>')


def render(text, ui):
    result, checks, items, paragraph, tag = [], [], [], [], ''
    number = 0

    def flush():
        nonlocal items, paragraph, number
        if items:
            start = f' start="{number - len(items) + 1}"' if tag == 'ol' and number > len(items) else ''
            result.append(f'<{tag}{start}>' + ''.join(f'<li>{inline(i)}</li>' for i in items) + f'</{tag}>')
        if paragraph:
            result.append('<p>' + inline(' '.join(paragraph)) + '</p>')
        items, paragraph = [], []
    lines = iter(text.strip().split('\n'))
    for line in lines:
        ordered = re.match(r'(\d+)\. (.*)', line)
        if line.startswith('```'):
            flush()
            code = []
            for line in lines:
                if line.startswith('```'):
                    break
                code.append(line)
            result.append('<pre><code>' + html.escape('\n'.join(code)) + '</code></pre>')
        elif ordered or line.startswith('- '):
            kind = 'ol' if ordered else 'ul'
            if paragraph or (items and tag != kind):
                flush()
            tag = kind
            number = int(ordered[1]) if ordered else 0
            items.append(ordered[2] if ordered else line[2:])
        elif not line.strip():
            flush()
        elif line.startswith('## '):
            flush(); result.append('<h2>' + inline(line[3:]) + '</h2>')
        elif line.startswith('> '):
            flush(); result.append('<p class="note">' + inline(line[2:]) + '</p>')
        elif line.startswith('@shot '):
            flush(); result.append(shot(line[6:], ui))
        elif line.startswith('@check '):
            flush(); checks.append(inline(line[7:]))
        else:
            if items:
                flush()
            paragraph.append(line)
    flush()
    assert checks, 'A chapter needs at least one @check'
    result.append(f'<aside class="check"><h2>{ui["check"]}</h2><ul>' + ''.join(f'<li>{c}</li>' for c in checks) + '</ul></aside>')
    return '\n'.join(result)


chapters = []
for source in sorted((root / 'packaging/guide').glob('*.md')):
    _, es, en = re.split(r'(?m)^=== (?:es|en)\n', source.read_text())
    entry = {'slug': source.stem[3:]}
    for language, body in (('es', es), ('en', en)):
        head, body = body.split('\n', 1)
        title, summary = head.split(' | ')
        entry[language] = (title, summary, body)
    chapters.append(entry)


def page(language, slug, title, description, content):
    ui, other = UI[language], 'en' if language == 'es' else 'es'
    menu = ''
    for i, chapter in enumerate(chapters, 1):
        if i in LEVEL_STARTS:
            menu += f'<strong>{ui["levels"][LEVEL_STARTS.index(i)]}</strong>'
        current = ' aria-current="page"' if chapter['slug'] == slug else ''
        menu += f'<a href="{chapter["slug"]}.html"{current}>{i}. {html.escape(chapter[language][0])}</a>'
    reference = '../../es/index.html' if language == 'es' else '../../index.html'
    return f'''<!doctype html>
<html lang="{language}">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark">
<meta name="description" content="{html.escape(description)}">
<title>{html.escape(title)} — Penguin cpp</title>
<link rel="stylesheet" href="../../manual.css"><script src="../../manual.js" defer></script>
<link rel="alternate" hreflang="{other}" href="../{other}/{slug}.html"><link rel="alternate" hreflang="{language}" href="{slug}.html">
</head>
<body class="guide">
<a class="skip" href="#main">{ui["skip"]}</a>
<header class="site-header"><a class="brand" href="index.html"><img src="../../assets/penguin.png" alt="" width="44" height="44"><span>Penguin cpp<small>{ui["name"].upper()}</small></span></a><nav aria-label="{ui["home"]}"><a href="{SITE}">{ui["home"]}</a><a href="{reference}">{ui["windows"]}</a><a href="../../es/windows.html">{ui["compat"]}</a><a href="https://github.com/JuanFranG/Penguin-cpp/issues">{ui["help"]}</a><a href="../{other}/{slug}.html" lang="{other}" hreflang="{other}">{ui["other"]}</a></nav></header>
<div class="manual-shell">
<aside><details class="contents" open><summary>{ui["chapters"]}</summary><nav aria-label="{ui["chapters"]}">{menu}</nav></details></aside>
<main id="main">
{content}
<footer><p>Penguin cpp {version}</p></footer>
</main>
</div>
<dialog id="image-viewer" aria-labelledby="viewer-caption"><div class="viewer-bar"><a id="viewer-original" href="#">{ui["original"]}</a><button type="button" id="viewer-close">{ui["close"]}</button></div><img id="viewer-image" alt=""><p id="viewer-caption"></p></dialog>
</body>
</html>
'''


for language, ui in UI.items():
    folder = out / language
    folder.mkdir(parents=True, exist_ok=True)
    cards = ''
    for i, chapter in enumerate(chapters, 1):
        title, summary, body = chapter[language]
        if i in LEVEL_STARTS:
            cards += ('</ol>' if cards else '') + f'<h2>{ui["levels"][LEVEL_STARTS.index(i)]}</h2><ol class="chapters" start="{i}">'
        cards += f'<li><a href="{chapter["slug"]}.html">{html.escape(title)}</a><span>{html.escape(summary)}</span></li>'
        links = ''
        if i > 1:
            links += f'<a rel="prev" href="{chapters[i - 2]["slug"]}.html"><small>{ui["prev"]}</small>{html.escape(chapters[i - 2][language][0])}</a>'
        if i < len(chapters):
            links += f'<a rel="next" href="{chapters[i]["slug"]}.html"><small>{ui["next"]}</small>{html.escape(chapters[i][language][0])}</a>'
        content = (f'<article><h1>{html.escape(title)}</h1><p class="lead">{html.escape(summary)}</p>\n{render(body, ui)}\n</article>\n'
                   f'<nav class="turn" aria-label="{ui["prev"]} / {ui["next"]}">{links}</nav>')
        (folder / (chapter['slug'] + '.html')).write_text(page(language, chapter['slug'], title, summary, content))
    content = (f'<h1>{ui["name"]}</h1><p class="lead">{ui["lead"]}</p>'
               f'<p><a class="button" href="{chapters[0]["slug"]}.html">{ui["start"]}: {html.escape(chapters[0][language][0])}</a></p>'
               f'{cards}</ol><p class="note web-only">{ui["note"] % version}</p>')
    (folder / 'index.html').write_text(page(language, 'index', ui['name'], ui['lead'], content))
print(f'Rendered {len(chapters)} guide chapters in {len(UI)} languages')
