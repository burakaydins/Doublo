"""Doublo stil testi: Meyve dünyası karakterleri (SVG, parçalı katmanlar)."""
import json, os

def hx(c):
    c = c.lstrip('#'); return [int(c[i:i+2], 16) for i in (0, 2, 4)]
def mix(a, b, t):
    A, B = hx(a), hx(b)
    return '#' + ''.join(f'{round(A[i]+(B[i]-A[i])*t):02x}' for i in range(3))
def dark(c, t=.45): return mix(c, '#3b1466' if STYLE in ('D','E','F','G','H') else '#2a1420', t)
import colorsys
def toward(h, target, deg):
    d = ((target - h + 180) % 360) - 180
    return (h + max(-deg, min(deg, d))) % 360
def shade(c, dl=-.13, ds=.08, deg=16, target=262):
    r, g, b = [v/255 for v in hx(c)]
    h, l, s_ = colorsys.rgb_to_hls(r, g, b)
    h = toward(h*360, target, deg)/360
    r, g, b = colorsys.hls_to_rgb(h, max(0, min(1, l+dl)), max(0, min(1, s_+ds)))
    return '#%02x%02x%02x' % (round(r*255), round(g*255), round(b*255))
def hue(c, t): return mix(c, '#4b2bd6', t)
def warm(c, t): return mix(c, '#fff3a0', t)
def light(c, t=.35): return mix(c, '#ffffff', t)

OUT = float(os.environ.get('OUT', 7))  # ana kontur kalınlığı (256 tuvalde)
STYLE = os.environ.get('STYLE', 'A')  # A: sevimli, B: olgun, C: yüzsüz premium

