"""Ekran görüntüsü hazır mı: düz renk (henüz çizilmemiş) ya da yükleme ekranı (gök mavisi zemin) değilse 0 döner.
Kullanım: python3 scripts/shot_ready.py <png>  (scripts/screenshots.sh kullanır)."""
import json
import sys
from pathlib import Path

from PIL import Image, ImageStat

ROOT = Path(__file__).resolve().parent.parent
LOADING_SHARE = 0.6  # zeminin bu kadarı yükleme rengindeyse ekran hazır değil


def pixels(image):
    data = image.tobytes()
    return zip(data[0::3], data[1::3], data[2::3])


def main(path):
    image = Image.open(path).convert('RGB')
    w, h = image.size
    middle = image.crop((0, h * 15 // 100, w, h * 85 // 100))
    if ImageStat.Stat(middle.convert('L')).stddev[0] <= 5:
        return 1
    config = json.loads((ROOT / 'Doublo/Resources/GameConfig.json').read_text())
    hexcolor = config['homeAmbient']['background'].lstrip('#')
    target = tuple(int(hexcolor[i:i + 2], 16) for i in (0, 2, 4))
    small = middle.resize((66, 100))
    near = sum(1 for p in pixels(small) if sum(abs(a - b) for a, b in zip(p, target)) < 40)
    # Harita da gök mavisi: yükleme ekranında üst ve alt çubuk yoktur, bu yüzden üst kenar da mavi olur.
    top = image.crop((0, h * 6 // 100, w, h * 9 // 100)).resize((66, 4))
    top_near = sum(1 for p in pixels(top) if sum(abs(a - b) for a, b in zip(p, target)) < 40)
    loading = near / (66 * 100) > LOADING_SHARE and top_near / (66 * 4) > 0.9
    return 1 if loading else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
