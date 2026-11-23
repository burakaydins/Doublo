"""Dünya çizimleri için ortak yardımcılar. Stil kuralları gen.py'de (STYLE=H); burada sadece kısa yollar var.

Ayrı hareket edecek parçalar `extra(kind, x, y, içerik)` ile işaretlenir. `kind` oyunda hangi animasyonun
oynayacağını söyler (belge 6.3):
    leaf, crown   sallanma (meyve dünyasından)
    ear           kulak oynatma          tail     kuyruk sallama
    wing          kanat çırpma           fin      yüzgeç / pervane salınımı
    claw          kıskaç açıp kapama     light    yanıp sönme (parıltı, ışık)
    spin          yavaşça dönme (güneş ışınları, galaksi kolları)
Gövdeden önce çizilen parça gövdenin arkasında, sonra çizilen önünde durur.
"""
import os
os.environ.setdefault('STYLE', 'H')
os.environ.setdefault('OUT', '0')
from gen import (INK, dark, light, mix, shade, shaded, shine, sweat, stem, leaf)  # noqa: F401

GOLD = '#ffcf3f'


def ell(cx, cy, rx, ry, rot=0):
    t = f' transform="rotate({rot} {cx} {cy})"' if rot else ''
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}"{t}/>'


def circ(cx, cy, r):
    return f'<circle cx="{cx}" cy="{cy}" r="{r}"/>'


def path(d):
    return f'<path d="{d}"/>'


def flat(shape, color, opacity=1):
    op = f' opacity="{opacity}"' if opacity != 1 else ''
    return f'<g fill="{color}"{op}>{shape}</g>'


def line(d, color, width=4, opacity=1):
    op = f' opacity="{opacity}"' if opacity != 1 else ''
    return f'<path d="{d}" stroke="{color}" stroke-width="{width}" fill="none" stroke-linecap="round" stroke-linejoin="round"{op}/>'


def outline(shape, color, width=2, opacity=.35):
    """Gövdenin üstüne çizilen desenlerden sonra kenar çizgisini yeniden çizmek için."""
    return f'<g fill="none" stroke="{shade(color, -.28, 0, 10)}" stroke-width="{width}" opacity="{opacity}">{shape}</g>'


def clipped(uid, inner):
    """`shaded(uid, ...)` gövdesinin içine kırpılmış desen (çizgiler, benekler)."""
    return f'<g clip-path="url(#c{uid})">{inner}</g>'


def extra(kind, x, y, inner):
    return f'<g class="{kind}" data-pivot="{x} {y}">{inner}</g>'


def crown(cx, base_y, s=1.0):
    """Son seviyenin tacı (belge 5.1): altın sarısı, kırmızı ve mavi taşlı. `base_y` tacın oturduğu çizgi."""
    inner = (f'<g transform="translate({cx - 128 * s:.1f} {base_y - 98 * s:.1f}) scale({s})">'
             f'<path d="M92 98 L84 56 L108 76 L128 46 L148 76 L172 56 L164 98Z" fill="{GOLD}" stroke="{dark(GOLD, .5)}" stroke-width="{7 * .85:.2f}" stroke-linejoin="round"/>'
             f'<path d="M96 92 L92 66 L108 80" stroke="#fff6c8" stroke-width="3" fill="none" stroke-linecap="round" opacity=".7"/>'
             f'<circle cx="128" cy="84" r="6" fill="#ff4d6d"/><circle cx="106" cy="88" r="4" fill="#4dc3ff"/><circle cx="150" cy="88" r="4" fill="#4dc3ff"/></g>')
    return extra('crown', cx, base_y, inner)


def face(eye_cx, eye_cy, u=2.0, expr='happy', mouth_at=None):
    """Sade yüz (belge 5.1/5.2). `mouth_at=(x, y)` verilirse ağız gözlerden ayrı yere konur (burnun altı gibi)."""
    g = 11 * u
    mx, my = mouth_at if mouth_at else (eye_cx, eye_cy + 7 * u)
    if expr == 'joy':
        eyes = ''.join(f'<path d="M{eye_cx + d * g - 4 * u:.1f} {eye_cy + 1.5 * u:.1f} Q{eye_cx + d * g:.1f} {eye_cy - 4 * u:.1f} {eye_cx + d * g + 4 * u:.1f} {eye_cy + 1.5 * u:.1f}" '
                       f'stroke="{INK}" stroke-width="{2 * u:.1f}" fill="none" stroke-linecap="round"/>' for d in (-1, 1))
        mouth = (f'<path d="M{mx - 4.2 * u:.1f} {my - 1 * u:.1f} Q{mx:.1f} {my + 6.5 * u:.1f} {mx + 4.2 * u:.1f} {my - 1 * u:.1f}Z" fill="{INK}" stroke="{INK}" stroke-width="{.8 * u:.1f}" stroke-linejoin="round"/>'
                 f'<path d="M{mx - 2.2 * u:.1f} {my + 2.6 * u:.1f} Q{mx:.1f} {my + 4.6 * u:.1f} {mx + 2.2 * u:.1f} {my + 2.6 * u:.1f} Q{mx:.1f} {my + 1.4 * u:.1f} {mx - 2.2 * u:.1f} {my + 2.6 * u:.1f}Z" fill="#ff7d93"/>')
    else:
        eyes = ''.join(f'<circle cx="{eye_cx + d * g:.1f}" cy="{eye_cy}" r="{3.3 * u:.1f}" fill="{INK}"/>'
                       f'<circle cx="{eye_cx + d * g - 1 * u:.1f}" cy="{eye_cy - 1.2 * u:.1f}" r="{1 * u:.1f}" fill="#fff" opacity=".9"/>' for d in (-1, 1))
        if expr == 'wow':
            mouth = f'<ellipse cx="{mx}" cy="{my + 1 * u:.1f}" rx="{2.2 * u:.1f}" ry="{2.8 * u:.1f}" fill="{INK}"/>'
        elif expr == 'worried':
            mouth = (f'<path d="M{mx - 4 * u:.1f} {my + 2 * u:.1f} Q{mx:.1f} {my - 1.5 * u:.1f} {mx + 4 * u:.1f} {my + 2 * u:.1f}" stroke="{INK}" stroke-width="{1.6 * u:.1f}" fill="none" stroke-linecap="round"/>'
                     + sweat(eye_cx + g + 6 * u, eye_cy - 6 * u, u))
        else:
            mouth = f'<path d="M{mx - 3 * u:.1f} {my:.1f} Q{mx:.1f} {my + 2.6 * u:.1f} {mx + 3 * u:.1f} {my:.1f}" stroke="{INK}" stroke-width="{1.6 * u:.1f}" fill="none" stroke-linecap="round"/>'
    return f'<g class="face"><g class="eyes">{eyes}</g><g class="mouth">{mouth}</g></g>'
