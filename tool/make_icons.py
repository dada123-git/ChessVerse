"""Erzeugt die App-Symbole von ChessVerse (Web, PWA, Android).

Gold-König (Celtic-Figur, MIT) auf dunklem Royal-Grund mit Goldrand.
Aufruf im Projektordner:  python tool/make_icons.py
Braucht Pillow (pip install pillow).
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parent.parent
BG = (16, 17, 20, 255)        # #101114
PANEL = (32, 33, 38, 255)     # #202126
GOLD = (212, 180, 119, 255)   # #D4B477
GOLD_DARK = (119, 99, 74, 255)


def gold_king(size: int) -> Image.Image:
    src = Image.open(ROOT / 'assets/pieces/3.0x/wK.png').convert('RGBA')
    src = src.resize((size, size), Image.LANCZOS)
    alpha = src.getchannel('A')
    lum = ImageOps.grayscale(src)
    # Helligkeit auf Gold abbilden: dunkle Konturen -> Dunkelgold, helle Flächen -> Gold
    r = lum.point(lambda v: int(GOLD_DARK[0] + (GOLD[0] - GOLD_DARK[0]) * v / 255))
    g = lum.point(lambda v: int(GOLD_DARK[1] + (GOLD[1] - GOLD_DARK[1]) * v / 255))
    b = lum.point(lambda v: int(GOLD_DARK[2] + (GOLD[2] - GOLD_DARK[2]) * v / 255))
    return Image.merge('RGBA', (r, g, b, alpha))


def icon(size: int, maskable: bool = False) -> Image.Image:
    s = size * 4  # erst groß zeichnen, dann glätten
    im = Image.new('RGBA', (s, s), BG if maskable else (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if maskable:
        # Sicherer Bereich = innere 80 %: Figur kleiner, Hintergrund vollflächig
        pad = int(s * 0.18)
        d.ellipse([pad, pad, s - pad, s - pad], fill=PANEL, outline=GOLD, width=max(4, s // 60))
        k = int(s * 0.56)
    else:
        m = int(s * 0.02)
        d.rounded_rectangle([m, m, s - m, s - m], radius=int(s * 0.22), fill=BG)
        w = max(4, s // 45)
        d.rounded_rectangle([m + w * 2, m + w * 2, s - m - w * 2, s - m - w * 2],
                            radius=int(s * 0.19), outline=GOLD, width=w)
        k = int(s * 0.70)
    king = gold_king(k)
    im.alpha_composite(king, ((s - k) // 2, (s - k) // 2 - int(s * 0.01)))
    return im.resize((size, size), Image.LANCZOS)


def main() -> None:
    web = ROOT / 'web'
    icon(192).save(web / 'icons/Icon-192.png')
    icon(512).save(web / 'icons/Icon-512.png')
    icon(192, maskable=True).save(web / 'icons/Icon-maskable-192.png')
    icon(512, maskable=True).save(web / 'icons/Icon-maskable-512.png')
    icon(32).save(web / 'favicon.png')
    out = ROOT / 'design/icons'
    out.mkdir(parents=True, exist_ok=True)
    icon(1024).save(out / 'icon-1024.png')
    icon(1024, maskable=True).save(out / 'icon-maskable-1024.png')
    res = ROOT / 'android/app/src/main/res'
    for name, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        folder = res / f'mipmap-{name}'
        folder.mkdir(parents=True, exist_ok=True)
        icon(px).save(folder / 'ic_launcher.png')
    print('Symbole erzeugt.')


if __name__ == '__main__':
    main()
