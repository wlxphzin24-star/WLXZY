#!/usr/bin/env python3
"""Gera as texturas procedurais do Aetheria 3D (1024x1024, tileaveis).

Somente PIL + biblioteca padrao (o CI do iPhone instala apenas pillow).
Deterministico: todas as sementes sao fixas.

Tecnicas:
- Ruido fractal multi-oitava (value noise) colorizado por paleta em gradiente,
  com camada de manchas de baixa frequencia para quebrar a repeticao.
- Tileabilidade: o ruido e fundido com uma copia deslocada de meia textura
  nas bordas; todo elemento desenhado perto da borda ganha copia do lado
  oposto (wrap); padroes em grade usam periodo que divide 1024.
- Elementos desenhados por tipo (laminas de grama, folhas individuais,
  tijolos com argamassa, telhas sobrepostas, veios de madeira, etc.),
  sombras/brilhos suaves em camadas borradas e grao fino final.
"""
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import random, math, os

OUT = os.path.join(os.getcwd(), 'assets/texturas')
ICON_PATH = os.path.join(os.getcwd(), 'icon.png')
os.makedirs(OUT, exist_ok=True)
S = 1024  # tamanho das texturas


# ---------------------------------------------------------------- utilidades
def clamp(v):
    return 0 if v < 0 else 255 if v > 255 else int(v)


