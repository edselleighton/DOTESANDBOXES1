"""Synthesize the original Paper Club score and effects, with no sampled audio.

The effects imitate pencil and paper: shaped noise for graphite and rustling,
and short damped tones for taps. Fixed seeds make every run produce the same files.

Run with Python/NumPy from the repository root. Output is 22,050 Hz mono PCM WAV.
The 24-second score uses eight bars at 80 BPM; release tails wrap into its start.
"""
from pathlib import Path
import wave

import numpy as np

RATE = 22050


def tone(frequency, duration, *, soft=False):
    t = np.arange(round(duration * RATE)) / RATE
    envelope = (1 - np.exp(-t / .018)) * np.exp(-t / (1.0 if soft else .12))
    envelope *= np.minimum(1, (duration - t) / .08)
    return envelope * (np.sin(2 * np.pi * frequency * t)
                       + .18 * np.sin(2 * np.pi * frequency * 2 * t)
                       + .035 * np.sin(2 * np.pi * frequency * 3 * t))


def note(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def add(track, sound, at, gain=1, *, wrap=False):
    start = round(at * RATE)
    if wrap:
        np.add.at(track, (np.arange(len(sound)) + start) % len(track), sound * gain)
    else:
        length = min(len(sound), len(track) - start)
        track[start:start + length] += sound[:length] * gain


def band(noise, low, high):
    """Keep one frequency range of a signal, with soft edges."""
    spectrum = np.fft.rfft(noise)
    frequency = np.maximum(np.fft.rfftfreq(len(noise), 1 / RATE), 1)
    spectrum *= 1 / (1 + (low / frequency) ** 4) / (1 + (frequency / high) ** 4)
    result = np.fft.irfft(spectrum, len(noise))
    return result / np.max(np.abs(result))


def fade(length, attack, release):
    t = np.arange(length) / RATE
    return np.minimum(1, t / attack) * np.minimum(1, t[::-1] / release)


def stroke(rng, duration):
    """A pencil line: graphite noise catching on the grain of the paper."""
    length = round(duration * RATE)
    graphite = band(rng.normal(size=length), 1400, 5200)
    body = band(rng.normal(size=length), 350, 1100)
    grain = .62 + .38 * band(rng.normal(size=length), 25, 110)
    t = np.linspace(0, 1, length)
    pressure = .55 + .45 * np.sin(np.pi * t ** .7)
    return (graphite + .35 * body) * grain * pressure * fade(length, .008, .05)


def tap(rng, pitch, duration=.09):
    """A light knock on paper over a wooden table."""
    length = round(duration * RATE)
    t = np.arange(length) / RATE
    knock = np.sin(2 * np.pi * pitch * t) * np.exp(-t / .018)
    knock += .4 * np.sin(2 * np.pi * pitch * 2.7 * t) * np.exp(-t / .008)
    paper = band(rng.normal(size=length), 900, 3800) * np.exp(-t / .007)
    return (knock + .5 * paper) * fade(length, .0015, .02)


def rustle(rng, duration):
    """A sheet of paper being turned, with small irregular crackles."""
    length = round(duration * RATE)
    t = np.linspace(0, 1, length)
    air = band(rng.normal(size=length), 700, 3200) * np.sin(np.pi * t) ** 1.5
    crackle = np.zeros(length)
    for at in rng.uniform(.08, .8, 26):
        size = round(rng.uniform(.004, .014) * RATE)
        snap = rng.normal(size=size) * np.exp(-np.arange(size) / (size / 4))
        add(crackle, snap, at * duration, rng.uniform(.1, .5))
    return (.7 * air + .5 * band(crackle, 1500, 6000)) * fade(length, .02, .06)


def effects():
    """Build each effect with its own seed, so editing one leaves the rest alone."""
    move = stroke(np.random.default_rng(11), .24)

    rng = np.random.default_rng(23)
    menu = tap(rng, 330)

    # The closing line, then a rubber stamp landing in the box.
    rng = np.random.default_rng(37)
    capture = np.zeros(round(.42 * RATE))
    add(capture, stroke(rng, .17), 0, .9)
    add(capture, tap(rng, 170, .2), .17, 1)
    add(capture, tap(rng, 460, .08), .172, .5)

    # The page turns and four soft notes from the score's key answer it.
    rng = np.random.default_rng(53)
    result = np.zeros(round(1.5 * RATE))
    add(result, rustle(rng, .6), 0, 1.3)
    for index, midi in enumerate((72, 76, 79, 84)):
        add(result, tone(note(midi), .75, soft=True), .34 + index * .13, .4)
        add(result, tap(rng, 330), .34 + index * .13, .3)
    return {'move': (move, .30), 'menu': (menu, .30), 'capture': (capture, .42), 'result': (result, .40)}


def write(path, track, peak):
    track = track / max(float(np.max(np.abs(track))), .001) * peak
    pcm = np.round(track * 32767).astype('<i2')
    with wave.open(str(path), 'wb') as stream:
        stream.setparams((1, 2, RATE, len(pcm), 'NONE', 'not compressed'))
        stream.writeframes(pcm.tobytes())


def generate(folder):
    folder.mkdir(parents=True, exist_ok=True)
    music = np.zeros(RATE * 24)
    chords = ((48, 55, 59, 64), (45, 52, 55, 60), (41, 48, 52, 57), (43, 50, 55, 59))
    melody = (76, 74, 72, 71, 72, 69, 67, 71)
    for bar in range(8):
        chord = chords[bar % 4]
        add(music, tone(note(chord[0]), 3.2, soft=True), bar * 3, .22, wrap=True)
        for beat, index in enumerate((1, 2, 3, 2)):
            add(music, tone(note(chord[index]), 2.3, soft=True), bar * 3 + beat * .75, .28, wrap=True)
        add(music, tone(note(melody[bar]), 2.8, soft=True), bar * 3 + .375, .19, wrap=True)
    write(folder / 'music.wav', music, .42)
    for name, (track, peak) in effects().items():
        write(folder / f'{name}.wav', track, peak)


if __name__ == '__main__':
    generate(Path(__file__).resolve().parents[1] / 'assets' / 'audio')