def shaded(uid, shape, color):
    """Gövde: dolgu + gölge (clip içinde) + parlama + kontur."""
    if STYLE == 'C':
        return (f'<radialGradient id="g{uid}" cx="35%" cy="30%" r="80%"><stop offset="0" stop-color="{light(color,.35)}"/><stop offset=".55" stop-color="{color}"/><stop offset="1" stop-color="{dark(color,.35)}"/></radialGradient>'
                f'<clipPath id="c{uid}">{shape}</clipPath><g class="body"><g fill="url(#g{uid})">{shape}</g></g>')
    if STYLE == 'H':
        return (f'<radialGradient id="g{uid}" cx="36%" cy="28%" r="88%"><stop offset="0" stop-color="{light(color,.5)}"/><stop offset=".33" stop-color="{color}"/>'
                f'<stop offset=".78" stop-color="{shade(color,-.12,.05,8)}"/><stop offset="1" stop-color="{shade(color,-.24,.05,12)}"/></radialGradient>'
                f'<filter id="f{uid}" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="7"/></filter>'
                f'<clipPath id="c{uid}">{shape}</clipPath><g class="body"><g fill="url(#g{uid})">{shape}</g>'
                f'<g clip-path="url(#c{uid})"><g filter="url(#f{uid})"><ellipse cx="118" cy="252" rx="110" ry="34" fill="{light(color,.35)}" opacity=".55"/>'
                f'<ellipse cx="236" cy="190" rx="40" ry="90" fill="{shade(color,-.2,.05,14)}" opacity=".45"/></g></g>'
                f'<g fill="none" stroke="{shade(color,-.28,0,10)}" stroke-width="2" opacity=".35">{shape}</g></g>')
    if STYLE == 'G':
        color = shade(color, .015, -.1, 0)  # biraz daha yumuşak, "tasarım" tonu
        return (f'<clipPath id="c{uid}">{shape}</clipPath><g class="body"><g fill="{color}">{shape}</g>'
                f'<g clip-path="url(#c{uid})"><circle cx="276" cy="290" r="156" fill="{shade(color, -.11, .06)}"/>'
                f'<circle cx="20" cy="14" r="104" fill="{shade(color, .08, .05, 10, 58)}"/></g></g>')
    if STYLE == 'D':
        return (f'<radialGradient id="g{uid}" cx="38%" cy="30%" r="78%"><stop offset="0" stop-color="{light(color,.55)}"/><stop offset=".45" stop-color="{color}"/><stop offset="1" stop-color="{hue(color,.4)}"/></radialGradient>'
                f'<clipPath id="c{uid}">{shape}</clipPath><g class="body"><g fill="url(#g{uid})">{shape}</g>'
                f'<g clip-path="url(#c{uid})"><ellipse cx="128" cy="238" rx="100" ry="34" fill="{light(color,.45)}" opacity=".45"/>'
                f'<ellipse cx="96" cy="78" rx="58" ry="24" fill="#fff" opacity=".42" transform="rotate(-24 96 78)"/></g>'
                f'<g fill="none" stroke="{hue(dark(color,.35),.3)}" stroke-width="{OUT}" stroke-linejoin="round">{shape}</g></g>')
    if STYLE == 'E':
        return (f'<linearGradient id="g{uid}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{warm(color,.45)}"/><stop offset=".5" stop-color="{color}"/><stop offset="1" stop-color="{hue(color,.5)}"/></linearGradient>'
                f'<clipPath id="c{uid}">{shape}</clipPath><g class="body"><g fill="url(#g{uid})">{shape}</g>'
                f'<g clip-path="url(#c{uid})"><circle cx="250" cy="150" r="70" fill="#7ad7ff" opacity=".22"/></g>'
                f'<g fill="none" stroke="{mix(color,"#2b1a6b",.6)}" stroke-width="{OUT}" stroke-linejoin="round">{shape}</g></g>')
    if STYLE == 'F':
        return (f'<clipPath id="c{uid}">{shape}</clipPath><g class="body">'
                f'<g transform="translate(5 9)" fill="{mix(color,"#2b1a6b",.55)}" opacity=".35">{shape}</g>'
                f'<g fill="#fff" stroke="#fff" stroke-width="18" stroke-linejoin="round">{shape}</g>'
                f'<g fill="{color}">{shape}</g>'
                f'<g clip-path="url(#c{uid})"><circle cx="220" cy="240" r="150" fill="{hue(color,.28)}" opacity=".55"/></g></g>')
    if STYLE == 'B':
        return (f'<clipPath id="c{uid}">{shape}</clipPath><g class="body"><g fill="{color}">{shape}</g>'
                f'<g clip-path="url(#c{uid})"><circle cx="220" cy="240" r="160" fill="{dark(color,.22)}" opacity=".6"/><circle cx="60" cy="40" r="90" fill="{light(color,.25)}" opacity=".5"/></g>'
                f'<g fill="none" stroke="{dark(color,.6)}" stroke-width="{OUT}" stroke-linejoin="round">{shape}</g></g>')
    return (f'<clipPath id="c{uid}">{shape}</clipPath>'
            f'<g class="body">'
            f'<g fill="{color}">{shape}</g>'
            f'<g clip-path="url(#c{uid})"><circle cx="210" cy="230" r="150" fill="{dark(color,.18)}" opacity=".55"/></g>'
            f'<g fill="none" stroke="{dark(color)}" stroke-width="{OUT}" stroke-linejoin="round">{shape}</g>'
            f'</g>')

def shine(x, y, rx=14, ry=8, rot=-35):
    if STYLE == 'H':
        return (f'<filter id="sb" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="3"/></filter>'
                f'<ellipse cx="{x+2}" cy="{y+2}" rx="{rx*1.5:.1f}" ry="{ry*1.2:.1f}" fill="#fff" opacity=".55" filter="url(#sb)" transform="rotate({rot} {x} {y})"/>'
                f'<ellipse cx="{x}" cy="{y}" rx="{rx*.7:.1f}" ry="{ry*.45:.1f}" fill="#fff" opacity=".9" transform="rotate({rot} {x} {y})"/>')
    if STYLE == 'G': return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry*.8:.1f}" fill="#fff" opacity=".85" transform="rotate({rot} {x} {y})"/>'
    if STYLE == 'C': return f'<ellipse cx="{x}" cy="{y}" rx="{rx*1.2}" ry="{ry*.9}" fill="#fff" opacity=".45" transform="rotate({rot} {x} {y})"/>'
    return (f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="#fff" opacity=".7" transform="rotate({rot} {x} {y})"/>'
            f'<circle cx="{x+rx*.9}" cy="{y+ry*1.3}" r="{ry*.45:.1f}" fill="#fff" opacity=".55"/>')