def vary(color, r, amt=14, bright=0.13):
    f = r.uniform(1.0 - bright, 1.0 + bright)
    return tuple(clamp(c * f + r.randint(-amt // 2, amt // 2)) for c in color)


def pick(r, colors, amt=14):
    return vary(r.choice(colors), r, amt)


def _edge_mask():
    band = 170
    g = []
    for x in range(S):
        d = min(x, S - 1 - x)
        g.append(0 if d >= band else int(255 * (0.5 + 0.5 * math.cos(math.pi * d / band))))
    horiz = Image.frombytes('L', (S, 1), bytes(g)).resize((S, S))
    vert = horiz.transpose(Image.ROTATE_90)
    return ImageChops.lighter(horiz, vert)


EDGE_MASK = _edge_mask()


def tileable(im):
    """Funde as bordas com a copia deslocada de meia textura (sem emenda)."""
    return Image.composite(ImageChops.offset(im, S // 2, S // 2), im, EDGE_MASK)


def fractal(seed, scales=((4, 1.0), (8, 0.6), (16, 0.38), (32, 0.24),
                          (64, 0.15), (128, 0.09), (256, 0.05))):
    r = random.Random(seed)
    out, cum = None, 0.0
    for n, w in scales:
        small = Image.frombytes('L', (n, n), r.randbytes(n * n))
        octave = small.resize((S, S), Image.BICUBIC)
        out = octave if out is None else Image.blend(out, octave, w / (cum + w))
        cum += w
    return tileable(out)


def _palette_lut(stops, contrast):
    lut = [[], [], []]
    for i in range(256):
        t = min(1.0, max(0.0, 0.5 + (i / 255.0 - 0.5) * contrast))
        for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
            if p0 <= t <= p1:
                f = 0.0 if p1 == p0 else (t - p0) / (p1 - p0)
                col = [c0[k] + (c1[k] - c0[k]) * f for k in range(3)]
                break
        else:
            col = list(stops[-1][1])
        for k in range(3):
            lut[k].append(clamp(col[k]))
    return lut[0] + lut[1] + lut[2]


def colorize(gray, stops, contrast=1.3):
    return gray.convert('RGB').point(_palette_lut(stops, contrast))


def base(stops, seed, contrast=1.3, patch_stops=None, patch_seed=None):
    """Fundo fractal colorizado, opcionalmente com manchas de outra paleta."""
    g = fractal(seed)
    im = colorize(g, stops, contrast)
    if patch_stops is not None:
        mask = fractal(patch_seed if patch_seed is not None else seed + 500,
                       ((4, 1.0), (8, 0.6), (16, 0.3)))
        mask = mask.point([clamp((i - 108) * 2.4) for i in range(256)])
        im = Image.composite(colorize(g, patch_stops, contrast), im, mask)
    return im  # RGB: desenhar com alfa mistura de verdade


def grain(im, seed, amt=11):
    r = random.Random(seed)
    g = Image.frombytes('L', (S, S), r.randbytes(S * S))
    g = g.point([clamp(128 + (i - 128) * amt / 128.0) for i in range(256)])
    return ImageChops.add(im, g.convert('RGB'), 1, -128)


def wrap_filter(im, filt, pad=24):
    """Aplica filtro com padding tileavel (sem artefato nas bordas)."""
    big = Image.new(im.mode, (S + 2 * pad, S + 2 * pad))
    for dx in (-S, 0, S):
        for dy in (-S, 0, S):
            big.paste(im, (dx + pad, dy + pad))
    return big.filter(filt).crop((pad, pad, pad + S, pad + S))


def blotches(im, color, n, seed, rmin=80, rmax=200, blur=42):
    """Manchas suaves (sombra/brilho) em camada borrada tileavel."""
    r = random.Random(seed)
    over = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    w = W(over)
    for _ in range(n):
        x, y = r.uniform(0, S), r.uniform(0, S)
        rx, ry = r.uniform(rmin, rmax), r.uniform(rmin, rmax) * r.uniform(0.5, 0.9)
        w.ellipse([x - rx, y - ry, x + rx, y + ry], fill=color)
    comp = im.convert('RGBA')
    comp.alpha_composite(wrap_filter(over, ImageFilter.GaussianBlur(blur)))
    im.paste(comp.convert('RGB'))
    return im


class W:
    """ImageDraw com wrap: elemento que cruza a borda e redesenhado do outro lado."""

    def __init__(self, im):
        self.d = ImageDraw.Draw(im, 'RGBA')

    def _offs(self, x0, y0, x1, y1, pad=0):
        dx, dy = [0], [0]
        if x0 - pad < 0:
            dx.append(S)
        if x1 + pad >= S:
            dx.append(-S)
        if y0 - pad < 0:
            dy.append(S)
        if y1 + pad >= S:
            dy.append(-S)
        return [(a, b) for a in dx for b in dy]

    def ellipse(self, box, **kw):
        for dx, dy in self._offs(*box):
            self.d.ellipse([box[0] + dx, box[1] + dy, box[2] + dx, box[3] + dy], **kw)

    def rectangle(self, box, **kw):
        for dx, dy in self._offs(*box):
            self.d.rectangle([box[0] + dx, box[1] + dy, box[2] + dx, box[3] + dy], **kw)

    def rounded_rectangle(self, box, radius=10, **kw):
        radius = max(1, min(radius, (box[2] - box[0]) / 2 - 1, (box[3] - box[1]) / 2 - 1))
        for dx, dy in self._offs(*box):
            self.d.rounded_rectangle(
                [box[0] + dx, box[1] + dy, box[2] + dx, box[3] + dy],
                radius=radius, **kw)

    def polygon(self, pts, **kw):
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        for dx, dy in self._offs(min(xs), min(ys), max(xs), max(ys)):
            self.d.polygon([(x + dx, y + dy) for x, y in pts], **kw)

    def line(self, pts, width=1, **kw):
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
        for dx, dy in self._offs(min(xs), min(ys), max(xs), max(ys), pad=width):
            self.d.line([(x + dx, y + dy) for x, y in pts], width=width, **kw)

    def arc(self, box, start, end, width=1, **kw):
        for dx, dy in self._offs(*box, pad=width):
            self.d.arc([box[0] + dx, box[1] + dy, box[2] + dx, box[3] + dy],
                       start, end, width=width, **kw)


def speckle(w, colors, n, seed, rmin=1, rmax=3, alpha=(90, 210)):
    r = random.Random(seed)
    for _ in range(n):
        x, y = r.uniform(0, S), r.uniform(0, S)
        rad = r.uniform(rmin, rmax)
        w.ellipse([x - rad, y - rad, x + rad, y + rad],
                  fill=pick(r, colors, 10) + (r.randint(*alpha),))


def leaf(w, x, y, length, width, angle, color, rib=None):
    ux, uy = math.cos(angle), math.sin(angle)
    vx, vy = -uy, ux
    pts = []
    for fu, fv in ((-0.5, 0.0), (-0.2, 0.46), (0.16, 0.4), (0.5, 0.0),
                   (0.16, -0.4), (-0.2, -0.46)):
        pts.append((x + ux * fu * length + vx * fv * width,
                    y + uy * fu * length + vy * fv * width))
    w.polygon(pts, fill=color)
    if rib is not None:
        w.line([(x - ux * length * 0.42, y - uy * length * 0.42),
                (x + ux * length * 0.44, y + uy * length * 0.44)],
               width=2, fill=rib)


def blade(w, x, y, h, lean, width, color):
    w.polygon([(x - width / 2, y),
               (x - width * 0.26 + lean * 0.45, y - h * 0.55),
               (x + lean, y - h),
               (x + width * 0.3 + lean * 0.3, y - h * 0.4),
               (x + width / 2, y)], fill=color)


def crack(w, r, x, y, steps, step, angle, color, width=2, branch=True):
    pts = [(x, y)]
    for _ in range(steps):
        angle += r.uniform(-0.55, 0.55)
        x += math.cos(angle) * step * r.uniform(0.6, 1.4)
        y += math.sin(angle) * step * r.uniform(0.6, 1.4)
        pts.append((x, y))
    w.line(pts, width=width, fill=color)
    if branch and steps > 6 and r.random() < 0.7:
        bx, by = pts[r.randrange(2, len(pts) - 2)]
        crack(w, r, bx, by, steps // 2, step, angle + r.choice((-1, 1)) * r.uniform(0.6, 1.1),
              color, max(1, width - 1), branch=False)


def sparkle(w, x, y, rad, color):
    w.line([(x - rad, y), (x + rad, y)], width=2, fill=color)
    w.line([(x, y - rad), (x, y + rad)], width=2, fill=color)
    w.ellipse([x - 2, y - 2, x + 2, y + 2], fill=color)


def finish(im, name, seed, grain_amt=11):
    im = wrap_filter(im, ImageFilter.UnsharpMask(radius=2, percent=58, threshold=2))
    im = grain(im, seed + 9000, max(4, int(grain_amt * 0.6)))
    im.convert('RGB').save(os.path.join(OUT, name))
    print(name)


# ------------------------------------------------------------------- terreno
def grama():
    im = base([(0.0, (42, 92, 36)), (0.45, (82, 146, 50)),
               (0.75, (132, 188, 72)), (1.0, (178, 208, 98))], 101, 1.25,
              patch_stops=[(0.0, (74, 116, 40)), (0.5, (128, 168, 62)),
                           (1.0, (196, 204, 104))], patch_seed=102)
    blotches(im, (30, 70, 28, 55), 22, 103, 90, 210, 48)
    blotches(im, (210, 230, 130, 34), 18, 104, 80, 190, 48)
    w, r = W(im), random.Random(105)
    dark = [(38, 88, 34), (52, 112, 40), (66, 128, 46)]
    light = [(104, 172, 62), (138, 198, 80), (168, 214, 96), (88, 156, 58)]
    for _ in range(6500):  # camada de fundo, mais escura
        blade(w, r.uniform(0, S), r.uniform(0, S), r.uniform(16, 34),
              r.uniform(-9, 9), r.uniform(3.5, 6), pick(r, dark) + (235,))
    for _ in range(7500):  # laminas claras por cima
        blade(w, r.uniform(0, S), r.uniform(0, S), r.uniform(14, 32),
              r.uniform(-10, 10), r.uniform(3, 5.5), pick(r, light) + (240,))
    for _ in range(700):  # trevos / folhinhas no chao
        leaf(w, r.uniform(0, S), r.uniform(0, S), r.uniform(12, 22),
             r.uniform(8, 14), r.uniform(0, 6.28), pick(r, light) + (220,))
    petals = [(250, 250, 246), (252, 214, 84), (238, 150, 190), (176, 150, 240)]
    for _ in range(95):  # flores esparsas
        x, y = r.uniform(0, S), r.uniform(0, S)
        c = r.choice(petals)
        for k in range(5):
            a = k * 6.283 / 5 + r.uniform(-0.2, 0.2)
            px, py = x + math.cos(a) * 5, y + math.sin(a) * 5
            w.ellipse([px - 4, py - 4, px + 4, py + 4], fill=c + (255,))
        w.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(246, 180, 52, 255))
    finish(im, 'grama.png', 101, 8)


def terra():
    im = base([(0.0, (84, 58, 36)), (0.5, (128, 94, 58)), (1.0, (172, 134, 88))],
              111, 1.3, patch_stops=[(0.0, (66, 46, 30)), (0.5, (104, 74, 46)),
                                     (1.0, (146, 108, 70))], patch_seed=112)
    w, r = W(im), random.Random(113)
    for _ in range(900):  # torrões
        x, y, rad = r.uniform(0, S), r.uniform(0, S), r.uniform(5, 16)
        c = pick(r, [(96, 66, 40), (142, 106, 66), (76, 52, 34)])
        w.ellipse([x - rad, y - rad * 0.7, x + rad, y + rad * 0.7], fill=c + (200,))
        w.arc([x - rad, y - rad * 0.7, x + rad, y + rad * 0.7], 180, 330,
              width=2, fill=(196, 160, 110, 150))
    for _ in range(420):  # pedrinhas
        x, y, rad = r.uniform(0, S), r.uniform(0, S), r.uniform(2.5, 7)
        c = pick(r, [(150, 146, 140), (128, 118, 106), (168, 156, 140)])
        w.ellipse([x - rad, y - rad * 0.75 + 2, x + rad, y + rad * 0.75 + 2],
                  fill=(40, 28, 18, 120))
        w.ellipse([x - rad, y - rad * 0.75, x + rad, y + rad * 0.75], fill=c + (255,))
        w.ellipse([x - rad * 0.4, y - rad * 0.45, x + rad * 0.15, y - rad * 0.1],
                  fill=(226, 220, 208, 170))
    for _ in range(9):
        crack(w, r, r.uniform(0, S), r.uniform(0, S), r.randint(8, 16), 22,
              r.uniform(0, 6.28), (52, 36, 22, 170), 2)
    for _ in range(60):  # raizinhas / gravetos
        x, y, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, 6.28)
        ln = r.uniform(24, 70)
        w.line([(x, y), (x + math.cos(a) * ln * 0.5, y + math.sin(a) * ln * 0.5 + 4),
                (x + math.cos(a) * ln, y + math.sin(a) * ln)], width=2,
               fill=(168, 132, 84, 160))
    speckle(w, [(70, 48, 30), (190, 152, 104), (120, 88, 54)], 4500, 114, 1, 2.6)
    finish(im, 'terra.png', 111, 13)


def _wave_segments(w, r, rows, k, amp, shadow, light, width=5, per_row=3):
    step = S / rows
    for row in range(rows):
        y0 = row * step + step / 2
        for _ in range(per_row):
            x0 = r.uniform(-80, S)
            ln = r.uniform(150, 380)
            phase = r.uniform(0, 6.28)
            pts = []
            x = x0
            while x <= x0 + ln:
                pts.append((x, y0 + math.sin(2 * math.pi * k * x / S + phase) * amp))
                x += 24
            w.line([(px, py + width * 0.9) for px, py in pts], width=width, fill=shadow)
            w.line(pts, width=max(2, width - 2), fill=light)


def areia():
    # dourada e quente (nada de ciano)
    im = base([(0.0, (210, 164, 98)), (0.5, (236, 196, 126)), (1.0, (252, 226, 170))],
              121, 1.15, patch_stops=[(0.0, (220, 178, 110)), (0.5, (244, 210, 146)),
                                      (1.0, (254, 236, 190))], patch_seed=122)
    w, r = W(im), random.Random(123)
    _wave_segments(w, r, 30, 3, 8, (180, 132, 74, 78), (254, 238, 196, 120), 5, 2)
    _wave_segments(w, r, 30, 5, 5, (192, 146, 84, 48), (250, 230, 180, 70), 4, 2)
    speckle(w, [(172, 124, 66), (254, 238, 198), (214, 170, 104)], 6500, 124, 1, 2.2,
            alpha=(70, 170))
    for _ in range(46):  # conchinhas e pedrinhas claras
        x, y, rad = r.uniform(0, S), r.uniform(0, S), r.uniform(3, 7)
        c = pick(r, [(250, 240, 224), (244, 214, 196), (236, 196, 170)])
        w.ellipse([x - rad, y - rad * 0.7, x + rad, y + rad * 0.7], fill=c + (255,))
        w.arc([x - rad, y - rad * 0.7, x + rad, y + rad * 0.7], 200, 340, width=2,
              fill=(196, 150, 116, 180))
    for _ in range(160):
        x, y = r.uniform(0, S), r.uniform(0, S)
        w.ellipse([x - 1.6, y - 1.6, x + 1.6, y + 1.6], fill=(255, 252, 240, 230))
    finish(im, 'areia.png', 121, 9)


def neve():
    im = base([(0.0, (188, 210, 236)), (0.5, (226, 238, 250)), (1.0, (255, 255, 255))],
              131, 1.15, patch_stops=[(0.0, (194, 216, 240)), (0.5, (222, 236, 250)),
                                      (1.0, (248, 252, 255))], patch_seed=132)
    blotches(im, (164, 196, 232, 46), 26, 133, 100, 230, 52)
    blotches(im, (255, 255, 255, 90), 22, 134, 90, 200, 52)
    w, r = W(im), random.Random(135)
    _wave_segments(w, r, 18, 2, 10, (182, 208, 238, 52), (255, 255, 255, 84), 6, 2)
    speckle(w, [(255, 255, 255), (206, 226, 246)], 2600, 136, 1, 2.4, alpha=(120, 255))
    for _ in range(170):  # brilho / sparkle
        sparkle(w, r.uniform(0, S), r.uniform(0, S), r.uniform(4, 9),
                (255, 255, 255, r.randint(160, 255)))
    finish(im, 'neve.png', 131, 6)


def _facets(w, r, n, colors, rmin, rmax, alpha, outline=None):
    for _ in range(n):
        x, y = r.uniform(0, S), r.uniform(0, S)
        rad = r.uniform(rmin, rmax)
        nv = r.randint(5, 7)
        a0 = r.uniform(0, 6.28)
        pts = [(x + math.cos(a0 + 6.283 * i / nv) * rad * r.uniform(0.55, 1.0),
                y + math.sin(a0 + 6.283 * i / nv) * rad * r.uniform(0.55, 1.0))
               for i in range(nv)]
        w.polygon(pts, fill=pick(r, colors) + (alpha,),
                  outline=outline, width=2 if outline else 1)


def pedra():
    im = base([(0.0, (88, 90, 96)), (0.5, (128, 130, 136)), (1.0, (172, 174, 178))],
              141, 1.22, patch_stops=[(0.0, (94, 92, 88)), (0.5, (134, 130, 124)),
                                      (1.0, (176, 170, 160))], patch_seed=142)
    w, r = W(im), random.Random(143)
    _facets(w, r, 85, [(110, 112, 118), (142, 144, 148), (96, 98, 104), (156, 154, 150)],
            70, 175, 58, outline=(72, 74, 80, 90))
    blotches(im, (58, 60, 66, 44), 16, 144, 90, 200, 46)
    blotches(im, (220, 224, 230, 36), 14, 145, 80, 180, 46)
    w = W(im)
    for _ in range(12):
        x, y = r.uniform(0, S), r.uniform(0, S)
        crack(w, r, x, y, r.randint(8, 18), 26, r.uniform(0, 6.28),
              (52, 54, 60, 185), 2)
    for _ in range(42):  # liquen
        x, y = r.uniform(0, S), r.uniform(0, S)
        for _ in range(r.randint(4, 9)):
            px, py = x + r.uniform(-16, 16), y + r.uniform(-12, 12)
            rad = r.uniform(2.5, 6)
            w.ellipse([px - rad, py - rad, px + rad, py + rad],
                      fill=pick(r, [(128, 148, 104), (156, 166, 118)]) + (150,))
    speckle(w, [(56, 58, 66), (176, 178, 184), (104, 102, 98)], 5000, 146, 1, 2.8)
    finish(im, 'pedra.png', 141, 12)


def lama():
    im = base([(0.0, (52, 44, 30)), (0.5, (84, 72, 46)), (1.0, (116, 100, 64))],
              151, 1.3, patch_stops=[(0.0, (44, 48, 32)), (0.5, (72, 78, 48)),
                                     (1.0, (104, 108, 66))], patch_seed=152)
    blotches(im, (30, 26, 18, 80), 20, 153, 90, 210, 46)
    blotches(im, (190, 200, 180, 30), 14, 154, 80, 180, 46)  # brilho umido
    w, r = W(im), random.Random(155)
    for _ in range(700):
        x, y, rad = r.uniform(0, S), r.uniform(0, S), r.uniform(5, 17)
        w.ellipse([x - rad, y - rad * 0.65, x + rad, y + rad * 0.65],
                  fill=pick(r, [(64, 54, 36), (96, 82, 52), (48, 42, 28)]) + (190,))
    for _ in range(14):  # pocas brilhantes de formato irregular
        x, y = r.uniform(0, S), r.uniform(0, S)
        rx, ry = r.uniform(48, 118), r.uniform(22, 50)
        blob = [(x + math.cos(a) * rx * r.uniform(0.72, 1.05),
                 y + math.sin(a) * ry * r.uniform(0.72, 1.05))
                for a in [i * 6.283 / 11 for i in range(11)]]
        w.polygon([(px, py + 5) for px, py in blob], fill=(34, 28, 18, 190))
        w.polygon(blob, fill=(50, 64, 64, 255))
        w.polygon([(x + (px - x) * 0.68, y + (py - y) * 0.62 - 3) for px, py in blob],
                  fill=(78, 98, 98, 165))
        w.arc([x - rx * 0.8, y - ry * 0.85, x + rx * 0.8, y + ry * 0.7], 195, 320,
              width=3, fill=(204, 222, 224, 110))
        sx = x + r.uniform(-rx * 0.4, rx * 0.1)
        w.line([(sx, y - ry * 0.28), (sx + rx * 0.34, y - ry * 0.4)], width=3,
               fill=(238, 248, 248, 175))
        for _ in range(r.randint(2, 6)):  # bolhas
            px, py = x + r.uniform(-rx, rx) * 0.8, y + r.uniform(-ry, ry) * 0.8
            rad = r.uniform(2, 5)
            w.ellipse([px - rad, py - rad, px + rad, py + rad],
                      outline=(220, 236, 236, 170), width=2)
    for _ in range(46):
        x, y, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, 6.28)
        ln = r.uniform(30, 90)
        w.line([(x, y), (x + math.cos(a) * ln, y + math.sin(a) * ln)], width=3,
               fill=(58, 44, 28, 220))
    speckle(w, [(40, 34, 22), (140, 124, 84), (90, 96, 60)], 3800, 156, 1, 2.8)
    finish(im, 'lama.png', 151, 10)


def obsidiana():
    im = base([(0.0, (12, 10, 18)), (0.5, (34, 28, 48)), (1.0, (66, 54, 88))],
              161, 1.35)
    blotches(im, (90, 60, 140, 44), 14, 162, 90, 200, 50)
    w, r = W(im), random.Random(163)
    _facets(w, r, 70, [(26, 22, 38), (48, 40, 68), (18, 16, 28), (62, 52, 86)],
            60, 160, 110, outline=(110, 92, 150, 90))
    for _ in range(18):  # reflexos vitreos
        x, y, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, 6.28)
        ln, wd = r.uniform(60, 160), r.uniform(2, 6)
        ux, uy, vx, vy = math.cos(a), math.sin(a), -math.sin(a), math.cos(a)
        w.polygon([(x, y), (x + ux * ln, y + uy * ln),
                   (x + ux * ln + vx * wd, y + uy * ln + vy * wd),
                   (x + vx * wd, y + vy * wd)], fill=(196, 178, 240, 26))
    for _ in range(8):  # veios de lava
        x, y, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, 6.28)
        seed = r.randrange(10 ** 6)
        for width, col in ((11, (120, 26, 10, 160)), (6, (238, 92, 24, 230)),
                           (2, (255, 206, 92, 255))):
            crack(w, random.Random(seed), x, y, 15, 30, a, col, width)
    speckle(w, [(255, 130, 50), (150, 126, 200), (20, 18, 30)], 1600, 164, 1, 2.6)
    finish(im, 'obsidiana.png', 161, 8)


