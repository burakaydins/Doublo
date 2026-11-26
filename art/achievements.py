"""Game Center başarım görselleri (belge 9.4, store/game-center.md).

12 adet 1024 x 1024 PNG: kare, saydamlık yok, yazı ve sayı yok. Game Center görseli daire içinde kırptığı için
her şey ortadaki rozet dairesinin içinde kalır. Kademeli başarımlarda halka bronz → gümüş → altın.

    cd art && python3 achievements.py          → ../store/game-center/achievements/<kısa-ad>.png
    python3 achievements.py --preview          → ayrıca out/preview_achievements.html
"""
import base64
import io
import math
import os
import re
import subprocess
import sys
import tempfile

from PIL import Image

import worlds

CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'store', 'game-center', 'achievements')
PX = 1024
C = PX / 2
R = 410  # rozet dairesi

RINGS = {  # (açık, orta, koyu)
    'bronze': ('#ffd2a6', '#d98a4e', '#9a5326'),
    'silver': ('#ffffff', '#c9d3e6', '#8592ad'),
    'gold': ('#fff3b0', '#ffcf3f', '#c98a12'),
    'plain': ('#ffffff', '#fff6ea', '#e9d8c4'),
}


def char(world, level, x, y, size, expr='joy', uid=''):
    """Dünya karakterini (seviye 1-11) 1024 tuvalde (x, y) merkezli, `size` px genişliğinde yerleştirir."""
    fn = worlds.load(world)[level - 1][1]
    inner = fn(expr)
    inner = re.sub(r'id="([^"]+)"', lambda m: f'id="{m.group(1)}_{uid}"', inner)
    inner = re.sub(r'url\(#([^)]+)\)', lambda m: f'url(#{m.group(1)}_{uid})', inner)
    s = size / 256
    return f'<g transform="translate({x - size / 2:.1f} {y - size / 2:.1f}) scale({s:.4f})">{inner}</g>'


def sparkle(x, y, r, color='#ffffff', op=.9):
    d = f'M{x} {y - r} Q{x + r * .18} {y - r * .18} {x + r} {y} Q{x + r * .18} {y + r * .18} {x} {y + r} Q{x - r * .18} {y + r * .18} {x - r} {y} Q{x - r * .18} {y - r * .18} {x} {y - r}Z'
    return f'<path d="{d}" fill="{color}" opacity="{op}"/>'


def badge(bg, ring, content, rays=False):
    """Kare zemin + daire rozet + metal halka. `bg` = (açık, koyu) zemin tonları."""
    hi, mid, lo = RINGS[ring]
    ray = ''
    if rays:
        ray = ''.join(f'<path d="M{C} {C} L{C + 700 * math.cos(a):.1f} {C + 700 * math.sin(a):.1f} '
                      f'L{C + 700 * math.cos(a + .2):.1f} {C + 700 * math.sin(a + .2):.1f}Z" fill="#fff" opacity=".10"/>'
                      for a in [k * 0.5236 for k in range(12)])
    return (f'<svg viewBox="0 0 {PX} {PX}" xmlns="http://www.w3.org/2000/svg">'
            f'<defs><radialGradient id="bg" cx="50%" cy="42%" r="75%"><stop offset="0" stop-color="{bg[0]}"/><stop offset="1" stop-color="{bg[1]}"/></radialGradient>'
            f'<radialGradient id="in" cx="40%" cy="32%" r="80%"><stop offset="0" stop-color="#ffffff"/><stop offset=".6" stop-color="{bg[0]}"/><stop offset="1" stop-color="{bg[1]}"/></radialGradient>'
            f'<linearGradient id="ring" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{hi}"/><stop offset=".45" stop-color="{mid}"/><stop offset="1" stop-color="{lo}"/></linearGradient>'
            f'<filter id="sh" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="14"/></filter></defs>'
            f'<rect width="{PX}" height="{PX}" fill="url(#bg)"/>{ray}'
            f'<circle cx="{C}" cy="{C + 16}" r="{R + 6}" fill="#3b1466" opacity=".22" filter="url(#sh)"/>'
            f'<circle cx="{C}" cy="{C}" r="{R}" fill="url(#ring)"/>'
            f'<circle cx="{C}" cy="{C}" r="{R - 34}" fill="url(#in)"/>'
            f'<circle cx="{C}" cy="{C}" r="{R - 34}" fill="none" stroke="{lo}" stroke-width="6" opacity=".45"/>'
            f'<path d="M{C - R + 40} {C - 90} A{R - 40} {R - 40} 0 0 1 {C + 90} {C - R + 40}" stroke="#fff" stroke-width="14" fill="none" stroke-linecap="round" opacity=".55"/>'
            f'{content}</svg>')


