"""Kratki originalni zvuci prijatelja. Generisanje van igre, samo standardni Python."""
import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "audio" / "pets"
RATE = 24000
TAU = math.tau


def render(name, duration, notes):
    rng = random.Random(name)
    samples = [0.0] * int(RATE * duration)
    for start, length, low, high, gain in notes:
        phase = 0.0
        noise = 0.0
        for j in range(int(RATE * length)):
            i = int(start * RATE) + j
            if i >= len(samples):
                break
            t = j / RATE
            u = t / length
            freq = low * (high / low) ** u
            phase += TAU * freq / RATE * (1 + .025 * math.sin(t * TAU * 7))
            env = math.sin(math.pi * u) ** 1.5
            noise = .82 * noise + .18 * rng.uniform(-1, 1)
            sound = math.sin(phase) + .19 * math.sin(2 * phase)
            if name == "purr":
                sound = (.5 * sound + 1.9 * noise) * (.64 + .36 * math.sin(25 * TAU * t))
                env *= .77 + .23 * math.sin(t * TAU * 1.7)
            elif name in ("woof", "baa", "croak", "rumble"):
                sound += .42 * math.sin(3 * phase) + .23 * math.sin(4 * phase) + .65 * noise
                if name in ("croak", "baa"):
                    sound *= .79 + .21 * math.sin(t * TAU * 20)
            elif name in ("chime", "tap"):
                env = min(1, t / .009) * math.exp(-6 * u) * min(1, (1-u)*20)
                sound += .28 * math.sin(phase * 2.74)
            elif name in ("wings", "rustle"):
                sound = noise * (1 + .65 * math.sin(TAU * 12 * t)) + .12 * sound
            samples[i] += sound * env * gain
    gain = .69 / max(abs(v) for v in samples)
    with wave.open(str(ROOT / (name + ".wav")), "wb") as out:
        out.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        out.writeframes(struct.pack("<%dh" % len(samples), *(round(v * gain * 32767) for v in samples)))


if __name__ == "__main__":
    ROOT.mkdir(exist_ok=True)
    render("purr", 1.28, [(0, 1.28, 125, 104, 1)])
    render("woof", .62, [(0,.21,420,178,1),(.27,.33,460,155,.8)])
    render("chirp", .62, [(0,.16,1180,2080,.7),(.18,.2,1420,930,1),(.4,.18,1140,1680,.8)])
    render("coo", .92, [(0,.33,475,358,.8),(.38,.52,410,315,1)])
    render("hop", .56, [(0,.16,210,630,1),(.28,.23,330,860,.76)])
    render("tap", .64, [(0,.3,512,360,1),(.15,.27,572,400,.8),(.32,.3,440,340,.94)])
    render("bubble", .73, [(0,.15,226,637,.9),(.19,.14,341,789,.7),(.4,.28,265,924,1)])
    render("whistle", .8, [(0,.33,700,1400,.8),(.29,.5,1420,584,1)])
    render("song", 1.25, [(0,.69,251,490,1),(.48,.75,490,218,.8)])
    render("chime", 1.14, [(0,.87,659,659,1),(.12,.87,988,988,.65),(.23,.88,1318,1318,.45)])
    render("beep", .54, [(0,.15,587,587,1),(.19,.12,784,784,.85),(.32,.21,988,988,.7)])
    render("wings", .65, [(0,.65,244,322,1)])
    render("rustle", .75, [(0,.38,302,367,1),(.33,.41,356,186,.86)])
    render("croak", .63, [(0,.27,227,154,.9),(.3,.32,311,176,1)])
    render("baa", .82, [(0,.41,248,396,.9),(.26,.56,394,236,1)])
    render("rumble", .95, [(0,.55,107,184,1),(.41,.54,184,102,.9)])
