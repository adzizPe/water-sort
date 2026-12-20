"""Run from project root to regenerate the original mono PCM cues."""
import math
import random
import wave
from array import array
from pathlib import Path

rate = 22050
rng = random.Random(8)


def save(name, seconds, notes):
    buf = [0.] * int(rate * seconds)
    for start, pitch, duration, gain, slide in notes:
        freq = 440 * 2 ** ((pitch - 69) / 12)
        for i in range(int(rate * duration)):
            t = i / rate
            phase = 2 * math.pi * freq * (t + slide * t * t)
            envelope = min(1, t * 95) * (1 - t / duration) ** 2
            buf[(int(start * rate) + i) % len(buf)] += gain * envelope * (
                math.sin(phase) + .16 * math.sin(2.005 * phase))
    with wave.open(str(Path('assets/audio') / (name + '.wav')), 'wb') as out:
        out.setparams((1, 2, rate, 0, 'NONE', 'NONE'))
        out.writeframes(array('h', (int(30000 * max(-1, min(1, x))) for x in buf)).tobytes())


melody = []
for bar, chord in enumerate([(48, 64, 67, 74), (45, 60, 64, 71),
                             (41, 60, 65, 69), (43, 62, 67, 69)] * 2):
    melody.append((bar * 2, chord[0], 2.4, .3, 0))
    for j, index in enumerate([1, 2, 3, 2] if bar < 4 else [3, 1, 2, 1]):
        melody.append((bar * 2 + j * .5, chord[index], 1.3, .18, 0))
save('lagoon', 16, melody)
save('tap', .14, [(0, 75, .13, .38, 2)])
save('pour', .52, [(i * .012, rng.randrange(48, 77), .08, .13, 6) for i in range(36)])
save('win', 1.4, [(i * .12, p, .78, .35, 0) for i, p in enumerate([60, 64, 67, 72, 76, 79])])
