"""Turns a script into voices, subtitles and a list of times.

    python voices.py films/<name>            # writes assets/<who>.mp3 and assets/words.srt
    python voices.py films/<name> --times    # only prints when each line is said

assets/script.txt has one line of speech per line: when it starts, who says it, and the words.

    @ana high                        a voice: child, high, mid or low
    1.0 ana | Did you lock the car?
    2.9-3.4 ben | Yes.               with an end, the words are spread up to there

The voices are mumbles with one syllable for each in the text. They hold the place of real recordings:
a recording with the same name, assets/ana.mp3, is never overwritten. Needs NumPy and FFmpeg.
"""
import json
import re
import subprocess
import sys
import wave
from pathlib import Path

RATE = 24000
MARK = "hemo mumble"
KINDS = {"child": (330.0, 1.3), "high": (255.0, 1.16), "mid": (180.0, 1.05), "low": (128.0, 0.95)}
# The first three resonances of a mouth saying each vowel.
VOWELS = {"a": (800, 1250, 2600), "e": (480, 1950, 2600), "i": (300, 2300, 3000), "o": (480, 850, 2500), "u": (330, 750, 2400)}


def stop(why):
    sys.exit(f"voices.py: {why}")


def read(path):
    """Returns the kind of voice of everyone, and the lines as (start, end or None, who, words)."""
    kinds, lines = {}, []
    for n, raw in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), 1):
        text = raw.strip()
        if not text or text.startswith("#"):
            continue
        if voice := re.fullmatch(r"@([a-z][a-z0-9_]*)\s+(\w+)", text):
            if voice[2] not in KINDS:
                stop(f"{path}:{n}: a voice is one of {', '.join(KINDS)}")
            kinds[voice[1]] = voice[2]
            continue
        said = re.fullmatch(r"(\d+(?:\.\d+)?)(?:\s*-\s*(\d+(?:\.\d+)?))?\s+([a-z][a-z0-9_]*)\s*\|\s*(\S.*)", text)
        if not said:
            stop(f"{path}:{n}: expected `1.0 ana | Words`, got `{text}`")
        start, end = float(said[1]), float(said[2]) if said[2] else None
        if end is not None and end <= start:
            stop(f"{path}:{n}: the line ends before it starts")
        lines.append((start, end, said[3], said[4].split()))
    if not lines:
        stop(f"{path} has no lines")
    for i, who in enumerate(dict.fromkeys(l[2] for l in lines)):
        kinds.setdefault(who, ("high", "low", "mid", "child")[i % 4])
    return kinds, sorted(lines, key=lambda l: l[0])


def timed(line):
    """Gives every word a start, an end, and the (vowel, seconds) of its syllables."""
    start, end, who, words = line
    at, out = 0.0, []
    for n, word in enumerate(words):
        groups = re.findall(r"[aeiouy]+", word.lower()) or ["a"]
        beats = []
        for g in groups:
            # A stretched vowel, as in "aaah", is longer, and so is the last word.
            long = 0.18 * (min(len(g), 6) if re.fullmatch(r"(.)\1\1+", g) else 1.25 if n == len(words) - 1 else 1.0)
            beats.append((g[0].replace("y", "i"), long))
        length = sum(b[1] for b in beats)
        out.append([at, at + length, word, beats])
        at += length + (0.16 if re.search(r"[.!?:;,]$", word) else 0.0)
    scale = (end - start) / out[-1][1] if end else 1.0
    return [(start + a * scale, start + b * scale, w, [(v, s * scale) for v, s in beats]) for a, b, w, beats in out]


def resonate(np, x, hz, width):
    r = np.exp(-np.pi * width / RATE)
    a, b = float(2 * r * np.cos(2 * np.pi * hz / RATE)), float(-r * r)
    gain, p, q, y = float(1 - r), 0.0, 0.0, []
    for v in x.tolist():
        p, q = gain * v + a * p + b * q, p
        y.append(p)
    return np.array(y)