def cristal():
    im = base([(0.0, (44, 30, 92)), (0.5, (92, 66, 168)), (1.0, (150, 122, 226))],
              171, 1.3, patch_stops=[(0.0, (24, 52, 110)), (0.5, (52, 110, 188)),
                                     (1.0, (110, 196, 236))], patch_seed=172)
    blotches(im, (90, 200, 255, 52), 14, 173, 90, 200, 50)
    blotches(im, (190, 140, 255, 48), 14, 174, 90, 200, 50)
    w, r = W(im), random.Random(175)
    for _ in range(150):  # facetas triangulares
        x, y = r.uniform(0, S), r.uniform(0, S)
        rad = r.uniform(36, 110)
        a0 = r.uniform(0, 6.28)
        pts = [(x + math.cos(a0 + 2.094 * i) * rad * r.uniform(0.6, 1.1),
                y + math.sin(a0 + 2.094 * i) * rad * r.uniform(0.6, 1.1))
               for i in range(3)]
        w.polygon(pts, fill=pick(r, [(122, 92, 214), (70, 160, 226), (168, 140, 250),
                                     (52, 64, 150), (196, 226, 255)]) + (105,),
                  outline=(224, 236, 255, 110), width=2)
    for _ in range(42):  # lascas de cristal (losangos facetados)
        x, y, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, 6.28)
        ln, wd = r.uniform(70, 170), r.uniform(16, 38)
        ux, uy, vx, vy = math.cos(a), math.sin(a), -math.sin(a), math.cos(a)
        tip = (x + ux * ln / 2, y + uy * ln / 2)
        bas = (x - ux * ln / 2, y - uy * ln / 2)
        s1 = (x + vx * wd / 2, y + vy * wd / 2)
        s2 = (x - vx * wd / 2, y - vy * wd / 2)
        c_light = pick(r, [(178, 226, 255), (206, 186, 255), (150, 240, 250)])
        c_dark = pick(r, [(84, 58, 170), (40, 90, 180), (110, 72, 200)])
        w.polygon([tip, s1, bas], fill=c_light + (235,))
        w.polygon([tip, bas, s2], fill=c_dark + (235,))
        w.line([tip, bas], width=2, fill=(255, 255, 255, 220))
        w.polygon([tip, s1, bas, s2], outline=(240, 248, 255, 200), width=2)
    for _ in range(130):
        sparkle(w, r.uniform(0, S), r.uniform(0, S), r.uniform(4, 11),
                (255, 255, 255, r.randint(150, 255)))
    speckle(w, [(210, 240, 255), (170, 150, 255)], 1200, 176, 1, 2.4)
    finish(im, 'cristal.png', 171, 7)