INK = '#2a1420'

def face(cx, cy, u=2.0, expr='happy', blush='#ff7a93'):
    if (STYLE == 'C' or os.environ.get('NOFACE')) and expr == 'happy': return ''
    if STYLE in ('B','C','D','E','F','G','H'): return face_b(cx, cy, u, expr)
    g = 13 * u  # göz aralığının yarısı
    s = []
    # gözler
    if expr == 'joy':
        for d in (-1, 1):
            x = cx + d * g
            s.append(f'<path d="M{x-5*u} {cy+2*u} Q{x} {cy-6*u} {x+5*u} {cy+2*u}" stroke="{INK}" stroke-width="{2.6*u:.1f}" fill="none" stroke-linecap="round"/>')
        eyes = ''.join(s); s = []
    else:
        ry = 6.2*u if expr != 'worried' else 5*u
        rx = 4.6*u if expr != 'wow' else 5.4*u
        for d in (-1, 1):
            x = cx + d * g
            s.append(f'<ellipse cx="{x}" cy="{cy}" rx="{rx:.1f}" ry="{ry:.1f}" fill="{INK}"/>'
                     f'<circle cx="{x-1.4*u:.1f}" cy="{cy-2.4*u:.1f}" r="{1.9*u:.1f}" fill="#fff"/>'
                     f'<circle cx="{x+1.6*u:.1f}" cy="{cy+2.2*u:.1f}" r="{.8*u:.1f}" fill="#fff" opacity=".8"/>')
        if expr == 'worried':
            for d in (-1, 1):
                x = cx + d * g
                s.append(f'<path d="M{x-5*u} {cy-10*u+d*-1.5*u} L{x+5*u} {cy-10*u+d*1.5*u}" stroke="{INK}" stroke-width="{1.8*u:.1f}" stroke-linecap="round"/>')
        eyes = ''.join(s); s = []
    # yanaklar
    cheeks = ''.join(f'<ellipse cx="{cx+d*(g+8*u):.1f}" cy="{cy+6*u:.1f}" rx="{4.6*u:.1f}" ry="{2.8*u:.1f}" fill="{blush}" opacity=".6"/>' for d in (-1, 1))
    # ağız
    my = cy + 6.5*u
    if expr in ('happy',):
        mouth = f'<path d="M{cx-4.5*u} {my} Q{cx} {my+5*u} {cx+4.5*u} {my}" stroke="{INK}" stroke-width="{2.2*u:.1f}" fill="none" stroke-linecap="round"/>'
    elif expr == 'joy':
        mouth = (f'<path d="M{cx-6*u} {my-1*u} Q{cx} {my+9*u} {cx+6*u} {my-1*u}Z" fill="{INK}"/>'
                 f'<path d="M{cx-3*u} {my+3.6*u} Q{cx} {my+6.4*u} {cx+3*u} {my+3.6*u}" fill="#ff6b81"/>')
    elif expr == 'wow':
        mouth = f'<ellipse cx="{cx}" cy="{my+2*u}" rx="{3.2*u:.1f}" ry="{4*u:.1f}" fill="{INK}"/>'
    else:  # worried
        mouth = f'<path d="M{cx-5*u} {my+2*u} Q{cx-2.5*u} {my-.5*u} {cx} {my+2*u} Q{cx+2.5*u} {my+4.5*u} {cx+5*u} {my+2*u}" stroke="{INK}" stroke-width="{2*u:.1f}" fill="none" stroke-linecap="round"/>'
        s.append(f'<path d="M{cx+g+9*u} {cy-8*u} q{-3*u} {5*u} 0 {7*u} q{3*u} {-2*u} 0 {-7*u}Z" fill="#7cc8ff" stroke="#3d8fd1" stroke-width="1.5"/>')
    return f'<g class="face"><g class="cheeks">{cheeks}</g><g class="eyes">{eyes}</g><g class="mouth">{mouth}</g>{"".join(s)}</g>'