PINK = ('#ffe1ea', '#ff9fb8')
PURPLE = ('#ece2ff', '#a98bff')
BLUE = ('#dff1ff', '#7fbfff')
SKY = ('#e2f6ff', '#6fb6f0')
MINT = ('#e0fbef', '#6fd3a5')
PEACH = ('#fff0dc', '#ffb36b')
NIGHT = ('#d9dcff', '#6c6fd8')


def first_merge():
    return badge(PINK, 'plain',
                 char('fruit', 1, 372, 540, 330, uid='a') + char('fruit', 1, 652, 540, 330, uid='b')
                 + sparkle(512, 430, 70, '#ffd84a', 1) + sparkle(470, 640, 26) + sparkle(560, 340, 22))


def first_star():
    return badge(PURPLE, 'plain', char('space', 1, 512, 520, 560, uid='a'))


def worlds_n(level, ring, bg):
    return lambda: badge(bg, ring, char('space', level, 512, 520, 540, uid='a') + sparkle(300, 330, 30) + sparkle(730, 700, 24),
                         rays=ring == 'gold')


def first_crown():
    return badge(PEACH, 'gold', char('fruit', 11, 512, 560, 560, uid='a') + sparkle(290, 360, 34) + sparkle(740, 330, 28), rays=True)


def stars30():
    return badge(NIGHT, 'silver',
                 char('space', 1, 360, 600, 300, uid='a') + char('space', 1, 664, 600, 300, uid='b')
                 + char('space', 1, 512, 400, 330, uid='c'))


def stars60():
    small = ''.join(char('space', 1, 512 + 280 * math.cos(a), 520 + 280 * math.sin(a), 150, 'happy', uid=f's{i}')
                    for i, a in enumerate([-2.6, -0.55, 0.9, 2.25]))
    return badge(NIGHT, 'gold', small + char('space', 10, 512, 520, 440, uid='a'), rays=True)


GROUP = [('animal', 5), ('sea', 4), ('sweets', 4), ('plants', 7), ('birds', 7), ('tech', 11), ('music', 6)]


def collection(n, ring, bg, level=None):
    """n karakterlik grup; `level` verilirse hepsi o seviyede (taçlı dünyalar için 11)."""
    def draw():
        if n == 3:
            spots = [(512, 380, 300), (350, 620, 290), (674, 620, 290)]
        elif n == 5:
            spots = [(512, 360, 260), (316, 480, 230), (708, 480, 230), (390, 680, 240), (634, 680, 240)]
        else:
            spots = [(512, 512, 250)] + [(512 + 250 * math.cos(a), 512 + 250 * math.sin(a), 190)
                                         for a in [-math.pi / 2 + k * math.pi / 3 for k in range(6)]]
        order = sorted(range(len(spots)), key=lambda i: spots[i][1])
        return badge(bg, ring, ''.join(char(GROUP[i][0], level or GROUP[i][1], *spots[i], uid=f'g{i}') for i in order),
                     rays=ring == 'gold')
    return draw


def login7():
    return badge(SKY, 'plain', char('winter', 10, 512, 530, 560, uid='a') + sparkle(300, 330, 34) + sparkle(730, 360, 26) + sparkle(720, 720, 22))


def single(world, level, ring, bg, size=540):
    return lambda: badge(bg, ring, char(world, level, 512, 530, size, uid='a') + sparkle(300, 330, 32) + sparkle(730, 690, 24),
                         rays=ring == 'gold')


