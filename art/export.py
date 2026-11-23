"""Doublo karakter dışa aktarıcı: gen.py çizimlerini katmanlara ayırır, PNG'ye çevirir, Xcode asset catalog'a yazar.

Kullanım (art/ klasöründen):
    python3 export.py                    # meyve dünyası: SVG katmanları + PNG @2x/@3x + asset catalog + önizleme
    python3 export.py --world animal     # başka bir dünya (art/worlds/animal.py)
    python3 export.py --svg-only         # sadece SVG katmanları ve önizleme (Chrome gerekmez)

Katmanlar (belge 5.3):
    body            gövde (gradyan, gölge, parlama dahil)
    eyes_open       açık gözler          eyes_joy        sevinçli gözler (^‿^)
    mouth_happy     mouth_joy            mouth_wow       mouth_worried (ter damlası dahil)
    extra_<tür>N    ayrı hareket eden parçalar (kit.py: leaf, ear, tail, wing, fin, claw, light, spin)
    extra_crown     taç
    anchors.json    her katmanın pivot noktası ve gövdenin önünde/arkasında olduğu

PNG'ye çevirme için kurulu Google Chrome görünmez modda kullanılır (ek araç gerekmez).
@2x boyutu macOS'un hazır `sips` aracıyla @3x'ten küçültülür.
"""
import copy
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor

os.environ.setdefault('STYLE', 'H')   # onaylanan final stil
os.environ.setdefault('OUT', '0')
import gen  # noqa: E402  (ortam değişkenleri içe aktarmadan önce ayarlanmalı)
import worlds  # noqa: E402

SVG_NS = 'http://www.w3.org/2000/svg'
ET.register_namespace('', SVG_NS)

WORLD = sys.argv[sys.argv.index('--world') + 1] if '--world' in sys.argv else 'fruit'
CHARS = worlds.load(WORLD)
EXTRA_KINDS = {'leaf', 'crown', 'ear', 'tail', 'wing', 'fin', 'claw', 'light', 'spin'}
CANVAS = 256                    # çizim tuvali (belge 5.1)
POINT_SIZE = 128                # oyunda sprite'ın nokta boyutu: @2x = 256 px, @3x = 384 px
SCALES = (2, 3)
PARALLEL = int(os.environ.get('PARALLEL', 2))  # aynı anda çalışan görünmez Chrome (bellek dar olunca 4 fazla geldi)
RETRIES = 3
DEFS_TAGS = {'radialGradient', 'linearGradient', 'filter', 'clipPath', 'defs'}

HERE = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.join(HERE, 'out', 'layers')
CATALOG = os.path.join(HERE, '..', 'Doublo', 'Resources', 'Art.xcassets', 'Characters')
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'

EXPRESSIONS = ('happy', 'joy', 'wow', 'worried')


def local(tag):
    return tag.split('}', 1)[-1]


def classes(el):
    return set((el.get('class') or '').split())


def parse(svg_text):
    return ET.fromstring(svg_text)


def keep_only(root, predicate):
    """Sadece `predicate`'e uyan öğeleri (ve onları taşıyan grupları, gradyan/filtre tanımlarını) bırakır."""
    tree = copy.deepcopy(root)

    def visit(el):
        """Öğenin içinde tutulacak bir şey kaldıysa True."""
        if predicate(el):
            return True
        kept_any = False
        for child in list(el):
            if local(child.tag) in DEFS_TAGS:
                continue  # gradyan/filtre tanımları içleriyle birlikte olduğu gibi kalır
            if visit(child):
                kept_any = True
            else:
                el.remove(child)
        return kept_any

    visit(tree)
    return tree


def remove_where(root, predicate):
    tree = copy.deepcopy(root)

    def visit(el):
        for child in list(el):
            if predicate(child):
                el.remove(child)
            else:
                visit(child)

    visit(tree)
    return tree


def document_order(root):
    return list(root.iter())


def translate_of(el):
    m = re.search(r'translate\(\s*([-\d.]+)[ ,]+([-\d.]+)\s*\)', el.get('transform') or '')
    return (float(m.group(1)), float(m.group(2))) if m else None


def eye_center(root):
    """Göz kırpma pivotu: koyu göz dairelerinin ortalaması."""
    pts = []
    for eyes in (e for e in root.iter() if 'eyes' in classes(e)):
        for c in eyes.iter():
            if local(c.tag) == 'circle' and c.get('fill') == gen.INK:
                pts.append((float(c.get('cx')), float(c.get('cy'))))
    if not pts:
        return (CANVAS / 2, CANVAS / 2)
    return (round(sum(p[0] for p in pts) / len(pts), 1), round(sum(p[1] for p in pts) / len(pts), 1))


def to_text(el):
    el.set('viewBox', f'0 0 {CANVAS} {CANVAS}')
    return ET.tostring(el, encoding='unicode')


