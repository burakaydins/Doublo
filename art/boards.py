"""Tahta görselleri (belge 4: "Tahta teması"). Hücrelerin ARKASINDAKİ zemin; hücreler oyunda üstüne çizilir.

    python3 boards.py                # bütün tahtalar: PNG + Xcode asset catalog (Boards/board_<dünya>)
    python3 boards.py --sheet        # sadece kontrol sayfası (out/boards.png)

Tuval 400×400, köşeler yuvarlak (oyundaki tahta köşesiyle aynı oran). Desenler sakin tutulur: göz karakterlerde kalsın.
"""
import json
import math
import os
import random
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CATALOG = os.path.join(HERE, '..', 'Doublo', 'Resources', 'Art.xcassets', 'Boards')
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
SIDE = 400
RADIUS = 34          # GameScene: köşe = hücre × 0,22 ≈ tahta × 0,04 (tahtaya göre ölçeklenir)
POINT_SIZE = 360     # oyunda tahta ~360 pt: @2x 720 px, @3x 1080 px


def frame(inner, rim):
    return (f'<svg viewBox="0 0 {SIDE} {SIDE}" xmlns="http://www.w3.org/2000/svg">'
            f'<clipPath id="r"><rect width="{SIDE}" height="{SIDE}" rx="{RADIUS}"/></clipPath>'
            f'<g clip-path="url(#r)">{inner}</g>'
            f'<rect x="3" y="3" width="{SIDE - 6}" height="{SIDE - 6}" rx="{RADIUS - 3}" fill="none" stroke="{rim}" stroke-width="6" opacity=".55"/></svg>')


def fruit():
    """Ahşap meyve kasası: yatay tahtalar, damar çizgileri, köşe çivileri."""
    rnd = random.Random(1)
    planks = []
    for i, y in enumerate(range(0, SIDE, 80)):
        col = '#c8915a' if i % 2 else '#bf8650'
        planks.append(f'<rect y="{y}" width="{SIDE}" height="80" fill="{col}"/>'
                      f'<rect y="{y + 76}" width="{SIDE}" height="4" fill="#8a5a2b" opacity=".55"/>')
        for _ in range(3):
            gy = y + rnd.randint(14, 64)
            planks.append(f'<path d="M0 {gy} C 120 {gy - 6}, 260 {gy + 8}, 400 {gy - 2}" stroke="#a06a3a" stroke-width="2" fill="none" opacity=".35"/>')
        for x in (18, SIDE - 18):
            planks.append(f'<circle cx="{x}" cy="{y + 40}" r="4" fill="#7a4a24" opacity=".6"/>')
    return frame(''.join(planks), '#8a5a2b')


def animal():
    """Çimenlik: yeşil zemin, ince çimen tutamları, küçük çiçekler."""
    rnd = random.Random(2)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a9d47a"/><stop offset="1" stop-color="#86bd57"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>']
    for _ in range(70):
        x, y = rnd.uniform(0, SIDE), rnd.uniform(0, SIDE)
        parts.append(f'<path d="M{x:.0f} {y:.0f} q-3 -10 -6 -14 M{x:.0f} {y:.0f} q1 -12 2 -16 M{x:.0f} {y:.0f} q4 -9 8 -12" '
                     f'stroke="#6fa544" stroke-width="2.4" fill="none" stroke-linecap="round" opacity=".6"/>')
    for _ in range(16):
        x, y = rnd.uniform(14, SIDE - 14), rnd.uniform(14, SIDE - 14)
        petal = rnd.choice(['#ffffff', '#ffe066', '#ffb3c7'])
        parts.append(''.join(f'<circle cx="{x + 4 * math.cos(a):.1f}" cy="{y + 4 * math.sin(a):.1f}" r="3.2" fill="{petal}" opacity=".85"/>'
                             for a in [k * math.pi * 2 / 5 for k in range(5)]) + f'<circle cx="{x:.1f}" cy="{y:.1f}" r="2.4" fill="#f5a623"/>')
    return frame(''.join(parts), '#5e9b4a')


