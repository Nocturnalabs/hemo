"""Makes the voices of Small Talk: a mumble with one syllable for each in the text, and one subtitle per word.

Run it from the root of the repository. It needs NumPy and FFmpeg:  python films/small-talk/assets/mumble.py
"""
import re
import subprocess
import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).parent
RATE = 24000
LENGTH = 15.0
# Who speaks, when, how long one syllable takes, and what they say.
LINES = [
    ("mira", 2.0, 0.17, "Hi! We can talk now!"),
    ("bo", 3.9, 0.20, "Talk? With what?"),
    ("mira", 5.4, 0.18, "With our mouths! Look: aaah!"),
    ("bo", 8.0, 0.18, "Nice. So who draws us?"),
    ("mira", 9.9, 0.24, "Somebody with no pencil."),
]
PITCH = {"mira": 255.0, "bo": 128.0}
SIZE = {"mira": 1.16, "bo": 0.95}
# The first three resonances of a mouth saying each vowel.
VOWELS = {"a": (800, 1250, 2600), "e": (480, 1950, 2600), "i": (300, 2300, 3000), "o": (480, 850, 2500), "u": (330, 750, 2400)}


def resonate(x, hz, width):
    r = np.exp(-np.pi * width / RATE)
    a, b = 2 * r * np.cos(2 * np.pi * hz / RATE), -r * r
    y = np.zeros(len(x))
    p = q = 0.0
    for i, v in enumerate(x):
        p, q = (1 - r) * v + a * p + b * q, p
        y[i] = p
    return y


def syllable(who, vowel, seconds, bend, noise):
    t = np.arange(int(seconds * RATE)) / RATE
    u = t / seconds
    hz = PITCH[who] * (1 + bend * u + 0.05 * np.sin(np.pi * u)) * (1 + 0.012 * np.sin(2 * np.pi * 5.5 * t))
    phase = np.cumsum(hz) / RATE
    buzz = np.maximum(0, np.sin(2 * np.pi * phase)) ** 3 - 0.2 + 0.03 * noise.standard_normal(len(t))
    out = sum(g * resonate(resonate(buzz, f * SIZE[who], w), f * SIZE[who], w * 2)
              for f, w, g in zip(VOWELS[vowel], (80, 110, 160), (1.0, 1.6, 1.0)))
    shape = np.minimum(1, t / 0.025) * np.minimum(1, (seconds - t) / 0.05)
    return out / np.abs(out).max() * shape


def stamp(s):
    ms = round(s * 1000)
    return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"


noise = np.random.default_rng(4)
tracks = {who: np.zeros(int(LENGTH * RATE)) for who in PITCH}
cues = []
for who, at, pace, text in LINES:
    words = text.split()
    for n, word in enumerate(words):
        start = at
        groups = re.findall(r"[aeiouy]+", word.lower()) or ["a"]
        # A silent "e" at the end, as in "nice".
        if len(groups) > 1 and re.search(r"[^aeiouy]e\W*$", word.lower()):
            groups.pop()
        for g in groups:
            long = pace * (3.2 if g == "aaa" else 1.25 if n == len(words) - 1 else 1.0)
            vowel = g[0].replace("y", "i")
            bend = 0.35 if word.endswith("?") else -0.12
            sound = syllable(who, vowel, long * 0.86, bend, noise)
            i = int(at * RATE)
            tracks[who][i:i + len(sound)] += sound * 0.5
            at += long
        cues.append((start, at, word))
        if re.search(r"[.!?:]$", word):
            at += 0.16

for who, x in tracks.items():
    raw = HERE / f"{who}.wav"
    with wave.open(str(raw), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(raw), "-b:a", "64k", str(HERE / f"{who}.mp3")], check=True)
    raw.unlink()
with open(HERE / "words.srt", "w", encoding="utf-8", newline="\n") as f:
    for n, (a, b, word) in enumerate(cues, 1):
        f.write(f"{n}\n{stamp(a)} --> {stamp(b + 0.04 if n == len(cues) or cues[n][0] > b + 0.1 else cues[n][0])}\n{word}\n\n")
