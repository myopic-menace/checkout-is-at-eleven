"""Puts the recorded sounds in the game. Everett picked each take by ear; the takes are in art/sounds.

    python art/src/build_takes.py      (needs numpy and soundfile)

Every other sound is made from arithmetic, in build_audio.py. To swap a take, replace its file and run this.
"""
import os
import numpy as np
import soundfile

HERE = os.path.dirname(os.path.abspath(__file__))
R = 32000
LOOPS = ['airnight']
# How loud each one is at its loudest (a loop: on the whole), in decibels as ears weigh them. Close to the sound
# each one took over from, except that the creak and the owl used to be louder than everything round them.
TAKES = {'airnight': -23.5, 'door': -21, 'creak': -15, 'paper': -17.5, 'splash': -18, 'munch': -18.5, 'cheer': -16.5, 'hoot': -11}


def loudness(x, whole):
    """The weighting that broadcasters use, done on the spectrum. whole: all of it, not only the loudest third of a second."""
    z = np.exp(-2j * np.pi * np.fft.rfftfreq(len(x), 1 / R) / 48000)
    h = (1.53512485958697 - 2.69169618940638 * z + 1.19839281085285 * z ** 2) / (1 - 1.69065929318241 * z + .73248077421585 * z ** 2)
    h *= (1 - 2 * z + z ** 2) / (1 - 1.99004745483398 * z + .99007225036621 * z ** 2)
    k = np.fft.irfft(np.fft.rfft(x) * h, len(x)) ** 2
    if not whole:
        n = min(len(k), int(.35 * R))
        c = np.cumsum(np.r_[0, k])
        k = (c[n:] - c[:-n]).max() / n
    return -.691 + 10 * np.log10(np.mean(k) + 1e-12)


if __name__ == '__main__':
    for name, goal in TAKES.items():
        x, r = soundfile.read(os.path.join(HERE, '../sounds', name + '.flac'))
        # to our rate on the spectrum, which takes the end as joined to the beginning: just right for a loop
        n = round(len(x) * R / r)
        x = np.fft.irfft(np.fft.rfft(x)[:n // 2 + 1], n) * n / len(x)
        for _ in range(6):  # what pokes out over the top is rounded off, which costs a little loudness: go round again
            x = x * 10 ** ((goal - loudness(x, name in LOOPS)) / 20)
            a = np.abs(x)
            x = np.where(a > .6, np.sign(x) * (.6 + .28 * np.tanh((a - .6) / .28)), x)
        with soundfile.SoundFile(os.path.join(HERE, '../../game/sounds', name + '.ogg'), 'w', R, 1, format='OGG', subtype='VORBIS') as f:
            for i in range(0, n, 8192):  # in slices: the encoder falls over when handed a long sound whole
                f.write(x[i:i + 8192])
        print(name, round(n / R, 1), 's')