def sea():
    """Su: açık-koyu mavi geçiş, dalga çizgileri, kabarcıklar."""
    rnd = random.Random(3)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8fd3ef"/><stop offset="1" stop-color="#4fa7d4"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>']
    for y in range(30, SIDE, 56):
        d = f'M-20 {y} ' + ' '.join(f'q25 -10 50 0 t50 0' for _ in range(1))
        parts.append(f'<path d="M-20 {y} q25 -10 50 0 t50 0 t50 0 t50 0 t50 0 t50 0 t50 0 t50 0 t50 0" stroke="#ffffff" stroke-width="3" fill="none" opacity=".28"/>')
    for _ in range(18):
        x, y, r = rnd.uniform(10, SIDE - 10), rnd.uniform(10, SIDE - 10), rnd.uniform(3, 8)
        parts.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.1f}" fill="#ffffff" fill-opacity=".15" stroke="#ffffff" stroke-width="1.5" opacity=".6"/>')
    return frame(''.join(parts), '#2f7fae')


def space():
    """Gece göğü: mor bulutsu lekeleri ve küçük yıldızlar."""
    rnd = random.Random(4)
    parts = ['<filter id="b"><feGaussianBlur stdDeviation="28"/></filter>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="#3a2f6b"/>',
             f'<g filter="url(#b)" opacity=".7"><circle cx="90" cy="110" r="90" fill="#7b5cf0"/><circle cx="310" cy="300" r="110" fill="#c0569e"/>'
             f'<circle cx="300" cy="70" r="60" fill="#3fa7d6"/></g>']
    for _ in range(60):
        x, y, r = rnd.uniform(0, SIDE), rnd.uniform(0, SIDE), rnd.choice([1, 1.2, 1.6, 2.2])
        parts.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r}" fill="#ffffff" opacity="{rnd.uniform(.35, .9):.2f}"/>')
    return frame(''.join(parts), '#8c6ff0')


def evolution():
    """Katmanlı toprak (zaman çizgisi): yatay dalgalı katmanlar, içlerinde küçük fosiller."""
    rnd = random.Random(6)
    cols = ['#e6d2ae', '#d9bd8f', '#c9a876', '#b8925f', '#a37d4f', '#8f6a42']
    parts = []
    for i, col in enumerate(cols):
        top = i * SIDE / len(cols) - 8
        d = f'M0 {top:.0f} ' + ' '.join(f'Q{x + 33} {top + (10 if (x // 66) % 2 else -10):.0f} {x + 66} {top:.0f}' for x in range(0, SIDE, 66)) + f' L{SIDE} {SIDE} L0 {SIDE}Z'
        parts.append(f'<path d="{d}" fill="{col}"/>')
    for _ in range(9):
        x, y = rnd.uniform(30, SIDE - 30), rnd.uniform(60, SIDE - 30)
        kind = rnd.choice(['shell', 'bone', 'leaf'])
        if kind == 'shell':
            parts.append(f'<path d="M{x} {y} m-10 0 a10 10 0 1 1 20 0 a6 6 0 1 1 -12 0 a3 3 0 1 1 6 0" stroke="#7a5a36" stroke-width="2.5" fill="none" opacity=".45"/>')
        elif kind == 'bone':
            parts.append(f'<path d="M{x - 12} {y} L{x + 12} {y}" stroke="#f1e6cf" stroke-width="5" stroke-linecap="round" opacity=".6"/>')
        else:
            parts.append(f'<path d="M{x} {y} q10 -10 20 0 q-10 10 -20 0Z" fill="#7a5a36" opacity=".3"/>')
    return frame(''.join(parts), '#7a5a36')


