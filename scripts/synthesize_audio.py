"""Synthesises every sound of Nightseed Survivor from scratch (no samples).

usage: python scripts/synthesize_audio.py godot/assets/audio   (needs numpy, scipy and ffmpeg)
"""
import sys, os, subprocess, shutil, wave
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100; rng = np.random.default_rng(7)
t = lambda d: np.arange(int(SR * d)) / SR
def filt(x, kind, f, o=2): return sosfilt(butter(o, f, kind, fs=SR, output='sos'), x)
def noise(d): return rng.standard_normal(int(SR * d))
def sweep(d, a, b, curve=1.0):
    k = (t(d) / d) ** curve; return np.sin(2 * np.pi * np.cumsum(a * (b / a) ** k) / SR)
def env(d, atk, dec): x = t(d); return np.minimum(1, x / max(atk, 1e-4)) * np.exp(-np.maximum(0, x - atk) / dec)
def pad(x, n): return np.pad(x, (0, max(0, n - len(x))))[:n] if len(x) < n else x[:n]
def mix(*xs): n = max(map(len, xs)); return sum(pad(x, n) for x in xs)
def at(x, s): return np.concatenate([np.zeros(int(SR * s)), x])
def room(x, d=0.9, wet=0.22, tone=3800):
    ir = filt(noise(d) * np.exp(-t(d) / (d / 5)), 'low', tone); ir /= np.sqrt((ir ** 2).sum())
    w = fftconvolve(x, ir); return mix(x, w * wet)
def bell(f, d, bright=1.0):
    parts = [(1, 1, 1), (2.0, .55, .7), (2.76, .38 * bright, .45), (5.4, .2 * bright, .25), (8.93, .1 * bright, .14)]
    return sum(a * np.sin(2 * np.pi * f * r * t(d)) * np.exp(-t(d) / (d * .35 * k)) for r, a, k in parts) * np.minimum(1, t(d) / .002)
def thump(f, d=.35, drop=2.6): return sweep(d, f * drop, f, .35) * env(d, .001, d / 4)
def whoosh(d, lo, hi):
    n = noise(d); out = np.zeros_like(n); seg = len(n) // 16
    for i in range(16):
        c = lo * (hi / lo) ** (i / 15); b = filt(n, 'band', [c * .7, min(c * 1.4, 20000)]); w = np.zeros_like(n)
        a, z = max(0, (i - 1) * seg), min(len(n), (i + 2) * seg); w[a:z] = np.hanning(z - a); out += b * w
    return out * np.hanning(len(out)) ** .5
def loop(x, n):
    """Fold the tail back on the start, so the loop point cannot be heard."""
    y = x[:n].copy(); tail = x[n:2 * n]; y[:len(tail)] += tail; return y
def voice(f, d, vib=.003, cut=1200):
    x = t(d); p = 2 * np.pi * f * x + vib * f / 5 * np.sin(2 * np.pi * 5 * x)
    s = sum(np.sin(p * k * dt) / k ** 1.25 for k in range(1, 10) for dt in (.997, 1.003)); return filt(s, 'low', cut) * .25