def folhas_ambar():
    im = base([(0.0, (74, 46, 24)), (0.5, (116, 74, 36)), (1.0, (156, 104, 50))],
              181, 1.3)
    blotches(im, (44, 28, 16, 80), 18, 182, 90, 200, 46)
    w, r = W(im), random.Random(183)
    dark = [(128, 72, 30), (150, 88, 34), (104, 58, 28)]
    bright = [(222, 150, 52), (240, 182, 76), (206, 110, 44), (188, 76, 40),
              (250, 206, 110)]
    for _ in range(1300):
        leaf(w, r.uniform(0, S), r.uniform(0, S), r.uniform(30, 58),
             r.uniform(18, 34), r.uniform(0, 6.28), pick(r, dark) + (255,))
    blotches(im, (50, 30, 16, 55), 16, 184, 90, 200, 46)
    w = W(im)
    for _ in range(1250):
        x, y = r.uniform(0, S), r.uniform(0, S)
        c = pick(r, bright)
        leaf(w, x, y, r.uniform(26, 52), r.uniform(16, 32), r.uniform(0, 6.28),
             c + (255,), rib=tuple(clamp(v * 0.62) for v in c) + (200,))
    for _ in range(70):  # gravetos e bolotas
        x, y, a = r.uniform(0, S), r.uniform(0, S), r.uniform(0, 6.28)
        ln = r.uniform(36, 110)
        w.line([(x, y), (x + math.cos(a) * ln, y + math.sin(a) * ln)], width=3,
               fill=(70, 46, 26, 230))
    for _ in range(90):
        x, y, rad = r.uniform(0, S), r.uniform(0, S), r.uniform(4, 8)
        w.ellipse([x - rad, y - rad, x + rad, y + rad], fill=(146, 102, 54, 255))
        w.arc([x - rad, y - rad, x + rad, y + rad], 180, 360, width=3,
              fill=(92, 60, 32, 255))
    finish(im, 'folhas_ambar.png', 181, 9)


