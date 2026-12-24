"""Erzeugt die ChessRegent-Sounds (selbst gemacht, CC0 / gemeinfrei).

Aufruf:  python tool/make_sounds.py   (braucht numpy)
Ergebnis: assets/sounds/move.wav, capture.wav, check.wav, end.wav
"""
import sys
import wave
import numpy as np

SR = 44100
rng = np.random.default_rng(7)


def env(n, attack, decay):
    t = np.arange(n) / SR
    a = np.clip(t / attack, 0, 1)
    return a * np.exp(-t / decay)


def lowpass(x, k):
    kernel = np.ones(k) / k
    return np.convolve(x, kernel, mode="same")


def wood(dur=0.11, pitch=180.0, bright=6, gain=1.0):
    """Holziger Klack: kurzer Rauschimpuls plus tiefer Resonanzton."""
    n = int(SR * dur)
    t = np.arange(n) / SR
    noise = lowpass(rng.standard_normal(n), bright) * env(n, 0.0008, 0.012)
    body = np.sin(2 * np.pi * pitch * t) * env(n, 0.001, 0.028)
    body2 = np.sin(2 * np.pi * pitch * 2.7 * t) * env(n, 0.0005, 0.010) * 0.35
    return gain * (0.9 * noise + 0.8 * body + body2)


def bell(freqs, dur, decay, gain=1.0, delays=None):
    n = int(SR * dur)
    out = np.zeros(n)
    t = np.arange(n) / SR
    for i, f in enumerate(freqs):
        d = int(SR * (delays[i] if delays else 0))
        tt = t[: n - d]
        tone = (np.sin(2 * np.pi * f * tt) + 0.25 * np.sin(2 * np.pi * f * 2.01 * tt)
                + 0.08 * np.sin(2 * np.pi * f * 3.0 * tt))
        out[d:] += tone * env(n - d, 0.004, decay)
    return gain * out


