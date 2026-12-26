"""Baut assets/fonts/NotoSansSC-Subset.ttf neu, wenn chinesische Texte neue
Zeichen brauchen.

Aufruf: python tool/l10n/zh_font.py <NotoSansSC[wght].ttf>
Quelle: github.com/google/fonts, ofl/notosanssc (OFL). Braucht: pip install fonttools
"""
import io
import json
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

texts = json.load(open("assets/l10n/zh.json", encoding="utf-8")).values()
chars = set("".join(texts)) | set("　、。《》“”‘’…—！？：；，（）【】·")
# Häufige Zeichen (GB2312, Stufe 1), damit auch Namen und Chat lesbar sind.
for row in range(0xB0, 0xD8):
    for cell in range(0xA1, 0xFF):
        try:
            chars.add(bytes([row, cell]).decode("gb2312"))
        except UnicodeDecodeError:
            pass
chars = {c for c in chars if ord(c) > 0x2000} | {" "}

font = TTFont(sys.argv[1])
options = subset.Options(layout_features=["*"], hinting=False)
sub = subset.Subsetter(options)
sub.populate(unicodes=[ord(c) for c in chars])
sub.subset(font)
buffer = io.BytesIO()
font.save(buffer)
buffer.seek(0)
font = instancer.instantiateVariableFont(TTFont(buffer), {"wght": (400, 700)})
font.save("assets/fonts/NotoSansSC-Subset.ttf")
print(len(chars), "Zeichen")
