"""Dünya 9: Fast Food. 🍟 🌭 🥪 🌮 🌯 🍔 🍕 🥗 🍝 🍱 🍣"""
from kit import circ, clipped, crown, dark, ell, extra, face, flat, light, line, outline, path, shade, shaded, shine

BUN = '#e9a84c'
LETTUCE = '#7cb342'
TOMATO = '#e53935'
CHEESE = '#ffc93c'


def fries(expr):
    sticks = ''.join(shaded(f's{i}', f'<rect x="{x}" y="{y}" width="20" height="120" rx="7" transform="rotate({r} {x + 10} {y + 60})"/>', '#ffd54f')
                     for i, (x, y, r) in enumerate([(70, 40, -12), (98, 28, -4), (124, 24, 3), (150, 34, 10), (172, 50, 16)]))
    carton = path('M54 112 L202 112 L186 236 L70 236Z')
    return sticks + shaded('ct', carton, '#e53935') + shine(80, 136, 10, 6) + face(128, 170, 2.0, expr)


def hot_dog(expr):
    bun = path('M30 150 C 30 116, 60 104, 128 104 C 196 104, 226 116, 226 150 C 226 186, 196 202, 128 202 C 60 202, 30 186, 30 150Z')
    sausage = '<rect x="20" y="112" width="216" height="44" rx="22"/>'
    mustard = line('M44 134 L64 122 L84 146 L104 122 L124 146 L144 122 L164 146 L184 122 L204 146 L218 134', '#ffd400', 6)
    return shaded('bn', bun, BUN) + shaded('ss', sausage, '#c9503c') + mustard + shine(70, 160, 12, 6) + face(128, 178, 1.8, expr)


def sandwich(expr):
    bread = '#f2d49b'
    back = shaded('bk', path('M40 196 L128 52 L216 196Z'), bread)  # shade() tonu kırmızıya kaydırıyordu
    lettuce = flat(path('M34 198 Q50 182 66 198 Q82 182 98 198 Q114 182 130 198 Q146 182 162 198 Q178 182 194 198 Q210 182 222 198 L222 208 L34 208Z'), LETTUCE)
    tomato = flat('<rect x="40" y="204" width="176" height="10" rx="5"/>', TOMATO)
    front = path('M34 212 L222 212 L222 236 L34 236Z')
    crust = outline(path('M40 196 L128 52 L216 196Z'), bread, 6, .5)
    return back + crust + lettuce + tomato + shaded('fr', front, bread) + shine(110, 100, 10, 6) + face(128, 152, 1.9, expr)


def taco(expr):
    shell = '#f6b93b'
    fillings = (flat(circ(70, 120, 22) + circ(104, 98, 24) + circ(144, 94, 24) + circ(180, 112, 22), LETTUCE)
                + flat(circ(92, 112, 10) + circ(150, 106, 10) + circ(124, 98, 9), TOMATO)
                + flat(circ(118, 116, 9) + circ(170, 122, 8), CHEESE))
    body = path('M28 196 C 28 126, 76 96, 128 96 C 180 96, 228 126, 228 196Z')
    return fillings + shaded('sh', body, shell) + shine(70, 140, 11, 6) + face(128, 162, 2.0, expr)


def burrito(expr):
    tortilla = '#e8c27a'
    body = '<rect x="34" y="84" width="188" height="96" rx="48" transform="rotate(-18 128 132)"/>'
    foil = clipped('bd', flat(path('M150 20 L260 20 L260 240 L196 240Z'), '#cfd8dc'))
    filling = flat(circ(60, 160, 26), '#b5651d') + flat(circ(52, 150, 10), LETTUCE) + flat(circ(66, 170, 8), TOMATO)
    return shaded('bd', body, tortilla) + foil + filling + outline(body, tortilla) + shine(84, 112, 10, 6) + face(118, 134, 1.9, expr)


def burger(expr):
    top = path('M36 124 C 36 64, 80 44, 128 44 C 176 44, 220 64, 220 124Z')
    seeds = ''.join(f'<ellipse cx="{x}" cy="{y}" rx="5" ry="3" fill="#fff6e0" transform="rotate({r} {x} {y})"/>'
                    for x, y, r in [(90, 72, -20), (128, 60, 0), (166, 72, 20), (108, 96, 10), (150, 94, -10)])
    lettuce = flat(path('M30 130 Q46 118 62 132 Q78 118 94 132 Q110 118 126 132 Q142 118 158 132 Q174 118 190 132 Q206 118 226 130 L226 140 L30 140Z'), LETTUCE)
    cheese = flat(path('M34 138 L222 138 L210 156 L190 146 L170 160 L150 146 L130 160 L110 146 L90 160 L70 146 L50 158Z'), CHEESE)
    patty = '<rect x="30" y="146" width="196" height="40" rx="20"/>'
    bottom = '<rect x="38" y="186" width="180" height="40" rx="16"/>'
    return (shaded('bt', bottom, BUN) + shaded('pt', patty, '#7b4a2e') + cheese + lettuce + shaded('tp', top, BUN) + seeds
            + shine(82, 72, 13, 7) + face(128, 100, 2.0, expr))


