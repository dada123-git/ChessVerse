"""Erzeugt die ChessRegent-Sounds (selbst gemacht, CC0 / gemeinfrei).

Aufruf:  python tool/make_sounds.py   (braucht numpy)
Ergebnis: assets/sounds/move.wav, capture.wav, check.wav, end.wav
"""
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