def music(bpm, bars, chords, melody, drums, cut):
    beat = 60 / bpm; bar = beat * 4; n = int(SR * bar * bars); L = np.zeros(2 * n); R = np.zeros(2 * n)
    def put(x, s, pan=0., g=1.):
        i = int(s * SR); x = x[:max(0, 2 * n - i)]; L[i:i + len(x)] += x * g * (1 - max(0, pan)); R[i:i + len(x)] += x * g * (1 + min(0, pan))
    for b in range(bars):
        ch = chords[b % len(chords)]
        for j, f in enumerate(ch):
            d = bar * 1.25; e = np.minimum(1, t(d) / (bar * .3)) * np.minimum(1, (d - t(d)) / (bar * .3)); put(voice(f, d, cut=cut) * e, b * bar, (-.5, .5, -.2, .2)[j % 4], .34)
        put(voice(ch[0] / 2, bar, cut=420) * env(bar, .02, bar * .7), b * bar, 0, .75)
        if drums:
            for s in drums['kick']: put(thump(46, .4), b * bar + s * beat, 0, .95)
            for s in drums['tom']: put(room(thump(92, .28, 1.7), .4, .3), b * bar + s * beat, .3 if s % 2 else -.3, .55)
            for s in drums['tick']: put(filt(noise(.05), 'high', 6500) * env(.05, .001, .012), b * bar + s * beat, .4 if int(s * 4) % 2 else -.4, .16)
    for s, f, g in melody: put(room(bell(f, 1.6, .7), 1.6, .5), s * beat, .25 * np.sin(s), .20 * g)
    x = np.stack([loop(L, n), loop(R, n)], 1); return np.tanh(x * 1.1)

S = {}
S['pickup_xp'] = mix(bell(1320, .16, 1.2) * .5, at(bell(1980, .12) * .25, .015))
S['pickup_gold'] = mix(bell(1568, .25, 1.6) * .4, at(bell(2093, .3, 1.6) * .4, .05), at(filt(noise(.03), 'high', 6000) * .1, .0))
S['level_up'] = room(mix(*[at(bell(f, 1.0) * .32, i * .07) for i, f in enumerate((659, 784, 988, 1319))], thump(70, .4) * .8), 1.2, .35)
S['evolve'] = room(mix(whoosh(.5, 300, 7000) * .7, *[at(bell(f, 1.6) * .3, .3 + i * .06) for i, f in enumerate((330, 494, 659, 988, 1319, 1976))], at(thump(44, .9) * 1.4, .3)), 1.8, .42)
S['kill'] = mix(thump(88, .16) * .8, filt(noise(.16), 'band', [380, 2100]) * env(.16, .001, .035) * .9)
S['hit'] = mix(filt(noise(.06), 'band', [900, 4200]) * env(.06, .001, .014), thump(160, .07) * .4)
S['damage'] = room(mix(thump(66, .3) * 1.1, filt(noise(.2), 'band', [220, 1200]) * env(.2, .001, .05)), .5, .18)
S['ui_click'] = mix(bell(988, .09) * .2, thump(200, .05) * .25)
S['boss_appear'] = room(mix(*[filt(sum(np.sin(2 * np.pi * f * k * t(2.0)) / k for k in range(1, 9)), 'low', 850) * np.sin(np.pi * t(2.0) / 2.0) ** .5 * .35 for f in (82.4, 87.3, 123.5)], thump(34, 1.2) * 1.3, at(thump(34, 1.0) * 1.1, .55)), 2.0, .42)
S['chest'] = room(mix(filt(noise(.3), 'band', [150, 900]) * env(.3, .05, .1) * .6, *[at(bell(f, 1.4) * .3, .5 + i * .075) for i, f in enumerate((392, 494, 587, 784, 988, 1175, 1568))], at(whoosh(.7, 500, 9000) * .5, .4), at(thump(50, .7), .5)), 1.7, .4)
S['ult_ready'] = room(mix(bell(784, .9) * .35, at(bell(1175, 1.1) * .4, .09)), 1.1, .4)
S['ultimate'] = room(mix(thump(34, 1.4) * 1.7, filt(noise(1.1), 'low', 1800) * env(1.1, .001, .22) * 1.3, whoosh(.8, 6000, 250) * .6, *[at(bell(f, 1.8) * .22, i * .04) for i, f in enumerate((330, 494, 740, 988))]), 1.9, .42)
S['victory'] = room(mix(*[at(bell(f, 2.4) * .3, s) for s, f in ((0, 494), (.15, 659), (.3, 784), (.45, 988), (.8, 1319), (.8, 988), (.8, 831), (.8, 659))], at(thump(50, .8), .8)), 2.3, .45)
S['defeat'] = room(mix(*[at(bell(f, 2.6, .4) * .34, s) for s, f in ((0, 494), (.32, 392), (.64, 330), (1.05, 165), (1.05, 247))], at(thump(34, 1.3), 1.05)), 2.3, .45)
E2, G2, A2, B2, C3, D3, E3, Fs3, G3, A3, B3, C4, D4, E4 = 82.41, 98, 110, 123.47, 130.81, 146.83, 164.81, 185, 196, 220, 246.94, 261.63, 293.66, 329.63
S['bgm_menu'] = music(66, 8, [(E3, G3, B3), (C3, E3, G3), (G2, B2, D3), (D3, Fs3, A3), (E3, G3, B3), (A2, C3, E3), (C3, E3, G3), (B2, 155.56, Fs3)],
    [(s, f * 2, g) for s, f, g in ((0, B3, 1), (1.5, G3, .7), (2.5, E3, .8), (4, C4, 1), (6, B3, .7), (8, D4, 1), (9.5, B3, .8), (11, G3, .7), (12, A3, 1), (14, Fs3, .8), (16, E4, 1), (17.5, D4, .8), (18.5, B3, .8), (20, C4, 1), (22, A3, .7), (24, G3, 1), (25.5, E3, .7), (28, Fs3, 1), (30, 311.13, .8))], None, 1100)
