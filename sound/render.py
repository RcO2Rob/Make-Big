"""Render the Make Big soundtrack and effects at 48 kHz."""
import argparse
from pathlib import Path

import numpy as np
import soundfile as sf

import dsp


BEAT_SECONDS = 60 / 80

# One guitar part. Each event gives beat, MIDI pitch, and touch.
GUITAR_BARS = [
    [(0.06, 50, .77), (1.31, 57, .58), (2.60, 66, .64)],  # D
    [(0.08, 55, .72), (1.41, 59, .55), (2.65, 62, .66)],  # G
    [(0.08, 54, .75), (1.46, 57, .60), (2.72, 64, .59)],  # D/F#
    [(0.10, 45, .76), (2.02, 61, .58)],                   # A
    [(0.07, 47, .78), (1.25, 54, .61), (2.53, 62, .62)],  # Bm
    [(0.09, 55, .75), (1.43, 62, .56), (2.77, 59, .60)],  # G
    [(0.08, 50, .74), (1.19, 54, .56), (2.43, 57, .64)],  # D
    [(0.10, 45, .76), (2.00, 64, .61)],                   # A
    [(0.06, 50, .79), (1.30, 57, .60), (2.56, 66, .62)],  # D
    [(0.08, 55, .73), (1.40, 59, .54), (2.65, 62, .60)],  # G
    [(0.10, 45, .76), (1.38, 52, .57), (2.61, 61, .60)],  # A
    [(0.05, 50, .74), (1.18, 57, .55), (2.16, 62, .66)],  # D
]
FIRST_PASS_PICKUPS = {1: 57, 3: 59, 5: 57, 7: 61, 9: 59}

# Seconds, MIDI pitch, touch. The endings share the fingerpicked guitar with the loop.
BOX_FULL = [
    (.36, 65, .68), (.93, 64, .57), (1.56, 62, .64),
    (2.34, 58, .57), (2.46, 60, .54), (3.16, 57, .60),
    (4.18, 50, .64), (4.32, 57, .46), (4.50, 62, .49), (4.71, 65, .38),
]
GALAXY_COMPLETE = [
    (.24, 57, .62), (.50, 62, .68), (.79, 66, .64), (1.09, 69, .76),
    (1.83, 55, .52), (2.14, 62, .62), (2.42, 67, .64), (2.74, 71, .71),
    (3.43, 57, .56), (3.71, 64, .62), (4.00, 69, .67), (4.28, 73, .62),
    (4.88, 50, .65), (5.02, 57, .54), (5.16, 66, .62), (5.36, 74, .69),
]


def midi(note):
    return 440 * 2 ** ((note - 69) / 12)


def nylon_string(note, seconds, touch, rng, final):
    pitch = midi(note)
    string = dsp.pluck(pitch, seconds, rng, .86 - .24 * touch, .987)
    body = dsp.filt(string, "peak", 235, .95, 2.6)
    body = dsp.filt(body, "peak", 475, .87, 1.4)
    body = dsp.filt(body, "lp", (975 if final else 1480) + 390 * touch)
    # Give each string a consistent resonant body while keeping variations in touch.
    envelope = dsp.decay(len(body), 1.85, start=.06)
    voice = dsp.fade(body * envelope, .019 if final else .011, .19)
    return dsp.norm(voice) * touch


def peak_guard(x, limit_db=-1.6):
    peak = np.max(np.abs(dsp.resample_poly(x, 4, 1, axis=-1)))
    return x * min(1.0, dsp.db(limit_db) / max(peak, 1e-9))