# ------------------------------------------------------------------ folhagem
def folhagem(name, base_stops, dark, mid, light, seed, extra=None):
    im = base(base_stops, seed, 1.3)
    w, r = W(im), random.Random(seed + 1)
    for _ in range(1650):
        ln = r.uniform(56, 98)
        leaf(w, r.uniform(0, S), r.uniform(0, S), ln, ln * r.uniform(0.38, 0.5),
             r.uniform(0, 6.28), pick(r, dark) + (255,))
    blotches(im, (10, 24, 12, 62), 20, seed + 2, 90, 210, 48)
    w = W(im)
    for _ in range(1550):
        ln = r.uniform(46, 80)
        leaf(w, r.uniform(0, S), r.uniform(0, S), ln, ln * r.uniform(0.38, 0.5),
             r.uniform(0, 6.28), pick(r, mid) + (255,))
    blotches(im, (255, 246, 200, 30), 16, seed + 3, 90, 200, 50)
    w = W(im)
    for _ in range(1050):
        ln = r.uniform(36, 66)
        c = pick(r, light)
        leaf(w, r.uniform(0, S), r.uniform(0, S), ln, ln * r.uniform(0.38, 0.5),
             r.uniform(0, 6.28), c + (255,),
             rib=tuple(clamp(v * 0.66) for v in c) + (190,))
    if extra:
        extra(w, r)
    finish(im, name, seed, 8)


def _extra_verde(w, r):
    for _ in range(60):
        x, y = r.uniform(0, S), r.uniform(0, S)
        w.ellipse([x - 4, y - 4, x + 4, y + 4],
                  fill=r.choice([(250, 250, 240), (252, 220, 110)]) + (255,))


def _extra_ambar(w, r):
    for _ in range(46):  # cachos de frutinhas
        x, y = r.uniform(0, S), r.uniform(0, S)
        for _ in range(r.randint(3, 6)):
            px, py = x + r.uniform(-12, 12), y + r.uniform(-12, 12)
            w.ellipse([px - 5, py - 5, px + 5, py + 5], fill=(186, 44, 38, 255))
            w.ellipse([px - 2, py - 3, px + 1, py], fill=(255, 190, 170, 220))


def _extra_neve(w, r):
    for _ in range(205):  # neve acumulada sobre as folhas
        x, y = r.uniform(0, S), r.uniform(0, S)
        rx, ry = r.uniform(8, 24), r.uniform(4, 10)
        w.ellipse([x - rx, y - ry, x + rx, y + ry], fill=(246, 250, 253, 208))
        w.arc([x - rx, y - ry, x + rx, y + ry], 180, 340, width=2,
              fill=(196, 220, 242, 200))
    for _ in range(70):
        sparkle(w, r.uniform(0, S), r.uniform(0, S), r.uniform(3, 7),
                (255, 255, 255, 220))


def _extra_pantano(w, r):
    for _ in range(120):  # musgo pendurado
        x, y = r.uniform(0, S), r.uniform(0, S)
        ln = r.uniform(50, 140)
        pts = [(x + math.sin(t * 0.09 + x) * 6, y + t) for t in range(0, int(ln), 16)]
        w.line(pts, width=3, fill=pick(r, [(122, 142, 92), (96, 120, 76)]) + (170,))
    for _ in range(50):
        x, y = r.uniform(0, S), r.uniform(0, S)
        w.ellipse([x - 5, y - 5, x + 5, y + 5], fill=(206, 196, 120, 230))


# ------------------------------------------------------------- casca e blocos
def casca():
    im = base([(0.0, (62, 42, 26)), (0.5, (100, 70, 44)), (1.0, (142, 104, 68))],
              201, 1.3)
    w, r = W(im), random.Random(202)
    cols, rows = 14, 7
    pw, ph = S / cols, S / rows + 34
    plates = [(112, 80, 50), (92, 62, 38), (130, 94, 60), (80, 54, 34)]
    col_off = [r.uniform(0, S / rows) for _ in range(cols + 2)]
    for row in range(-2, rows + 2):
        for col in range(-1, cols + 1):
            x = col * pw + r.uniform(-7, 7)
            y = row * (S / rows) + col_off[col + 1] + r.uniform(-9, 9)
            c = pick(r, plates)
            w.rounded_rectangle([x + 4, y, x + pw - 4, y + ph], radius=18,
                                fill=c + (255,), outline=(44, 30, 18, 175), width=3)
            w.line([(x + 11, y + 12), (x + 9, y + ph - 14)], width=4,
                   fill=(196, 152, 104, 130))
            for _ in range(8):  # fibras verticais na placa
                gx = x + r.uniform(12, pw - 12)
                w.line([(gx, y + 10), (gx + r.uniform(-5, 5), y + ph - 12)], width=2,
                       fill=(56, 38, 22, 140))
    for col in range(cols + 1):  # sulcos profundos ondulados entre colunas
        x0 = col * pw
        phase = r.uniform(0, 6.28)
        pts = [(x0 + math.sin(2 * math.pi * 3 * y / S + phase) * 6, y)
               for y in range(0, S + 1, 32)]
        w.line(pts, width=7, fill=(34, 22, 14, 220))
        w.line([(px + 7, py) for px, py in pts], width=3, fill=(206, 164, 112, 110))
    for _ in range(46):  # rachaduras horizontais
        x, y = r.uniform(0, S), r.uniform(0, S)
        ln = r.uniform(22, 62)
        w.line([(x, y), (x + ln * 0.5, y + r.uniform(-4, 4)), (x + ln, y)], width=3,
               fill=(38, 25, 15, 200))
    blotches(im, (74, 116, 58, 52), 16, 203, 60, 150, 40)  # musgo
    speckle(w, [(160, 120, 78), (48, 32, 20)], 3200, 204, 1, 2.6)
    finish(im, 'casca.png', 201, 11)


def blocos(name, mortar_stops, colors, seed, cols, rows, gap=12, extra=None,
           speckle_colors=None):
    im = base(mortar_stops, seed, 1.2)
    w, r = W(im), random.Random(seed + 1)
    bw, bh = S / cols, S / rows
    for row in range(rows):
        off = bw / 2 if row % 2 else 0
        for col in range(-1, cols + 1):
            x, y = col * bw + off, row * bh
            c = pick(r, colors, 10)
            box = [x + gap / 2, y + gap / 2, x + bw - gap / 2, y + bh - gap / 2]
            w.rectangle([box[0] + 3, box[1] + 5, box[2] + 3, box[3] + 5],
                        fill=(0, 0, 0, 70))  # sombra na argamassa
            w.rectangle(box, fill=c + (255,))
            light = tuple(clamp(v * 1.28 + 14) for v in c) + (200,)
            dark = tuple(clamp(v * 0.6) for v in c) + (210,)
            w.line([(box[0], box[1] + 2), (box[2], box[1] + 2)], width=4, fill=light)
            w.line([(box[0] + 2, box[1]), (box[0] + 2, box[3])], width=4, fill=light)
            w.line([(box[0], box[3] - 2), (box[2], box[3] - 2)], width=5, fill=dark)
            w.line([(box[2] - 2, box[1]), (box[2] - 2, box[3])], width=4, fill=dark)
            if extra:
                extra(w, r, box, c)
    if speckle_colors:
        speckle(w, speckle_colors, 4200, seed + 2, 1, 2.4, alpha=(60, 150))
    finish(im, name, seed, 10)
    return im


def _extra_tijolo(w, r, box, c):
    for _ in range(34):  # poros e desgaste
        px = r.uniform(box[0] + 6, box[2] - 6)
        py = r.uniform(box[1] + 6, box[3] - 6)
        rad = r.uniform(1, 3.2)
        col = (90, 42, 30) if r.random() < 0.6 else (214, 138, 104)
        w.ellipse([px - rad, py - rad, px + rad, py + rad], fill=col + (150,))
    if r.random() < 0.3:  # lasca mostrando a argamassa
        cx = r.choice((box[0], box[2]))
        cy = r.choice((box[1], box[3]))
        s = r.uniform(10, 24)
        w.polygon([(cx, cy), (cx + (s if cx == box[0] else -s), cy),
                   (cx, cy + (s if cy == box[1] else -s))],
                  fill=(202, 184, 164, 255))
    if r.random() < 0.16:
        crack(w, r, r.uniform(box[0], box[2]), box[1] + 4, 5, 13,
              1.57 + r.uniform(-0.4, 0.4), (70, 34, 24, 190), 2, branch=False)


