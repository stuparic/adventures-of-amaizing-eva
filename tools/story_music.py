"""Render the storybook score offline. Requires numpy, scipy and soundfile."""
import functools
import os
from pathlib import Path
import random
import sys
import urllib.parse
import urllib.request

import numpy as np
from scipy import signal
import soundfile as sf

RATE = 32000
OUT = Path(__file__).resolve().parents[1] / 'audio' / 'storybook'
CACHE = Path(os.getenv('VSCO_CACHE', Path.home() / '.cache' / 'eva-vsco'))
SOURCE = 'https://raw.githubusercontent.com/sgossner/VSCO-2-CE/440300901dfe9275fd84e0b7763af1f8443ae62e/'
# Filename octaves differ across recording sessions. Keys here are sounding MIDI notes.
BANK = {
    'p': ('Keys/Upright Nr1/UR1_{}_pp_RR1.wav', 'C3 G3 C4 G4 C5 G5 C6', 0),
    'h': ('Strings/Harp/KSHarp_{}_mf.wav', 'C3 E3 G3 B3 D4 F4 A4 C5 E5 G5 B5 D6', 0),
    'b': ('Strings/Cello Section/pizzT/pizzT_{}_v1_RR1.wav', 'G1 B1 D2 A2 C3', 12),
    'v': ('Strings/Violin Section/Pizz/VlnEns_Pizz_{}_v1_rr1.wav', 'G2 B2 D3 A3 C4 E4 G4 B4', 12),
    's': ('Strings/Violin Section/susVib/VlnEns_susVib_{}_v1.wav', 'G2 B2 D3 A3 C4 E4 G4', 12),
    'f': ('Woodwinds/Flute/expvib/LDFlute_expvib_{}_v1_1.wav', 'C3 E3 A3 C4 E4 A4 C5', 12),
}
NOTES = dict(zip('CDEFGABcdefga', [60,62,64,65,67,69,71,72,74,76,77,79,81]))
CHORDS = {
    'C': (36,52,55,60,64), 'G': (43,50,55,59,62), 'A': (45,52,57,60,64),
    'F': (41,48,53,57,60), 'D': (38,50,53,57,62), 'E': (40,52,55,59,64),
}
# Six eighth-note pulses per bar. Dash sustains, dot leaves room for a breath.
VERSE = [
    ('CGAFFGCG', 'E-Gc-- B-AG-D E--.EG A-GF-- A-cd-c B--G-D E-GC-- D---.G'),
    ('CFAGFDCG', '.GAGE- F-Ac-A E-GA-c B-GD-- A--cAF D-FAD- E--GEC D---..'),
    ('ACFGADGG', 'A-.E-A c-BG-E F-AC-F G--.GA c-ec-A d--A-F G-AB-D G---..'),
    ('DFCAFDGG', 'D--FA- c-AF-- E-Gc-B A--E-. F-AG-F D-FA-c B-A.GD G---..'),
    ('FCEAFDCG', 'c--A-G E--.EG B-GE-- A--c-B A-FC-F A---.D E-Gc-- d---..'),
    ('CGAFDGCG', 'G-E.GE D-G.BG A-E.AB c--A-F D-FA-- B-dB-G c-GE-- D--.EG'),
    ('AEFCDFGG', 'E--Ac- B-GE-- F--.AC G-EG-- A--d-c A-F.AB d--BAG G---..'),
    ('CDFGECFG', 'c-GE-G A-FD-- C-FAC- B--.DG E-GB-- c--.GE F-AC-F G---..'),
]
BRIDGE = [
    ('FAECDFGG', 'A--c-d e--c-A B-GE-G c--G-- d-cAF- A--F-A G-Bd-B G---..'),
    ('ACFCDAGG', 'c--e-c G--E-G F-AC-F E---.G A-dc-A c--A-E D-GAB- d---..'),
    ('DCGEFDCG', 'F-Ad-- e-dc-G B--d-B G--E-- A-cA-F D--.FA G-EGC- D---..'),
    ('FEADFCGG', 'A--F-A B--G-B c-ec-A d--A-- F-GAc- G--E-G B-AG-D G---..'),
]
# Island, verse, bridge, key offset, dotted-quarter tempo, lead instruments.
SCORES = {
    'livada': (0,0,2,69,'pfh'), 'plaza': (1,2,5,76,'hvp'),
    'dzungla': (2,3,0,81,'vfp'), 'pustinja': (3,1,2,64,'fhp'),
    'sneg': (4,0,3,56,'hph'), 'vulkan': (6,2,0,77,'pfv'),
    'podvodni': (7,3,-2,55,'hfp'), 'oblaci': (4,1,5,62,'fph'),
    'pecina': (3,0,-3,60,'phv'), 'bajka': (0,3,5,63,'hfp'),
    'slatkisi': (5,2,3,79,'vph'), 'svemir': (6,1,4,53,'hph'),
    'mocvara': (2,0,-2,65,'pvh'), 'bambus': (1,3,0,73,'fvh'),
    'rif': (7,1,2,75,'vhp'),
}