def syllable(np, kind, vowel, seconds, bend, noise):
    pitch, size = KINDS[kind]
    t = np.arange(max(int(seconds * RATE), 2)) / RATE
    u = t / seconds
    hz = pitch * (1 + bend * u + 0.05 * np.sin(np.pi * u)) * (1 + 0.012 * np.sin(2 * np.pi * 5.5 * t))
    buzz = np.maximum(0, np.sin(2 * np.pi * np.cumsum(hz) / RATE)) ** 3 - 0.2 + 0.03 * noise.standard_normal(len(t))
    out = sum(g * resonate(np, resonate(np, buzz, f * size, w), f * size, w * 2)
              for f, w, g in zip(VOWELS[vowel], (80, 110, 160), (1.0, 1.6, 1.0)))
    shape = np.minimum(1, t / 0.025) * np.minimum(1, np.maximum(0, seconds - t) / 0.05)
    return out / max(np.abs(out).max(), 1e-9) * shape * 0.5


def stamp(s):
    ms = round(s * 1000)
    return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"


def ours(path):
    """Whether this script made the file, so that it may be replaced."""
    found = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format_tags=comment", "-of", "json", str(path)], capture_output=True, text=True)
    return found.returncode == 0 and json.loads(found.stdout).get("format", {}).get("tags", {}).get("comment") == MARK


def main():
    args = [a for a in sys.argv[1:] if a != "--times"]
    if len(args) != 1:
        stop("usage: voices.py films/<name> [--times]")
    assets = Path(args[0]) / "assets"
    if not (assets / "script.txt").is_file():
        stop(f"{assets / 'script.txt'} does not exist")
    kinds, lines = read(assets / "script.txt")
    said = [(who, timed((start, end, who, words))) for start, end, who, words in lines]
    for who, words in said:
        print(f"{words[0][0]:6.2f} {words[-1][1]:6.2f}  {who}: {' '.join(w[2] for w in words)}")
    last = {}
    for who, words in said:
        if words[0][0] < last.get(who, 0.0):
            stop(f"{who} starts `{words[0][2]}` at {words[0][0]:.2f} while still talking until {last[who]:.2f}")
        last[who] = words[-1][1]
    if "--times" in sys.argv:
        return

    cues = sorted(w[:3] for _, words in said for w in words)
    with open(assets / "words.srt", "w", encoding="utf-8", newline="\n") as f:
        for n, (a, b, word) in enumerate(cues, 1):
            # A word stays until the next one when that follows at once.
            until = b + 0.06 if n == len(cues) or cues[n][0] > b + 0.1 else max(cues[n][0], a + 0.05)
            f.write(f"{n}\n{stamp(a)} --> {stamp(until)}\n{word}\n\n")

    import numpy as np

    for who, kind in kinds.items():
        target = assets / f"{who}.mp3"
        if target.exists() and not ours(target):
            print(f"kept {target}: it is a recording")
            continue
        noise = np.random.default_rng(sum(map(ord, who)))
        track = np.zeros(int((max(last.values()) + 0.5) * RATE))
        for speaker, words in said:
            if speaker != who:
                continue
            for a, _, word, beats in words:
                at = a
                for vowel, seconds in beats:
                    sound = syllable(np, kind, vowel, seconds * 0.86, 0.35 if word.endswith("?") else -0.12, noise)
                    i = int(at * RATE)
                    track[i:i + len(sound)] += sound
                    at += seconds
        raw = assets / f"{who}.wav"
        with wave.open(str(raw), "wb") as f:
            f.setnchannels(1)
            f.setsampwidth(2)
            f.setframerate(RATE)
            f.writeframes((np.clip(track, -1, 1) * 32767).astype("<i2").tobytes())
        try:
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(raw), "-metadata", f"comment={MARK}", "-b:a", "64k", str(target)], check=True)
        finally:
            raw.unlink()
        print(f"made {target}: a mumble in place of a recording")


main()
