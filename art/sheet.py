"""Kontrol sayfası: bir dünyanın 11 karakterini 4 ifadeyle tek PNG'ye çizer (geliştirme içindir).

    python3 sheet.py animal            # out/sheet_animal.png
"""
import os
import subprocess
import sys
import tempfile

os.environ.setdefault('STYLE', 'H')
os.environ.setdefault('OUT', '0')
import worlds  # noqa: E402

CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
EXPRS = ('happy', 'joy', 'worried', 'wow')


def main(world, bg='#fff7ea', cell='#fffdf8'):
    chars = worlds.load(world)
    cells = []
    for i, (name, fn) in enumerate(chars):
        row = ''.join(f'<div class="c">{worlds.svg(fn, e, f"_{i}{e}")}</div>' for e in EXPRS)
        cells.append(f'<div class="r"><b>{i + 1}. {name}</b>{row}</div>')
    html = (f'<html><body style="margin:0;background:{bg};font:14px sans-serif;color:#888">'
            f'<style>.r{{display:inline-flex;flex-direction:column;align-items:center;margin:6px;width:150px}}'
            f'.c{{width:140px;height:140px;background:{cell};border-radius:24px;margin:3px}}svg{{width:140px;height:140px}}</style>'
            + ''.join(cells) + '</body></html>')
    os.makedirs('out', exist_ok=True)
    page = os.path.abspath(f'out/sheet_{world}.html')
    open(page, 'w').write(html)
    png = os.path.abspath(f'out/sheet_{world}.png')
    with tempfile.TemporaryDirectory() as profile:
        subprocess.run([CHROME, '--headless=new', f'--user-data-dir={profile}', '--hide-scrollbars',
                        f'--screenshot={png}', '--window-size=1000,1250', f'file://{page}'],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    print(png)


if __name__ == '__main__':
    main(*sys.argv[1:])