def save(name, x):
    x = x / max(1e-9, np.max(np.abs(x))) * 0.85
    fade = int(SR * 0.004)
    x[-fade:] *= np.linspace(1, 0, fade)
    data = (x * 32767).astype("<i2").tobytes()
    with wave.open(f"assets/sounds/{name}.wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)


if len(sys.argv) == 1:
    save("move", wood())
    cap = wood(0.16, 150, 4, 1.0)
    second = wood(0.16, 120, 3, 0.9)
    start = int(SR * 0.035)
    cap[start:] += second[: len(cap) - start]
    save("capture", cap)
    save("check", bell([880, 1318.5], 0.55, 0.16, delays=[0, 0.07]) + np.pad(wood(0.1, 200), (0, int(SR * 0.45))))
    save("end", bell([523.25, 659.25, 783.99, 1046.5], 1.4, 0.45, delays=[0, 0.12, 0.24, 0.36]))

    # Partieende (seit 0.88): Sieg = aufsteigender Dur-Akkord, Niederlage =
    # absteigende, gedämpfte Moll-Töne, Remis = zwei ruhige Töne.
    save("win", bell([523.25, 659.25, 783.99, 1046.5, 1318.5], 1.8, 0.55, delays=[0, 0.1, 0.2, 0.3, 0.42]))
    save("loss", bell([440.0, 349.23, 293.66, 220.0], 1.9, 0.6, gain=0.8, delays=[0, 0.22, 0.44, 0.7]))
    save("draw", bell([392.0, 523.25], 1.3, 0.5, delays=[0, 0.25]))


# ── Klangpakete (seit 1.0, Premium) ─────────────────────────────────────
# Halbe Abtastrate, damit die App klein bleibt.
# Aufruf nur für die Pakete:  python tool/make_sounds.py packs
def save_pack(pack, name, x, peak=0.8):
    import os
    os.makedirs(f"assets/sounds/{pack}", exist_ok=True)
    x = lowpass(x, 3)[::2]
    x = x / max(1e-9, np.max(np.abs(x))) * peak
    fade = int(SR / 2 * 0.006)
    x[-fade:] *= np.linspace(1, 0, fade)
    with wave.open(f"assets/sounds/{pack}/{name}.wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR // 2)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def mix(*parts):
    """Teile (Startzeit in s, Klang) übereinanderlegen."""
    n = max(int(SR * t) + len(x) for t, x in parts)
    out = np.zeros(n)
    for t, x in parts:
        i = int(SR * t)
        out[i:i + len(x)] += x
    return out


def glass(f, dur=0.35, decay=0.09):
    n = int(SR * dur)
    t = np.arange(n) / SR
    return sum(a * np.sin(2 * np.pi * f * m * t) * env(n, 0.001, decay / m ** 0.5)
               for m, a in ((1, 1.0), (2.76, 0.5), (5.4, 0.2)))


def soft(f, dur=0.16, decay=0.035):
    n = int(SR * dur)
    t = np.arange(n) / SR
    return (np.sin(2 * np.pi * f * t) * env(n, 0.006, decay)
            + 0.25 * lowpass(rng.standard_normal(n), 40) * env(n, 0.004, 0.02))


def marble(f=310, dur=0.3):
    n = int(SR * dur)
    t = np.arange(n) / SR
    hit = lowpass(rng.standard_normal(n), 3) * env(n, 0.0005, 0.006)
    ring = np.sin(2 * np.pi * f * t) * env(n, 0.0005, 0.022)
    hall = lowpass(rng.standard_normal(n), 12) * env(n, 0.03, 0.09) * 0.12
    return hit + 0.9 * ring + hall


def chip(freqs, step=0.06, decay=0.05):
    parts = []
    for i, f in enumerate(freqs):
        n = int(SR * (step + decay * 3))
        t = np.arange(n) / SR
        parts.append((i * step, lowpass(np.sign(np.sin(2 * np.pi * f * t)), 5) * env(n, 0.002, decay)))
    return mix(*parts)


def make_packs():
    p = "kristall"
    save_pack(p, "move", glass(1250, 0.28, 0.06), 0.55)
    save_pack(p, "capture", mix((0, glass(980)), (0.05, glass(1480))), 0.65)
    save_pack(p, "check", mix((0, glass(1568, 0.6, 0.16)), (0.09, glass(2093, 0.6, 0.18))), 0.65)
    save_pack(p, "end", mix(*[(i * 0.12, glass(f, 0.9, 0.3)) for i, f in enumerate((784, 988, 1175))]))
    save_pack(p, "win", mix(*[(i * 0.1, glass(f, 1.1, 0.35)) for i, f in enumerate((784, 988, 1175, 1568, 1976))]))
    save_pack(p, "loss", mix(*[(i * 0.22, glass(f, 1.0, 0.35)) for i, f in enumerate((880, 698, 587))]), 0.65)
    save_pack(p, "draw", mix((0, glass(784, 0.9, 0.3)), (0.25, glass(1047, 0.9, 0.3))), 0.65)
    p = "samt"
    save_pack(p, "move", soft(150), 0.6)
    save_pack(p, "capture", mix((0, soft(150)), (0.06, soft(105))), 0.7)
    save_pack(p, "check", mix((0, soft(330, 0.4, 0.1)), (0.1, soft(440, 0.4, 0.12))), 0.6)
    save_pack(p, "end", mix(*[(i * 0.16, soft(f, 0.8, 0.25)) for i, f in enumerate((262, 330, 392))]), 0.6)
    save_pack(p, "win", mix(*[(i * 0.14, soft(f, 1.0, 0.3)) for i, f in enumerate((262, 330, 392, 523))]), 0.65)
    save_pack(p, "loss", mix(*[(i * 0.24, soft(f, 1.0, 0.3)) for i, f in enumerate((294, 233, 196))]), 0.6)
    save_pack(p, "draw", mix((0, soft(262, 0.8, 0.25)), (0.28, soft(294, 0.8, 0.25))), 0.6)
    p = "palast"
    save_pack(p, "move", marble(), 0.7)
    save_pack(p, "capture", mix((0, marble(260)), (0.05, marble(200, 0.35))), 0.8)
    save_pack(p, "check", mix((0, marble()), (0.02, bell([587.3, 880], 0.9, 0.28, delays=[0, 0.1]))), 0.7)
    save_pack(p, "end", bell([293.7, 440, 587.3], 1.5, 0.5, delays=[0, 0.2, 0.4]))
    save_pack(p, "win", bell([293.7, 370, 440, 587.3, 740], 1.9, 0.6, delays=[0, 0.14, 0.28, 0.42, 0.56]))
    save_pack(p, "loss", bell([293.7, 233.1, 174.6], 1.8, 0.6, delays=[0, 0.3, 0.6]), 0.7)
    save_pack(p, "draw", bell([293.7, 392], 1.4, 0.5, delays=[0, 0.3]), 0.7)
    p = "arcade"
    save_pack(p, "move", chip([523], 0.03, 0.03), 0.35)
    save_pack(p, "capture", chip([392, 262], 0.045, 0.035), 0.4)
    save_pack(p, "check", chip([880, 1175, 880], 0.07, 0.04), 0.4)
    save_pack(p, "end", chip([523, 659, 784], 0.1, 0.06), 0.4)
    save_pack(p, "win", chip([523, 659, 784, 1047, 784, 1047], 0.09, 0.07), 0.4)
    save_pack(p, "loss", chip([392, 370, 349, 262], 0.16, 0.09), 0.4)
    save_pack(p, "draw", chip([523, 523], 0.16, 0.07), 0.4)


if len(sys.argv) > 1:
    make_packs()
