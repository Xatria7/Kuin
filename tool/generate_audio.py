"""Generate original royalty-free WAV audio assets for Kuin (M2 prototype).

All sounds are synthesized mathematically from scratch (no external samples,
no copyrighted Who Wants to Be a Millionaire audio).
"""

from __future__ import annotations

import math
import os
import struct
import wave

SAMPLE_RATE = 22050
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")


def _write_wav(filename: str, samples: list[float]) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, filename)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            clamped = max(-1.0, min(1.0, s))
            frames.extend(struct.pack("<h", int(clamped * 32767)))
        wf.writeframes(frames)
    size_kb = os.path.getsize(path) / 1024
    print(f"wrote {filename} ({len(samples) / SAMPLE_RATE:.2f}s, {size_kb:.1f} KB)")


def _env_ad(i: int, n: int, attack: float = 0.01, release: float = 0.15) -> float:
    t = i / SAMPLE_RATE
    total = n / SAMPLE_RATE
    if t < attack and attack > 0:
        return t / attack
    if t > total - release and release > 0:
        return max(0.0, (total - t) / release)
    return 1.0


def gen_bgm_menu() -> list[float]:
    # Gentle warm major-7 pad loop (4.0 seconds)
    dur = 4.0
    n = int(SAMPLE_RATE * dur)
    chords = [
        [261.63, 329.63, 392.00, 493.88],  # Cmaj7
        [220.00, 261.63, 329.63, 392.00],  # Am7
    ]
    out = [0.0] * n
    for i in range(n):
        t = i / SAMPLE_RATE
        chord = chords[0] if t < 2.0 else chords[1]
        local_t = t % 2.0
        fade = math.sin(math.pi * local_t / 2.0) ** 0.5
        val = 0.0
        for f in chord:
            val += math.sin(2 * math.pi * f * t) * 0.09
            val += math.sin(2 * math.pi * (f * 0.5) * t) * 0.04
        out[i] = val * fade * 0.65
    return out


def gen_bgm_game() -> list[float]:
    # Subtle tense studio pulse loop (4.0 seconds, 120 BPM)
    dur = 4.0
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / SAMPLE_RATE
        beat = (t * 2.0) % 1.0
        # Low heartbeat bass drone (D2 + A2)
        drone = (
            math.sin(2 * math.pi * 73.42 * t) * 0.16
            + math.sin(2 * math.pi * 110.0 * t) * 0.09
        )
        # Soft pulsing fifth every half-second
        pulse_env = math.exp(-beat * 6.5)
        pulse = math.sin(2 * math.pi * 146.83 * t) * 0.14 * pulse_env
        # Subtle airy shimmer
        shimmer = math.sin(2 * math.pi * 293.66 * t) * 0.03 * (
            0.5 + 0.5 * math.sin(2 * math.pi * 0.5 * t)
        )
        out[i] = (drone + pulse + shimmer) * 0.75
    return out


def gen_sfx_lock() -> list[float]:
    # Crisp dramatic lock chime (low fifth + transient)
    dur = 0.45
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        decay = math.exp(-t * 6.5)
        attack = min(1.0, t / 0.008)
        s = (
            math.sin(2 * math.pi * 196.0 * t) * 0.45
            + math.sin(2 * math.pi * 293.66 * t) * 0.35
            + math.sin(2 * math.pi * 587.33 * t) * 0.12 * math.exp(-t * 16.0)
        )
        out.append(s * decay * attack * 0.85)
    return out


def gen_sfx_correct() -> list[float]:
    # Bright ascending major triad arpeggio
    notes = [(523.25, 0.00), (659.25, 0.09), (783.99, 0.18), (1046.50, 0.27)]
    dur = 0.75
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for freq, start in notes:
        si = int(start * SAMPLE_RATE)
        for i in range(si, n):
            t = (i - si) / SAMPLE_RATE
            env = min(1.0, t / 0.01) * math.exp(-t * 5.2)
            out[i] += (
                math.sin(2 * math.pi * freq * t) * 0.28
                + math.sin(2 * math.pi * freq * 2 * t) * 0.08
            ) * env
    return out