def layers_for(index, fn):
    """Bir karakterin bütün katmanlarını (ad → SVG metni) ve anchors verisini üretir."""
    uid = f'_{index}'
    trees = {e: parse(worlds.svg(fn, e, uid)) for e in EXPRESSIONS}
    happy = trees['happy']
    is_extra = lambda el: bool(classes(el) & EXTRA_KINDS)  # noqa: E731

    layers = {
        'body': remove_where(happy, lambda el: bool(classes(el) & ({'face'} | EXTRA_KINDS))),
        'eyes_open': keep_only(happy, lambda el: 'eyes' in classes(el)),
        'eyes_joy': keep_only(trees['joy'], lambda el: 'eyes' in classes(el)),
    }
    for e in EXPRESSIONS:
        layers[f'mouth_{e}'] = keep_only(trees[e], lambda el: 'mouth' in classes(el))

    order = document_order(happy)
    # Hareketli parçaların içindeki öğeler (kendi gövde gölgeleri olabilir) arka/ön kararına karışmasın.
    inside_extra = set()
    for el in order:
        if is_extra(el):
            inside_extra.update(id(x) for x in el.iter() if x is not el)
    first_body = next((i for i, el in enumerate(order) if 'body' in classes(el) and id(el) not in inside_extra), 0)
    anchors = {'canvas': CANVAS, 'eyes': {'pivot': list(eye_center(happy))}, 'extras': []}

    counts = {}
    for i, el in enumerate(order):
        if not is_extra(el) or id(el) in inside_extra:
            continue
        kind = next(k for k in sorted(EXTRA_KINDS) if k in classes(el))
        counts[kind] = counts.get(kind, 0) + 1
        if kind == 'crown':
            name = 'extra_crown'
        else:
            name = f'extra_{kind}{counts[kind]}'
        if el.get('data-pivot'):
            pivot = [float(v) for v in el.get('data-pivot').split()]
        else:
            pivot = list(translate_of(el) or (CANVAS / 2, CANVAS / 2))
        target = el
        layers[name] = keep_only(happy, lambda x, t=target: _same(x, t))
        anchors['extras'].append({
            'name': name,
            'kind': kind,
            'pivot': pivot,
            'z': 'back' if i < first_body else 'front',
        })
    return {k: to_text(v) for k, v in layers.items()}, anchors


def _same(a, b):
    """keep_only derin kopya üzerinde çalışır; öğeleri kimlik yerine içerikle eşleştir."""
    return a.tag == b.tag and a.attrib == b.attrib and ET.tostring(a) == ET.tostring(b)


def render_png(svg_path, png_path, px, profile_dir):
    """SVG'yi Chrome ile saydam arka planlı PNG'ye çevirir. Bellek sıkışınca Chrome ölebilir: birkaç kez dener."""
    for attempt in range(RETRIES):
        try:
            return _render_once(svg_path, png_path, px, profile_dir)
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
            if attempt == RETRIES - 1:
                raise