def _extra_gelo(w, r, box, c):
    for _ in range(3):  # manchas de geada
        px = r.uniform(box[0] + 20, box[2] - 20)
        py = r.uniform(box[1] + 16, box[3] - 16)
        rx, ry = r.uniform(30, 78), r.uniform(7, 17)
        w.ellipse([px - rx, py - ry, px + rx, py + ry], fill=(240, 248, 253, 30))
    for _ in range(2):
        crack(w, r, r.uniform(box[0], box[2]), r.uniform(box[1], box[3]),
              r.randint(5, 9), 20, r.uniform(0, 6.28), (238, 250, 255, 200), 2)
    for _ in range(16):  # bolhas presas no gelo
        px = r.uniform(box[0] + 8, box[2] - 8)
        py = r.uniform(box[1] + 8, box[3] - 8)
        rad = r.uniform(1.5, 4)
        w.ellipse([px - rad, py - rad, px + rad, py + rad],
                  fill=(246, 252, 255, 190))
    w.line([(box[0], box[1] + 3), (box[2], box[1] + 3)], width=7,
           fill=(252, 253, 255, 235))  # neve no topo do bloco


def _extra_arenito(w, r, box, c):
    for i in range(3):  # estratos sedimentares
        y = box[1] + (box[3] - box[1]) * (0.28 + 0.24 * i) + r.uniform(-5, 5)
        phase = r.uniform(0, 6.28)
        pts = [(x, y + math.sin(2 * math.pi * 2 * x / S + phase) * 4)
               for x in range(int(box[0]) + 4, int(box[2]) - 2, 28)]
        if len(pts) > 1:
            w.line(pts, width=3, fill=(164, 124, 76, 150))
            w.line([(px, py + 4) for px, py in pts], width=2,
                   fill=(244, 222, 178, 130))
    for _ in range(22):  # erosao / poros
        px = r.uniform(box[0] + 6, box[2] - 6)
        py = r.uniform(box[1] + 6, box[3] - 6)
        rad = r.uniform(1, 3.6)
        w.ellipse([px - rad, py - rad, px + rad, py + rad],
                  fill=(150, 112, 68, 140))


def paralelepipedo():
    im = base([(0.0, (62, 62, 62)), (0.5, (88, 88, 86)), (1.0, (112, 110, 104))],
              241, 1.25)
    w, r = W(im), random.Random(242)
    n = 7
    cell = S / n
    stones = [(138, 138, 142), (118, 120, 128), (154, 150, 142), (128, 126, 120),
              (144, 140, 134)]
    for row in range(n):
        for col in range(-1, n + 1):
            cx = col * cell + cell / 2 + (cell / 2 if row % 2 else 0) + r.uniform(-13, 13)
            cy = row * cell + cell / 2 + r.uniform(-12, 12)
            rx = cell / 2 - r.uniform(5, 14)
            ry = cell / 2 - r.uniform(7, 17)
            c = pick(r, stones, 12)
            rad_c = r.uniform(28, 50)
            w.rounded_rectangle([cx - rx + 4, cy - ry + 8, cx + rx + 4, cy + ry + 8],
                                radius=rad_c, fill=(16, 16, 18, 150))
            w.rounded_rectangle([cx - rx, cy - ry, cx + rx, cy + ry], radius=rad_c,
                                fill=c + (255,),
                                outline=tuple(clamp(v * 0.55) for v in c) + (255,),
                                width=3)
            w.arc([cx - rx + 7, cy - ry + 7, cx + rx - 7, cy + ry - 7], 195, 320,
                  width=6, fill=(236, 236, 230, 95))  # luz no topo da pedra
            w.arc([cx - rx + 6, cy - ry + 6, cx + rx - 6, cy + ry - 6], 25, 155,
                  width=6, fill=(44, 44, 48, 130))
            for _ in range(20):
                px = cx + r.uniform(-rx, rx) * 0.82
                py = cy + r.uniform(-ry, ry) * 0.82
                rad = r.uniform(1, 3)
                col = (86, 86, 90) if r.random() < 0.55 else (196, 194, 188)
                w.ellipse([px - rad, py - rad, px + rad, py + rad], fill=col + (140,))
    for _ in range(260):  # musgo nas juntas
        x, y = r.uniform(0, S), r.uniform(0, S)
        rad = r.uniform(2, 6)
        w.ellipse([x - rad, y - rad, x + rad, y + rad],
                  fill=pick(r, [(84, 116, 62), (104, 134, 74)]) + (170,))
    finish(im, 'paralelepipedo.png', 241, 10)


# ------------------------------------------------------------------- madeira
def madeira(name, stops, plank_colors, grain_dark, grain_light, seed):
    im = base(stops, seed, 1.25)
    w, r = W(im), random.Random(seed + 1)
    planks, pw = 8, S / 8
    for p in range(planks):
        w.rectangle([p * pw, 0, (p + 1) * pw, S],
                    fill=pick(r, plank_colors, 10) + (120,))
    for p in range(planks):
        for _ in range(26):  # veios ondulados (periodo divide S: tileavel)
            x0 = p * pw + r.uniform(10, pw - 10)
            phase, amp = r.uniform(0, 6.28), r.uniform(2, 6)
            k = r.choice((2, 3))
            pts = [(x0 + math.sin(2 * math.pi * k * y / S + phase) * amp, y)
                   for y in range(0, S + 1, 64)]
            dark = r.random() < 0.68
            w.line(pts, width=r.choice((2, 2, 3)),
                   fill=(grain_dark if dark else grain_light) + (r.randint(90, 170),))
    for _ in range(7):  # nos
        cx = r.randrange(planks) * pw + r.uniform(34, pw - 34)
        cy = r.uniform(90, S - 90)
        for rad in (26, 19, 13, 8):
            w.ellipse([cx - rad, cy - rad * 1.35, cx + rad, cy + rad * 1.35],
                      outline=grain_dark + (200,), width=3)
        w.ellipse([cx - 5, cy - 7, cx + 5, cy + 7], fill=grain_dark + (255,))
    for p in range(planks + 1):  # juntas entre tabuas
        x = p * pw
        w.line([(x, 0), (x, S)], width=6, fill=(30, 19, 11, 235))
        w.line([(x + 5, 0), (x + 5, S)], width=2, fill=(232, 196, 148, 90))
    for p in range(planks):  # pregos
        for y in (46, S - 46):
            x = p * pw + pw / 2
            w.ellipse([x - 5, y - 5, x + 5, y + 5], fill=(52, 50, 54, 255))
            w.ellipse([x - 2, y - 3, x + 1, y], fill=(210, 212, 218, 220))
    speckle(w, [grain_dark, grain_light], 2600, seed + 2, 1, 2.2, alpha=(50, 130))
    finish(im, name, seed, 10)