def leaf(x, y, rot=-20, sc=1.0, col='#5cc95a'):
    if STYLE == 'H':
        gid = 'lg' + col[1:]
        return (f'<linearGradient id="{gid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{light(col,.3)}"/><stop offset="1" stop-color="{shade(col,-.15,.05,10)}"/></linearGradient>'
                f'<g transform="translate({x} {y}) rotate({rot}) scale({sc})" class="leaf">'
                f'<path d="M0 0 C 14 -22, 44 -24, 58 -8 C 40 8, 14 10, 0 0Z" fill="url(#{gid})"/>'
                f'<path d="M6 -2 C 22 -8, 36 -10, 48 -8" stroke="{light(col,.35)}" stroke-width="2.5" fill="none" stroke-linecap="round" opacity=".7"/></g>')
    return (f'<g transform="translate({x} {y}) rotate({rot}) scale({sc})" class="leaf">'
            f'<path d="M0 0 C 14 -22, 44 -24, 58 -8 C 40 8, 14 10, 0 0Z" fill="{col}" stroke="{dark(col)}" stroke-width="{OUT/sc:.1f}" stroke-linejoin="round"/>'
            f'<path d="M6 -2 C 22 -8, 36 -10, 48 -8" stroke="{dark(col,.25)}" stroke-width="3" fill="none" stroke-linecap="round"/></g>')

def stem(d, w=9, col='#8a5a34'):
    return (f'<path d="{d}" stroke="{dark(col)}" stroke-width="{w+OUT}" fill="none" stroke-linecap="round"/>'
            f'<path d="{d}" stroke="{col}" stroke-width="{w}" fill="none" stroke-linecap="round"/>')

def sweat(x, y, u):
    """Endişeli ifadenin ter damlası (belge 5.2). Ağız katmanıyla birlikte dışa aktarılır."""
    return (f'<g class="sweat"><path d="M{x:.1f} {y:.1f} q{-3.2*u:.1f} {4.6*u:.1f} 0 {6.4*u:.1f} q{3.2*u:.1f} {-1.8*u:.1f} 0 {-6.4*u:.1f}Z" '
            f'fill="#8fd3ff" stroke="#4aa3e0" stroke-width="{.5*u:.1f}"/>'
            f'<ellipse cx="{x-.8*u:.1f}" cy="{y+3.6*u:.1f}" rx="{.7*u:.1f}" ry="{1.1*u:.1f}" fill="#fff" opacity=".8"/></g>')

def face_b(cx, cy, u, expr):
    g = 11 * u; my = cy + 7*u
    if expr == 'joy':
        eyes = ''.join(f'<path d="M{cx+d*g-4*u} {cy+1.5*u} Q{cx+d*g} {cy-4*u} {cx+d*g+4*u} {cy+1.5*u}" stroke="{INK}" stroke-width="{2*u:.1f}" fill="none" stroke-linecap="round"/>' for d in (-1,1))
        # açık ağız (belge 5.2): koyu yarım ay ve küçük pembe dil
        mouth = (f'<path d="M{cx-4.2*u:.1f} {my-1*u:.1f} Q{cx} {my+6.5*u:.1f} {cx+4.2*u:.1f} {my-1*u:.1f}Z" fill="{INK}" stroke="{INK}" stroke-width="{.8*u:.1f}" stroke-linejoin="round"/>'
                 f'<path d="M{cx-2.2*u:.1f} {my+2.6*u:.1f} Q{cx} {my+4.6*u:.1f} {cx+2.2*u:.1f} {my+2.6*u:.1f} Q{cx} {my+1.4*u:.1f} {cx-2.2*u:.1f} {my+2.6*u:.1f}Z" fill="#ff7d93"/>')
    else:
        eyes = ''.join(f'<circle cx="{cx+d*g}" cy="{cy}" r="{3.3*u:.1f}" fill="{INK}"/><circle cx="{cx+d*g-1*u:.1f}" cy="{cy-1.2*u:.1f}" r="{1*u:.1f}" fill="#fff" opacity=".9"/>' for d in (-1,1))
        if expr == 'wow': mouth = f'<ellipse cx="{cx}" cy="{my+1*u}" rx="{2.2*u:.1f}" ry="{2.8*u:.1f}" fill="{INK}"/>'
        elif expr == 'worried':
            mouth = f'<path d="M{cx-4*u} {my+2*u} Q{cx} {my-1.5*u} {cx+4*u} {my+2*u}" stroke="{INK}" stroke-width="{1.6*u:.1f}" fill="none" stroke-linecap="round"/>'
            mouth += sweat(cx + g + 6*u, cy - 6*u, u)
        else: mouth = f'<path d="M{cx-3*u} {my} Q{cx} {my+2.6*u} {cx+3*u} {my}" stroke="{INK}" stroke-width="{1.6*u:.1f}" fill="none" stroke-linecap="round"/>'
    return f'<g class="face"><g class="eyes">{eyes}</g><g class="mouth">{mouth}</g></g>'

