"""Makes every tune in the game from arithmetic. No samples. (The sounds came the same way, for The Basement Files.)

    python art/src/build_audio.py [name ...]      (needs numpy and soundfile)

Tunes go to game/music/<name>.ogg and loop. """
import os, sys, zlib
import numpy as np
import soundfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../game')
R = 32000
NAMES = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
rng = np.random.default_rng(1911)


def hz(n):
    """'A4' or a midi number to a frequency."""
    if isinstance(n, str):
        n = NAMES[n[:-1]] + 12 * (int(n[-1]) + 1)
    return 440.0 * 2 ** ((n - 69) / 12)


def midi(n):
    return NAMES[n[:-1]] + 12 * (int(n[-1]) + 1)


def tt(s):
    return np.arange(int(s * R)) / R


def env(t, a, d, hold=0.0):
    return np.minimum(1, t / max(a, 1e-4)) * np.exp(-np.maximum(0, t - a - hold) / d)


def low(x, f):
    """A soft low pass, done in one go on the spectrum."""
    X = np.fft.rfft(x)
    q = np.fft.rfftfreq(len(x), 1 / R)
    return np.fft.irfft(X / np.sqrt(1 + (q / f) ** 4), len(x))


def high(x, f):
    return x - low(x, f)


def noise(n):
    return rng.standard_normal(n)


# ------------------------------------------------------------ instruments: (freq, seconds) -> sound

def pluck(f, s, bright=0.5):
    """A plucked string."""
    n = int(max(s, 0.35) * R)
    p = int(R / f)
    b = low(noise(p + 64), 900 + 5000 * bright)[:p]
    b -= b.mean()
    out = np.empty(n)
    k = 0
    keep = 0.996 - 0.02 * (f / 1000)
    while k < n:
        m = min(p, n - k)
        out[k:k + m] = b[:m]
        b = keep * 0.5 * (b + np.roll(b, 1))
        k += m
    out *= np.minimum(1, (n - np.arange(n)) / (0.05 * R))
    return out / (np.abs(out).max() + 1e-6)


def pizz(f, s):
    t = tt(0.32)
    return (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(4 * np.pi * f * t) * np.exp(-t * 20) + 0.25 * np.sin(6 * np.pi * f * t) * np.exp(-t * 30)) * env(t, 0.003, 0.09)


def ep(f, s):
    t = tt(s + 0.5)
    return np.sin(2 * np.pi * f * t + 1.3 * np.exp(-t * 5) * np.sin(2 * np.pi * f * t) + 0.25 * np.exp(-t * 14) * np.sin(2 * np.pi * f * 14 * t)) * env(t, 0.004, 0.5, 0.05) * np.minimum(1, (s + 0.5 - t) / 0.3)


def mar(f, s):
    t = tt(0.5)
    return (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t * 30)) * env(t, 0.002, 0.13)


def bell(f, s):
    t = tt(1.4)
    return (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 5) + 0.25 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 9)) * env(t, 0.002, 0.35)


def bass(f, s):
    t = tt(s + 0.08)
    x = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(4 * np.pi * f * t) + 0.12 * np.sin(6 * np.pi * f * t)
    return x * env(t, 0.006, 0.6, s * 0.4) * np.minimum(1, (s + 0.08 - t) / 0.08)


def chip(f, s):
    # a square, a bit rounded off, stepping down in volume the way the old ones did
    t = tt(s)
    x = np.tanh(4 * (np.sin(2 * np.pi * f * t) + 0.25))
    return x * np.ceil(np.maximum(0, 1 - 0.75 * t / max(s, 1e-3)) * 8) / 8 * np.minimum(1, (s - t) / 0.004)


def tuba(f, s):
    t = tt(s + 0.06)
    x = sum(np.sin(2 * np.pi * f * k * t) / k ** 1.4 for k in range(1, 7))
    return np.tanh(x * 1.2) * env(t, 0.03, 0.35, s * 0.5) * np.minimum(1, (s + 0.06 - t) / 0.06)


def brass(f, s):
    t = tt(s + 0.1)
    swell = 1 - 0.7 * np.exp(-t * 9)
    x = sum(np.sin(2 * np.pi * f * k * t * (1 + 0.0004 * np.sin(33 * t))) / k * swell ** (k * 0.7) for k in range(1, 10) if f * k < R / 2.2)
    return x * env(t, 0.03, 1.4, s) * np.minimum(1, (s + 0.1 - t) / 0.1)


def reed(f, s):
    """A clarinet that has seen things."""
    t = tt(s + 0.05)
    v = 1 + 0.004 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 3)
    ph = 2 * np.pi * np.cumsum(f * v) / R
    x = np.sin(ph) + 0.4 * np.sin(3 * ph) + 0.18 * np.sin(5 * ph) + 0.08 * np.sin(2 * ph)
    return x * np.minimum(1, t / 0.03) * np.minimum(1, (s + 0.05 - t) / 0.05)


def squeeze(f, s):
    """An accordion: two reeds that nearly agree, and somebody's arms."""
    t = tt(s + 0.06)
    x = sum((np.sign(np.sin(2 * np.pi * f * d * t)) * .3 + np.sin(2 * np.pi * f * d * t) + .5 * np.sin(4 * np.pi * f * d * t) + .35 * np.sin(6 * np.pi * f * d * t)) for d in (1, 1.007))
    return low(x, 3800) * np.minimum(1, t * 22) * np.minimum(1, np.maximum(0, s + .06 - t) * 18) * (.86 + .14 * np.sin(2 * np.pi * 1.1 * t)) * .5


def organ(f, s):
    t = tt(s + 0.05)
    x = sum(a * np.sin(2 * np.pi * f * k * t + 0.6 * np.sin(2 * np.pi * 6.1 * t) * 0.3) for k, a in [(0.5, 0.5), (1, 1), (2, 0.6), (3, 0.3), (4, 0.2)])
    return x * np.minimum(1, t / 0.012) * np.minimum(1, (s + 0.05 - t) / 0.05)


def pad(f, s):
    t = tt(s + 1.0)
    x = sum(np.sin(2 * np.pi * f * d * t + p) + 0.3 * np.sin(4 * np.pi * f * d * t + p) for d, p in [(1, 0), (1.004, 1), (0.996, 2)])
    return x * np.minimum(1, t / 0.7) * np.minimum(1, (s + 1 - t) / 1.0)


def theremin(notes, beat, total):
    """One voice that slides between notes: [(name or None, beats)]."""
    n = int(total * R)
    f = np.zeros(n)
    a = np.zeros(n)
    k = 0.0
    last = None
    for name, b in notes:
        i, j = int(k * beat * R), int((k + b) * beat * R)
        j = min(j, n)
        if name:
            f[i:j] = midi(name)
            a[i:j] = 1
            last = midi(name)
            if j - i > 2400:
                a[j - 1600:j] = 0.35
        else:
            f[i:j] = last or 60
        k += b
    f[f == 0] = last or 60
    w = int(0.09 * R)
    ker = np.hanning(w)
    ker /= ker.sum()
    f = np.convolve(np.pad(f, w, mode='edge'), ker, 'same')[w:-w]
    a = np.convolve(np.pad(a, w), ker, 'same')[w:-w]
    t = np.arange(n) / R
    f = 440 * 2 ** ((f + 0.28 * np.sin(2 * np.pi * 5.6 * t) - 69) / 12)
    ph = 2 * np.pi * np.cumsum(f) / R
    return (np.sin(ph) + 0.22 * np.sin(2 * ph) + 0.08 * np.sin(3 * ph)) * a


def kick(f=0, s=0):
    t = tt(0.3)
    return np.sin(2 * np.pi * (45 * t + 6 * (1 - np.exp(-t * 28)))) * np.exp(-t * 14)


def snare(f=0, s=0):
    t = tt(0.22)
    return high(noise(len(t)), 1200) * np.exp(-t * 22) * 0.5 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30) * 0.6


def brush(f=0, s=0):
    t = tt(0.18)
    return high(noise(len(t)), 3000) * np.minimum(1, t / 0.03) * np.exp(-t * 20) * 0.5


def hat(f=0, s=0):
    t = tt(0.06)
    return high(noise(len(t)), 6500) * np.exp(-t * 80) * 0.6


def block(f=0, s=0):
    t = tt(0.12)
    return np.sin(2 * np.pi * 1050 * t) * np.exp(-t * 55) + 0.5 * np.sin(2 * np.pi * 1610 * t) * np.exp(-t * 70)


# ------------------------------------------------------------ writing tunes down

class Tune:
    def __init__(self, beats, bpm):
        self.beat = 60 / bpm
        self.n = int(beats * self.beat * R)
        self.L = np.zeros(self.n)
        self.R = np.zeros(self.n)
        self.beats = beats

    def add(self, x, at, vol, side=0.0):
        """Puts sound in at a beat. What runs over the end comes round to the start, so it loops cleanly."""
        i = int(at * self.beat * R) % self.n
        while len(x):
            m = min(len(x), self.n - i)
            self.L[i:i + m] += x[:m] * vol * min(1, 1 - side)
            self.R[i:i + m] += x[:m] * vol * min(1, 1 + side)
            x, i = x[m:], 0

    def line(self, inst, text, vol, at=0.0, side=0.0, up=0, long=0.92, swing=0.0):
        """'C4:1 E4:.5 -:.5 C4+E4:2' : notes, chords and rests with their length in beats."""
        k = at
        cache = {}
        for w in text.split():
            name, b = w.split(':')
            b = float(b)
            if name != '-':
                late = swing if abs((k % 1) - 0.5) < 0.01 else 0
                for one in name.split('+'):
                    key = (one, b)
                    if key not in cache:
                        cache[key] = inst(hz(midi(one) + up), b * self.beat * long)
                    self.add(cache[key] * rng.uniform(0.86, 1.0), k + late, vol, side)
            k += b
        return k

    def beat_(self, inst, pattern, step, vol, side=0.0, bars=1, skip=()):
        """'x--x' : one hit per x, repeated to fill the tune."""
        x = inst()
        k = 0
        i = 0
        while k < self.beats - 1e-6:
            c = pattern[i % len(pattern)]
            if c != '-' and int(k) not in skip:
                self.add(x * rng.uniform(0.75, 1), k, vol * (1.3 if c == 'X' else 1), side)
            k += step
            i += 1

    def save(self, name, room=0.18, loud=0.16):
        for ch in ('L', 'R'):
            x = getattr(self, ch)
            wet = np.zeros(self.n)
            for d, g in ((0.031, .5), (0.047, .42), (0.071, .36), (0.103, .3), (0.149, .22), (0.211, .16), (0.307, .1)):
                wet += np.roll(x, int((d + (0.004 if ch == 'R' else 0)) * R)) * g
            setattr(self, ch, x + low(wet, 3200) * room)
        x = np.stack([self.L, self.R], 1)
        x *= loud / (np.sqrt((x ** 2).mean()) + 1e-9)
        x = np.tanh(x * 1.1) / 1.1
        put('music', name, x)


