#!/usr/bin/env python3
"""Deterministic Gaslamp Ledger audio forge.

Uses only the Python standard library. Every generated sample is original
program output; no recorded or third-party audio is consumed.
"""

from __future__ import annotations

import argparse
import hashlib
import math
import random
import struct
import wave
from pathlib import Path
from typing import Callable, Iterable

SAMPLE_RATE = 22_050
ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUTPUT = ROOT / "assets" / "audio" / "generated"


def _silence(duration: float) -> list[float]:
    return [0.0] * int(round(duration * SAMPLE_RATE))


def _mix(target: list[float], source: Iterable[float], gain: float = 1.0, offset: int = 0) -> None:
    for index, value in enumerate(source):
        destination = offset + index
        if 0 <= destination < len(target):
            target[destination] += value * gain


def _normalize(samples: list[float], peak: float = 0.82) -> list[float]:
    highest = max((abs(value) for value in samples), default=0.0)
    if highest < 1e-9:
        return samples
    scale = peak / highest
    return [max(-1.0, min(1.0, value * scale)) for value in samples]


def _decayed_tone(duration: float, frequency: float, decay: float, phase: float = 0.0, attack: float = 0.003) -> list[float]:
    count = int(round(duration * SAMPLE_RATE))
    result: list[float] = []
    for index in range(count):
        time = index / SAMPLE_RATE
        envelope = min(1.0, time / max(attack, 1e-5)) * math.exp(-decay * time)
        result.append(math.sin(math.tau * frequency * time + phase) * envelope)
    return result


def _music_box_note(duration: float, midi_note: int, velocity: float = 1.0) -> list[float]:
    frequency = 440.0 * (2.0 ** ((midi_note - 69) / 12.0))
    count = int(round(duration * SAMPLE_RATE))
    output: list[float] = []
    for index in range(count):
        time = index / SAMPLE_RATE
        attack = min(1.0, time / 0.004)
        primary = math.sin(math.tau * frequency * time) * math.exp(-5.2 * time)
        tine = math.sin(math.tau * frequency * 2.01 * time + 0.2) * math.exp(-8.5 * time) * 0.32
        bell = math.sin(math.tau * frequency * 4.03 * time + 0.6) * math.exp(-12.0 * time) * 0.14
        output.append((primary + tine + bell) * attack * velocity)
    return output


def _noise_burst(duration: float, seed: int, decay: float, colour: float = 0.36) -> list[float]:
    rng = random.Random(seed)
    count = int(round(duration * SAMPLE_RATE))
    previous = 0.0
    result: list[float] = []
    for index in range(count):
        time = index / SAMPLE_RATE
        white = rng.uniform(-1.0, 1.0)
        previous = previous * colour + white * (1.0 - colour)
        result.append(previous * math.exp(-decay * time) * min(1.0, time / 0.002))
    return result


def make_move() -> list[float]:
    output = _silence(0.105)
    _mix(output, _decayed_tone(0.09, 1380.0, 42.0), 0.58)
    _mix(output, _decayed_tone(0.07, 2210.0, 58.0, 0.7), 0.26)
    _mix(output, _noise_burst(0.035, 11, 95.0, 0.18), 0.18)
    return _normalize(output, 0.66)


def make_push() -> list[float]:
    output = _silence(0.19)
    _mix(output, _decayed_tone(0.18, 104.0, 22.0), 0.72)
    _mix(output, _decayed_tone(0.13, 176.0, 28.0, 0.5), 0.34)
    _mix(output, _noise_burst(0.16, 23, 24.0, 0.72), 0.48)
    _mix(output, _decayed_tone(0.11, 610.0, 44.0, 0.9), 0.16)
    return _normalize(output, 0.76)


def make_goal() -> list[float]:
    output = _silence(0.46)
    _mix(output, _decayed_tone(0.42, 1046.5, 8.5), 0.46)
    _mix(output, _decayed_tone(0.40, 1568.0, 10.5, 0.3), 0.32, int(0.045 * SAMPLE_RATE))
    _mix(output, _decayed_tone(0.30, 2349.3, 15.0, 0.8), 0.12, int(0.08 * SAMPLE_RATE))
    return _normalize(output, 0.68)


def make_win() -> list[float]:
    output = _silence(1.52)
    melody = [(0.00, 72), (0.14, 76), (0.28, 79), (0.42, 84), (0.68, 79), (0.92, 84)]
    for start, note in melody:
        _mix(output, _music_box_note(0.62, note, 0.62), 1.0, int(start * SAMPLE_RATE))
    _mix(output, _decayed_tone(0.75, 65.41, 4.8), 0.34)
    _mix(output, _noise_burst(0.18, 37, 30.0, 0.78), 0.28, int(0.035 * SAMPLE_RATE))
    return _normalize(output, 0.84)


def make_ui() -> list[float]:
    output = _silence(0.085)
    _mix(output, _noise_burst(0.07, 41, 56.0, 0.28), 0.42)
    _mix(output, _decayed_tone(0.065, 932.0, 54.0, 0.4), 0.42)
    return _normalize(output, 0.54)


def make_error() -> list[float]:
    output = _silence(0.22)
    _mix(output, _decayed_tone(0.20, 132.0, 17.0), 0.60)
    _mix(output, _decayed_tone(0.16, 174.0, 22.0, 0.4), 0.28, int(0.015 * SAMPLE_RATE))
    _mix(output, _noise_burst(0.05, 53, 80.0, 0.82), 0.22)
    return _normalize(output, 0.62)