# ---------------- karakterler ----------------
def cherry(expr):
    c = '#ff3d5a'
    out = [stem('M92 140 Q100 92 140 52'), stem('M168 152 Q160 100 140 52'), leaf(140, 52, -18, .9)]
    for i, (x, y) in enumerate([(92, 172), (166, 182)]):
        out.append(shaded(f'ch{i}', f'<circle cx="{x}" cy="{y}" r="47"/>', c))
        out.append(shine(x-20, y-22, 11, 6))
        out.append(face(x+2, y+4, 1.25, expr))
    return ''.join(out)

def strawberry(expr):
    c = '#ff4558'
    body = '<path d="M128 230 C 72 204, 38 150, 54 108 C 66 76, 104 70, 128 84 C 152 70, 190 76, 202 108 C 218 150, 184 204, 128 230Z"/>'
    seeds = ''.join(f'<ellipse cx="{x}" cy="{y}" rx="3.2" ry="5" fill="#ffe38a" transform="rotate({(x-128)/4} {x} {y})"/>'
                    for x, y in [(80,118),(108,108),(148,108),(176,118),(70,150),(186,150),(94,186),(162,186),(128,206),(112,212),(146,212)])
    leaves = ''.join(f'<path d="M128 86 l{dx} {dy} q{-dy*.35:.1f} {dx*.35:.1f} {-dx} {-dy}Z" fill="#4fbf55" stroke="{dark("#4fbf55")}" stroke-width="{OUT*.85}" stroke-linejoin="round"/>'
                     for dx, dy in [(-46,-6),(-26,-30),(26,-30),(46,-6),(0,-38)])
    return shaded('sb', body, c) + seeds + leaves + stem('M128 60 L128 44', 7, '#4fbf55') + shine(84, 118, 12, 7) + face(128, 148, 2.0, expr)

def grape(expr):
    c = '#9a62e0'
    pts = [(98,96),(158,96),(128,92),(78,136),(178,136),(108,134),(148,134),(96,176),(160,176),(128,172),(112,210),(144,210)]
    out = [stem('M128 70 Q130 52 142 40', 8), leaf(132, 62, -150, .75, '#5cc95a')]
    for i, (x, y) in enumerate(pts):
        out.append(shaded(f'gr{i}', f'<circle cx="{x}" cy="{y}" r="29"/>', c if i % 3 else light(c, .08)))
        out.append(f'<circle cx="{x-10}" cy="{y-11}" r="5" fill="#fff" opacity=".55"/>')
    out.append(face(128, 148, 1.8, expr, '#ff9ad0'))
    return ''.join(out)

def lemon(expr):
    c = '#ffe03d'
    body = '<path d="M34 140 C 30 128, 40 120, 52 116 C 70 84, 104 70, 128 70 C 152 70, 186 84, 204 116 C 216 120, 226 128, 222 140 C 226 152, 216 160, 204 164 C 186 196, 152 210, 128 210 C 104 210, 70 196, 52 164 C 40 160, 30 152, 34 140Z"/>'
    pores = ''.join(f'<circle cx="{x}" cy="{y}" r="2.4" fill="{dark(c,.2)}" opacity=".5"/>' for x, y in [(70,130),(186,128),(90,180),(172,178),(150,92),(104,96)])
    return f'<g transform="rotate(-12 128 140)">{shaded("lm", body, c)}{pores}{shine(84, 104, 15, 8)}{face(128, 142, 2.0, expr)}</g>' + leaf(150, 72, -40, .7)

