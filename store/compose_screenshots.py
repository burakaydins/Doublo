#!/usr/bin/env python3
"""Ham simülatör görüntülerini (store/screenshots/raw/<dil>/NN.png) mağaza görseline çevirir:
renkli zemin + üstte kısa başlık + yuvarlak köşeli ekran. Çıktı: store/screenshots/<dil>/NN.png (1320 x 2868).

Başlıklar 11 dilde aşağıda. Yazı tipleri macOS'un sistem yazı tipleridir (CJK için ayrı).
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent / "screenshots"
W, H = 1320, 2868

# Her görselin zemin rengi (üst, alt) — ikonla aynı canlı tonlar.
BACKGROUNDS = {
    "01": ("#74D9FF", "#3567F5"),
    "02": ("#FFD36E", "#FF8A3D"),
    "03": ("#8E7CFF", "#3B2A9E"),
    "04": ("#FF9DB3", "#EE3A6C"),
    "05": ("#9FF0CF", "#22A979"),
    "06": ("#FFB86B", "#FF6F61"),
}

CAPTIONS = {
    "en-US": ["Swipe, merge,\nwatch them grow!", "Collect stars,\nunlock new worlds", "Every world is\na new adventure",
              "Find every\ncharacter", "New tasks\nevery day", "A daily gift\nthat keeps growing"],
    "tr": ["Kaydır, birleştir,\nbüyümelerini izle!", "Yıldız topla,\nyeni dünyalar aç", "Her dünya\nbambaşka bir macera",
           "Bütün karakterleri\nbul", "Her gün\nyeni görevler", "Her gün büyüyen\nhediye"],
    "de-DE": ["Wischen, verschmelzen,\nwachsen sehen!", "Sterne sammeln,\nneue Welten entdecken", "Jede Welt ist\nein neues Abenteuer",
              "Finde jede\nFigur", "Jeden Tag\nneue Aufgaben", "Ein Tagesgeschenk,\ndas wächst"],
    "es-ES": ["¡Desliza, fusiona\ny míralos crecer!", "Gana estrellas,\ndesbloquea mundos", "Cada mundo es\nuna nueva aventura",
              "Encuentra a todos\nlos personajes", "Nuevas tareas\ncada día", "Un regalo diario\nque no para de crecer"],
    "fr-FR": ["Glisse, fusionne,\nregarde-les grandir !", "Gagne des étoiles,\ndébloque des mondes", "Chaque monde est\nune nouvelle aventure",
              "Trouve tous\nles personnages", "De nouvelles tâches\nchaque jour", "Un cadeau du jour\nqui grandit"],
    "it": ["Scorri, unisci,\nguardali crescere!", "Raccogli stelle,\nsblocca nuovi mondi", "Ogni mondo è\nuna nuova avventura",
           "Trova tutti\ni personaggi", "Nuove sfide\nogni giorno", "Un regalo del giorno\nche cresce"],
    "pt-BR": ["Deslize, junte\ne veja crescer!", "Ganhe estrelas,\ndesbloqueie mundos", "Cada mundo é\numa nova aventura",
              "Encontre todos\nos personagens", "Novas tarefas\ntodo dia", "Um presente diário\nque só cresce"],
    "ja": ["スワイプして合体!\nどんどん育つ", "スターを集めて\n新しいワールドへ", "ワールドごとに\n新しい冒険",
           "キャラを全部\n集めよう", "毎日あたらしい\nミッション", "毎日大きくなる\nデイリーギフト"],
    "ko": ["밀고 합치고\n쑥쑥 키워요!", "별을 모아\n새 월드를 열어요", "월드마다\n새로운 모험", "모든 캐릭터를\n찾아보세요",
           "매일 새로운\n미션", "매일 커지는\n일일 선물"],
    "zh-Hans": ["滑动合成,\n看它们长大!", "收集星星,\n解锁新世界", "每个世界\n都是新冒险", "集齐\n所有角色", "每天都有\n新任务", "每天越来越大的\n每日礼物"],
    "zh-Hant": ["滑動合成,\n看它們長大!", "收集星星,\n解鎖新世界", "每個世界\n都是新冒險", "集滿\n所有角色", "每天都有\n新任務", "每天越來越大的\n每日禮物"],
}

FONTS = {
    "ja": ("/System/Library/Fonts/Hiragino Sans GB.ttc", 2),       # W6
    "zh-Hans": ("/System/Library/Fonts/Hiragino Sans GB.ttc", 2),  # W6
    "zh-Hant": ("/System/Library/Fonts/STHeiti Medium.ttc", 0),    # Heiti TC Medium
    "ko": ("/System/Library/Fonts/AppleSDGothicNeo.ttc", 16),      # Heavy
}
LATIN = "/System/Library/Fonts/SFNSRounded.ttf"


def font(lang, size):
    path, index = FONTS.get(lang, (LATIN, 0))
    face = ImageFont.truetype(path, size, index=index)
    if path == LATIN:
        try:
            face.set_variation_by_name("Heavy")
        except (OSError, ValueError):
            pass
    return face


def gradient(top, bottom):
    def rgb(h):
        return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
    a, b = rgb(top), rgb(bottom)
    column = Image.new("RGB", (1, H))
    for y in range(H):
        t = y / (H - 1)
        column.putpixel((0, y), tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)))
    return column.resize((W, H))


def compose(lang, number, caption, raw):
    canvas = gradient(*BACKGROUNDS[number]).convert("RGBA")
    draw = ImageDraw.Draw(canvas)

    # Başlık: en fazla iki satır, sığmazsa küçülür.
    size = 128
    while size > 70:
        face = font(lang, size)
        box = draw.multiline_textbbox((0, 0), caption, font=face, spacing=size * 0.18, align="center")
        if box[2] - box[0] <= W - 160:
            break
        size -= 6
    width = box[2] - box[0]
    # CJK yazı tiplerinin en kalını bile SF Rounded Heavy'den ince: aynı renkte kenar çizgisiyle kalınlaştır.
    stroke = round(size * 0.035) if lang in FONTS else 0
    draw.multiline_text(((W - width) / 2 - box[0], 210 - box[1]), caption, font=face, fill="white",
                        spacing=size * 0.18, align="center", stroke_width=stroke, stroke_fill="white")

    # Ekran: yuvarlak köşeli, gölgeli, altta taşar gibi.
    shot = Image.open(raw).convert("RGBA")
    scale = 0.80
    sw, sh = int(shot.width * scale), int(shot.height * scale)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    radius = 120
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw, sh), radius=radius, fill=255)
    x, y = (W - sw) // 2, 640
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x, y + 30, x + sw, y + sh + 30), radius=radius, fill=(20, 10, 60, 110))
    canvas = Image.alpha_composite(canvas, shadow.filter(ImageFilter.GaussianBlur(40)))
    frame = Image.new("RGBA", (sw + 28, sh + 28), (0, 0, 0, 0))
    ImageDraw.Draw(frame).rounded_rectangle((0, 0, sw + 27, sh + 27), radius=radius + 14, fill=(255, 255, 255, 235))
    canvas.alpha_composite(frame, (x - 14, y - 14))
    canvas.paste(shot, (x, y), mask)

    out = ROOT / lang / f"{number}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.convert("RGB").save(out)


def main():
    count = 0
    for lang, captions in CAPTIONS.items():
        for index, caption in enumerate(captions, start=1):
            number = f"{index:02d}"
            raw = ROOT / "raw" / lang / f"{number}.png"
            if raw.exists():
                compose(lang, number, caption, raw)
                count += 1
    print(f"{count} görsel yazıldı → {ROOT}")


if __name__ == "__main__":
    main()