def put(folder, name, x):
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    x = np.asarray(x, dtype=np.float32)
    path = os.path.join(ROOT, folder, name + '.ogg')
    # written in slices: the encoder falls over when handed a long sound whole
    with soundfile.SoundFile(path, 'w', R, 1 if x.ndim == 1 else x.shape[1], format='OGG', subtype='VORBIS') as f:
        for i in range(0, len(x), 8192):
            f.write(x[i:i + 8192])
    print(folder, name, round(len(x) / R, 1), 's')


# ------------------------------------------------------------ the tunes

CH = {'C': 'C3 E4 G4 C5', 'Cm': 'C3 D#4 G4 C5', 'C7': 'C3 E4 G4 A#4', 'D': 'D3 F#4 A4 D5', 'Dm': 'D3 F4 A4 D5', 'D7': 'D3 F#4 A4 C5', 'E': 'E2 E4 G#4 B4', 'E7': 'E2 D4 G#4 B4', 'Em': 'E2 E4 G4 B4', 'F': 'F2 F4 A4 C5', 'Fm': 'F2 F4 G#4 C5',
      'G': 'G2 D4 G4 B4', 'G7': 'G2 F4 G4 B4', 'Gm': 'G2 D4 G4 A#4', 'A': 'A2 E4 A4 C#5', 'A7': 'A2 E4 G4 C#5', 'Am': 'A2 E4 A4 C5', 'Bb': 'A#2 D4 F4 A#4', 'B7': 'B2 D#4 A4 B4', 'Bm': 'B2 D4 F#4 B4', 'Eb': 'D#3 D#4 G4 A#4', 'Ab': 'G#2 D#4 G#4 C5',
      'Cmaj': 'C3 E4 G4 B4', 'Fmaj': 'F2 E4 A4 C5', 'Am7': 'A2 E4 G4 C5', 'Dm7': 'D3 F4 A4 C5', 'Bdim': 'B2 D4 F4 G#4'}


def slide(f, s):
    """A steel guitar with somewhere else to be."""
    t = tt(s + 0.5)
    v = 1 - 0.06 * np.exp(-t * 9) + 0.006 * np.sin(2 * np.pi * 5.4 * t) * np.minimum(1, t * 2)
    ph = 2 * np.pi * np.cumsum(f * v) / R
    x = np.sin(ph) + 0.45 * np.sin(2 * ph) + 0.22 * np.sin(3 * ph) + 0.1 * np.sin(4 * ph)
    return x * np.minimum(1, t / 0.02) * np.exp(-t * 0.55) * np.minimum(1, (s + 0.5 - t) / 0.4)


def box(f, s):
    """A music box."""
    t = tt(1.6)
    return (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 4.02 * t) * np.exp(-t * 7) + 0.12 * np.sin(2 * np.pi * f * 9.1 * t) * np.exp(-t * 22)) * env(t, 0.001, 0.42)


def back(t, chords, n, low_, up, vl=0.3, vu=0.12, shape='oom'):
    """The part nobody listens to, and everybody would miss. n beats to a chord."""
    for i, c in enumerate(chords.split()):
        k = CH[c].split()
        b, m, at = k[0], '+'.join(k[1:]), i * n
        fifth = NAMES[b[:-1]] + 12 * (int(b[-1]) + 1) + 7
        if shape == 'oom':
            for q in range(0, n, 2):
                t.line(low_, f'{b if q % 4 == 0 else fifth_name(fifth)}:1', vl, at + q)
                t.line(up, f'{m}:.6', vu, at + q + 1, 0.3)
        elif shape == 'waltz':
            t.line(low_, f'{b}:1', vl, at)
            t.line(up, f'{m}:.7 -:.3 {m}:.7', vu, at + 1, 0.3)
        elif shape == 'long':
            t.line(low_, f'{b}:{n}', vl, at)
            t.line(up, f'{m}:{n}', vu, at, 0.2)
        elif shape == 'roll':
            t.line(low_, f'{b}:{n}', vl, at)
            for j in range(n * 2): t.line(up, f'{k[1 + [0, 1, 2, 1][j % 4]]}:.5', vu, at + j * .5, 0.35 - 0.1 * (j % 4))
        elif shape == 'bossa':
            t.line(low_, f'{b}:1.5 {fifth_name(fifth)}:.5 {fifth_name(fifth)}:1.5 {b}:.5', vl, at)
            t.line(up, f'{m}:.7 -:.8 {m}:.5 -:.5 {m}:.7', vu, at, 0.3)