def gen_sfx_wrong() -> list[float]:
    # Low descending minor two-tone buzzer (soft)
    notes = [(220.0, 0.00, 0.24), (164.81, 0.22, 0.45)]
    dur = 0.70
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for freq, start, length in notes:
        si = int(start * SAMPLE_RATE)
        ei = min(n, int((start + length) * SAMPLE_RATE))
        for i in range(si, ei):
            t = (i - si) / SAMPLE_RATE
            env = _env_ad(i - si, ei - si, 0.012, 0.18)
            s = (
                math.sin(2 * math.pi * freq * t) * 0.35
                + math.sin(2 * math.pi * freq * 1.5 * t) * 0.12
            )
            out[i] += s * env
    return out


def gen_sfx_tick() -> list[float]:
    # Short woodblock-like tick
    dur = 0.07
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = min(1.0, t / 0.002) * math.exp(-t * 55.0)
        s = math.sin(2 * math.pi * 1200.0 * t) * 0.55
        out.append(s * env)
    return out


def gen_sfx_lifeline() -> list[float]:
    # Sparkle upward sweep chime
    notes = [(587.33, 0.00), (880.00, 0.07), (1174.66, 0.14)]
    dur = 0.45
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for freq, start in notes:
        si = int(start * SAMPLE_RATE)
        for i in range(si, n):
            t = (i - si) / SAMPLE_RATE
            env = min(1.0, t / 0.008) * math.exp(-t * 9.0)
            out[i] += math.sin(2 * math.pi * freq * t) * 0.28 * env
    return out


def gen_sfx_ring() -> list[float]:
    # Classic soft dual-tone phone ring (two short rings)
    dur = 1.2
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    bursts = [(0.0, 0.42), (0.60, 1.02)]
    for start, end in bursts:
        si = int(start * SAMPLE_RATE)
        ei = int(end * SAMPLE_RATE)
        for i in range(si, ei):
            t = (i - si) / SAMPLE_RATE
            env = _env_ad(i - si, ei - si, 0.015, 0.04)
            trem = 0.65 + 0.35 * math.sin(2 * math.pi * 18.0 * t)
            s = (
                math.sin(2 * math.pi * 440.0 * t) * 0.22
                + math.sin(2 * math.pi * 480.0 * t) * 0.22
            )
            out[i] += s * env * trem
    return out


def gen_sfx_win() -> list[float]:
    # Celebratory major-9 fanfare chord
    notes = [
        (523.25, 0.00),
        (659.25, 0.08),
        (783.99, 0.16),
        (1046.50, 0.26),
        (1318.51, 0.36),
    ]
    dur = 1.35
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    for freq, start in notes:
        si = int(start * SAMPLE_RATE)
        for i in range(si, n):
            t = (i - si) / SAMPLE_RATE
            env = min(1.0, t / 0.012) * math.exp(-t * 2.6)
            out[i] += (
                math.sin(2 * math.pi * freq * t) * 0.22
                + math.sin(2 * math.pi * freq * 2 * t) * 0.06
            ) * env
    return out


def main() -> None:
    _write_wav("bgm_menu.wav", gen_bgm_menu())
    _write_wav("bgm_game.wav", gen_bgm_game())
    _write_wav("sfx_lock.wav", gen_sfx_lock())
    _write_wav("sfx_correct.wav", gen_sfx_correct())
    _write_wav("sfx_wrong.wav", gen_sfx_wrong())
    _write_wav("sfx_tick.wav", gen_sfx_tick())
    _write_wav("sfx_lifeline.wav", gen_sfx_lifeline())
    _write_wav("sfx_ring.wav", gen_sfx_ring())
    _write_wav("sfx_win.wav", gen_sfx_win())


if __name__ == "__main__":
    main()