def _render_once(svg_path, png_path, px, profile_dir):
    with open(svg_path, encoding='utf-8') as f:
        text = f.read()
    sized = text.replace('<svg ', f'<svg width="{px}" height="{px}" ', 1)
    with tempfile.NamedTemporaryFile('w', suffix='.svg', delete=False, encoding='utf-8') as tmp:
        tmp.write(sized)
    try:
        subprocess.run([
            CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
            '--no-default-browser-check', f'--user-data-dir={profile_dir}',
            '--default-background-color=00000000', f'--window-size={px},{px}',
            f'--screenshot={png_path}', 'file://' + tmp.name,
        ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    finally:
        os.unlink(tmp.name)


def write_catalog(char_id, png_by_layer, anchors):
    ns_dir = os.path.join(CATALOG, char_id)
    if os.path.isdir(ns_dir):
        shutil.rmtree(ns_dir)
    os.makedirs(ns_dir)
    with open(os.path.join(ns_dir, 'Contents.json'), 'w') as f:
        json.dump({'info': {'author': 'xcode', 'version': 1}, 'properties': {'provides-namespace': True}}, f, indent=2)

    for layer, pngs in png_by_layer.items():
        iset = os.path.join(ns_dir, f'{layer}.imageset')
        os.makedirs(iset)
        images = [{'idiom': 'universal', 'scale': '1x'}]
        for scale, src in sorted(pngs.items()):
            name = f'{layer}@{scale}x.png'
            shutil.copyfile(src, os.path.join(iset, name))
            images.append({'filename': name, 'idiom': 'universal', 'scale': f'{scale}x'})
        with open(os.path.join(iset, 'Contents.json'), 'w') as f:
            json.dump({'images': images, 'info': {'author': 'xcode', 'version': 1}}, f, indent=2)

    dset = os.path.join(ns_dir, 'anchors.dataset')
    os.makedirs(dset)
    with open(os.path.join(dset, 'anchors.json'), 'w') as f:
        json.dump(anchors, f, indent=2)
    with open(os.path.join(dset, 'Contents.json'), 'w') as f:
        json.dump({'data': [{'filename': 'anchors.json', 'idiom': 'universal'}], 'info': {'author': 'xcode', 'version': 1}}, f, indent=2)


def _unique_ids(svg_text, suffix):
    text = re.sub(r'id="([^"]+)"', lambda m: f'id="{m.group(1)}__{suffix}"', svg_text)
    return re.sub(r'url\(#([^)]+)\)', lambda m: f'url(#{m.group(1)}__{suffix})', text)


def write_preview(all_layers, all_anchors):
    """Katmanların üst üste doğru oturduğunu ve dört ifadeyi gösteren önizleme sayfası."""
    data = []
    for i, (name, _) in enumerate(CHARS):
        # Aynı HTML sayfasında katmanlar kimlik paylaşmasın: her katmanın id'lerine ek getir.
        layers = {n: _unique_ids(t, f'{i}_{n}') for n, t in all_layers[i].items()}
        anchors = all_anchors[i]
        data.append({
            'name': name, 'level': i + 1, 'layers': layers,
            'back': [e['name'] for e in anchors['extras'] if e['z'] == 'back'],
            'front': [e['name'] for e in anchors['extras'] if e['z'] == 'front'],
        })
    tpl_path = os.path.join(HERE, 'preview_layers_template.html')
    with open(tpl_path, encoding='utf-8') as f:
        tpl = f.read()
    out = tpl.replace('/*DATA*/', 'const DATA=' + json.dumps(data, ensure_ascii=False) + ';')
    with open(os.path.join(HERE, 'out', f'preview_layers_{WORLD}.html'), 'w', encoding='utf-8') as f:
        f.write(out)


def main():
    svg_only = '--svg-only' in sys.argv
    if not svg_only and not os.path.exists(CHROME):
        sys.exit('Google Chrome bulunamadı: ' + CHROME)
    os.makedirs(OUT_DIR, exist_ok=True)

    # 1) SVG katmanları ve anchors
    all_layers, all_anchors, jobs = [], [], []
    for i, (_, fn) in enumerate(CHARS):
        char_id = f'{WORLD}_{i + 1:02d}'
        layers, anchors = layers_for(i, fn)
        all_layers.append(layers)
        all_anchors.append(anchors)
        char_dir = os.path.join(OUT_DIR, char_id)
        os.makedirs(char_dir, exist_ok=True)
        for layer, text in layers.items():
            svg_path = os.path.join(char_dir, f'{layer}.svg')
            with open(svg_path, 'w', encoding='utf-8') as f:
                f.write(text)
            jobs.append((char_id, layer, svg_path))
        with open(os.path.join(char_dir, 'anchors.json'), 'w') as f:
            json.dump(anchors, f, indent=2)
        print(f'{char_id}: {len(layers)} katman')
    write_preview(all_layers, all_anchors)
    if svg_only:
        print('ok')
        return

    # 2) PNG: en büyük ölçek Chrome ile (paralel), küçükler sips ile
    big = max(SCALES)
    profiles = [tempfile.mkdtemp(prefix='doublo-chrome-') for _ in range(PARALLEL)]

    def render(job_index):
        char_id, layer, svg_path = jobs[job_index]
        png_big = svg_path[:-4] + f'@{big}x.png'
        render_png(svg_path, png_big, POINT_SIZE * big, profiles[job_index % PARALLEL])
        pngs = {big: png_big}
        for scale in SCALES:
            if scale != big:
                small = svg_path[:-4] + f'@{scale}x.png'
                subprocess.run(['sips', '-Z', str(POINT_SIZE * scale), png_big, '--out', small],
                               check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                pngs[scale] = small
        return char_id, layer, pngs

    try:
        by_char = {}
        with ThreadPoolExecutor(max_workers=PARALLEL) as pool:
            for done, (char_id, layer, pngs) in enumerate(pool.map(render, range(len(jobs))), 1):
                by_char.setdefault(char_id, {})[layer] = pngs
                if done % 10 == 0 or done == len(jobs):
                    print(f'PNG {done}/{len(jobs)}', flush=True)
    finally:
        for p in profiles:
            shutil.rmtree(p, ignore_errors=True)

    # 3) Asset catalog
    os.makedirs(CATALOG, exist_ok=True)
    with open(os.path.join(CATALOG, 'Contents.json'), 'w') as f:
        json.dump({'info': {'author': 'xcode', 'version': 1}}, f, indent=2)
    for i in range(len(CHARS)):
        char_id = f'{WORLD}_{i + 1:02d}'
        write_catalog(char_id, by_char[char_id], all_anchors[i])
    print('ok')


if __name__ == '__main__':
    main()