def orange(expr):
    c = '#ff9b1f'
    dots = ''.join(f'<circle cx="{x}" cy="{y}" r="2.6" fill="{dark(c,.18)}" opacity=".55"/>' for x, y in [(72,120),(184,116),(64,170),(196,170),(100,208),(160,210),(128,66),(96,80),(166,82)])
    return (shaded('or', '<circle cx="128" cy="144" r="88"/>', c) + dots +
            f'<circle cx="128" cy="60" r="7" fill="{dark("#5cc95a",.2)}"/>' + leaf(130, 60, -25, .8) +
            shine(80, 100, 16, 9) + face(128, 148, 2.2, expr))

def apple(expr):
    c = '#ff3b3b'
    body = '<path d="M128 80 C 100 58, 46 64, 42 124 C 38 184, 82 232, 112 228 C 120 227, 124 222, 128 222 C 132 222, 136 227, 144 228 C 174 232, 218 184, 214 124 C 210 64, 156 58, 128 80Z"/>'
    return (stem('M128 82 Q126 58 136 38', 9) + leaf(134, 52, -20, .85) + shaded('ap', body, c) +
            shine(76, 104, 16, 9) + face(128, 150, 2.2, expr))

def pear(expr):
    c = '#bfe05a'
    body = '<path d="M128 46 C 150 46, 160 72, 162 96 C 164 118, 208 140, 208 182 C 208 222, 172 238, 128 238 C 84 238, 48 222, 48 182 C 48 140, 92 118, 94 96 C 96 72, 106 46, 128 46Z"/>'
    freckles = ''.join(f'<circle cx="{x}" cy="{y}" r="2.6" fill="{dark(c,.22)}" opacity=".5"/>' for x, y in [(80,170),(176,168),(100,214),(158,214),(120,84)])
    return (stem('M128 50 Q128 30 140 20', 8) + leaf(134, 36, -30, .65) + shaded('pr', body, c) + freckles +
            shine(82, 150, 14, 8) + face(128, 178, 2.0, expr))

def peach(expr):
    c = '#ffaa85'
    body = '<path d="M128 66 C 168 50, 218 86, 216 144 C 214 200, 174 232, 128 232 C 82 232, 42 200, 40 144 C 38 86, 88 50, 128 66Z"/>'
    crease = f'<path d="M128 68 C 112 100, 112 150, 124 196" stroke="{dark(c,.3)}" stroke-width="5" fill="none" stroke-linecap="round" opacity=".7"/>'
    return (stem('M128 68 Q130 54 138 46', 8) + leaf(136, 50, -15, .8) + shaded('pc', body, c) + crease +
            shine(76, 104, 15, 9) + face(150, 156, 2.0, expr, '#ff5f7e'))

def pineapple(expr):
    c = '#ffc53a'
    crown_col = '#3fb150'
    crown = ''.join(f'<path d="M128 112 C {128+dx*.4} {112-dy*.5}, {128+dx*.8} {112-dy*.9}, {128+dx} {112-dy} C {128+dx*.5} {112-dy*.7}, {128+dx*.15} {112-dy*.4}, 128 112Z" fill="{crown_col if i%2 else light(crown_col,.15)}" stroke="{dark(crown_col)}" stroke-width="{OUT*.85}" stroke-linejoin="round"/>'
                    for i, (dx, dy) in enumerate([(-58,30),(58,30),(-40,74),(40,74),(-16,96),(16,96),(0,104)]))
    body = '<ellipse cx="128" cy="172" rx="70" ry="64"/>'
    hatch = (f'<g clip-path="url(#cpa)" stroke="{dark(c,.3)}" stroke-width="3.5" opacity=".5">' +
             ''.join(f'<line x1="{x}" y1="100" x2="{x+140}" y2="240"/><line x1="{x+140}" y1="100" x2="{x}" y2="240"/>' for x in range(-60, 200, 34)) + '</g>')
    return crown + shaded('pa', body, c) + hatch + f'<g fill="none" stroke="{dark(c)}" stroke-width="{OUT}">{body}</g>' + shine(90, 132, 13, 7) + face(128, 174, 2.0, expr)

