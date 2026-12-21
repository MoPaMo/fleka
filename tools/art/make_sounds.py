#!/usr/bin/env python3
"""Synthesize Fleka's sound effects (no samples, no licences): bell chimes and soft thuds.

Usage: python3 -I tools/art/make_sounds.py App/Resources/Sounds
"""
import math
import os
import random
import struct
import sys
import wave

RATE = 44100


def bell(freq, start, length, volume):
    """A soft bell: a sine with a quieter octave, fast attack, exponential decay."""
    out = []
    for i in range(int(RATE * length)):
        t = i / RATE
        attack = min(1.0, t / 0.004)
        decay = math.exp(-5.5 * t / length)
        v = math.sin(2 * math.pi * freq * t) + 0.35 * math.sin(4 * math.pi * freq * t) * math.exp(-8 * t)
        out.append(v * attack * decay * volume)
    return start, out


def thud(freq, start, length, volume):
    """A soft low tone that drops in pitch: the 'not quite' sound."""
    out, phase = [], 0.0
    for i in range(int(RATE * length)):
        t = i / RATE
        f = freq * (1 - 0.18 * t / length)
        phase += 2 * math.pi * f / RATE
        v = math.sin(phase) + 0.25 * math.sin(3 * phase)
        out.append(v * min(1.0, t / 0.006) * math.exp(-6 * t / length) * volume)
    return start, out


def render(parts, length):
    buf = [0.0] * int(RATE * length)
    for start, samples in parts:
        offset = int(RATE * start)
        for i, v in enumerate(samples):
            if offset + i < len(buf):
                buf[offset + i] += v
    peak = max(1e-9, max(abs(v) for v in buf))
    scale = min(1.0, 0.9 / peak)
    return [v * scale for v in buf]


def write(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v)) * 32767)) for v in samples))


C5, E5, G5, C6, E6, G6, C7 = 523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0, 2093.0


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    sounds = {
        "correct": render([bell(C6, 0, 0.35, 0.6), bell(G6, 0.085, 0.45, 0.7)], 0.6),
        "wrong": render([thud(330, 0, 0.18, 0.5), thud(247, 0.12, 0.3, 0.55)], 0.45),
        "combo": render([bell(C6, 0, 0.25, 0.5), bell(E6, 0.06, 0.25, 0.55), bell(G6, 0.12, 0.3, 0.6),
                         bell(C7, 0.18, 0.45, 0.6)], 0.7),
        "finish": render([bell(C5, 0, 0.5, 0.5), bell(E5, 0.12, 0.5, 0.5), bell(G5, 0.24, 0.5, 0.5),
                          bell(C6, 0.36, 1.1, 0.6), bell(E6, 0.36, 1.1, 0.35), bell(G5, 0.36, 1.1, 0.35)], 1.5),
        "tap": render([bell(1760, 0, 0.05, 0.25)], 0.06),
        "match": render([bell(E6, 0, 0.18, 0.45), bell(G6, 0.05, 0.22, 0.45)], 0.3),
    }
    rnd = random.Random(7)
    sparkle = [bell(rnd.choice([C6, E6, G6, C7, 2637.0]), i * 0.055, 0.3, 0.4) for i in range(10)]
    sounds["chest"] = render(sparkle + [bell(C5, 0, 0.9, 0.35)], 1.0)
    for name, samples in sounds.items():
        write(os.path.join(out, name + ".wav"), samples)
    print("wrote", ", ".join(sorted(sounds)))


if __name__ == "__main__":
    main()
