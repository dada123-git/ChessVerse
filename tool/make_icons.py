"""Erzeugt Logo und App-Symbole von ChessRegent (Web, PWA, Android, Stores).

Zeichen: „Kronen-Turm“ – ein eigener, flacher Art-Déco-Turm mit Krone und
Raute, in einem achteckigen Rahmen. Schwarz + Champagner-Gold, Elfenbein nur
als kleiner Akzent. Keine 3D-Effekte, kein Glanz. Alles aus geraden Formen,
damit es auch in 16 px erkennbar bleibt.

Die Formen stehen unten einmal (Raster 100 × 100) und werden für PNG und SVG
benutzt. Dieselben Koordinaten nutzt die App (lib/core/widgets/brand_mark.dart).

Aufruf im Projektordner:  python tool/make_icons.py
Braucht Pillow (pip install pillow).
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
BLACK = (16, 17, 20, 255)      # #101114
PANEL = (32, 33, 38, 255)      # #202126
GOLD = (212, 180, 119, 255)    # #D4B477
IVORY = (245, 240, 230, 255)   # #F5F0E6
HEX = {BLACK: '#101114', PANEL: '#202126', GOLD: '#D4B477', IVORY: '#F5F0E6'}

# ── Formen (Raster 100 × 100) ─────────────────────────────────────────


def octagon(inset: float):
    a, b = 4 + inset, 96 - inset
    c = 12  # Eckschnitt
    return [(a + c, a), (b - c, a), (b, a + c), (b, b - c), (b - c, b), (a + c, b), (a, b - c), (a, a + c)]


CROWN = [(31, 37), (31, 23), (39.5, 30), (50, 17), (60.5, 30), (69, 23), (69, 37)]
BAND = [(29, 39), (71, 39), (71, 44), (29, 44)]
BODY = [(35, 46), (65, 46), (61.5, 70), (38.5, 70)]
STEP1 = [(33, 72.5), (67, 72.5), (67, 77), (33, 77)]
STEP2 = [(28, 79.5), (72, 79.5), (72, 84), (28, 84)]
GEM = [(50, 51), (55.5, 58), (50, 65), (44.5, 58)]          # ausgeschnitten
TIP = [(50, 9.5), (53, 13.5), (50, 17.5), (47, 13.5)]        # Elfenbein-Akzent
GOLD_SHAPES = [CROWN, BAND, BODY, STEP1, STEP2]


def rays():
    """Feine Art-Déco-Strahlen hinter der Krone (nur große Größen)."""
    out = []
    cx, cy = 50, 44
    for dx in (-30, -20, -10, 10, 20, 30):
        out.append(((cx + dx * 0.55, cy - 16), (cx + dx, 12)))
    return out


# ── Raster ────────────────────────────────────────────────────────────

def draw_mark(size: int, *, background: str = 'octagon', detail=None) -> Image.Image:
    """background: 'octagon' (Rahmen, Rest transparent), 'square' (volle
    Fläche, Stores/Launcher), 'none' (nur Zeichen), 'maskable' (Sicherheitsrand)."""
    if detail is None:
        detail = size >= 96
    s = size * 4
    im = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    scale, off = 1.0, 0.0
    if background == 'maskable':
        scale, off = 0.72, 14.0
    elif background == 'none':
        scale, off = 1.12, -6.0

    def P(pts):
        return [((x * scale + off) * s / 100, (y * scale + off) * s / 100) for x, y in pts]

    def lw(v):
        return max(1, int(v * scale * s / 100))

    if background in ('square', 'maskable'):
        d.rectangle([0, 0, s, s], fill=BLACK)
    if background in ('octagon', 'square', 'maskable'):
        if background == 'octagon':
            d.polygon(P(octagon(0)), fill=BLACK)
        d.polygon(P(octagon(0)), outline=GOLD, width=lw(2.0 if detail else 3.0))
        if detail:
            d.polygon(P(octagon(4)), outline=GOLD, width=lw(0.8))
            for a, b in rays():
                d.line(P([a, b]), fill=GOLD[:3] + (110,), width=lw(0.7))
    for shape in GOLD_SHAPES:
        d.polygon(P(shape), fill=GOLD)
    d.polygon(P(GEM), fill=BLACK if background != 'none' else (0, 0, 0, 0))
    if size >= 48:
        d.polygon(P(TIP), fill=IVORY)
    return im.resize((size, size), Image.LANCZOS)


def _font(px: int) -> ImageFont.FreeTypeFont:
    font = ImageFont.truetype(str(ROOT / 'assets/fonts/PlayfairDisplay.ttf'), px)
    try:
        font.set_variation_by_axes([700])
    except Exception:
        pass
    return font


def wordmark(height: int, text: str = 'CHESSREGENT', color=GOLD, tracking: float = 0.22) -> Image.Image:
    font = _font(int(height * 0.8))
    widths = [font.getlength(ch) for ch in text]
    gap = height * tracking
    w = int(sum(widths) + gap * (len(text) - 1)) + 4
    im = Image.new('RGBA', (w, height), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x = 0.0
    for ch, cw in zip(text, widths):
        d.text((x, height * 0.02), ch, font=font, fill=color)
        x += cw + gap
    return im


def horizontal_logo(height: int, bg=None) -> Image.Image:
    mark = draw_mark(height, background='octagon')
    wm = wordmark(int(height * 0.36))
    pad = int(height * 0.24)
    w = height + pad + wm.width + int(height * 0.1)
    im = Image.new('RGBA', (w, height), bg or (0, 0, 0, 0))
    im.alpha_composite(mark, (0, 0))
    top = (height - wm.height) // 2 - int(height * 0.04)
    im.alpha_composite(wm, (height + pad, top))
    d = ImageDraw.Draw(im)
    y = top + wm.height + int(height * 0.07)
    d.line([(height + pad, y), (height + pad + wm.width - 4, y)], fill=GOLD, width=max(1, height // 100))
    return im


def feature_graphic() -> Image.Image:
    """Play Store Feature-Grafik 1024 × 500."""
    im = Image.new('RGBA', (1024, 500), BLACK)
    layer = Image.new('RGBA', (1024, 500), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for i in range(19):
        a = math.pi + i * math.pi / 18
        d.line([(512, 560), (512 + math.cos(a) * 900, 560 + math.sin(a) * 900)], fill=(212, 180, 119, 24), width=2)
    for k in range(1, 5):
        r = 150 * k
        d.arc([512 - r, 560 - r, 512 + r, 560 + r], 180, 360, fill=(212, 180, 119, 44), width=2)
    im.alpha_composite(layer)
    logo = horizontal_logo(190)
    im.alpha_composite(logo, ((1024 - logo.width) // 2, 118))
    d = ImageDraw.Draw(im)
    font = _font(30)
    t = 'Schach mit Stil · Chess with style'
    tw = d.textlength(t, font=font)
    d.text(((1024 - tw) / 2, 352), t, font=font, fill=IVORY[:3] + (215,))
    return im.convert('RGB')


# ── SVG ───────────────────────────────────────────────────────────────

def svg_mark() -> str:
    def pts(p):
        return ' '.join(f'{x:g},{y:g}' for x, y in p)
    rays_svg = '\n'.join(
        f'  <line x1="{a[0]:g}" y1="{a[1]:g}" x2="{b[0]:g}" y2="{b[1]:g}" '
        f'stroke="{HEX[GOLD]}" stroke-opacity="0.43" stroke-width="0.7"/>'
        for a, b in rays())
    gold = '\n'.join(f'  <polygon points="{pts(s)}" fill="{HEX[GOLD]}"/>' for s in GOLD_SHAPES)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="1024" height="1024">
  <title>ChessRegent – Kronen-Turm</title>
  <polygon points="{pts(octagon(0))}" fill="{HEX[BLACK]}" stroke="{HEX[GOLD]}" stroke-width="2"/>
  <polygon points="{pts(octagon(4))}" fill="none" stroke="{HEX[GOLD]}" stroke-width="0.8"/>
{rays_svg}
{gold}
  <polygon points="{pts(GEM)}" fill="{HEX[BLACK]}"/>
  <polygon points="{pts(TIP)}" fill="{HEX[IVORY]}"/>
</svg>
'''


def main() -> None:
    web = ROOT / 'web'
    (web / 'icons').mkdir(parents=True, exist_ok=True)
    draw_mark(192, background='square').save(web / 'icons/Icon-192.png')
    draw_mark(512, background='square').save(web / 'icons/Icon-512.png')
    draw_mark(192, background='maskable').save(web / 'icons/Icon-maskable-192.png')
    draw_mark(512, background='maskable').save(web / 'icons/Icon-maskable-512.png')
    draw_mark(32, background='octagon').save(web / 'favicon.png')

    out = ROOT / 'design/brand'
    out.mkdir(parents=True, exist_ok=True)
    (out / 'logo-mark.svg').write_text(svg_mark(), encoding='utf-8')
    draw_mark(1024, background='octagon').save(out / 'logo-mark-1024.png')
    draw_mark(1024, background='none').save(out / 'logo-symbol-only-1024.png')
    horizontal_logo(256).save(out / 'logo-horizontal.png')
    horizontal_logo(256, bg=BLACK).convert('RGB').save(out / 'logo-horizontal-dark.png')
    draw_mark(1024, background='square').convert('RGB').save(out / 'app-store-icon-1024.png')
    draw_mark(512, background='square').save(out / 'play-store-icon-512.png')
    feature_graphic().save(out / 'play-store-feature-1024x500.png')
    sheet = Image.new('RGBA', (440, 84), PANEL)
    x = 10
    for px in (16, 24, 32, 48, 64):
        sheet.alpha_composite(draw_mark(px, background='square'), (x, 42 - px // 2))
        x += px + 18
    sheet.alpha_composite(draw_mark(64, background='maskable'), (x, 10))
    sheet.save(out / 'small-sizes.png')

    res = ROOT / 'android/app/src/main/res'
    for name, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        folder = res / f'mipmap-{name}'
        folder.mkdir(parents=True, exist_ok=True)
        draw_mark(px, background='square').save(folder / 'ic_launcher.png')
    print('Logo und Symbole erzeugt.')


if __name__ == '__main__':
    main()