def coconut(expr):
    c = '#a8703f'
    hair = ''.join(f'<path d="M{x} {y} q4 -6 9 -3" stroke="{light(c,.25) if i%2 else dark(c,.2)}" stroke-width="3" fill="none" stroke-linecap="round"/>'
                   for i, (x, y) in enumerate([(70,110),(180,106),(60,160),(192,158),(90,208),(156,212),(120,70),(150,82),(98,84)]))
    return (shaded('cc', '<circle cx="128" cy="144" r="88"/>', c) + hair + shine(82, 98, 15, 8) +
            f'<path d="M84 72 C 104 40, 150 40, 170 66" stroke="#3fb150" stroke-width="10" fill="none" stroke-linecap="round"/>' +
            leaf(150, 60, -60, .7, '#3fb150') + leaf(104, 58, -125, .7, '#3fb150') +
            face(128, 150, 2.3, expr, '#ff8a8a'))

def watermelon(expr):
    c = '#45b04b'
    body = '<ellipse cx="128" cy="158" rx="106" ry="76"/>'
    stripes = (f'<g clip-path="url(#cwm)" fill="{dark(c,.16)}">' +
               ''.join(f'<path d="M{x} 70 q-12 22 0 44 q12 22 0 44 q-12 22 0 44 q8 14 0 40 h16 q-8 -26 0 -40 q-12 -22 0 -44 q12 -22 0 -44 q-12 -22 0 -44Z"/>' for x in range(36, 240, 38)) + '</g>')
    gold = '#ffcf3f'
    crown = (f'<path d="M92 98 L84 56 L108 76 L128 46 L148 76 L172 56 L164 98Z" fill="{gold}" stroke="{dark(gold,.5)}" stroke-width="{OUT*.85}" stroke-linejoin="round"/>'
             f'<circle cx="128" cy="84" r="6" fill="#ff4d6d"/><circle cx="106" cy="88" r="4" fill="#4dc3ff"/><circle cx="150" cy="88" r="4" fill="#4dc3ff"/>')
    return (shaded('wm', body, c) + stripes + f'<g fill="none" stroke="{dark(c)}" stroke-width="{OUT}">{body}</g>' +
            shine(66, 124, 16, 9) + face(128, 166, 2.4, expr) + f'<g class="crown" data-pivot="128 98">{crown}</g>')

CHARS = [('Kiraz', cherry), ('Çilek', strawberry), ('Üzüm', grape), ('Limon', lemon), ('Portakal', orange),
         ('Elma', apple), ('Armut', pear), ('Şeftali', peach), ('Ananas', pineapple), ('Hindistan cevizi', coconut),
         ('Karpuz', watermelon)]

def svg(fn, expr='happy', uid=''):
    inner = fn(expr)
    # aynı sayfada çakışmasın diye clip id'lerini tekilleştir
    for key in ['ch0','ch1','sb','gr','lm','or','ap','pr','pc','pa','cc','wm']:
        for pre in 'cgf':
            inner = inner.replace(f'id="{pre}{key}', f'id="{pre}{key}{uid}').replace(f'url(#{pre}{key}', f'url(#{pre}{key}{uid}')
    return f'<svg viewBox="0 0 256 256" xmlns="http://www.w3.org/2000/svg">{inner}</svg>'

if __name__ == '__main__':
  data = {
      'chars': [{'name': n, 'svg': svg(f, 'happy', f'_{i}'), 'joy': svg(f, 'joy', f'_j{i}')} for i, (n, f) in enumerate(CHARS)],
      'expr': [{'name': lab, 'svg': svg(apple, e, f'_e{e}')} for lab, e in
               [('Mutlu', 'happy'), ('Sevinçli', 'joy'), ('Şaşkın', 'wow'), ('Endişeli', 'worried')]],
  }
  os.makedirs('out', exist_ok=True)
  for i, (n, f) in enumerate(CHARS):
      open(f'out/{i+1:02d}.svg', 'w').write(svg(f, 'happy', f'_{i}'))
  tpl = open('template.html').read()
  open('index.html', 'w').write(tpl.replace('/*DATA*/', 'const DATA=' + json.dumps(data, ensure_ascii=False) + ';'))
  print('ok')
