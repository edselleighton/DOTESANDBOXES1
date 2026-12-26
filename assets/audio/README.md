# Paper Club audio

These five PCM WAV files are original synthesized compositions for this game.
They contain no third-party recordings, sampled instruments, or licensed songs.
Regenerate them with `python tools/generate_audio.py` from the repository root.

`music.wav` is a seamless 24-second, eight-bar loop at 80 BPM, with soft harmonic
plucks and a simple original melody. Its release tails wrap across the loop.
The effects imitate pencil and paper, using shaped noise and short damped tones:

- `move.wav`: a pencil line on grainy paper.
- `capture.wav`: the closing line, then a rubber stamp landing in the box.
- `menu.wav`: a light tap on the table.
- `result.wav`: a page turning, then four soft notes in the music's key.

All files use 22,050 Hz, 16-bit mono PCM. Playback applies the user's independent
music/effect volumes and mute choices; defaults are 15% and 50% respectively.