def stoneage():
    """Taş zemin: düzensiz yassı taşlar, düşük karşıtlık (hücreler üstüne binince karışık durmasın)."""
    rnd = random.Random(7)
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#8c7e70"/>']
    for gy in range(0, SIDE, 50):
        offset = 25 if (gy // 50) % 2 else 0
        for gx in range(-offset, SIDE, 56):
            w, h = rnd.uniform(46, 52), rnd.uniform(40, 45)
            col = rnd.choice(['#a39686', '#9d907f', '#a89b8b', '#998b7a'])
            parts.append(f'<rect x="{gx + 4:.0f}" y="{gy + 4:.0f}" width="{w:.0f}" height="{h:.0f}" rx="14" fill="{col}"/>')
    return frame(''.join(parts), '#5d5046')


def transport():
    """Asfalt yol: koyu gri zemin, kenar çizgileri ve kesik orta şeritler."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#5b6270"/>',
             f'<rect x="12" width="6" height="{SIDE}" fill="#ffffff" opacity=".55"/>',
             f'<rect x="{SIDE - 18}" width="6" height="{SIDE}" fill="#ffffff" opacity=".55"/>']
    for x in (SIDE / 3, SIDE * 2 / 3):
        parts += [f'<rect x="{x - 4:.0f}" y="{y}" width="8" height="34" rx="3" fill="#ffd54f" opacity=".7"/>' for y in range(10, SIDE, 64)]
    rnd = random.Random(8)
    parts += [f'<circle cx="{rnd.uniform(0, SIDE):.0f}" cy="{rnd.uniform(0, SIDE):.0f}" r="{rnd.uniform(1, 2.5):.1f}" fill="#ffffff" opacity=".12"/>'
              for _ in range(120)]
    return frame(''.join(parts), '#3b4049')


def sweets():
    """Pembe şeker çizgileri: çapraz pastel şeritler."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#f8c6d8"/>']
    for i, x in enumerate(range(-SIDE, SIDE * 2, 40)):
        col = ['#ffffff', '#fbd3e2', '#ffe8c9', '#fbd3e2'][i % 4]
        parts.append(f'<path d="M{x} 0 L{x + 20} 0 L{x + 20 - SIDE} {SIDE} L{x - SIDE} {SIDE}Z" fill="{col}" opacity=".7"/>')
    return frame(''.join(parts), '#e87aa4')


def fastfood():
    """Kareli piknik örtüsü: kırmızı-beyaz kareler, yarı saydam şeritler."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#fff4ea"/>']
    step = 50
    parts += [f'<rect x="{x}" y="0" width="{step / 2:.0f}" height="{SIDE}" fill="#e0574f" opacity=".45"/>' for x in range(0, SIDE, step)]
    parts += [f'<rect x="0" y="{y}" width="{SIDE}" height="{step / 2:.0f}" fill="#e0574f" opacity=".45"/>' for y in range(0, SIDE, step)]
    return frame(''.join(parts), '#c2453d')


def plants():
    """Bahçe toprağı: koyu toprak, dağınık küçük yapraklar ve çakıllar."""
    rnd = random.Random(9)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#9a6b48"/><stop offset="1" stop-color="#7d5338"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>']
    for _ in range(40):
        x, y = rnd.uniform(0, SIDE), rnd.uniform(0, SIDE)
        parts.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rnd.uniform(2, 4):.1f}" fill="#b98a62" opacity=".6"/>')
    for _ in range(18):
        x, y, r = rnd.uniform(10, SIDE - 10), rnd.uniform(10, SIDE - 10), rnd.uniform(0, 360)
        col = rnd.choice(['#6fae4f', '#8bc34a', '#5e9b4a'])
        parts.append(f'<path d="M{x:.0f} {y:.0f} q10 -12 22 0 q-12 12 -22 0Z" fill="{col}" opacity=".8" transform="rotate({r:.0f} {x:.0f} {y:.0f})"/>')
    return frame(''.join(parts), '#5e4029')


def birds():
    """Gökyüzü ve bulutlar: açık mavi geçiş, dağınık yumuşak bulutlar."""
    rnd = random.Random(10)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8ecbf0"/><stop offset="1" stop-color="#cbe8fa"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>']
    for _ in range(7):
        x, y, sc = rnd.uniform(20, SIDE - 20), rnd.uniform(20, SIDE - 20), rnd.uniform(.5, .9)
        parts.append(''.join(f'<circle cx="{x + dx * sc:.0f}" cy="{y + dy * sc:.0f}" r="{r * sc:.0f}" fill="#ffffff" opacity=".7"/>'
                             for dx, dy, r in [(-30, 4, 20), (-10, -10, 24), (16, -6, 22), (34, 6, 16), (0, 8, 24)]))
    return frame(''.join(parts), '#5b9bd5')


def weather():
    """Gün batımı gökyüzü: turuncu-pembe-mor geçiş, alçalan güneş."""
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7e6bc4"/>'
             '<stop offset=".5" stop-color="#f08a9a"/><stop offset="1" stop-color="#ffc48c"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>',
             '<circle cx="290" cy="330" r="70" fill="#ffe08a" opacity=".75"/>',
             '<path d="M0 340 Q100 320 200 340 T400 340 L400 400 L0 400Z" fill="#e57399" opacity=".5"/>']
    return frame(''.join(parts), '#c0607a')


def sports():
    """Futbol sahası: açık-koyu yeşil şeritler ve beyaz saha çizgileri."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#5fae5f"/>']
    parts += [f'<rect x="0" y="{y}" width="{SIDE}" height="40" fill="#6dbd6a"/>' for y in range(0, SIDE, 80)]
    w = 'stroke="#ffffff" stroke-width="5" fill="none" opacity=".75"'
    parts += [f'<rect x="20" y="20" width="{SIDE - 40}" height="{SIDE - 40}" {w}/>', f'<line x1="20" y1="200" x2="{SIDE - 20}" y2="200" {w}/>',
              f'<circle cx="200" cy="200" r="50" {w}/>', f'<rect x="120" y="20" width="160" height="60" {w}/>',
              f'<rect x="120" y="{SIDE - 80}" width="160" height="60" {w}/>']
    return frame(''.join(parts), '#3e8e45')


def treasure():
    """Ahşap sandık, altın kenar: koyu ahşap tahtalar, altın köşe bantları ve perçinler."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#8d5a32"/>']
    parts += [f'<rect x="0" y="{y}" width="{SIDE}" height="4" fill="#6b4226" opacity=".7"/>' for y in range(66, SIDE, 66)]
    gold = '#e0b23a'
    for x, y in [(0, 0), (SIDE - 70, 0), (0, SIDE - 70), (SIDE - 70, SIDE - 70)]:
        parts.append(f'<rect x="{x}" y="{y}" width="70" height="70" fill="{gold}" opacity=".85"/>')
        parts.append(f'<circle cx="{x + 35}" cy="{y + 35}" r="6" fill="#fff3c4"/>')
    parts += [f'<rect x="0" y="{SIDE / 2 - 10:.0f}" width="{SIDE}" height="20" fill="{gold}" opacity=".8"/>']
    return frame(''.join(parts), '#b07a12')


def buildings():
    """Tuğla duvar: düşük karşıtlık (taş zemindeki gibi hücrelerin altında karışık durmasın)."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#b9705a"/>']
    rnd = random.Random(11)
    for row, y in enumerate(range(0, SIDE, 32)):
        offset = 30 if row % 2 else 0
        for x in range(-offset, SIDE, 60):
            col = rnd.choice(['#c98068', '#c47a61', '#cd866e', '#c27459'])
            parts.append(f'<rect x="{x + 3}" y="{y + 3}" width="54" height="26" rx="4" fill="{col}"/>')
    return frame(''.join(parts), '#8a3f2a')


def music():
    """Piyano tuşları: beyaz tuşlar ve aralarında siyah tuşlar, yatay iki sıra."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#e9e2f5"/>']
    for band_y in (0, SIDE / 2):
        parts += [f'<rect x="{x + 2}" y="{band_y + 2:.0f}" width="36" height="{SIDE / 2 - 4:.0f}" rx="5" fill="#ffffff"/>' for x in range(0, SIDE, 40)]
        parts += [f'<rect x="{x + 28}" y="{band_y + 2:.0f}" width="24" height="{SIDE / 4:.0f}" rx="4" fill="#5e35b1" opacity=".85"/>'
                  for i, x in enumerate(range(0, SIDE - 40, 40)) if i % 7 not in (2, 6)]
    return frame(''.join(parts), '#7e57c2')


def faces():
    """Güneş sarısı ışınlar: ortadan yayılan açık-koyu sarı dilimler."""
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#ffe082"/>']
    for k in range(0, 24, 2):
        a1, a2 = math.radians(k * 15), math.radians((k + 1) * 15)
        parts.append(f'<path d="M200 200 L{200 + 400 * math.cos(a1):.0f} {200 + 400 * math.sin(a1):.0f} '
                     f'L{200 + 400 * math.cos(a2):.0f} {200 + 400 * math.sin(a2):.0f}Z" fill="#fff3c4" opacity=".7"/>')
    return frame(''.join(parts), '#f2b01e')


def winter():
    """Karlı mavi: buz mavisi geçiş, altta kar tepeleri, dağınık kar taneleri."""
    rnd = random.Random(12)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a9d2f0"/><stop offset="1" stop-color="#dcedf9"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>',
             '<path d="M0 330 Q100 290 200 330 T400 320 L400 400 L0 400Z" fill="#ffffff" opacity=".85"/>']
    for _ in range(40):
        x, y, r = rnd.uniform(0, SIDE), rnd.uniform(0, SIDE), rnd.uniform(1.5, 4)
        parts.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.1f}" fill="#ffffff" opacity=".8"/>')
    return frame(''.join(parts), '#5aa0d8')


def witches():
    """Mor gece ve dolunay: koyu mor geçiş, köşede ay, küçük yıldızlar."""
    rnd = random.Random(13)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3b2d63"/><stop offset="1" stop-color="#241b3d"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>',
             '<circle cx="310" cy="90" r="70" fill="#fff3c4" opacity=".18"/><circle cx="310" cy="90" r="46" fill="#fff3c4" opacity=".55"/>']
    for _ in range(45):
        x, y = rnd.uniform(0, SIDE), rnd.uniform(0, SIDE)
        parts.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rnd.choice([1, 1.4, 2])}" fill="#ffffff" opacity="{rnd.uniform(.3, .8):.2f}"/>')
    return frame(''.join(parts), '#9b6bd6')


def tech():
    """Devre kartı: koyu yeşil zemin, dik açılı açık yeşil hatlar ve lehim noktaları."""
    rnd = random.Random(14)
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#1f6b4a"/>']
    for _ in range(14):
        x, y = rnd.choice(range(20, SIDE, 40)), rnd.choice(range(20, SIDE, 40))
        x2, y2 = x + rnd.choice([-80, -40, 40, 80]), y + rnd.choice([-80, -40, 40, 80])
        parts.append(f'<path d="M{x} {y} L{x2} {y} L{x2} {y2}" stroke="#58d39a" stroke-width="4" fill="none" opacity=".55" stroke-linejoin="round"/>')
        parts.append(f'<circle cx="{x}" cy="{y}" r="6" fill="#c8f0dc" opacity=".7"/><circle cx="{x2}" cy="{y2}" r="6" fill="#c8f0dc" opacity=".7"/>')
    return frame(''.join(parts), '#14553a')


def golden():
    """Altın tahta (bütün yıldızların ödülü, belge 3.3): parlak altın geçiş ve yıldızcıklar."""
    rnd = random.Random(5)
    parts = ['<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffe58a"/><stop offset=".5" stop-color="#f6c343"/><stop offset="1" stop-color="#d99a1e"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#g)"/>',
             '<path d="M-40 140 L140 -40 L200 -40 L-40 200Z" fill="#ffffff" opacity=".22"/>',
             '<path d="M120 440 L440 120 L440 170 L170 440Z" fill="#ffffff" opacity=".14"/>']
    for _ in range(14):
        x, y, r = rnd.uniform(20, SIDE - 20), rnd.uniform(20, SIDE - 20), rnd.uniform(5, 10)
        parts.append(f'<path d="M{x} {y - r} Q{x} {y} {x + r} {y} Q{x} {y} {x} {y + r} Q{x} {y} {x - r} {y} Q{x} {y} {x} {y - r}Z" fill="#fffbe6" opacity=".8"/>')
    return frame(''.join(parts), '#b07a12')



# Kozmetik tahtalar (Ayarlar > Tahta; tahta paketi ya da Doublo Pro ile açılır, bütün dünyalarda kullanılır).

def rainbow():
    """Gökkuşağı: yumuşak pastel kuşaklar köşeden köşeye; karakterler her renkte okunur kalsın diye açık tonlar."""
    colors = ['#ffd6d6', '#ffe6c7', '#fff4c2', '#dcf5d3', '#d4ecff', '#e4dcff']
    band = SIDE * 2 / len(colors)
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="{colors[0]}"/>']
    for i, c in enumerate(colors):
        o = -SIDE + i * band
        parts.append(f'<path d="M{o} {SIDE} L{o + SIDE} 0 L{o + SIDE + band} 0 L{o + band} {SIDE}Z" fill="{c}"/>')
    rnd = random.Random(11)
    for _ in range(10):
        x, y, r = rnd.uniform(20, SIDE - 20), rnd.uniform(20, SIDE - 20), rnd.uniform(3, 6)
        parts.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="#ffffff" opacity=".7"/>')
    return frame(''.join(parts), '#b48ad8')


def night():
    """Gece göğü: lacivertten mora geçiş, küçük yıldızlar ve köşede ay; Uzay dünyasından daha sakin ve koyu mavi."""
    rnd = random.Random(21)
    parts = ['<linearGradient id="n" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1f2a5c"/><stop offset="1" stop-color="#4a3a7a"/></linearGradient>',
             f'<rect width="{SIDE}" height="{SIDE}" fill="url(#n)"/>',
             f'<circle cx="{SIDE - 60}" cy="60" r="30" fill="#fff6d6"/><circle cx="{SIDE - 48}" cy="52" r="28" fill="#2a3266"/>']
    for _ in range(40):
        x, y, r = rnd.uniform(10, SIDE - 10), rnd.uniform(10, SIDE - 10), rnd.uniform(1, 2.6)
        parts.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="#ffffff" opacity="{rnd.uniform(.4, .95):.2f}"/>')
    return frame(''.join(parts), '#141b3d')


def candy():
    """Şekerleme: pembe zeminde çapraz şeker çubuğu çizgileri ve renkli serpme şekerler."""
    rnd = random.Random(31)
    parts = [f'<rect width="{SIDE}" height="{SIDE}" fill="#ffe3ee"/>']
    for i in range(-SIDE, SIDE * 2, 56):
        parts.append(f'<path d="M{i} 0 L{i + 24} 0 L{i + 24 - SIDE} {SIDE} L{i - SIDE} {SIDE}Z" fill="#ffffff" opacity=".55"/>')
    sprinkles = ['#ff7aa8', '#7ad3ff', '#ffd25e', '#8be08b', '#c79bff']
    for _ in range(36):
        x, y, a = rnd.uniform(15, SIDE - 15), rnd.uniform(15, SIDE - 15), rnd.uniform(0, 180)
        parts.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="12" height="4" rx="2" fill="{rnd.choice(sprinkles)}" transform="rotate({a:.0f} {x:.1f} {y:.1f})"/>')
    return frame(''.join(parts), '#e86b9a')


def wood():
    """Ahşap: sıcak tahta kalaslar, ince damarlar ve düğümler."""
    rnd = random.Random(41)
    plank = SIDE / 6
    tones = ['#d9a066', '#cf9558', '#e0aa72']
    parts = []
    for i in range(6):
        y = i * plank
        parts.append(f'<rect y="{y:.1f}" width="{SIDE}" height="{plank:.1f}" fill="{tones[i % 3]}"/>')
        parts.append(f'<rect y="{y + plank - 2:.1f}" width="{SIDE}" height="2" fill="#a8703c" opacity=".55"/>')
        for _ in range(3):
            yy = y + rnd.uniform(8, plank - 8)
            parts.append(f'<path d="M0 {yy:.1f} Q{SIDE * .3:.0f} {yy - 6:.1f} {SIDE * .6:.0f} {yy:.1f} T{SIDE} {yy:.1f}" stroke="#b97f45" stroke-width="1.5" fill="none" opacity=".45"/>')
        if rnd.random() < .6:
            cx, cy = rnd.uniform(40, SIDE - 40), y + plank / 2
            parts.append(f'<ellipse cx="{cx:.1f}" cy="{cy:.1f}" rx="9" ry="5" fill="#a8703c" opacity=".6"/>')
    return frame(''.join(parts), '#8a5a2b')

BOARDS = {'fruit': fruit, 'animal': animal, 'sea': sea, 'space': space, 'evolution': evolution,
          'stoneage': stoneage, 'transport': transport, 'sweets': sweets, 'fastfood': fastfood, 'plants': plants,
          'birds': birds, 'weather': weather, 'sports': sports,
          'treasure': treasure, 'buildings': buildings, 'music': music,
          'faces': faces, 'winter': winter, 'witches': witches, 'tech': tech, 'golden': golden,
          'rainbow': rainbow, 'night': night, 'candy': candy, 'wood': wood}


def render(svg_text, png_path, px):
    sized = svg_text.replace('<svg ', f'<svg width="{px}" height="{px}" ', 1)
    with tempfile.TemporaryDirectory() as tmp:
        src = os.path.join(tmp, 'b.svg')
        open(src, 'w').write(sized)
        for attempt in range(3):
            try:
                subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', f'--user-data-dir={tmp}/p',
                                '--default-background-color=00000000', f'--window-size={px},{px}', f'--screenshot={png_path}',
                                'file://' + src], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
                return
            except subprocess.CalledProcessError:
                if attempt == 2:
                    raise


def unique(svg, name):
    """Aynı sayfada birden çok tahta varken gradyan/filtre kimlikleri çakışmasın."""
    for key in ('g', 'b', 'r'):
        svg = svg.replace(f'id="{key}"', f'id="{key}_{name}"').replace(f'url(#{key})', f'url(#{key}_{name})')
    return svg


def sheet():
    cells = ''.join(f'<div style="display:inline-block;margin:8px;text-align:center;font:14px sans-serif">'
                    f'<div style="width:220px;height:220px">{unique(fn(), name).replace("<svg ", "<svg width=\'220\' height=\'220\' ")}</div>{name}</div>'
                    for name, fn in BOARDS.items())
    os.makedirs(os.path.join(HERE, 'out'), exist_ok=True)
    page = os.path.join(HERE, 'out', 'boards.html')
    open(page, 'w').write(f'<html><body style="margin:0;background:#eee">{cells}</body></html>')
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run([CHROME, '--headless=new', f'--user-data-dir={tmp}', '--hide-scrollbars', '--window-size=1250,1060',
                        f'--screenshot={os.path.join(HERE, "out", "boards.png")}', 'file://' + page],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    print(os.path.join(HERE, 'out', 'boards.png'))


def main():
    if '--sheet' in sys.argv:
        return sheet()
    os.makedirs(CATALOG, exist_ok=True)
    with open(os.path.join(CATALOG, 'Contents.json'), 'w') as f:
        json.dump({'info': {'author': 'xcode', 'version': 1}}, f, indent=2)
    for name, fn in BOARDS.items():
        iset = os.path.join(CATALOG, f'board_{name}.imageset')
        if os.path.isdir(iset):
            shutil.rmtree(iset)
        os.makedirs(iset)
        svg = fn()
        images = [{'idiom': 'universal', 'scale': '1x'}]
        big = os.path.join(iset, f'board_{name}@3x.png')
        render(svg, big, POINT_SIZE * 3)
        small = os.path.join(iset, f'board_{name}@2x.png')
        subprocess.run(['sips', '-Z', str(POINT_SIZE * 2), big, '--out', small], check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        images += [{'filename': os.path.basename(small), 'idiom': 'universal', 'scale': '2x'},
                   {'filename': os.path.basename(big), 'idiom': 'universal', 'scale': '3x'}]
        with open(os.path.join(iset, 'Contents.json'), 'w') as f:
            json.dump({'images': images, 'info': {'author': 'xcode', 'version': 1}}, f, indent=2)
        print('board_' + name)
    print('ok')


if __name__ == '__main__':
    main()