@functools.lru_cache(None)
def sample(path):
    file = CACHE / Path(path).name
    if not file.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(SOURCE + urllib.parse.quote(path), timeout=45) as response:
            file.write_bytes(response.read())
    wave, rate = sf.read(file, always_2d=True, dtype='float32')
    wave = wave.mean(axis=1)
    wave = signal.sosfilt(signal.butter(2, 64, 'highpass', fs=rate, output='sos'), wave)
    start = np.argmax(abs(wave) > .045 * abs(wave).max())
    return wave[max(0, start - int(rate * .006)):], rate


@functools.lru_cache(None)
def voice(inst, pitch):
    pattern, names, shift = BANK[inst]
    pitches = {NOTES[n[0]] + (int(n[1]) - 4) * 12 + shift: n for n in names.split()}
    key = min(pitches, key=lambda k: abs(k - pitch))
    wave, rate = sample(pattern.format(pitches[key]))
    ratio = rate / RATE * 2 ** ((pitch - key + (.08 if inst == 'h' else 0)) / 12)
    wave = np.interp(np.arange(0, min(len(wave), rate * 5), ratio), np.arange(len(wave)), wave)
    rms = np.sqrt(np.mean(wave[:RATE // 2] ** 2))
    return wave / rms


class Ensemble:
    def __init__(self, seconds, seed):
        self.rng = random.Random(seed)
        self.audio = np.zeros((round(seconds * RATE), 2))

    def play(self, inst, note, time, length, gain):
        start = round((time + self.rng.uniform(-.016, .016)) * RATE)
        sustain = inst in 'fs'
        release = .18 if sustain else .41
        wave = voice(inst, note)[:round((length + release) * RATE)].copy()
        attack = round(RATE * {'f': .045, 's': .31}.get(inst, .003))
        fade = min(round(release * RATE), len(wave) // 2)
        wave[:attack] *= np.linspace(0, 1, attack)
        wave[-fade:] *= np.linspace(1, 0, fade) ** 2
        pan = {'p': -.12, 'h': .24, 's': -.27, 'f': .06, 'v': .18, 'b': -.07}[inst]
        wave *= gain * self.rng.uniform(.91, 1.08)
        idx = np.arange(start, start + len(wave)) % len(self.audio)
        self.audio[idx, 0] += wave * (1 - pan)
        self.audio[idx, 1] += wave * (1 + pan)

    def export(self, name, loop=True):
        # Circular convolution keeps the room tail across the loop boundary.
        rng = np.random.default_rng(321)
        t = np.arange(int(1.6 * RATE)) / RATE
        for channel in self.audio.T:
            impulse = rng.normal(size=len(t)) * np.exp(-5.1 * t)
            impulse[t < .023] = 0
            impulse = signal.sosfilt(signal.butter(2, 4200, fs=RATE, output='sos'), impulse)
            impulse *= .27 / np.linalg.norm(impulse)
            wet = signal.oaconvolve(channel, impulse)
            channel += wet[:len(channel)]
            if loop:
                channel[:len(impulse)-1] += wet[len(channel):]
        if not loop:
            self.audio[-RATE:] *= np.linspace(1, 0, RATE)[:, None]
        self.audio *= .118 / np.sqrt(np.mean(self.audio ** 2))
        self.audio = .91 * np.tanh(self.audio / .91)
        sf.write(OUT / (name + '.ogg'), self.audio, RATE, subtype='VORBIS', compression_level=.72)
        print(name, round(len(self.audio) / RATE, 2), flush=True)


def render(name):
    verse, bridge, shift, tempo, leads = SCORES[name]
    band = Ensemble(24 * 120 / tempo, name)
    chord_a, tune_a = VERSE[verse]
    chord_b, tune_b = BRIDGE[bridge]
    chords = chord_a + chord_b + chord_a[:6] + 'DG'
    bars = tune_a.split() + tune_b.split() + tune_a.split()[:6] + ['F-AD-F', 'G---..']
    # A little push through the phrase, a breath at each cadence.
    durations = np.tile([1, .988, .982, 1.026, .996, .979, .984, 1.045], 3)
    clock = np.cumsum(np.r_[0, durations]) * (24 * 120 / tempo) / durations.sum()
    for i, (chord, bar) in enumerate(zip(chords, bars, strict=True)):
        assert len(bar) == 6, bar
        start = clock[i] + .04
        unit = (clock[i+1] - clock[i]) / 6
        root, low, mid, high, top = [n + shift for n in CHORDS[chord]]
        lead = leads[i // 8]
        band.play('b' if tempo >= 65 else 'p', root, start, unit * 3.6, .48)
        backing = 'h' if lead == 'p' else 'p'
        pattern = [(1, mid), (2, high), (3, top), (5, high)]
        if (i + verse) % 3 == 1:
            pattern = [(0, low), (2, mid), (3, high), (4, mid)]
        if i % 4 == 3:
            pattern = [(1, mid), (1.08, high), (3, low)]
        for when, pitch in pattern:
            band.play(backing, pitch, start + when * unit, 2.4 * unit, .255 if when == 3 else .21)
        if i in (3, 7, 11, 15, 19, 23):
            for j, pitch in enumerate([mid, high, top]):
                band.play('h', pitch + 12, start + unit * (4 + j * .59), .68, .19 + .03 * j)
        if i >= 8 and i % 8 != 7:
            band.play('s', high, start - .1, unit * 5.6, .115)
        if tempo >= 69 and i % 4 != 3:
            band.play('v', mid + 12, start + unit * 3.04, .44, .19)
        for j, char in enumerate(bar):
            if char in '.-':
                continue
            beats = 1
            while j + beats < 6 and bar[j + beats] == '-':
                beats += 1
            pitch = NOTES[char] + shift
            if lead == 'f' and pitch < 59:
                pitch += 12
            duration = unit * beats * (.84 if lead == 'f' else 1.22)
            accent = [1, .77, .84, .94, .8, .73][j]
            strength = {'f': .53, 'h': .78, 'p': .82, 'v': .74}[lead]
            band.play(lead, pitch, start + unit * j, duration, strength * accent)
    band.export(name)


CUES = {'star': [72], 'checkpoint': [67, 74], 'heart': [64, 67, 72, 76]}


def cue(name):
    band = Ensemble(1.1 + .09 * len(CUES[name]), name)
    for j, pitch in enumerate(CUES[name]):
        band.play('h', pitch, .025 + j * .09, .42, .75)
    band.export(name, False)


def victory():
    band = Ensemble(5.4, 97)
    for j, pitch in enumerate([62, 66, 69, 74, 73, 71, 69, 76, 78]):
        time = [.04, .2, .38, .59, .99, 1.18, 1.43, 1.82, 2.23][j]
        band.play('p', pitch, time, 1.05 if j < 8 else 2.4, .8)
        band.play('h', pitch + 12, time + .03, .89, .34)
    for j, chord in enumerate([[50, 57, 66], [43, 59, 67], [45, 57, 64], [50, 57, 66, 69, 74]]):
        for k, note in enumerate(chord):
            band.play('p', note, [.04, .98, 1.69, 2.23][j] + k * .028, 1.6, .38)
    band.export('bravo', False)


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    for title in sys.argv[1:] or [*SCORES, 'bravo', *CUES]:
        if title == 'bravo':
            victory()
        elif title in CUES:
            cue(title)
        else:
            render(title)