def music(final):
    rng = np.random.default_rng(7771)
    seconds = len(GUITAR_BARS) * 4 * BEAT_SECONDS
    guitar = dsp.silence(seconds)
    for bar, notes in enumerate(GUITAR_BARS):
        start = bar * 4 * BEAT_SECONDS
        if not final and bar in FIRST_PASS_PICKUPS:
            notes = [*notes, (3.41, FIRST_PASS_PICKUPS[bar], .40)]
        for beat, note, touch in notes:
            voice = nylon_string(note, 1.13, touch * rng.uniform(.94, 1.03), rng, final)
            position = start + beat * BEAT_SECONDS + rng.uniform(-.021, .019)
            dsp.place(guitar, dsp.pan(voice, (note - 55) * .007), position)

    # Warm up the filters and room with the loop's actual tail.
    pad = dsp.n_of(1.5)
    guitar = np.pad(guitar, ((0, 0), (pad, pad)), mode="wrap")
    guitar = dsp.filt(guitar, "hp", 72)
    room = dsp.space(.47 if final else .70, .013, .83, .61, seed=34)
    mix = dsp.reverb(guitar, room, -24 if final else -20, 205, 2050)
    return peak_guard(dsp.level(mix[:, pad:-pad], -24.5))


def ending(celebration, final):
    rng = np.random.default_rng(548 if celebration else 234)
    notes = GALAXY_COMPLETE if celebration else BOX_FULL
    length = 7.28 if celebration else 6.48
    guitar = dsp.silence(length)
    for start, note, touch in notes:
        duration = 1.34 if start >= notes[-4][0] else .96
        played_touch = touch * rng.uniform(.95, 1.04) if final else touch
        voice = nylon_string(note, duration, played_touch, rng, final)
        time = start + rng.uniform(-.014, .019) if final else start
        dsp.place(guitar, dsp.pan(voice, (note - 60) * (.010 if final else .014)), time)

    if celebration:
        # Two sympathetic strings swell underneath the last arpeggio.
        t = dsp.t_of(1.72)
        envelope = dsp.attack(len(t), .25) * dsp.decay(len(t), 2.04)
        for start, note, side in [(5.05, 69, -.24), (5.37, 74, .24)]:
            frequency = midi(note) * (1 + .0012 * np.sin(2 * np.pi * 3.2 * t))
            harmonic = dsp.sine(frequency) + .18 * np.exp(-t * 3.8) * dsp.sine(frequency * 2)
            tone = dsp.fade(harmonic * envelope, .02, .27)
            dsp.place(guitar, dsp.pan(tone * (.085 if final else .15), side), start)

    room = dsp.space((.63 if celebration else .46) if final else .78, .017, .82, .65, seed=62)
    mix = dsp.reverb(dsp.filt(guitar, "hp", 68), room, -22 if final else -17.5, 190, 2500)
    mix = dsp.fade(dsp.dc_block(mix), .02, .20)
    mix[:, 0] = mix[:, -1] = 0
    return peak_guard(dsp.level(mix, -23.0))


def merge(index, final):
    rng = np.random.default_rng(442 + index)
    bus = dsp.silence(.44)
    n = dsp.n_of(.13)
    tap = dsp.resonate(dsp.contact(n, .004, rng, .16), [241, 475, 820], [.10, .062, .035], [1., .37, .18])
    dsp.place(bus, dsp.pan(dsp.norm(tap) * .40, 0), 0)
    for i, when in enumerate([.004, .012, .023, .034] if final else [.005, .018, .035, .052]):
        t = dsp.t_of(.036)
        shell = dsp.filt(dsp.noise(len(t), rng), "bp", rng.uniform(1650, 5400), 1.2)
        shell = dsp.fade(dsp.norm(shell) * np.exp(-t * 125), .0015, .008)
        dsp.place(bus, dsp.pan(shell * [.47, .30, .24, .14][i], rng.uniform(-.40, .40)), when)
    f = midi([77, 79, 76][index])
    n = dsp.n_of(.29)
    glass = dsp.resonate(dsp.contact(n, .0028, rng, .07), [f, f * 2.004, f * 2.73],
                          [.23 if final else .39, .13, .091], [1., .25, .085])
    dsp.place(bus, dsp.pan(dsp.fade(dsp.norm(glass), .002, .026) * .50, .10), .031 if final else .055)
    room = dsp.space(.24 if final else .39, .010, .71, .61, seed=55)
    return finish_effect(dsp.reverb(bus, room, -28 if final else -23, 430, 4750), 93, -21)