def merges100():
    return badge(PINK, 'bronze', ''.join(char('fruit', 1, x, y, 290, uid=f'k{i}')
                                         for i, (x, y) in enumerate([(512, 400), (370, 620), (654, 620)])))


def merges1000():
    spots = [(512, 300, 220), (330, 420, 210), (694, 420, 210), (400, 640, 230), (624, 640, 230), (512, 500, 250)]
    return badge(PINK, 'gold', ''.join(char('fruit', 1, x, y, s, uid=f'k{i}') for i, (x, y, s) in enumerate(spots))
                 + sparkle(250, 600, 34, '#ffd84a', 1) + sparkle(780, 600, 30, '#ffd84a', 1), rays=True)


ACHIEVEMENTS = [
    ('firstMerge', first_merge),
    ('firstStar', first_star),
    ('worlds5', worlds_n(7, 'bronze', BLUE)),
    ('worlds10', worlds_n(8, 'silver', PURPLE)),
    ('worlds20', worlds_n(11, 'gold', NIGHT)),
    ('firstCrown', first_crown),
    ('stars30', stars30),
    ('stars60', stars60),
    ('collection50', collection(3, 'bronze', MINT)),
    ('collection110', collection(5, 'silver', BLUE)),
    ('collection220', collection(7, 'gold', PEACH)),
    ('login7', login7),
    # İkinci grup (Bölüm 15: sayaç kodu ayrı yapılacak)
    ('merges100', merges100),
    ('merges1000', merges1000),
    ('crowns5', single('sports', 11, 'silver', PEACH)),
    ('crowns20', single('treasure', 11, 'gold', PURPLE)),
    ('login30', single('winter', 11, 'gold', SKY)),
    ('dailyTasks10', single('tech', 2, 'silver', MINT)),
    ('powerUps10', single('weather', 8, 'bronze', NIGHT)),
    # Taçlı dünyalar (son seviye karakteri oluşturulan dünya sayısı)
    ('crownedWorlds1', single('animal', 11, 'bronze', MINT)),
    ('crownedWorlds5', collection(3, 'silver', PINK, level=11)),
    ('crownedWorlds10', collection(5, 'silver', SKY, level=11)),
    ('crownedWorlds20', collection(7, 'gold', NIGHT, level=11)),
]


def render(svg_text, png_path, profile):
    with tempfile.NamedTemporaryFile('w', suffix='.html', delete=False, encoding='utf-8') as tmp:
        tmp.write(f'<html><body style="margin:0">{svg_text.replace("<svg ", f"<svg width=\"{PX}\" height=\"{PX}\" style=\"display:block\" ", 1)}</body></html>')
    try:
        subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
                        '--no-default-browser-check', f'--user-data-dir={profile}', '--force-device-scale-factor=1',
                        f'--window-size={PX},{PX}', f'--screenshot={png_path}', 'file://' + tmp.name],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=90)
    finally:
        os.unlink(tmp.name)
    img = Image.open(png_path).convert('RGB')  # saydamlık kanalı olmasın
    assert img.size == (PX, PX), img.size
    img.save(png_path, optimize=True)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    pngs = []
    with tempfile.TemporaryDirectory() as profile:
        for name, fn in ACHIEVEMENTS:
            p = os.path.join(OUT_DIR, f'{name}.png')
            render(fn(), p, profile)
            pngs.append((name, p))
            print(os.path.relpath(p))
    if '--preview' in sys.argv:
        cells = ''.join(f'<figure><img src="data:image/png;base64,{base64.b64encode(_small(p)).decode()}"><figcaption>{n}</figcaption></figure>'
                        for n, p in pngs)
        os.makedirs('out', exist_ok=True)
        open('out/preview_achievements.html', 'w', encoding='utf-8').write(cells)


def _small(p):
    buf = io.BytesIO()
    Image.open(p).resize((360, 360), Image.LANCZOS).save(buf, 'PNG', optimize=True)
    return buf.getvalue()


if __name__ == '__main__':
    main()