def pizza(expr):
    c = '#ffd36b'
    slice_ = path('M30 60 C 90 36, 166 36, 226 60 L128 236Z')
    crust = path('M24 58 C 88 30, 168 30, 232 58 L226 76 C 166 54, 90 54, 30 76Z')
    # Sucuklar yüzden uzakta: göz ve ağızla karışmasın.
    pepperoni = clipped('sl', flat(circ(82, 88, 13) + circ(174, 88, 13) + circ(132, 178, 12) + circ(116, 208, 8), '#c62828')
                        + flat(circ(79, 85, 3.5) + circ(171, 85, 3.5), '#e57373', .7))
    return shaded('sl', slice_, c) + pepperoni + shaded('cr', crust, '#d08b4c') + shine(70, 70, 10, 5) + face(128, 124, 1.9, expr)


def salad(expr):
    bowl = path('M28 140 L228 140 C 224 196, 182 230, 128 230 C 74 230, 32 196, 28 140Z')
    leaves = flat(''.join(circ(x, y, r) for x, y, r in [(54, 128, 26), (86, 104, 30), (124, 94, 32), (164, 102, 30), (198, 124, 26)]), LETTUCE)
    toppings = (flat(circ(100, 108, 12) + circ(176, 118, 11), TOMATO) + flat(ell(140, 98, 12, 7), '#fff59d')
                + flat(circ(66, 116, 7) + circ(150, 120, 6), '#ffffff', .9))
    rim = flat('<rect x="24" y="134" width="208" height="14" rx="7"/>', '#f4f6f9')
    return leaves + toppings + shaded('bw', bowl, '#4fa3e0') + rim + shine(66, 166, 11, 6) + face(128, 180, 2.0, expr)


def spaghetti(expr):
    plate = ell(128, 196, 108, 38)
    noodles = path('M44 180 C 40 120, 90 90, 128 92 C 166 90, 216 120, 212 180Z')
    strands = clipped('nd', ''.join(line(f'M{x} 200 C {x + 20} 150, {x - 20} 130, {x + 10} 90', dark('#f6d08a', .2), 3, .5) for x in range(50, 220, 22)))
    sauce = flat(path('M96 108 C 120 88, 176 92, 188 116 C 168 130, 112 128, 96 108Z'), '#c62828')
    # Tek köfte, yandan: iki köfte yüzün üstünde ikinci bir göz çifti gibi duruyordu.
    meatballs = shaded('m0', circ(168, 112, 14), '#8d3f2a')
    fork = extra('fin', 200, 120, line('M200 160 L228 70', '#b0bec5', 7) + line('M222 74 L232 50 M228 76 L240 54 M216 72 L224 48', '#b0bec5', 4))
    return (shaded('pl', plate, '#f4f6f9') + shaded('nd', noodles, '#f6d08a') + strands + sauce + meatballs + fork
            + shine(70, 140, 10, 5) + face(128, 156, 1.9, expr))


def bento(expr):
    box = '<rect x="30" y="64" width="196" height="160" rx="22"/>'
    rice = flat('<rect x="44" y="78" width="80" height="132" rx="12"/>', '#ffffff')
    umeboshi = flat(circ(84, 112, 9), '#e53935')
    side1 = flat('<rect x="134" y="78" width="78" height="60" rx="10"/>', '#ffd54f')
    side2 = flat('<rect x="134" y="148" width="78" height="62" rx="10"/>', LETTUCE) + flat(circ(156, 170, 9) + circ(186, 186, 8), '#ff8a65')
    lid_band = flat('<rect x="30" y="64" width="196" height="12" rx="6"/>', '#c62828', .8)
    return shaded('bx', box, '#d84a3a') + rice + umeboshi + side1 + side2 + lid_band + shine(52, 84, 9, 5) + face(84, 164, 1.7, expr)


def sushi(expr):
    rice = path('M40 200 C 34 160, 52 140, 128 140 C 204 140, 222 160, 216 200 C 212 224, 180 230, 128 230 C 76 230, 44 224, 40 200Z')
    grains = clipped('rc', flat(''.join(ell(x, y, 5, 3) for x, y in [(70, 170), (100, 160), (150, 166), (190, 176), (86, 206), (170, 210)]), '#eceff1'))
    fish = path('M28 150 C 40 104, 100 90, 150 96 C 196 100, 232 118, 228 150 C 220 168, 170 168, 128 166 C 80 166, 34 172, 28 150Z')
    stripes = clipped('fs', ''.join(line(f'M{x} 96 C {x + 10} 120, {x - 4} 150, {x + 6} 170', '#ffe0cc', 6, .8) for x in (70, 110, 150, 190)))
    return (shaded('rc', rice, '#ffffff') + grains + shaded('fs', fish, '#ff8a65') + stripes + shine(70, 116, 11, 6)
            + face(128, 196, 1.9, expr) + crown(128, 104, .7))


CHARS = [('Patates kızartması', fries), ('Sosisli', hot_dog), ('Sandviç', sandwich), ('Tako', taco), ('Dürüm', burrito),
         ('Hamburger', burger), ('Pizza', pizza), ('Salata', salad), ('Spagetti', spaghetti), ('Bento', bento), ('Suşi', sushi)]