riff = ([(0, E3), (.75, G3), (1.5, B3), (2.5, A3)], [(0, G3), (1, E3), (2.5, D3)], [(0, C4), (1.5, B3), (2.5, G3)], [(0, A3), (.75, B3), (1.5, D4), (3, Fs3)])
S['bgm_game'] = music(118, 16, [(E3, G3, B3), (E3, G3, B3), (C3, E3, G3), (D3, Fs3, A3), (E3, G3, B3), (G2, B2, D3), (A2, C3, E3), (B2, 155.56, Fs3)] * 2,
    [(b * 4 + s, f * 2, 1 if s == 0 else .65) for b in range(16) for s, f in riff[b % 4] if b % 8 not in (5,)],
    dict(kick=(0, 1.75, 2, 3.5), tom=(1, 3, 3.75), tick=[i / 2 for i in range(8)] + [1.75, 3.25]), 1500)
low = ([(0, E3), (.5, 174.61), (1, E3), (2, G3), (2.5, 174.61)], [(0, B3), (.5, 233.08), (1.5, G3), (2.5, E3)])
S['bgm_boss'] = music(146, 16, [(E2 * 2, G3, B3), (E2 * 2, 174.61, B3), (C3, E3, G3), (B2, 155.56, A3)] * 4,
    [(b * 4 + s, f * 2, 1 if s == 0 else .7) for b in range(16) for s, f in low[b % 2]],
    dict(kick=(0, .75, 1.5, 2, 2.75, 3.5), tom=(1, 1.25, 3, 3.25, 3.75), tick=[i / 4 for i in range(16)]), 1900)

if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    level = dict(pickup_xp=.32, pickup_gold=.4, kill=.6, hit=.35, ui_click=.4, bgm_menu=.65, bgm_game=.75, bgm_boss=.8)
    for k, v in S.items():
        music_ = k.startswith('bgm')
        x = np.asarray(v); x = x / np.abs(x).max() * level.get(k, .85); x = x if x.ndim == 2 else x[:, None]
        if not music_: f = int(.02 * SR); x = x.copy(); x[-f:] *= np.linspace(1, 0, f)[:, None]
        w = os.path.join(out, k + '.wav')
        with wave.open(w, 'wb') as h: h.setnchannels(x.shape[1]); h.setsampwidth(2); h.setframerate(SR); h.writeframes((x * 32767).astype('<i2').tobytes())
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '3' if music_ else '4', w[:-3] + 'ogg'], check=True); os.remove(w)
        print(k, round(len(x) / SR, 2), 's', os.path.getsize(w[:-3] + 'ogg') // 1024, 'KB')