def scan(index, final):
    rng = np.random.default_rng(181 + index)
    n = dsp.n_of(.125 if final else .157)
    frequency = [1244, 1318, 1274][index]
    flick = dsp.resonate(dsp.contact(n, .0018 if final else .0023, rng, .12),
                        [frequency, frequency * 1.49, frequency * 2.35],
                        [.077 if final else .119, .048, .032], [1., .33, .11])
    air = dsp.filt(dsp.noise(n, rng), "bp", 3100, .85)
    air *= dsp.attack(n, .0014) * dsp.decay(n, .026 if final else .041)
    cue = dsp.pan(.71 * dsp.norm(flick) + .19 * dsp.norm(air), [-.09, .08, 0.0][index])
    return finish_effect(cue, 350, -32)


def burst(final):
    rng = np.random.default_rng(951)
    length = .68
    bus = dsp.silence(length)
    t = dsp.t_of(.33)
    low = dsp.sine(dsp.glide(len(t), 151, 63, .032))
    low *= dsp.attack(len(t), .006) * np.exp(-t / (.034 if final else .056))
    dsp.place(bus, dsp.pan(.55 * dsp.drive(low, 1.53), 0), .008)
    rip = dsp.filt(dsp.filt(dsp.noise(len(t), rng), "hp", 730), "lp", 5300)
    rip *= dsp.attack(len(t), .0017) * np.exp(-t / .010)
    dsp.place(bus, dsp.pan(dsp.norm(rip) * (.80 if final else .63), -.08), 0)
    pressure = dsp.noise(len(t), rng)
    low_band = dsp.filt(pressure, "bp", 370, .75)
    mid_band = dsp.filt(pressure, "bp", 1160, .72)
    air = .52 * dsp.norm(low_band) + (.58 if final else .37) * dsp.norm(mid_band)
    air *= dsp.attack(len(t), .008) * np.exp(-t / (.055 if final else .071))
    dsp.place(bus, dsp.pan(dsp.norm(air) * .94, .04), .009)
    shell = dsp.resonate(dsp.contact(len(t), .006, rng, .36), [187, 292, 438, 683],
                         [.16, .12, .085, .056], [1.0, .68, .41, .19])
    dsp.place(bus, dsp.pan(dsp.norm(shell) * .39, -.09), .007)
    crumbs = dsp.silence(length)
    for i in range(16):
        hit = .035 + .23 * (i / 15) ** 1.6 + rng.uniform(-.008, .009)
        t = dsp.t_of(rng.uniform(.025, .057))
        chip = dsp.filt(dsp.noise(len(t), rng), "bp", rng.uniform(700, 4700), 1.10)
        chip = dsp.fade(dsp.norm(chip) * np.exp(-t * 110), .002, .010)
        side = (-1 if i % 2 else 1) * rng.uniform(.32, .90)
        dsp.place(crumbs, dsp.pan(chip * .34 * np.exp(-hit * 4.8), side), hit)
    bus += dsp.reverb(crumbs, dsp.space(.32 if final else .42, .010, .73, .90, seed=86), -22, 420, 5100)
    return finish_effect(bus, 54, -17.5)


def finish_effect(bus, highpass, target):
    bus = dsp.filt(bus, "hp", highpass)
    bus = dsp.fade(dsp.dc_block(bus), .001, .046)
    bus[:, 0] = bus[:, -1] = 0
    padded = np.pad(bus, ((0, 0), (0, max(0, dsp.n_of(.43) - bus.shape[-1]))))
    return peak_guard(bus * dsp.db(target - dsp.loudness(padded)))


def render(output, endings_only=False):
    for name, final in [("pass1", False), ("pass2", True)]:
        folder = output / name
        folder.mkdir(parents=True, exist_ok=True)
        files = {"box-full": ending(False, final), "galaxy-complete": ending(True, final)}
        if not endings_only:
            files.update({"quiet-strings": music(final), "box-pop": burst(final)})
            files.update({f"sugar-snap-{i + 1}": merge(i, final) for i in range(3)})
            files.update({f"picker-tick-{i + 1}": scan(i, final) for i in range(3)})
        for cue, samples in files.items():
            sf.write(folder / f"{cue}.wav", samples.T, dsp.SR, subtype="PCM_16")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--endings-only", action="store_true", help="Render just the two ending cues.")
    args = parser.parse_args()
    render(args.output, args.endings_only)
