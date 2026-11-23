"""Dünya çizim modülleri. Her modül `CHARS = [(ad, fonksiyon), ...]` (seviye 1 → 11) tanımlar."""
import importlib
import re


def load(world):
    """Dünyanın karakter listesini döndürür. Meyve dünyası tarihsel olarak gen.py'dedir."""
    if world == 'fruit':
        import gen
        return gen.CHARS
    return importlib.import_module(f'worlds.{world}').CHARS


def svg(fn, expr='happy', uid=''):
    """Tek karakterin tam SVG'si. Aynı sayfada birden çok SVG çakışmasın diye bütün id'ler `uid` ile tekilleşir."""
    inner = fn(expr)
    if uid:
        inner = re.sub(r'id="([^"]+)"', lambda m: f'id="{m.group(1)}{uid}"', inner)
        inner = re.sub(r'url\(#([^)]+)\)', lambda m: f'url(#{m.group(1)}{uid})', inner)
    return f'<svg viewBox="0 0 256 256" xmlns="http://www.w3.org/2000/svg">{inner}</svg>'
