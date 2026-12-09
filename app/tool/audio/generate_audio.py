"""Generates MindRush's original music loops and sound effects.

Everything is synthesized here (no samples), so the audio is the project's
own. Run from app/:  python3 tool/audio/generate_audio.py
Output: assets/audio/*.wav (mono, 16-bit). Music loops are seamless.
"""
import os
import wave

import numpy as np

OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'audio')
SR_SFX = 44100
SR_MUSIC = 24000
rng = np.random.default_rng(7)


def hz(note):
    """MIDI note number to frequency."""
    return 440.0 * 2 ** ((note - 69) / 12)


def lowpass(x, cutoff, sr):
    """One-pole low-pass, vectorized enough for our lengths."""
    a = np.exp(-2 * np.pi * cutoff / sr)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def env(n, sr, a=0.005, d=0.1, s=0.0, r=0.05, hold=None):
    """ADSR envelope of n samples; hold = sustain time before release."""
    t = np.arange(n) / sr
    hold = hold if hold is not None else max(0.0, n / sr - a - d - r)
    e = np.zeros(n)
    e = np.where(t < a, t / max(a, 1e-6), e)
    dec = (t >= a) & (t < a + d)
    e = np.where(dec, 1 - (1 - s) * (t - a) / max(d, 1e-6), e)
    sus = (t >= a + d) & (t < a + d + hold)
    e = np.where(sus, s, e)
    rel = t >= a + d + hold
    e = np.where(rel, s * np.clip(1 - (t - a - d - hold) / max(r, 1e-6), 0, 1), e)
    return e


def osc(kind, f, n, sr, detune=0.0):
    t = np.arange(n) / sr
    ph = 2 * np.pi * f * (1 + detune) * t
    if kind == 'sine':
        return np.sin(ph)
    if kind == 'tri':
        return 2 / np.pi * np.arcsin(np.sin(ph))
    if kind == 'soft_saw':  # first harmonics only: warm, not buzzy
        return sum(np.sin(k * ph) / k for k in range(1, 7)) * 0.6
    if kind == 'soft_square':
        return sum(np.sin(k * ph) / k for k in (1, 3, 5, 7)) * 0.8
    raise ValueError(kind)