def make_bgm_rain_waltz() -> list[float]:
    """Eight bars of a slow 3/4 night waltz: music box, low strings, rain.

    The 16 second length is the least common period of the note grid and all
    sustained sines, so the final sample flows directly back into the first.
    """

    beat = 2.0 / 3.0
    bars = 8
    duration = bars * 3 * beat
    count = int(round(duration * SAMPLE_RATE))
    output = [0.0] * count
    rng = random.Random(1891)

    # Warm low strings: A minor colour with a suspended sixth that opens outward.
    for frequency, amplitude, phase in [
        (55.0, 0.085, 0.0),
        (82.4069, 0.047, 0.7),
        (110.0, 0.040, 1.1),
        (164.8138, 0.021, 0.2),
    ]:
        cycles = round(frequency * duration)
        exact_frequency = cycles / duration
        for index in range(count):
            time = index / SAMPLE_RATE
            swell = 0.72 + 0.28 * math.sin(math.tau * time * 0.125 + phase)
            output[index] += math.sin(math.tau * exact_frequency * time + phase) * amplitude * swell

    # Seamless rain: a fixed sum of integer-cycle partials, like a distant hiss.
    for partial in range(28):
        slot = 18.0 + partial * 5.0
        cycles = round((slot * 43.0 + rng.random() * 120.0) * duration)
        frequency = cycles / duration
        phase = rng.random() * math.tau
        amplitude = 0.0028 + rng.random() * 0.0048
        modulation_cycles = round((0.125 + rng.random() * 0.25) * duration)
        modulation_frequency = modulation_cycles / duration
        for index in range(count):
            time = index / SAMPLE_RATE
            air = 0.52 + 0.48 * math.sin(math.tau * modulation_frequency * time + phase * 0.3)
            output[index] += math.sin(math.tau * frequency * time + phase) * amplitude * air

    # A minor / C major waltz: gentle low oom-pah-pah under the music box.
    chords = [
        (45, [57, 60, 64]),
        (45, [57, 60, 64]),
        (41, [53, 57, 60]),
        (43, [55, 59, 62]),
        (45, [57, 60, 64]),
        (41, [53, 57, 60]),
        (38, [50, 53, 57]),
        (40, [52, 56, 59]),
    ]
    for bar_index, (bass_note, chord) in enumerate(chords):
        bar_start = bar_index * 3 * beat
        _mix(output, _decayed_tone(beat * 0.92, 440.0 * 2.0 ** ((bass_note - 69) / 12.0), 8.0), 0.16, int(bar_start * SAMPLE_RATE))
        for pulse in (1, 2):
            for note in chord:
                start = bar_start + pulse * beat
                _mix(output, _music_box_note(beat * 0.62, note + 12, 0.21), 1.0, int(start * SAMPLE_RATE))

    melody = [
        76, 72, 74, 76, 79, 76,
        74, 72, 69, 72, 74, 76,
        72, 69, 67, 69, 72, 74,
        76, 74, 72, 71, 69, 69,
    ]
    for beat_index, note in enumerate(melody):
        if beat_index == 23:
            break
        if beat_index % 6 in (1, 4):
            continue
        velocity = 0.74 if beat_index % 3 == 0 else 0.55
        start = beat_index * beat
        _mix(output, _music_box_note(beat * 1.55, note, velocity), 0.50, int(start * SAMPLE_RATE))
        if beat_index in (11, 17):
            _mix(output, _music_box_note(beat * 1.3, note - 12, 0.24), 0.36, int((start + 0.018) * SAMPLE_RATE))

    # Soft clockwork ticking every half beat, kept below the melodic line.
    for half in range(bars * 6):
        start = half * beat * 0.5
        gain = 0.032 if half % 2 == 0 else 0.022
        _mix(output, _decayed_tone(0.055, 1760.0 if half % 2 == 0 else 1320.0, 70.0), gain, int(start * SAMPLE_RATE))

    return _normalize(output, 0.72)


TRACKS: dict[str, tuple[Callable[[], list[float]], bool]] = {
    "move.wav": (make_move, False),
    "push.wav": (make_push, False),
    "goal.wav": (make_goal, False),
    "win.wav": (make_win, False),
    "ui.wav": (make_ui, False),
    "error.wav": (make_error, False),
    "bgm_rain_waltz.wav": (make_bgm_rain_waltz, True),
}


def _pcm16(samples: Iterable[float]) -> bytes:
    return b"".join(struct.pack("<h", int(round(max(-1.0, min(1.0, sample)) * 32767.0))) for sample in samples)


def write_track(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(SAMPLE_RATE)
        output.writeframes(_pcm16(samples))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--verify", action="store_true", help="regenerate in memory and verify existing files without writing")
    args = parser.parse_args()
    failures = 0
    for filename, (builder, loop) in TRACKS.items():
        samples = builder()
        target = args.output / filename
        if args.verify:
            if not target.exists():
                print(f"MISSING {filename}")
                failures += 1
                continue
            existing = target.read_bytes()
            expected = _pcm16(samples)
            # Compare PCM payload only; wave headers are deterministic on CPython but not essential.
            with wave.open(str(target), "rb") as current:
                payload = current.readframes(current.getnframes())
                rate_ok = current.getframerate() == SAMPLE_RATE and current.getnchannels() == 1 and current.getsampwidth() == 2
            if payload == expected and rate_ok:
                print(f"VERIFY_OK {filename} duration={len(samples) / SAMPLE_RATE:.3f}s loop={str(loop).lower()} sha256={hashlib.sha256(existing).hexdigest()}")
            else:
                print(f"VERIFY_FAILED {filename}")
                failures += 1
        else:
            write_track(target, samples)
            data = target.read_bytes()
            print(f"GENERATED {filename} duration={len(samples) / SAMPLE_RATE:.3f}s loop={str(loop).lower()} bytes={len(data)} sha256={hashlib.sha256(data).hexdigest()}")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