# --------------------------------------------------------------------- telha
def telha(name, shadow_stops, colors, seed):
    im = base(shadow_stops, seed, 1.2)
    w, r = W(im), random.Random(seed + 1)
    rows, cols = 12, 8
    step, tw = S / rows, S / cols
    tile_h = step + 46
    # de baixo para cima: a fileira de cima sobrepoe a de baixo (com wrap)
    for row in range(rows, -2, -1):
        y = row * step
        off = tw / 2 if row % 2 else 0
        for col in range(-1, cols + 1):
            x = col * tw + off
            c = pick(r, colors, 15)
            box = [x + 3, y, x + tw - 3, y + tile_h]
            w.rounded_rectangle([box[0], box[1] + 13, box[2], box[3] + 13],
                                radius=36, fill=(18, 12, 10, 130))  # sombra
            w.rounded_rectangle(box, radius=36, fill=c + (255,),
                                outline=tuple(clamp(v * 0.52) for v in c) + (255,),
                                width=4)
            # canal da telha: bordas escuras e brilho central
            w.line([(x + tw * 0.16, y + 8), (x + tw * 0.16, y + tile_h - 26)],
                   width=7, fill=tuple(clamp(v * 0.62) for v in c) + (170,))
            w.line([(x + tw * 0.84, y + 8), (x + tw * 0.84, y + tile_h - 26)],
                   width=7, fill=tuple(clamp(v * 0.62) for v in c) + (170,))
            w.line([(x + tw * 0.5, y + 6), (x + tw * 0.5, y + tile_h - 20)],
                   width=11, fill=tuple(clamp(v * 1.3 + 16) for v in c) + (105,))
            w.arc([box[0] + 5, box[3] - 62, box[2] - 5, box[3] - 4], 15, 165,
                  width=5, fill=tuple(clamp(v * 1.32 + 18) for v in c) + (190,))
            for _ in range(9):
                px = r.uniform(box[0] + 8, box[2] - 8)
                py = r.uniform(y + step * 0.55, box[3] - 12)
                rad = r.uniform(1, 3)
                w.ellipse([px - rad, py - rad, px + rad, py + rad],
                          fill=tuple(clamp(v * 0.66) for v in c) + (150,))
    finish(im, name, seed, 9)


# ---------------------------------------------------------------------- agua
def agua():
    im = base([(0.0, (10, 78, 128)), (0.5, (18, 132, 168)), (1.0, (58, 188, 198))],
              301, 1.25, patch_stops=[(0.0, (8, 58, 108)), (0.5, (14, 104, 152)),
                                      (1.0, (40, 158, 184))], patch_seed=302)
    blotches(im, (150, 232, 240, 44), 18, 303, 90, 200, 48)
    blotches(im, (6, 44, 92, 60), 16, 304, 90, 200, 48)
    w, r = W(im), random.Random(305)
    _wave_segments(w, r, 30, 4, 7, (8, 62, 108, 105), (196, 244, 250, 135), 6, 3)
    _wave_segments(w, r, 30, 6, 5, (12, 84, 132, 90), (230, 252, 255, 130), 4, 3)
    for _ in range(60):  # espuma agrupada
        x, y = r.uniform(0, S), r.uniform(0, S)
        for _ in range(r.randint(4, 10)):
            px, py = x + r.uniform(-34, 34), y + r.uniform(-9, 9)
            rad = r.uniform(1.6, 4.6)
            w.ellipse([px - rad, py - rad * 0.7, px + rad, py + rad * 0.7],
                      fill=(244, 253, 255, r.randint(110, 230)))
    for _ in range(120):
        sparkle(w, r.uniform(0, S), r.uniform(0, S), r.uniform(3, 8),
                (255, 255, 255, r.randint(130, 240)))
    finish(im, 'agua.png', 301, 7)


# ---------------------------------------------------------------------- icone
def icone():
    n = 1024  # desenha grande e reduz para 512 (antialiasing)
    grad = Image.new('RGB', (1, n))
    stops = [(0.0, (16, 26, 64)), (0.45, (38, 74, 128)), (0.72, (96, 140, 178)),
             (0.88, (238, 168, 104)), (1.0, (250, 196, 128))]
    grad.putdata([tuple(clamp(c) for c in
                        [stops[j][1][k] + (stops[j + 1][1][k] - stops[j][1][k]) *
                         ((i / n - stops[j][0]) / (stops[j + 1][0] - stops[j][0]))
                         for k in range(3)])
                  for i in range(n)
                  for j in [max(0, min(len(stops) - 2,
                                       next((t for t in range(len(stops) - 1)
                                             if stops[t][0] <= i / n <= stops[t + 1][0]),
                                            len(stops) - 2)))]] )
    im = grad.resize((n, n)).convert('RGBA')
    d = ImageDraw.Draw(im, 'RGBA')
    r = random.Random(401)
    for _ in range(150):  # estrelas
        x, y = r.uniform(0, n), r.uniform(0, n * 0.5)
        rad = r.uniform(1, 3)
        d.ellipse([x - rad, y - rad, x + rad, y + rad],
                  fill=(255, 255, 255, r.randint(90, 230)))
    glow = Image.new('RGBA', (n, n), (0, 0, 0, 0))  # lua com brilho
    gd = ImageDraw.Draw(glow)
    gd.ellipse([742, 62, 902, 222], fill=(255, 244, 200, 120))
    im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(46)))
    d = ImageDraw.Draw(im, 'RGBA')
    d.ellipse([782, 102, 862, 182], fill=(252, 246, 220, 255))
    d.ellipse([800, 122, 822, 144], fill=(232, 222, 196, 255))
    d.ellipse([824, 150, 840, 166], fill=(236, 228, 202, 255))
    # montanhas ao fundo com neve
    d.polygon([(0, 640), (190, 360), (360, 640)], fill=(64, 84, 128, 255))
    d.polygon([(600, 640), (830, 330), (1024, 640)], fill=(56, 76, 118, 255))
    d.polygon([(190, 360), (238, 432), (212, 448), (190, 424), (166, 450), (142, 430)],
              fill=(240, 246, 252, 255))
    d.polygon([(830, 330), (882, 408), (852, 426), (830, 400), (806, 428), (780, 404)],
              fill=(240, 246, 252, 255))
    d.polygon([(120, 680), (420, 430), (700, 680)], fill=(48, 92, 84, 255))
    # colina e caminho
    d.ellipse([-220, 640, 1244, 1180], fill=(40, 104, 58, 255))
    d.ellipse([-220, 700, 1244, 1220], fill=(52, 126, 66, 255))
    d.polygon([(486, 1024), (512, 800), (548, 800), (600, 1024)],
              fill=(216, 192, 146, 255))
    # castelo
    stone, stone_d = (176, 182, 196, 255), (128, 136, 154, 255)
    roof = (146, 52, 66, 255)
    d.rectangle([392, 560, 632, 812], fill=stone)               # muralha central
    for x in range(392, 632, 40):
        d.rectangle([x, 532, x + 24, 566], fill=stone)
    for tx in (330, 626):                                        # torres
        d.rectangle([tx, 470, tx + 68, 812], fill=stone)
        d.rectangle([tx + 48, 470, tx + 68, 812], fill=stone_d)
        d.polygon([(tx - 14, 478), (tx + 34, 372), (tx + 82, 478)], fill=roof)
        d.polygon([(tx + 34, 372), (tx + 82, 478), (tx + 34, 478)],
                  fill=(116, 40, 54, 255))
        d.line([(tx + 34, 372), (tx + 34, 330)], width=5, fill=(60, 44, 30, 255))
        d.polygon([(tx + 34, 330), (tx + 74, 342), (tx + 34, 356)],
                  fill=(238, 178, 64, 255))
    d.rectangle([452, 452, 572, 812], fill=stone)                # torreao
    d.rectangle([536, 452, 572, 812], fill=stone_d)
    d.polygon([(430, 462), (512, 322), (594, 462)], fill=roof)
    d.polygon([(512, 322), (594, 462), (512, 462)], fill=(116, 40, 54, 255))
    for bx in range(404, 624, 44):                               # fiadas de pedra
        for by in range(600, 800, 44):
            d.line([(bx, by), (bx + 30, by)], width=3, fill=(140, 148, 166, 160))
    d.pieslice([472, 676, 552, 780], 180, 360, fill=(52, 36, 28, 255))  # portao
    d.rectangle([472, 726, 552, 812], fill=(52, 36, 28, 255))
    d.line([(512, 690), (512, 812)], width=4, fill=(30, 20, 14, 255))
    for wx, wy in ((356, 540), (652, 540), (496, 520), (496, 606),
                   (424, 640), (576, 640)):                      # janelas acesas
        d.rounded_rectangle([wx, wy, wx + 24, wy + 40], radius=11,
                            fill=(255, 206, 96, 255), outline=(90, 64, 30, 255),
                            width=3)
    # cristal flutuante sobre o castelo, com brilho
    glow = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([412, 92, 612, 292], fill=(120, 220, 255, 150))
    im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(42)))
    d = ImageDraw.Draw(im, 'RGBA')
    d.polygon([(512, 96), (566, 196), (512, 288)], fill=(168, 232, 255, 255))
    d.polygon([(512, 96), (512, 288), (458, 196)], fill=(96, 168, 240, 255))
    d.polygon([(512, 96), (540, 196), (512, 288)], fill=(216, 248, 255, 255))
    d.polygon([(512, 96), (566, 196), (512, 288), (458, 196)],
              outline=(240, 252, 255, 255), width=4)
    for _ in range(26):
        x, y = 512 + r.uniform(-150, 150), 192 + r.uniform(-130, 130)
        rad = r.uniform(3, 8)
        d.line([(x - rad, y), (x + rad, y)], width=2, fill=(255, 255, 255, 220))
        d.line([(x, y - rad), (x, y + rad)], width=2, fill=(255, 255, 255, 220))
    for tx, ty, th in ((150, 880, 150), (228, 916, 112), (796, 892, 140),
                       (874, 926, 104), (96, 940, 96), (936, 950, 88)):  # pinheiros
        d.rectangle([tx - 7, ty - 26, tx + 7, ty], fill=(74, 50, 30, 255))
        for i in range(3):
            wdt = th * (0.42 - 0.1 * i)
            top = ty - th * (0.34 + 0.3 * i)
            d.polygon([(tx - wdt, top + th * 0.36), (tx, top), (tx + wdt, top + th * 0.36)],
                      fill=(28, 84, 50, 255))
    # vinheta suave
    vig = Image.new('L', (n, n), 0)
    ImageDraw.Draw(vig).ellipse([-160, -160, n + 160, n + 160], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(120))
    dark = Image.new('RGBA', (n, n), (8, 10, 26, 120))
    im = Image.composite(im, Image.alpha_composite(im, dark), vig)
    im.convert('RGB').resize((512, 512), Image.LANCZOS).save(ICON_PATH)
    print('icon.png')