def fifth_name(m):
    return 'C C# D D# E F F# G G# A A# B'.split()[m % 12] + str(m // 12 - 1)


def title():
    # the sign comes on, and hums
    t = Tune(96, 84)
    back(t, 'C Am F G C Am Dm G F Fm C A7 Dm G7 C G7'.replace(' ', ' '), 6, bass, ep, 0.34, 0.09, 'waltz')
    back(t, 'C Am F G C Am Dm G F Fm C A7 Dm G7 C G7', 6, pad, pad, 0.05, 0.05, 'long')
    t.line(slide, 'G4:3 E5:3 D5:2 C5:1 A4:3 -:1 A4:1 C5:1 F5:3 E5:3 D5:6 G4:3 E5:3 G5:2 E5:1 C5:3 F5:3 E5:1.5 D5:1.5 B4:6', 0.2, 0, -0.15)
    t.line(slide, 'A4:2 C5:1 F5:3 G#5:2 F5:1 C5:3 E5:3 G5:3 A5:3 G5:1.5 E5:1.5 F5:2 E5:1 D5:3 F5:2 D5:1 B4:3 C5:6 -:6', 0.2, 48, -0.15)
    t.line(box, '-:3 G5:1 C6:1 E6:1 -:6 -:3 A5:1 C6:1 F6:1 -:6 -:3 G5:1 C6:1 E6:1 -:6 -:3 F5:1 A5:1 D6:1 -:6 ' * 2, 0.07, 0, 0.45)
    t.beat_(brush, 'x--x-x', 1, 0.1, 0.2)
    t.save('title', 0.19)


def motel():
    # a town that's in no hurry, and a cart with one bad wheel
    t = Tune(64, 104)
    back(t, 'C C F C Am D7 G G7 C C7 F Fm C A7 D7 G7', 4, bass, pluck, 0.36, 0.12)
    t.line(slide, '-:1 G4:1 C5:1 E5:1 D5:1.5 C5:.5 A4:2 -:1 A4:1 C5:1 F5:1 E5:3 -:1 E5:1.5 D5:.5 C5:1 A4:1 F#4:1 A4:1 C5:1 D5:1 B4:3 -:1 D5:2 F5:2', 0.17, 0, -0.2, swing=0.12)
    t.line(slide, 'E5:1.5 G5:.5 E5:1 C5:1 A#4:2 E5:2 F5:1.5 E5:.5 F5:1 A5:1 G#5:2 F5:2 G5:1 E5:1 C5:1 E5:1 C#5:1.5 E5:.5 G5:2 F#5:1 E5:1 D5:1 C5:1 B4:2 G4:2', 0.17, 32, -0.2, swing=0.12)
    t.line(mar, '-:14 G5:.5 E5:.5 C5:1 -:14 B5:.5 G5:.5 D5:1 -:14 C6:.5 A5:.5 F5:1 -:12 A5:.5 G5:.5 F5:.5 D5:.5 B4:1 G4:1', 0.24, 0, 0.4, swing=0.1)
    t.beat_(brush, '-x-x', 1, 0.26, 0.2)
    t.beat_(hat, 'x-xx', .5, 0.03, 0.5)
    t.save('motel', 0.2)


def evening():
    # everybody's been told to go to sleep, and nobody minds
    t = Tune(64, 66)
    back(t, 'Fmaj Em Dm7 Cmaj Fmaj Em Dm7 G7 Am7 Fmaj Cmaj G Am7 Fmaj Dm7 G7', 4, bass, ep, 0.26, 0.12, 'roll')
    t.line(slide, 'C5:3 A4:1 B4:4 A4:2 F4:2 G4:4 C5:3 E5:1 D5:4 F5:2 D5:2 B4:4', 0.13, 0, -0.2)
    t.line(slide, 'E5:4 C5:4 G5:3 E5:1 D5:4 E5:3 C5:1 A4:4 F5:2 E5:1 D5:1 B4:4', 0.13, 32, -0.2)
    t.line(box, '-:7 C6:.5 E6:.5 -:7 G5:.5 B5:.5 ' * 4, 0.08, 0, 0.5)
    t.save('evening', 0.16)


def breakfast():
    # it's ready. it's been ready. it keeps being ready
    t = Tune(64, 152)
    back(t, 'F F C C C C F F F F7 Bb Bb C C F F'.replace('F7', 'F'), 4, tuba, squeeze, 0.4, 0.07)
    t.line(reed, 'C5:.5 C#5:.5 D5:1 C5:1 A4:1 F5:1 A4:1 C5:2 A#4:.5 B4:.5 C5:1 A#4:1 G4:1 E5:1 G4:1 A#4:2 A#4:.5 B4:.5 C5:1 A#4:1 G4:1 C5:1 D5:1 E5:1 G5:1 F5:1 C5:1 A4:1 C5:1 F5:2 -:2', 0.16, 0, -0.3)
    t.line(brass, 'F5:1.5 E5:.5 F5:1 A5:1 C6:2 A5:2 A#5:1 A5:1 G5:1 F5:1 D5:2 A#4:2 C5:1 D5:1 E5:1 F5:1 G5:1 A5:1 A#5:1 E5:1 F5:1 C5:.5 C5:.5 A4:1 C5:1 F5:2 -:2', 0.09, 32, 0.15)
    t.line(mar, '-:3 F6:.5 E6:.5 -:3 D6:.5 C6:.5 ' * 8, 0.22, 0, 0.45)
    t.beat_(kick, 'x-x-', 1, 0.3)
    t.beat_(snare, '-x-x', 1, 0.13, 0.1)
    t.beat_(block, 'x-xx-x-xx-x-xxxx', .5, 0.07, 0.5)
    t.save('breakfast', 0.2)


def luggage():
    # now boarding: everybody else
    t = Tune(64, 120)
    back(t, 'Dm7 G7 Cmaj Am7 Dm7 G7 Cmaj Cmaj Fm Bb Eb Cm Dm7 G7 Cmaj A7', 4, bass, ep, 0.34, 0.1, 'bossa')
    t.line(mar, 'A5:1.5 F5:.5 D5:1 F5:1 B5:1.5 G5:.5 F5:2 E5:1.5 G5:.5 B5:2 C6:1 B5:.5 G5:.5 E5:2 D5:.5 F5:.5 A5:1 C6:2 B5:.5 A5:.5 G5:1 F5:2 G5:4 -:4', 0.3, 0, -0.2)
    t.line(reed, 'C5:1.5 G#4:.5 F4:1 G#4:1 D5:1.5 A#4:.5 G#4:2 G4:1.5 A#4:.5 D5:2 D#5:2 C5:2 F5:1 E5:1 D5:1 C5:1 B4:1 D5:1 F5:1 G5:1 E5:4 C#5:4', 0.13, 32, -0.1)
    t.line(bell, 'E5:1 C5:3 -:28 G5:1 E5:3 -:28', 0.07, 0, 0.5)
    t.beat_(hat, 'x-xxx-xx', .5, 0.05, 0.4)
    t.beat_(block, 'x--x--x---x-x---', .5, 0.12, -0.4)
    t.beat_(kick, 'x--xx--x', .5, 0.2)
    t.save('luggage', 0.2)


def laundry():
    # delicates, cold
    t = Tune(96, 108)
    back(t, 'Am Dm G C F Bdim E7 Am Am Dm G C F E7 Am E7', 6, bass, box, 0.2, 0.09, 'roll')
    t.line(box, 'E5:2 A5:1 C6:3 B5:1 A5:1 F5:1 D5:3 D5:2 G5:1 B5:3 A5:1 G5:1 E5:1 C5:3 C5:2 F5:1 A5:3 G#5:2 F5:1 D5:3 E5:1 F5:1 E5:1 D5:1 C5:1 B4:1 A4:6', 0.24, 0, -0.15)
    t.line(slide, 'C5:3 E5:3 F5:4 D5:2 B4:3 D5:3 E5:6 A5:3 F5:3 E5:3 G#4:3 A4:6 B4:6', 0.12, 48, 0.1)
    t.line(pad, 'A3+E4:6 A3+F4:6 B3+D4:6 C4+E4:6 A3+C4:6 B3+D4:6 G#3+E4:6 A3+E4:6 ' * 2, 0.05, 0)
    t.beat_(low_drum, 'x-----x--x--', .5, 0.18)
    t.save('laundry', 0.18)


def low_drum(f=0, s=0):
    # a trainer, going round
    t = tt(0.22)
    return (np.sin(2 * np.pi * (70 * t + 2 * (1 - np.exp(-t * 30)))) + 0.2 * low(noise(len(t)), 600)) * np.exp(-t * 17)


def dog():
    # BALL
    t = Tune(64, 144)
    back(t, 'G G C G G Em A7 D G G C G C G D7 G'.replace('A7', 'A7'), 4, bass, pluck, 0.38, 0.12)
    roll = lambda a, b, c: f'{a}:.5 {b}:.5 {c}:.5 {a}:.5 {b}:.5 {c}:.5 {a}:.5 {b}:.5 '
    t.line(pluck, ''.join(roll(*x) for x in [('G4', 'B4', 'D5'), ('G4', 'B4', 'D5'), ('G4', 'C5', 'E5'), ('G4', 'B4', 'D5'), ('G4', 'B4', 'D5'), ('G4', 'B4', 'E5'), ('A4', 'C#5', 'G5'), ('A4', 'D5', 'F#5')] * 2), 0.2, 0, 0.35)
    t.line(squeeze, 'B4:.5 D5:.5 G5:1 D5:1 B4:1 D5:1.5 B4:.5 G4:2 C5:1 E5:1 G5:1 E5:1 D5:3 B4:1 G5:1 F#5:1 E5:1 D5:1 B4:1 G4:1 B4:1 E5:1 C#5:1 E5:1 G5:1 E5:1 D5:4', 0.09, 0, -0.25)
    t.line(squeeze, 'B4:.5 D5:.5 G5:1 A5:1 B5:1 G5:1.5 D5:.5 B4:2 C5:1 E5:1 G5:1 C6:1 B5:3 G5:1 E5:1 G5:1 C6:1 G5:1 D5:1 G5:1 B5:1 G5:1 F#5:1 A5:1 D5:1 F#5:1 G5:4', 0.09, 32, -0.25)
    t.beat_(brush, '-x-x', 1, 0.3, 0.2)
    t.beat_(kick, 'x-x-', 1, 0.24)
    t.save('dog', 0.2)


def phones():
    # your call is important to somebody
    t = Tune(64, 92)
    back(t, 'Am7 Am7 Fmaj Fmaj Dm7 Dm7 Em E7 Am7 Am7 Fmaj Fmaj Dm7 E7 Am7 Am7', 4, bass, ep, 0.28, 0.1, 'roll')
    ring = 'A5:.12 C6:.12 ' * 6
    t.line(bell, '-:3 E6:.12 G6:.12 E6:.12 G6:.12 E6:.12 G6:.28 -:12.12 C6:.12 E6:.12 C6:.12 E6:.12 C6:.12 E6:.28 -:12.12 A5:.12 D6:.12 A5:.12 D6:.12 A5:.12 D6:.28', 0.06, 0, 0.5)
    t.line(reed, 'E5:3 C5:1 A4:4 C5:2 A4:2 F4:4 A4:3 D5:1 F5:4 E5:3 G5:1 G#5:4 A5:3 E5:1 C5:4 A4:2 C5:2 F5:4 D5:2 F5:2 E5:2 G#4:2 A4:8', 0.11, 0, -0.2)
    t.line(bell, 'B5:.12 E6:.12 B5:.12 E6:.12 B5:.12 E6:.4', 0.05, 47, -0.5)
    t.beat_(hat, 'x---x-x-', .5, 0.035, 0.4)
    t.save('phones', 0.17)


def opera():
    # places, please
    t = Tune(64, 126)
    back(t, 'Cm Cm G7 G7 G7 G7 Cm Cm Ab Ab Eb Eb Fm G7 Cm G7', 4, tuba, pizz, 0.32, 0.24)
    t.line(brass, 'C5:1.5 D5:.5 D#5:1 G5:1 C6:2 G5:2 F5:1.5 D#5:.5 D5:1 F5:1 B4:2 G4:2 G4:1.5 B4:.5 D5:1 F5:1 G#5:2 F5:2 D#5:1 D5:1 C5:1 B4:1 C5:4', 0.1, 0, -0.1)
    t.line(brass, 'D#5:2 C5:2 G#4:2 C5:2 G5:2 D#5:2 A#4:2 D#5:2 G#5:1 G5:1 F5:1 C5:1 B4:1 D5:1 F5:1 G5:1 C6:2 G5:2 G5:.5 G5:.5 G5:1 -:2', 0.1, 32, -0.1)
    t.line(reed, '-:2 G5:.5 F5:.5 D#5:.5 D5:.5 -:4 -:2 G5:.5 G#5:.5 G5:.5 F5:.5 -:4 ' * 4, 0.07, 0, 0.35)
    t.beat_(snare, 'x-xxx-x-', .5, 0.06, 0.2)
    t.beat_(kick, 'x-x-', 1, 0.26)
    t.save('opera', 0.2)


def hallway():
    # it doesn't have one
    t = Tune(64, 50)
    t.line(pad, 'A2+E3:16 A2+F3:16 A2+E3:16 G#2+E3:16', 0.2, 0)
    t.line(box, 'E5:2 C5:2 A4:4 -:8 F5:2 C5:2 A4:4 -:8 E5:2 C5:2 A4:3 B4:1 C5:4 -:4 B4:2 G#4:2 E4:4 -:8', 0.16, 0, 0.2)
    t.line(bass, '-:12 A1:3 -:13 A1:3 -:13 A1:3 -:13 E1:3', 0.3, 0)
    t.save('hallway', 0.15)


def tide():
    # it's gone out. it'll be back
    t = Tune(96, 92)
    back(t, 'Em C G D Em C Am B7 G D Em Bm C G Am B7'.replace('B7 G', 'B7 G'), 6, squeeze, squeeze, 0.09, 0.035, 'waltz')
    back(t, 'Em C G D Em C Am B7 G D Em Bm C G Am B7', 6, bass, pad, 0.22, 0.03, 'long')
    t.line(squeeze, 'B4:2 E5:1 G5:3 E5:2 D5:1 C5:3 B4:2 D5:1 G5:3 F#5:2 E5:1 D5:3 B4:2 E5:1 G5:3 A5:2 G5:1 E5:3 E5:2 C5:1 A4:3 B4:3 D#5:3', 0.1, 0, -0.25)
    t.line(reed, 'G5:3 B5:2 A5:1 F#5:3 D5:3 E5:2 G5:1 B5:3 A5:2 F#5:1 D5:3 E5:3 G5:2 E5:1 D5:3 B4:3 C5:2 E5:1 A5:3 G5:1 F#5:1 E5:1 D#5:3', 0.1, 48, 0.1)
    t.line(box, '-:3 B5:1 E6:1 G6:1 -:6 ' * 8, 0.07, 0, 0.5)
    t.save('tide', 0.24)


def train():
    # mind the gap, mind the gap, mind the gap
    t = Tune(64, 132)
    back(t, 'G G G7 G7 C C G G D7 C G Em Am D7 G D7', 4, bass, pluck, 0.38, 0.14)
    t.line(slide, 'D5:2 B4:1 G4:1 A4:.5 B4:1.5 D5:2 F5:2 D5:1 B4:1 G4:4 E5:2 C5:1 A4:1 G4:1 A4:1 C5:2 D5:3 B4:1 G4:4', 0.17, 0, -0.2, swing=0.12)
    t.line(slide, 'F#5:2 D5:1 A4:1 G5:2 E5:2 D5:1.5 B4:.5 G4:2 E5:2 G5:2 C5:1 E5:1 A5:2 F#5:1 E5:1 D5:2 G5:4 A5:2 F#5:2', 0.17, 32, -0.2, swing=0.12)
    t.line(pluck, 'G4:.5 B4:.5 D5:.5 B4:.5 G4:.5 B4:.5 D5:.5 B4:.5 ' * 4 + 'C5:.5 E5:.5 G5:.5 E5:.5 C5:.5 E5:.5 G5:.5 E5:.5 ' * 2 + 'G4:.5 B4:.5 D5:.5 B4:.5 G4:.5 B4:.5 D5:.5 B4:.5 ' * 2, 0.1, 0, 0.4)
    t.beat_(brush, 'x-xxx-xx', .5, 0.13, 0.2)
    t.beat_(kick, 'x-x-', 1, 0.2)
    t.save('train', 0.18)


def wob(f, s):
    """What a spoon hears."""
    t = tt(s + 0.25)
    ph = 2 * np.pi * np.cumsum(f * (1 + 0.035 * np.sin(2 * np.pi * 7.5 * t) * np.exp(-t * 2.2))) / R
    return (np.sin(ph) + 0.4 * np.sin(2 * ph) * np.exp(-t * 6)) * env(t, 0.006, 0.28, 0.02)


def jelly():
    # it wobbled first
    t = Tune(64, 112)
    back(t, 'Cmaj Cmaj Am7 Am7 Dm7 G7 Cmaj A7 Dm7 G7 Em Am7 Fmaj Fm Cmaj G7', 4, wob, mar, 0.4, 0.16, 'bossa')
    t.line(wob, 'G5:1 E5:.5 G5:.5 B5:1.5 A5:.5 G5:3 -:1 E5:1 C5:.5 E5:.5 G5:1.5 E5:.5 A4:3 -:1 D5:1 F5:.5 A5:.5 C6:1 A5:1 B5:1.5 G5:.5 F5:1 D5:1 E5:3 C5:1 C#5:2 E5:2', 0.2, 0, -0.15)
    t.line(wob, 'F5:1 A5:1 D6:1.5 C6:.5 B5:1 G5:1 D5:2 G5:1.5 B5:.5 E5:2 C6:1 A5:1 E5:2 A5:2 F5:1 A5:1 G#5:2 F5:1 C5:1 E5:1 G5:.5 E5:.5 C5:2 B4:1 D5:1 F5:2', 0.2, 32, -0.15)
    t.line(bell, '-:3 E6:.5 G6:.5 -:12 ' * 4, 0.07, 0, 0.5)
    t.beat_(block, 'x--x--x---x-x---', .5, 0.1, -0.4)
    t.beat_(brush, '-x-x', 1, 0.16, 0.2)
    t.beat_(kick, 'x--xx--x', .5, 0.2)
    t.save('jelly', 0.2)


def mountain():
    # nearly there. nearly there. nearly there
    t = Tune(96, 118)
    back(t, 'D D G A7 D Bm Em A7 F#m G D Bm Em G A7 D'.replace('F#m', 'Bm'), 6, bass, pizz, 0.3, 0.16, 'waltz')
    t.line(box, 'D5:1 E5:1 F#5:1 A5:3 F#5:1 G5:1 A5:1 D6:3 B5:1 A5:1 G5:1 B5:3 A5:3 E5:3 D5:1 E5:1 F#5:1 A5:3 F#5:1 G5:1 A5:1 D6:3 B5:2 G5:1 E5:3 A5:3 C#5:3', 0.2, 0, -0.2)
    t.line(reed, 'F#5:3 D5:2 F#5:1 G5:3 B5:3 A5:3 F#5:2 A5:1 D5:3 F#5:3 E5:2 G5:1 B5:3 D6:3 B5:3 C#6:2 A5:1 G5:1 F#5:1 E5:1 D5:6', 0.11, 48, 0.1)
    t.line(bell, 'A6:1 -:5 -:6 ' * 8, 0.04, 0, 0.5)
    t.beat_(hat, 'xx-xx-', .5, 0.025, 0.4)
    t.save('mountain', 0.24)


def gameshow():
    # come on down
    t = Tune(64, 140)
    back(t, 'C C F F G G7 C G7 Am D7 G E7 F Fm C G7', 4, bass, organ, 0.4, 0.07)
    t.line(brass, 'G4:.5 C5:.5 E5:1 -:.5 E5:.5 G5:1 C6:2 G5:1 E5:1 A5:1.5 G5:.5 F5:1 A5:1 C6:2 A5:2 B5:1 G5:.5 B5:.5 D6:2 B5:.5 A5:.5 G5:1 F5:2 E5:.5 G5:.5 C6:1 -:2 G5:2 F5:2', 0.1, 0, -0.1)
    t.line(brass, 'E5:.5 A5:.5 C6:1 A5:2 F#5:.5 A5:.5 D6:1 A5:2 B5:1 D6:1 B5:1 G5:1 G#5:1 B5:1 E6:2 C6:1.5 A5:.5 F5:2 G#5:1 C6:1 G#5:2 G5:.5 G5:.5 C6:1 E6:2 D6:1 B5:1 G5:2', 0.1, 32, -0.1)
    t.line(organ, '-:3 C5:.25 E5:.25 G5:.25 C6:.25 ' * 16, 0.04, 0, 0.4)
    t.beat_(snare, '-x-x', 1, 0.13, 0.1)
    t.beat_(kick, 'x-xx', 1, 0.28)
    t.beat_(hat, 'x', .5, 0.05, 0.4)
    t.save('gameshow', 0.17)


def roller():
    # all skate
    t = Tune(64, 118)
    ch = 'Am7 Am7 Dm7 Dm7 G7 G7 Cmaj Cmaj Fmaj Fmaj Bdim Bdim E7 E7 Am7 E7'
    for i, c in enumerate(ch.split()):
        b = CH[c].split()[0]
        up = b[:-1] + str(int(b[-1]) + 1)
        t.line(bass, ''.join(f'{b}:.5 {up}:.5 ' for _ in range(4)), 0.32, i * 4)
        m = '+'.join(CH[c].split()[1:])
        t.line(ep, f'-:.5 {m}:.4 -:.6 {m}:.3 -:.7 {m}:.4 -:.6 {m}:.3', 0.11, i * 4, 0.3)
    t.line(pad, 'E5:4 C5:4 F5:4 D5:4 D5:4 F5:4 E5:4 G5:4 A5:4 F5:4 F5:4 D5:4 E5:4 G#5:4 A5:4 G#5:4', 0.09, 0, 0)
    t.line(brass, '-:2 E5:.5 G5:.5 A5:1 -:4 -:2 F5:.5 A5:.5 C6:1 -:4 -:2 G5:.5 B5:.5 D6:1 -:4 -:2 E5:.5 G5:.5 B5:1 -:4 ', 0.08, 0, -0.2)
    t.line(brass, 'C6:1.5 A5:.5 F5:2 -:4 B5:1.5 G#5:.5 F5:2 -:4 E5:.5 G#5:.5 B5:.5 D6:.5 E6:2 -:4 C6:.5 A5:.5 E5:1 -:2 B5:.5 G#5:.5 E5:1 -:2', 0.08, 32, -0.2)
    t.beat_(kick, 'x', 1, 0.32)
    t.beat_(snare, '-x-x', 1, 0.13, 0.1)
    t.beat_(hat, '-x', .5, 0.09, 0.4)
    t.beat_(hat, 'x', .25, 0.02, -0.3)
    t.save('roller', 0.16)


def library():
    # shh
    t = Tune(96, 84)
    back(t, 'Am F C G Am Dm E7 Am F C Dm Am F G Am E7', 6, pluck, pizz, 0.24, 0.07, 'waltz')
    t.line(ep, 'E5:2 A5:1 G5:2 E5:1 C5:3 A4:3 G5:2 E5:1 C5:2 E5:1 D5:4 B4:2 C5:2 E5:1 A5:3 F5:2 D5:1 F5:3 E5:2 G#4:1 B4:2 D5:1 C5:2 B4:1 A4:3', 0.15, 0, -0.2)
    t.line(reed, 'A5:3 C6:2 A5:1 G5:3 E5:3 F5:2 A5:1 D5:3 E5:4 C5:2 A5:2 G5:1 F5:3 B4:2 D5:1 G5:3 A5:2 E5:1 C5:3 B4:3 G#4:3', 0.09, 48, 0.15)
    t.line(box, '-:4 E6:.5 A6:.5 C7:1 -:6 ' * 8, 0.04, 0, 0.5)
    t.beat_(brush, 'x-----', 1, 0.07, 0.3)
    t.save('library', 0.26)


def choir_note(f, s):
    """Somebody with a very big chest, going aah."""
    t = tt(s + 0.4)
    v = 1 + 0.006 * np.sin(2 * np.pi * 5.1 * t) * np.minimum(1, t * 1.5)
    ph = 2 * np.pi * np.cumsum(f * v) / R
    x = np.zeros(len(t))
    for k in range(1, 22):  # the shape of a mouth, saying it
        q = f * k
        if q > 5200: break
        g = np.exp(-((q - 700) / 190) ** 2) + 0.55 * np.exp(-((q - 1150) / 210) ** 2) + 0.16 * np.exp(-((q - 2700) / 420) ** 2) + 0.28 * np.exp(-q / 330)
        x += g * np.sin(k * ph + k * k * 0.7)
    return 0.6 * x * np.minimum(1, t / 0.09) * np.minimum(1, (s + 0.4 - t) / 0.35)


def choir():
    # the hills come in on two
    t = Tune(64, 76)
    back(t, 'C F C G Am F G C F C Dm Am F C G7 C', 4, organ, pad, 0.07, 0.05, 'long')
    t.line(choir_note, 'E4+G4+C5:3 E4+G4:1 F4+A4+C5:4 E4+G4+C5:2 G4+C5+E5:2 D4+G4+B4:4 E4+A4+C5:2 E4+A4+E5:2 F4+A4+D5:2 F4+A4+C5:2 D4+G4+B4:2 F4+G4+D5:2 E4+G4+C5:4', 0.11, 0, -0.15)
    t.line(choir_note, 'F4+A4+C5:2 A4+C5+F5:2 G4+C5+E5:4 F4+A4+D5:2 A4+D5+F5:2 A4+C5+E5:4 F4+A4+C5:3 A4+D5:1 G4+C5+E5:4 F4+G4+D5:2 D4+G4+B4:2 E4+G4+C5:4', 0.11, 32, -0.15)
    t.line(choir_note, 'C3:4 F2:4 C3:4 G2:4 A2:4 F2:4 G2:4 C3:4 F2:4 C3:4 D3:4 A2:4 F2:4 C3:4 G2:4 C3:4', 0.15, 0, 0.25)
    t.line(bell, '-:3 G5:.5 C6:.5 -:4 ' * 8, 0.035, 0, 0.5)
    t.save('choir', 0.4)


def quarry():
    # very soft shoe
    t = Tune(64, 96)
    back(t, 'Fmaj Fmaj Dm7 Dm7 Gm C7 Fmaj D7 Gm C7 Am7 D7 Gm C7 Fmaj C7', 4, bass, ep, 0.26, 0.07, 'bossa')
    t.line(mar, 'A4:1 C5:.5 E5:.5 -:2 D5:1 C5:.5 A4:.5 -:2 F4:1 A4:.5 C5:.5 -:2 E5:1 D5:.5 A4:.5 -:2 A#4:1 D5:.5 F5:.5 -:1 E5:1 D5:1 C5:.5 G4:.5 -:2 A4:3 -:1 F#4:1 A4:1 C5:1 -:1', 0.2, 0, -0.25)
    t.line(mar, 'D5:1.5 A#4:.5 G4:1 -:1 E5:1.5 C5:.5 G4:1 -:1 G5:1 E5:.5 C5:.5 A4:1 -:1 F#5:1 D5:.5 C5:.5 A4:1 -:1 A#4:1 D5:1 G5:1 F5:1 E5:1 D5:1 C5:1 A#4:1 A4:3 -:1 G4:1 A#4:1 C5:1 -:1', 0.2, 32, -0.25)
    t.beat_(brush, 'x-xx-x-x', .5, 0.09, 0.3)
    t.beat_(block, '------x-------x-', .5, 0.05, -0.4)
    t.beat_(low_drum, 'x-------', .5, 0.16)
    t.save('quarry', 0.2)


def weather():
    # clearing up later, in aisle four
    t = Tune(64, 124)
    back(t, 'Cmaj Am7 Dm7 G7 Cmaj Am7 Dm7 G7 Fmaj Fm Cmaj A7 Dm7 G7 Cmaj G7', 4, bass, organ, 0.3, 0.035, 'bossa')
    t.line(organ, 'E5:1 G5:.5 E5:.5 C5:1 -:1 E5:1 D5:.5 C5:.5 A4:1 -:1 F5:1 A5:.5 F5:.5 D5:1 -:1 B4:1 D5:1 G5:1 -:1 E5:1 G5:.5 B5:.5 C6:1 -:1 A5:1 G5:.5 E5:.5 C5:1 -:1 D5:1 F5:.5 A5:.5 C6:1.5 A5:.5 B5:2 -:2', 0.085, 0, -0.2)
    t.line(slide, 'C6:2 A5:1 F5:1 G#5:2 F5:2 G5:2 E5:1 G5:1 C#5:1 E5:1 A5:2 F5:1 D5:1 A5:2 B5:1 G5:1 F5:2 E5:4 -:4', 0.12, 32, -0.1)
    t.line(bell, '-:3.5 G6:.5 -:4 ' * 8, 0.05, 0, 0.5)
    t.beat_(brush, 'x-x-x-xx', .5, 0.12, 0.2)
    t.beat_(block, 'x--x--x---x-x---', .5, 0.07, -0.4)
    t.beat_(kick, 'x--xx--x', .5, 0.16)
    t.save('weather', 0.18)


def cake():
    # the first dance, and the second, and the one with the uncles
    t = Tune(96, 150)
    back(t, 'C G7 C C F C D7 G7 C G7 C C7 F C G7 C'.replace('D7', 'D'), 6, tuba, brass, 0.26, 0.045, 'waltz')
    t.line(brass, 'G4:1 C5:1 E5:1 G5:3 F5:1 D5:1 B4:1 G4:3 E5:2 D5:1 C5:3 E5:1 G5:1 C6:1 G5:3 A5:2 F5:1 C5:3 G5:2 E5:1 C5:3 F#5:1 A5:1 D5:1 F#5:3 G5:3 -:3', 0.11, 0, -0.2)
    t.line(reed, 'E5:1 G5:1 C6:1 E6:3 D6:1 B5:1 G5:1 F5:3 E5:2 G5:1 C6:3 A#5:2 G5:1 E5:3 F5:1 A5:1 C6:1 F6:3 E6:2 C6:1 G5:3 D6:1 B5:1 G5:1 F5:1 D5:1 B4:1 C5:4 -:2', 0.12, 48, 0.1)
    t.line(bell, 'C6:1 -:2 G6:1 -:2 ' * 16, 0.05, 0, 0.5)
    t.beat_(kick, 'x--', 1, 0.2)
    t.beat_(snare, '-xx', 1, 0.06, 0.2)
    t.save('cake', 0.2)


def golf():
    # quiet, please
    t = Tune(64, 112)
    back(t, 'G G C G Em A7 D D7 G G7 C Cm G Em D7 G', 4, tuba, pizz, 0.24, 0.13)
    t.line(reed, 'D5:1 G5:.5 B5:.5 A5:1 G5:1 E5:1 G5:1 D5:2 E5:1 G5:.5 C6:.5 B5:1 A5:1 G5:3 -:1 E5:1 G5:.5 B5:.5 A5:1 G5:1 E5:1 C#5:1 A4:2 D5:1 F#5:1 A5:1 F#5:1 D5:3 -:1', 0.13, 0, -0.15, swing=0.1)
    t.line(mar, 'B5:1 A5:.5 G5:.5 D5:2 F5:1 G5:.5 B5:.5 D6:2 C6:1 B5:.5 A5:.5 G5:1 E5:1 D#5:1 G5:1 C6:2 B5:1 D6:1 G5:2 E5:1 G5:1 B5:2 A5:1 F#5:.5 A5:.5 C6:1 A5:1 G5:3 -:1', 0.2, 32, 0.1, swing=0.1)
    t.beat_(block, 'x-xx--x-', .5, 0.08, -0.4)
    t.beat_(brush, '-x-x', 1, 0.11, 0.3)
    t.save('golf', 0.18)


def socks():
    # a very long walk, in very soft shoes
    t = Tune(64, 88)
    back(t, 'Am Am Dm Am F C E7 Am Dm Am Bdim E7 Am F E7 Am', 4, bass, pluck, 0.28, 0.07, 'roll')
    t.line(reed, 'E5:1.5 D#5:.25 E5:.25 C5:1 A4:1 B4:.5 C5:.5 B4:.5 G#4:.5 A4:2 F5:1.5 E5:.25 F5:.25 D5:1 A4:1 C5:1 B4:.5 A4:.5 E4:2 A5:1 G5:.5 F5:.5 E5:1 C5:1 G5:1 F5:.5 E5:.5 D5:1 C5:1 B4:1 D5:1 G#4:1 E5:1 A4:3 -:1', 0.12, 0, -0.2)
    t.line(squeeze, 'D5:2 F5:1 A5:1 G5:.5 F5:.5 E5:1 C5:2 B4:1 D5:1 F5:1 G#5:1 B5:1 G#5:.5 F5:.5 E5:2 C5:1 E5:1 A5:2 G5:.5 F5:.5 E5:.5 D5:.5 C5:2 B4:1 D5:.5 C5:.5 B4:1 G#4:1 A4:3 -:1', 0.1, 32, 0.15)
    t.beat_(low_drum, 'x--x--x-', .5, 0.2)
    t.beat_(brush, '--x-x-xx', .5, 0.08, 0.3)
    t.beat_(block, '-x---x--', .5, 0.05, -0.4)
    t.save('socks', 0.2)


def clock():
    # ten to eleven, on the water
    t = Tune(72, 104)
    back(t, 'F C Dm Am Bb F Gm C7 F C Dm Am Bb C7 F C7 Bb F Gm Dm Bb F C7 F', 3, bass, ep, 0.26, 0.07, 'waltz')
    t.line(box, 'C5:1 F5:1 A5:1 G5:2 E5:1 F5:1 A5:1 D6:1 C6:3 D6:2 A#5:1 A5:2 F5:1 G5:1 A#5:1 D5:1 E5:3 C5:1 F5:1 A5:1 G5:2 C6:1 A5:1 F5:1 D5:1 E5:3 D5:1 F5:1 A#5:1 G5:2 E5:1 F5:3 -:3', 0.17, 0, 0.1)
    t.line(squeeze, 'D5:2 F5:1 C5:3 D5:1 A#4:1 G4:1 A4:3 A#4:1 D5:1 F5:1 A5:2 F5:1 G5:1 E5:1 C5:1 F5:3', 0.1, 48, -0.2)
    t.beat_(block, 'xx', .5, 0.045, -0.45)
    t.beat_(hat, '-x', .5, 0.02, 0.45)
    t.save('clock', 0.2)


def pears():
    # roll up, roll up, and then a sit down
    t = Tune(64, 118)
    back(t, 'G G C G D7 D7 G G C Cm G E7 A7 D7 G D7', 4, tuba, pluck, 0.26, 0.1)
    t.line(squeeze, 'D5:.5 G5:.5 B5:1 A5:.5 G5:.5 E5:1 D5:2 B4:1 D5:1 E5:.5 G5:.5 C6:1 B5:.5 A5:.5 G5:1 B5:2 G5:2 F#5:.5 A5:.5 C6:1 B5:.5 A5:.5 F#5:1 E5:1 D5:1 F#5:1 A5:1 B5:1 G5:.5 E5:.5 D5:1 B4:1 G4:3 -:1', 0.11, 0, -0.15, swing=0.1)
    t.line(reed, 'E5:1.5 G5:.5 C6:2 D#5:1.5 G5:.5 C6:2 B5:1 G5:1 D5:2 G#5:1 B5:1 E5:2 C#5:1 E5:1 A5:1 G5:1 F#5:1 A5:1 D5:2 B5:1 A5:.5 F#5:.5 G5:2 A5:1 F#5:1 D5:1 -:1', 0.12, 32, 0.1, swing=0.1)
    t.beat_(brush, '-x-x', 1, 0.11, 0.3)
    t.beat_(kick, 'x---x-x-', .5, 0.17)
    t.save('pears', 0.19)


def exam():
    # you may begin
    t = Tune(64, 116)
    back(t, 'Dm Dm A7 Dm Gm Dm E7 A7 Dm Dm A7 Dm Gm A7 Dm A7', 4, pizz, pizz, 0.3, 0.12)
    t.line(reed, 'D5:.5 -:.5 F5:.5 -:.5 A5:.5 G#5:.5 A5:1 D6:.5 -:.5 A5:.5 -:.5 F5:1 -:1 E5:.5 -:.5 G5:.5 -:.5 C#5:.5 D5:.5 E5:1 F5:.5 E5:.5 D5:1 -:2 A#5:.5 -:.5 G5:.5 -:.5 D5:1 G5:1 A5:.5 -:.5 F5:.5 -:.5 D5:1 F5:1 E5:.5 F5:.5 G#5:.5 B5:.5 D6:1 B5:1 C#6:2 A5:1 -:1', 0.12, 0, -0.2)
    t.line(mar, 'D6:.5 C#6:.5 D6:.5 A5:.5 F5:1 D5:1 F5:.5 E5:.5 F5:.5 A5:.5 D6:2 E6:.5 D6:.5 C#6:.5 A#5:.5 A5:1 G5:1 F5:1 A5:1 D5:2 A#5:.5 A5:.5 G5:.5 D5:.5 A#4:1 D5:1 C#5:.5 E5:.5 G5:.5 A#5:.5 A5:1 G5:1 F5:1 E5:1 D5:2 A4:1 C#5:1 E5:1 -:1', 0.19, 32, 0.15)
    t.beat_(block, 'x-', .5, 0.09, -0.35)
    t.beat_(block, '--------------xx', .5, 0.05, 0.35)
    t.save('exam', 0.18)


def garden():
    # the town band. They're all vegetables
    t = Tune(64, 126)
    back(t, 'C C F C G7 G7 C C F F C A7 D G7 C G7', 4, tuba, brass, 0.28, 0.05)
    t.line(brass, 'G4:.5 C5:.5 E5:1 E5:.5 D5:.5 C5:1 G5:1.5 E5:.5 C5:2 A5:1 G5:.5 F5:.5 A5:1 C6:1 G5:2 E5:2 F5:1 D5:.5 B4:.5 G4:1 B4:1 D5:1 F5:1 E5:.5 D5:.5 B4:1 C5:1 E5:.5 G5:.5 C6:1 G5:1 E5:1 D5:.5 E5:.5 C5:2', 0.11, 0, -0.15)
    t.line(reed, 'A5:.5 C6:.5 F6:1 C6:.5 A5:.5 F5:1 A5:1 F5:1 C5:2 G5:.5 E5:.5 G5:1 C6:1 G5:1 C#6:1 A5:.5 G5:.5 E5:2 F#5:1 A5:1 D6:1 A5:1 B5:1 G5:1 F5:1 D5:1 E5:1 G5:.5 E5:.5 C5:2 G5:1 F5:1 D5:1 -:1', 0.12, 32, 0.1)
    t.beat_(kick, 'x-x-', 1, 0.2)
    t.beat_(snare, '-x-x-x-xx', .5, 0.05, 0.2)
    t.beat_(brush, '-x-x', 1, 0.09, 0.3)
    t.save('garden', 0.19)


def orbit():
    # button eleven, from a long way up
    t = Tune(64, 84)
    back(t, 'Cmaj Am7 Dm7 G7 Cmaj Am7 Fmaj Fm Cmaj Am7 Dm7 G7 Fmaj Fm Cmaj G7', 4, pad, ep, 0.12, 0.09, 'roll')
    t.line(slide, 'E5:3 G5:1 C6:2 A5:2 F5:3 A5:1 G5:4 E5:2 G5:2 B5:2 A5:2 A5:3 C6:1 G#5:4', 0.12, 0, -0.2)
    t.line(bell, 'G5:1 E5:1 C5:2 E5:1 C5:1 A4:2 A5:1 F5:1 D5:2 B4:1 D5:1 G5:2 A5:1 C6:1 E6:2 G#5:1 C6:1 F6:2 E6:2 B5:2 G5:4', 0.09, 32, 0.25)
    t.line(bass, 'C2:3 G2:1 A2:3 E2:1 D2:3 A2:1 G2:3 D2:1 C2:3 G2:1 A2:3 E2:1 F2:3 C3:1 F2:3 C3:1 ' * 2, 0.24)
    t.beat_(brush, 'x-xx', 1, 0.05, 0.3)
    t.save('orbit', 0.2)


def balloon():
    # beep beep
    t = Tune(64, 132)
    back(t, 'F F Bb F C7 C7 F C7 F F Bb F Bb F C7 F', 4, tuba, pluck, 0.26, 0.1)
    t.line(brass, 'F4:.5 A4:.5 C5:.5 F5:.5 E5:.5 C5:1 A4:.5 D5:1 C5:.5 A4:.5 F4:2 D5:.5 F5:.5 A#5:1 A5:.5 F5:.5 D5:1 C5:1.5 A4:.5 F4:2 E4:.5 G4:.5 C5:1 A#4:.5 G4:.5 E4:1 G4:1 A#4:1 D5:.5 C5:.5 A#4:1 A4:.5 C5:.5 F5:1 C5:1 A4:1 G4:.5 A4:.5 G4:3', 0.11, 0, -0.15, swing=0.08)
    t.line(reed, 'C6:1 A5:.5 F5:.5 C5:1 F5:1 A5:1.5 G5:.5 F5:2 D5:.5 F5:.5 A#5:.5 D6:.5 C6:1 A#5:1 A5:1 F5:1 C5:2 A#5:1 D6:.5 A#5:.5 F5:1 D5:1 C5:.5 F5:.5 A5:.5 C6:.5 A5:2 G5:1 E5:.5 G5:.5 A#5:1 G5:1 F5:1 -:1 F5:1 -:1', 0.12, 32, 0.15, swing=0.08)
    t.beat_(brush, '-x-x', 1, 0.11, 0.3)
    t.beat_(kick, 'x-x-', 1, 0.17)
    t.beat_(block, '------x-x-------', .5, 0.07, -0.4)
    t.save('balloon', 0.19)


def party():
    # everybody's here, and they're all tied to something
    t = Tune(96, 126)
    back(t, 'G C D7 G Em Am D7 G C G Am D7 Bm Em Am D7 C D7 Bm Em Am D7 G G C C G Em Am D7 G G', 3, tuba, squeeze, 0.24, 0.05)
    t.line(mar, 'D5:1 G5:1 B5:1 E6:1.5 D6:.5 C6:1 A5:1 F#5:1 D5:1 B5:3 G5:1 B5:1 E6:1 C6:1.5 B5:.5 A5:1 F#5:1 A5:1 C6:1 B5:3 C6:1 E6:1 G6:1 D6:1.5 B5:.5 G5:1 C6:1 B5:1 A5:1 D6:3 B5:1 D6:1 F#6:1 E6:1.5 D6:.5 B5:1 A5:1 C6:1 E6:1 D6:3', 0.17, 0, 0.12, swing=0.05)
    t.line(reed, 'E5:1 G5:1 C6:1 B5:1 A5:1 F#5:1 D5:1.5 F#5:.5 B5:1 G5:3 A5:1 C6:1 E6:1 D6:1 C6:1 A5:1 B5:3 -:1 G5:1 B5:1 C6:2 G5:1 E5:1.5 G5:.5 C6:1 B5:1 G5:1 D5:1 E5:3 A5:1 B5:1 C6:1 A5:1 F#5:1 D5:1 G5:3 G5:2 -:1', 0.13, 48, -0.12, swing=0.05)
    t.line(mar, 'G5:3 C6:3 D6:3 B5:3 E6:3 C6:3 A5:3 B5:3', 0.07, 48, 0.35)
    t.beat_(kick, 'x--', 1, 0.15)
    t.beat_(brush, '-xx', 1, 0.09, 0.3)
    t.beat_(block, '----x-----xx', .5, 0.05, -0.35)
    t.save('party', 0.19)


def lift():
    # going up
    t = Tune(64, 96)
    back(t, 'Cmaj Dm7 Em Fmaj G7 Am7 Bdim Cmaj Fmaj Em Dm7 G7 Cmaj Fmaj G7 Cmaj', 4, bass, ep, 0.24, 0.08, 'roll')
    t.line(mar, 'C5:.5 E5:.5 G5:1 E5:1 G5:1 D5:.5 F5:.5 A5:1 F5:1 A5:1 E5:.5 G5:.5 B5:1 G5:1 B5:1 F5:.5 A5:.5 C6:2 A5:1 B5:1 G5:1 D5:1 G5:1 C6:1 A5:1 E5:2 D6:1 B5:1 F5:1 B5:1 C6:3 -:1', 0.17, 0, 0.1)
    t.line(slide, 'A5:2 F5:1 A5:1 G5:3 E5:1 F5:2 A5:2 G5:1 F5:1 D5:2 E5:2 G5:1 C6:1 A5:2 F5:2 G5:1 F5:1 D5:1 B4:1 C5:4', 0.11, 32, -0.2)
    t.beat_(brush, 'x-xx', 1, 0.07, 0.3)
    t.save('lift', 0.19)


def museum():
    # mind the rope
    t = Tune(64, 92)
    back(t, 'D A7 D G D A7 D A7 Bm G D A7 G D A7 D', 4, pizz, ep, 0.28, 0.07)
    t.line(brass, 'D5:2 F#5:1 A5:1 G5:1.5 F#5:.5 E5:2 F#5:1 D5:1 A4:1 D5:1 B4:3 -:1 D5:2 F#5:1 A5:1 C#6:1.5 B5:.5 A5:2 F#5:1 A5:1 D5:1 F#5:1 E5:3 -:1', 0.09, 0, -0.15)
    t.line(reed, 'B5:1.5 A5:.5 F#5:1 D5:1 G5:1 B5:1 D6:2 A5:1.5 F#5:.5 D5:1 F#5:1 E5:1 C#5:1 A4:2 B4:1 D5:1 G5:1 B5:1 A5:1 F#5:1 D5:2 E5:1 G5:1 F#5:1 E5:1 D5:3 -:1', 0.12, 32, 0.15)
    t.beat_(block, 'x---x-x-', .5, 0.06, -0.35)
    t.beat_(brush, '-x-x', 1, 0.06, 0.3)
    t.save('museum', 0.19)


def beacon():
    # nights
    t = Tune(72, 76)
    back(t, 'Am7 Dm7 G7 Cmaj Fmaj Bdim E7 Am7 Am7 Dm7 G7 Cmaj Fmaj E7 Am7 E7 Fmaj G7 Cmaj Am7 Dm7 E7 Am7 Am7', 3, bass, pad, 0.24, 0.1, 'waltz')
    t.line(squeeze, 'E5:2 C5:1 D5:2 F5:1 B4:2 D5:1 C5:3 A4:2 C5:1 D5:2 F5:1 E5:3 -:3 E5:1 A5:1 C6:1 A5:2 F5:1 D5:2 B4:1 E5:3 C5:2 A4:1 B4:2 G#4:1 A4:3 -:3', 0.11, 0, -0.15)
    t.line(bell, 'A5:2 C6:1 B5:2 D6:1 E6:3 C6:3 F5:1 A5:1 D6:1 B5:2 G#5:1 A5:3 -:3', 0.09, 48, 0.25)
    t.beat_(brush, 'x--', 1, 0.05, 0.3)
    t.save('beacon', 0.2)


def china():
    # tiptoe, and then don't
    t = Tune(64, 104)
    back(t, 'Em Em Am B7 Em C Am B7 G D Em C Am B7 Em B7', 4, pizz, pizz, 0.26, 0.09)
    t.line(box, 'E6:.5 -:.5 B5:.5 -:.5 G5:1 -:1 F#5:.5 G5:.5 B5:1 E5:2 A5:.5 -:.5 C6:.5 -:.5 E6:1 C6:1 B5:.5 A5:.5 F#5:1 D#5:2 E5:.5 G5:.5 B5:.5 E6:.5 D6:1 B5:1 C6:1 G5:1 E5:2 A5:.5 C6:.5 F#5:1 A5:1 C6:1 B5:2 -:2', 0.16, 0, 0.1)
    t.line(reed, 'D5:1 G5:1 B5:1.5 A5:.5 F#5:1 A5:1 D6:2 B5:1 G5:.5 F#5:.5 E5:1 G5:1 C6:1.5 B5:.5 G5:2 A5:1 C6:1 E6:1 C6:1 B5:1 A5:.5 F#5:.5 D#5:1 F#5:1 E5:2 G5:1 B4:1 D#5:2 -:2', 0.12, 32, -0.15)
    t.beat_(block, 'x-------x--x----', .5, 0.05, -0.35)
    t.save('china', 0.19)


def bag():
    # zzz
    t = Tune(72, 66)
    back(t, 'Fmaj Dm7 Bb C7 Fmaj Am7 Bb C7 Fmaj Dm7 Gm C7 Bb C7 F F Bb Am7 Gm C7 Fmaj Bb C7 F', 3, bass, ep, 0.24, 0.09, 'waltz')
    t.line(slide, 'A5:3 F5:2 D5:1 F5:2 A#5:1 G5:3 A5:3 C6:2 A5:1 A#5:1 A5:1 F5:1 G5:3 C6:3 A5:2 F5:1 D5:2 G5:1 E5:3 D5:1 F5:1 A#5:1 G5:2 E5:1 F5:3 -:3', 0.12, 0, -0.15)
    t.line(box, 'D6:1 A#5:1 F5:1 C6:1 A5:1 E5:1 A#5:1 G5:1 D5:1 G5:2 E5:1 F5:1 A5:1 C6:1 D6:2 A#5:1 C6:1 A#5:1 G5:1 A5:3', 0.13, 48, 0.2)
    t.beat_(brush, 'x-x', 1, 0.045, 0.3)
    t.save('bag', 0.2)


def eleven():
    # button eleven, all the way through, with the other half of it
    t = Tune(96, 72)
    back(t, 'Cmaj G7 Am7 Em Fmaj Cmaj Dm7 G7 Cmaj G7 Am7 Em Fmaj G7 Cmaj Cmaj Fmaj Fm Cmaj Am7 Dm7 G7 Cmaj G7 Cmaj G7 Am7 Em Fmaj G7 Cmaj Cmaj', 3, bass, pad, 0.24, 0.11, 'waltz')
    t.line(box, 'E5:2 G5:1 D5:3 C5:2 E5:1 B4:3 A4:1 C5:1 F5:1 E5:3 D5:1 F5:1 A5:1 G5:3 E5:2 G5:1 D6:3 C6:2 E5:1 G5:3 A5:1 C6:1 A5:1 G5:1 F5:1 D5:1 C5:3 -:3', 0.17, 0, -0.1)
    t.line(slide, 'A5:2 F5:1 G#5:3 G5:2 E5:1 C5:3 D5:1 F5:1 A5:1 B5:2 G5:1 E5:3 D5:3', 0.12, 48, 0.2)
    t.line(squeeze, 'C5:2 E5:1 B4:3 A4:2 C5:1 G4:3 F4:1 A4:1 C5:1 B4:1 A4:1 F4:1 E4:3 -:3', 0.1, 72, 0.25)
    t.line(box, 'E5:2 G5:1 D6:3 C6:2 E5:1 G5:3 A5:1 C6:1 A5:1 G5:1 F5:1 D5:1 C5:3 -:3', 0.15, 72, -0.15)
    t.beat_(brush, 'x-x', 1, 0.05, 0.3)
    t.save('eleven', 0.2)


def sea():
    # it's come in, and it's had to duck
    t = Tune(96, 78)
    back(t, 'G Em C D G Bm C D Em Bm C G Am C D G', 6, bass, pad, 0.24, 0.06, 'long')
    back(t, 'G Em C D G Bm C D Em Bm C G Am C D G', 6, bass, ep, 0.0, 0.06, 'roll')
    t.line(squeeze, 'D5:3 B4:2 D5:1 G5:3 E5:3 C5:2 E5:1 G5:2 E5:1 D5:6 B4:2 D5:1 G5:2 A5:1 F#5:3 D5:3 E5:2 G5:1 C5:3 A4:2 B4:1 D5:3', 0.1, 0, -0.2)
    t.line(slide, 'G5:3 E5:2 G5:1 F#5:3 D5:3 E5:2 C5:1 E5:2 G5:1 D5:3 B4:3 C5:2 E5:1 A5:3 G5:2 E5:1 C5:3 D5:2 E5:1 F#5:2 A5:1 G5:3 -:3', 0.13, 48, -0.1)
    t.line(box, '-:3 D6:1 G6:1 B6:1 -:6 -:3 E6:1 G6:1 C7:1 -:6 ' * 4, 0.06, 0, 0.5)
    t.save('sea', 0.21)


def moon():
    # somebody's left the light on
    t = Tune(72, 62)
    back(t, 'Cmaj Am7 Fmaj G7 Em Am7 Dm7 G7 Fmaj Fm Cmaj A7 Dm7 G7 Cmaj Cmaj Fmaj Em Dm7 Cmaj Fmaj G7 Cmaj G7', 3, bass, ep, 0.22, 0.1, 'waltz')
    t.line(box, 'G5:2 E5:1 C6:3 A5:2 F5:1 B5:3 G5:2 B5:1 E6:2 C6:1 A5:1 F5:1 D5:1 G5:3 A5:2 C6:1 G#5:3 G5:2 E5:1 C#6:3 D6:2 A5:1 B5:2 F5:1 E5:3 -:3', 0.14, 0, 0.1)
    t.line(slide, 'A5:2 F5:1 G5:3 F5:2 D5:1 E5:3 A5:1 C6:1 A5:1 B5:2 G5:1 C6:3 -:3', 0.1, 48, -0.2)
    t.line(bell, '-:2 G6:1 -:9 ' * 6, 0.035, 0, 0.5)
    t.save('moon', 0.18)


def winter():
    # it isn't stopping. It's only sat down for a minute
    t = Tune(64, 84)
    back(t, 'Am7 Em Fmaj Cmaj Am7 Em Fmaj G7 Cmaj G7 Am7 Fmaj Cmaj G7 Fmaj Cmaj', 4, bass, pad, 0.22, 0.07, 'long')
    t.line(pizz, 'A3:.5 E4:.5 C4:.5 E4:.5 -:2 E3:.5 B3:.5 G3:.5 B3:.5 -:2 F3:.5 C4:.5 A3:.5 C4:.5 -:2 C4:.5 G4:.5 E4:.5 G4:.5 -:2 ' * 4, 0.13, 0, -0.35)
    t.line(bell, 'E5:1.5 A5:.5 C6:2 B5:1 G5:1 E5:2 A5:1 C6:1 F5:2 G5:3 -:1 E5:1.5 A5:.5 C6:1 E6:1 D6:1 B5:1 G5:2 A5:1 C6:1 D6:2 B5:3 -:1', 0.09, 0, 0.2)
    t.line(reed, 'G5:2 E5:1 G5:1 B5:2 D5:2 C5:1 E5:1 A5:2 G5:1 F5:1 C5:2 E5:1.5 D5:.5 E5:1 G5:1 F5:1 D5:1 B4:2 A4:1 C5:1 F5:1 A5:1 G5:3 -:1', 0.085, 32, -0.1)
    t.beat_(brush, 'x---x---', 1, 0.05, 0.3)
    t.save('winter', 0.18)


def you():
    # button eleven, for once, for whoever's always been playing it
    t = Tune(96, 60)
    back(t, 'Fmaj Cmaj Dm7 Am7 Bb Fmaj Gm C7 Fmaj Cmaj Dm7 Am7 Bb C7 Fmaj Fmaj Bb Am7 Gm Dm7 Bb Am7 Gm C7 Fmaj Cmaj Dm7 Am7 Bb C7 Fmaj Fmaj', 3, bass, ep, 0.22, 0.09, 'waltz')
    t.line(slide, 'A4:2 C5:1 G4:3 F4:2 A4:1 E4:3 D4:1 F4:1 A#4:1 A4:3 G4:1 A#4:1 D5:1 C5:3 A4:2 C5:1 G5:3 F5:2 A4:1 C5:3 D5:1 F5:1 D5:1 C5:1 A#4:1 G4:1 F4:3 -:3', 0.14, 0, -0.1)
    t.line(squeeze, 'D5:2 F5:1 E5:3 D5:2 A#4:1 A4:3 A#4:1 D5:1 F5:1 E5:2 C5:1 D5:3 E5:3', 0.07, 48, 0.2)
    t.line(box, 'A5:2 C6:1 G5:3 F5:2 A5:1 E5:3 D5:1 F5:1 A#5:1 C6:1 A#5:1 G5:1 F5:3 -:3', 0.13, 72, 0.25)
    t.line(pad, 'A3+C4+F4:6 F3+A3+D4:6 D4+F4+A#4:6 C4+F4+A4:6', 0.04, 72, -0.2)
    t.save('you', 0.18)


# ------------------------------------------------------------ and noises

def noises():
    t = tt(0.7)
    f = 150 + 420 * np.minimum(1, t / 0.22) + 45 * np.sin(2 * np.pi * 14 * t) * np.exp(-t * 4)
    put('sounds', 'boing', 0.5 * np.sin(2 * np.pi * np.cumsum(f) / R) * env(t, 0.004, 0.22, 0.1))
    t = tt(0.45)
    f = 210 * np.exp(-t * 6) + 60 + 25 * np.sin(2 * np.pi * 17 * t) * np.exp(-t * 6)
    put('sounds', 'land', 0.55 * np.sin(2 * np.pi * np.cumsum(f) / R) * np.exp(-t * 11))
    t = tt(1.7)
    x = sum(np.sin(2 * np.pi * q * (1 - 0.02 * np.exp(-t * 6)) * t) + 0.4 * np.sin(4 * np.pi * q * t) for q in (311, 370, 466))
    put('sounds', 'whistle', 0.12 * (x + low(noise(len(t)), 4000) * 0.7) * np.minimum(1, t / 0.08) * np.minimum(1, (1.7 - t) / 0.4))
    t = tt(0.8)
    f = 420 + 40 * np.sign(np.sin(2 * np.pi * 21 * t)) - 90 * t
    x = np.tanh(3 * np.sin(2 * np.pi * np.cumsum(f) / R))
    put('sounds', 'baa', 0.28 * low(x, 1700) * np.minimum(1, t / 0.05) * np.minimum(1, (0.8 - t) / 0.25))
    t = tt(0.75)
    put('sounds', 'buzzer', 0.2 * low(np.sign(np.sin(2 * np.pi * 98 * t)) + np.sign(np.sin(2 * np.pi * 104 * t)), 1500) * np.minimum(1, (0.75 - t) / 0.03))
    t = tt(2.4)
    f = 62 + 26 * np.sin(np.pi * t / 2.4) + 3 * np.sin(2 * np.pi * 4 * t)
    put('sounds', 'whale', 0.5 * (np.sin(2 * np.pi * np.cumsum(f * 2) / R) + 0.4 * np.sin(2 * np.pi * np.cumsum(f * 3.02) / R)) * np.sin(np.pi * t / 2.4) ** 0.7)
    put('sounds', 'aah', choir_note(hz(midi('F4')), 0.55) * 0.42)


def cats():
    """Five of them, near enough. A buzz with a mouth on it, opening and shutting."""
    def meow(name, s, notes, open_, rough=0.0, vol=0.3):
        t = tt(s)
        k = t / s
        f = np.interp(k, np.linspace(0, 1, len(notes)), notes) * (1 + 0.012 * np.sin(2 * np.pi * 6.5 * t)) * (1 + rough * low(noise(len(t)), 60))
        p = 2 * np.pi * np.cumsum(f) / R
        w = np.interp(k, np.linspace(0, 1, len(open_)), open_)  # how far open
        x = sum(np.sin(p * n) / n * np.exp(-((n * f - (700 + 1500 * w)) / (500 + 700 * w)) ** 2) for n in range(1, 13)) + 0.35 * np.sin(p)
        put('sounds', name, vol * np.tanh(1.6 * x) * np.minimum(1, t / 0.05) * np.minimum(1, (s - t) / 0.12))
    meow('meow', 0.62, [520, 690, 640, 470], [0.1, 0.9, 0.6, 0.0])
    meow('yell', 1.35, [430, 760, 800, 770, 720, 430], [0.2, 1.0, 1.0, 0.9, 0.7, 0.1], 0.5, 0.42)
    meow('mrrp', 0.34, [380, 520, 760], [0.0, 0.3, 0.5], 0.9, 0.26)
    t = tt(2.6)
    b = np.maximum(0, np.sin(2 * np.pi * 25 * t)) ** 3
    x = low(noise(len(t)), 420) * b * (0.65 + 0.35 * np.sin(2 * np.pi * t / 1.3))
    put('sounds', 'purr', 2.2 * x * np.minimum(1, t / 0.25) * np.minimum(1, (2.6 - t) / 0.5))


def bone():
    """A trombone, holding one for as long as you like (it goes round), and a short one with a stop on it."""
    def blow(t, f, wob):
        p = 2 * np.pi * f * t + wob * np.sin(2 * np.pi * 5.5 * t)
        x = sum(np.sin(p * n + 0.4 * n * n) * (n / 3.0 if n < 3 else 1.0) * np.exp(-n / 3.4) for n in range(1, 15))
        return np.tanh(1.5 * x / np.abs(x).max())
    put('sounds', 'bone', 0.4 * blow(tt(2.0), 233.0, 0.12))
    t = tt(0.8)
    put('sounds', 'mwap', 0.42 * low(blow(t, 233.0 * (1 - 0.05 * np.exp(-t * 14)), 0.1), 2600) * np.minimum(1, t / 0.05) * np.minimum(1, (0.8 - t) / 0.3))


ALL = [title, motel, evening, breakfast, luggage, laundry, dog, phones, opera, hallway, tide, train, jelly, mountain, gameshow, roller, library, choir, quarry, weather, cake, golf, socks, clock, pears, exam, garden, orbit, balloon, party, lift, museum, beacon, china, bag, eleven, sea, moon, winter, you, noises, cats, bone]
if __name__ == '__main__':
    want = sys.argv[1:]
    for f in ALL:
        if not want or f.__name__ in want:
            rng = np.random.default_rng(zlib.crc32(f.__name__.encode()))
            f()