def write(name, x, sr, peak=0.89):
    x = x / max(1e-9, np.max(np.abs(x))) * peak
    data = (x * 32767).astype('<i2')
    with wave.open(os.path.join(OUT, name), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(data.tobytes())


def tone(f, dur, kind='sine', sr=SR_SFX, **e):
    n = int(dur * sr)
    return osc(kind, f, n, sr) * env(n, sr, **e)


def seq(parts, sr=SR_SFX):
    """parts: list of (start_seconds, signal). Mixes into one buffer."""
    n = max(int(s * sr) + len(x) for s, x in parts)
    out = np.zeros(n)
    for s, x in parts:
        i = int(s * sr)
        out[i:i + len(x)] += x
    return out


# ---------------------------------------------------------------- SFX

def sfx():
    sr = SR_SFX
    # Tap: short soft click.
    n = int(0.05 * sr)
    click = osc('sine', 1800, n, sr) * env(n, sr, a=0.001, d=0.04)
    click += rng.normal(0, 0.15, n) * env(n, sr, a=0.0005, d=0.01)
    write('tap.wav', click, sr, peak=0.5)

    # Correct: bright rising two-note chime.
    bell = lambda f, d: tone(f, d, 'sine', a=0.003, d=d * 0.9) + 0.35 * tone(
        f * 2, d, 'sine', a=0.003, d=d * 0.5)
    write('correct.wav', seq([(0, bell(hz(81), 0.25)), (0.09, bell(hz(88), 0.45))]), sr, 0.8)

    # Wrong: low falling double buzz.
    def buzz(f0, f1, d):
        n = int(d * sr)
        f = np.linspace(f0, f1, n)
        ph = 2 * np.pi * np.cumsum(f) / sr
        x = sum(np.sin(k * ph) / k for k in (1, 3, 5)) * env(n, sr, a=0.005, d=d * 0.8)
        return lowpass(x, 1800, sr)
    write('wrong.wav', seq([(0, buzz(220, 180, 0.16)), (0.14, buzz(175, 130, 0.28))]), sr, 0.7)

    # Timeout: soft descending three tones.
    write('timeout.wav', seq([(i * 0.11, tone(hz(n), 0.22, 'tri', a=0.004, d=0.2))
                              for i, n in enumerate((67, 63, 58))]), sr, 0.6)

    # Tick: clock tick for the last seconds.
    n = int(0.06 * sr)
    tick = osc('sine', 2500, n, sr) * env(n, sr, a=0.0005, d=0.03)
    tick += 0.5 * osc('sine', 1250, n, sr) * env(n, sr, a=0.0005, d=0.05)
    write('tick.wav', tick, sr, peak=0.45)

    # Countdown 3-2-1 beep, and the higher "go".
    write('countdown.wav', tone(hz(72), 0.18, 'tri', a=0.003, d=0.17), sr, 0.6)
    write('go.wav', tone(hz(84), 0.4, 'tri', a=0.003, d=0.38)
          + 0.5 * tone(hz(79), 0.4, 'sine', a=0.003, d=0.38), sr, 0.7)

    # Finish: short ascending fanfare.
    notes = [(0.0, 72), (0.12, 76), (0.24, 79), (0.38, 84)]
    parts = [(s, tone(hz(m), 0.5 if m == 84 else 0.2, 'soft_saw', a=0.005, d=0.4 if m == 84 else 0.18))
             for s, m in notes]
    parts.append((0.38, 0.6 * tone(hz(76), 0.6, 'sine', a=0.01, d=0.55)))
    write('finish.wav', lowpass(seq(parts), 5000, sr), sr, 0.75)

    # Coin: classic two-step sparkle.
    write('coin.wav', seq([(0, tone(hz(83), 0.08, 'soft_square', a=0.001, d=0.07)),
                           (0.07, tone(hz(88), 0.35, 'soft_square', a=0.001, d=0.33))]), sr, 0.5)

    # Level up: arpeggio up an octave plus shimmer.
    arp = [(i * 0.07, tone(hz(m), 0.3, 'tri', a=0.002, d=0.28))
           for i, m in enumerate((72, 76, 79, 84, 88, 91))]
    arp.append((0.42, 0.5 * tone(hz(96), 0.6, 'sine', a=0.01, d=0.58)))
    write('level_up.wav', seq(arp), sr, 0.7)

    # Purchase: cash-register-like ding + coin.
    write('purchase.wav', seq([(0, tone(hz(91), 0.5, 'sine', a=0.001, d=0.48)),
                               (0, 0.4 * tone(hz(103), 0.3, 'sine', a=0.001, d=0.28)),
                               (0.1, tone(hz(84), 0.3, 'soft_square', a=0.001, d=0.28) * 0.4)]), sr, 0.6)


# ---------------------------------------------------------------- music

class Track:
    def __init__(self, bpm, bars, sr=SR_MUSIC):
        self.sr = sr
        self.beat = 60 / bpm
        self.length = int(round(bars * 4 * self.beat * sr))
        self.buf = np.zeros(self.length + sr * 3)  # room for tails

    def at(self, beat):
        return int(round(beat * self.beat * self.sr))

    def add(self, beat, x, gain=1.0):
        i = self.at(beat)
        self.buf[i:i + len(x)] += x * gain

    def note(self, beat, midi, beats, kind, gain, **e):
        n = int(beats * self.beat * self.sr)
        self.add(beat, osc(kind, hz(midi), n, self.sr) * env(n, self.sr, **e), gain)

    def pad(self, beat, chord, beats, gain):
        n = int(beats * self.beat * self.sr)
        e = env(n, self.sr, a=0.4, d=0.3, s=0.8, r=0.6, hold=max(0, n / self.sr - 1.3))
        x = sum(osc('soft_saw', hz(m), n, self.sr, d) for m in chord for d in (-0.003, 0.003))
        self.add(beat, lowpass(x * e, 1100, self.sr), gain)

    def kick(self, beat, gain):
        n = int(0.25 * self.sr)
        t = np.arange(n) / self.sr
        f = 50 + 90 * np.exp(-t * 30)
        x = np.sin(2 * np.pi * np.cumsum(f) / self.sr) * np.exp(-t * 14)
        self.add(beat, x, gain)

    def hat(self, beat, gain, dur=0.05):
        n = int(dur * self.sr)
        x = rng.normal(0, 1, n)
        x = x - lowpass(x, 6000, self.sr)  # high-pass
        self.add(beat, x * np.exp(-np.arange(n) / self.sr * 60), gain)

    def clap(self, beat, gain):
        n = int(0.18 * self.sr)
        x = rng.normal(0, 1, n)
        x = lowpass(x, 3500, self.sr) - lowpass(x, 900, self.sr)
        self.add(beat, x * np.exp(-np.arange(n) / self.sr * 22), gain)

    def render(self, name):
        # Wrap the tail into the start so the loop is seamless.
        out = self.buf[:self.length].copy()
        tail = self.buf[self.length:]
        out[:len(tail)] += tail
        # Gentle echo for space (also wrapped).
        d = int(self.beat * 0.75 * self.sr)
        echo = np.roll(out, d) * 0.22 + np.roll(out, 2 * d) * 0.09
        write(name, out + echo, self.sr, peak=0.8)


def menu_music():
    # Calm and friendly: A minor, i-VI-III-VII, 92 BPM, 16 bars.
    t = Track(92, 16)
    prog = [(57, [57, 60, 64]), (53, [53, 57, 60]), (48, [55, 60, 64]), (55, [55, 59, 62])]
    for bar in range(16):
        root, chord = prog[bar % 4]
        b = bar * 4
        t.pad(b, chord, 4, 0.10)
        t.note(b, root - 12, 2.8, 'sine', 0.55, a=0.01, d=0.3, s=0.7, r=0.3)
        t.note(b + 3, root - 12, 0.9, 'sine', 0.4, a=0.01, d=0.2, s=0.6, r=0.2)
        # Plucked arpeggio, 8ths.
        arp = [chord[0] + 12, chord[1] + 12, chord[2] + 12, chord[1] + 12] * 2
        for i, m in enumerate(arp):
            t.note(b + i * 0.5, m, 0.5, 'tri', 0.16, a=0.003, d=0.35)
        if bar >= 4:
            for i in range(4):
                t.hat(b + i + 0.5, 0.05)
        if bar >= 8:
            t.kick(b, 0.5)
            t.kick(b + 2, 0.4)
    # Bell melody over bars 8-15.
    mel = [(0, 76, 1.5), (1.5, 74, 0.5), (2, 72, 2), (4, 72, 1.5), (5.5, 74, 0.5), (6, 76, 1),
           (7, 79, 1), (8, 79, 1.5), (9.5, 76, 0.5), (10, 74, 2), (12, 74, 1), (13, 72, 1),
           (14, 71, 2)]
    for rep in (32, 48):
        for s, m, d in mel:
            t.note(rep + s, m, d, 'sine', 0.22, a=0.005, d=d * 0.6, s=0.2, r=0.2)
    t.render('music_menu.wav')


def game_music():
    # Driving but light: D minor, i-VI-III-VII, 122 BPM, 16 bars.
    t = Track(122, 16)
    prog = [(50, [62, 65, 69]), (46, [62, 65, 70]), (53, [60, 65, 69]), (48, [60, 64, 67])]
    for bar in range(16):
        root, chord = prog[bar % 4]
        b = bar * 4
        t.pad(b, [m - 12 for m in chord], 4, 0.06)
        for i in range(8):  # 8th-note bass, octave bounce
            m = root - 12 + (12 if i % 2 else 0)
            t.note(b + i * 0.5, m, 0.45, 'soft_square', 0.22, a=0.003, d=0.2, s=0.4, r=0.05)
        for i in range(16):  # 16th arpeggio
            m = chord[i % 3] + (12 if (i // 3) % 2 else 0)
            t.note(b + i * 0.25, m, 0.25, 'tri', 0.07, a=0.002, d=0.18)
        for i in range(4):
            t.kick(b + i, 0.55)
            t.hat(b + i + 0.5, 0.07)
        if bar % 2 == 1 or bar >= 8:
            t.clap(b + 1, 0.18)
            t.clap(b + 3, 0.18)
        if bar >= 8:
            for i in range(8):
                t.hat(b + i * 0.5 + 0.25, 0.03, 0.03)
    t.render('music_game.wav')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    sfx()
    menu_music()
    game_music()