def main():
    grama()
    terra()
    areia()
    neve()
    pedra()
    lama()
    obsidiana()
    cristal()
    folhas_ambar()
    folhagem('folhagem_verde.png',
             [(0.0, (26, 62, 28)), (0.5, (48, 104, 40)), (1.0, (84, 148, 56))],
             [(30, 76, 30), (40, 94, 36), (24, 62, 28)],
             [(62, 132, 48), (80, 152, 56), (52, 118, 44)],
             [(120, 188, 76), (152, 212, 96), (98, 170, 68)],
             191, _extra_verde)
    folhagem('folhagem_ambar.png',
             [(0.0, (92, 48, 22)), (0.5, (142, 80, 32)), (1.0, (196, 120, 46))],
             [(140, 74, 30), (120, 60, 28), (158, 88, 34)],
             [(206, 124, 44), (224, 148, 54), (188, 100, 40)],
             [(248, 188, 84), (254, 214, 118), (238, 156, 64), (216, 96, 48)],
             192, _extra_ambar)
    folhagem('folhagem_neve.png',
             [(0.0, (30, 64, 58)), (0.5, (52, 98, 84)), (1.0, (84, 138, 114))],
             [(36, 82, 70), (30, 70, 62), (46, 96, 80)],
             [(66, 124, 104), (80, 142, 116), (56, 110, 94)],
             [(116, 172, 146), (148, 198, 172), (96, 154, 128)],
             193, _extra_neve)
    folhagem('folhagem_pantano.png',
             [(0.0, (34, 52, 34)), (0.5, (58, 82, 50)), (1.0, (88, 114, 66))],
             [(42, 68, 42), (36, 58, 38), (52, 78, 48)],
             [(76, 106, 62), (90, 122, 70), (66, 94, 56)],
             [(128, 154, 92), (156, 176, 110), (108, 136, 80)],
             194, _extra_pantano)
    casca()
    blocos('tijolo_vermelho.png',
           [(0.0, (176, 158, 138)), (0.5, (204, 188, 166)), (1.0, (228, 214, 192))],
           [(168, 78, 56), (152, 64, 46), (184, 94, 64), (138, 56, 42),
            (196, 110, 74)],
           211, cols=6, rows=12, gap=13, extra=_extra_tijolo)
    blocos('pedra_gelo.png',
           [(0.0, (196, 218, 236)), (0.5, (224, 240, 250)), (1.0, (246, 252, 255))],
           [(148, 188, 222), (166, 204, 234), (132, 174, 214), (182, 218, 242)],
           221, cols=4, rows=6, gap=14, extra=_extra_gelo)
    blocos('arenito.png',
           [(0.0, (196, 164, 116)), (0.5, (222, 194, 146)), (1.0, (242, 222, 182))],
           [(214, 176, 118), (200, 160, 104), (228, 192, 134), (190, 150, 96)],
           231, cols=4, rows=6, gap=13, extra=_extra_arenito)
    paralelepipedo()
    madeira('madeira.png',
            [(0.0, (104, 70, 40)), (0.5, (142, 102, 60)), (1.0, (178, 134, 84))],
            [(150, 108, 64), (134, 94, 54), (164, 122, 74)],
            (84, 54, 30), (216, 176, 122), 251)
    madeira('madeira_escura.png',
            [(0.0, (56, 38, 24)), (0.5, (84, 58, 36)), (1.0, (116, 84, 54))],
            [(92, 64, 40), (78, 52, 32), (104, 74, 46)],
            (44, 28, 16), (158, 118, 78), 261)
    telha('telha_vermelha.png',
          [(0.0, (84, 36, 28)), (0.5, (116, 52, 38)), (1.0, (146, 70, 50))],
          [(178, 84, 58), (162, 70, 48), (194, 102, 68), (148, 60, 44)], 271)
    telha('telha_azul.png',
          [(0.0, (30, 42, 72)), (0.5, (44, 60, 98)), (1.0, (62, 82, 128))],
          [(74, 100, 150), (62, 86, 134), (88, 116, 168), (54, 74, 118)], 281)
    telha('telha_dourada.png',
          [(0.0, (110, 76, 30)), (0.5, (146, 104, 42)), (1.0, (180, 134, 58))],
          [(206, 156, 74), (188, 136, 60), (224, 176, 92), (172, 120, 52)], 291)
    agua()
    icone()


if __name__ == '__main__':
    main()
