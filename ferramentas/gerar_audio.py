"""Música e sons PROVISÓRIOS, sintetizados. A música será trocada pela da Suno.
100 bpm, lá menor, progressão Am F C G. Todas as partes têm duração múltipla de 8 compassos."""
from pathlib import Path
import wave
import numpy as np
OUT = Path(__file__).resolve().parent.parent / "audio"
SR, BPM = 44100, 100
B = SR * 60 // BPM          # amostras por batida (exato: 26460)
rng = np.random.default_rng(7)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)

def tempo(s): return np.arange(int(s * SR)) / SR
def env(t, a, d): return np.minimum(t / a, 1) * np.exp(-t / d)
def passa_baixa(x, fc):     # filtro por FFT, só para sons curtos ou laços fechados
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(X / np.sqrt(1 + (f / fc) ** 4), len(x))
def passa_alta(x, fc): return x - passa_baixa(x, fc)
def serra(f, t, n=14):
    return sum(np.sin(2 * np.pi * f * k * t) / k for k in range(1, n + 1) if f * k < 16000) * .6
def quadrada(f, t, n=9):
    return sum(np.sin(2 * np.pi * f * k * t) / k for k in range(1, 2 * n, 2) if f * k < 16000) * .8
def soma(buf, x, ini, g=1.0):   # escreve com volta ao começo: o laço não tem emenda
    np.add.at(buf, (np.arange(len(x)) + int(ini)) % len(buf), x * g)
def grava(nome, x, pico=None):
    x = np.asarray(x)
    if pico: x = x * pico / np.abs(x).max()
    x = np.tanh(x)
    with wave.open(str(OUT / f"{nome}.wav"), "wb") as w:
        w.setnchannels(1 if x.ndim == 1 else 2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32000).astype("<i2").tobytes())
def fim_suave(x, n=400):
    x = x.copy(); x[-n:] *= np.linspace(1, 0, n); return x

# ---------- instrumentos ----------
t = tempo(.34); bumbo = fim_suave(np.sin(2*np.pi*(46*t + 115*.032*(1-np.exp(-t/.032)))) * np.exp(-t/.13) + rng.normal(0,1,len(t))*np.exp(-t/.003)*.25)
t = tempo(.09); prato = fim_suave(passa_alta(rng.normal(0,1,len(t)), 7000) * np.exp(-t/.018))
t = tempo(.3);  aberto = fim_suave(passa_alta(rng.normal(0,1,len(t)), 6500) * np.exp(-t/.08))
t = tempo(.25); palma = fim_suave(passa_alta(passa_baixa(rng.normal(0,1,len(t)), 3500), 900) * (np.exp(-t/.06) + 1.2*np.exp(-((t-.012)/.004)**2)))
ACORDES = [(45, (57,60,64,67)), (41, (57,60,65,69)), (48, (55,60,64,67)), (43, (55,59,62,67))]
COMP = 4 * B

# ---------- parte 1: bumbo e baixo ----------
n = 8 * COMP; base = np.zeros(n); baixo = np.zeros(n)
for b in range(32): soma(base, bumbo, b * B, .95)
padrao = [(0,0),(3,0),(6,12),(8,0),(11,0),(14,7)]   # em semicolcheias
for c in range(8):
    raiz = ACORDES[c % 4][0] - 12 + (0 if ACORDES[c % 4][0] > 42 else 0)
    for s, iv in padrao:
        t = tempo(.33); f = hz(raiz + iv)
        x = passa_baixa(serra(f, t), 420) * env(t, .006, .16) + .7*np.sin(2*np.pi*f*t)*env(t, .006, .2)
        soma(baixo, fim_suave(x), c*COMP + s*B/4, .5)
fase = (np.arange(n) % B) / B
baixo *= np.clip(.25 + fase * 2.2, 0, 1)            # o baixo abre espaço para o bumbo
grava("base", (base + baixo) * .62)

# ---------- parte 2: pratos, palma e arpejo ----------
n = 8 * COMP; E, D = np.zeros(n), np.zeros(n)
for s in range(8 * 16):
    g = (.10, .05, .20, .06)[s % 4]
    soma(E, prato, s*B/4, g*.8); soma(D, prato, s*B/4, g*1.1)
    if s % 8 == 6: soma(E, aberto, s*B/4, .10); soma(D, aberto, s*B/4, .08)
    if s % 8 == 4: soma(E, palma, s*B/4, .34); soma(D, palma, s*B/4, .34)
ordem = [0,2,1,3,2,1,3,2,0,2,3,1,2,3,1,2]
for s in range(8 * 16):
    notas = ACORDES[(s // 16) % 4][1]; m = notas[ordem[s % 16]] + 12
    t = tempo(.26); x = fim_suave(passa_baixa(quadrada(hz(m), t), 1500 + 900*np.sin(s/128*2*np.pi)) * env(t, .003, .075))
    for k, (ge, gd) in enumerate(((.15,.09),(.03,.075),(.035,.015))):   # ecos de 3 semicolcheias
        soma(E, x, (s + 3*k)*B/4, ge); soma(D, x, (s + 3*k)*B/4, gd)
grava("arpejo", np.stack([E, D], 1) * .8)

# ---------- parte 3: acordes longos e melodia ----------
n = 16 * COMP; E, D = np.zeros(n), np.zeros(n)
for c in range(16):
    t = tempo(COMP/SR + .5); ev = np.minimum(t/.25, 1) * np.clip((COMP/SR + .5 - t)/.5, 0, 1)
    for m in ACORDES[c % 4][1]:
        soma(E, passa_baixa(serra(hz(m)*.9975, t, 8), 1300)*ev, c*COMP, .060)
        soma(D, passa_baixa(serra(hz(m)*1.0025, t, 8), 1300)*ev, c*COMP, .060)
fase = (np.arange(n) % B) / B; bomba = np.clip(.3 + fase*1.7, 0, 1); E *= bomba; D *= bomba
MEL = [(0,76,3),(3,74,1),(4,72,4),(10,69,2),(12,72,4), (16,72,3),(19,69,1),(20,65,4),(26,69,2),(28,72,4),
       (32,76,3),(35,79,1),(36,76,4),(42,74,2),(44,72,4), (48,74,6),(56,71,3),(60,74,4)]
for volta in range(4):
    for s, m, d in MEL:
        if volta % 2 and s >= 48: m += 5 if s >= 56 else 0
        t = tempo(d*B/4/SR + .35); f = hz(m)
        vib = 1 + .0035*np.sin(2*np.pi*5.2*t)*np.minimum(t/.3, 1)
        ph = 2*np.pi*np.cumsum(f*vib)/SR
        x = fim_suave((np.sin(ph) + .28*np.sin(2*ph) + .1*np.sin(3*ph)) * np.minimum(t/.012,1) * np.exp(-t/.55))
        for k, (ge, gd) in enumerate(((.17,.17),(.075,.02),(.015,.045))):
            soma(E, x, volta*4*COMP + (s + 3*k)*B/4, ge); soma(D, x, volta*4*COMP + (s + 3*k)*B/4, gd)
grava("melodia", np.stack([E, D], 1) * .85)

# ---------- efeitos ----------
t = tempo(.7); f = hz(69)     # nota do bloco em lá4: o jogo muda o tom
sino = np.sin(2*np.pi*f*t)*np.exp(-t/.16) + .45*np.sin(2*np.pi*2*f*t)*np.exp(-t/.08) + .22*np.sin(2*np.pi*4.02*f*t)*np.exp(-t/.03)
grava("nota", fim_suave(sino*np.minimum(t/.002,1)), .55)
t = tempo(.2); grava("golpe", fim_suave(passa_baixa(rng.normal(0,1,len(t)), 1100)*np.exp(-t/.022) + .7*np.sin(2*np.pi*(150*t - 220*t*t))*np.exp(-t/.05)), .6)
t = tempo(.45); grava("estouro", fim_suave(passa_alta(rng.normal(0,1,len(t)), 1800)*np.exp(-t/.07)*np.minimum(t/.004,1) + .5*passa_baixa(rng.normal(0,1,len(t)), 500)*np.exp(-t/.1)), .5)
t = tempo(.12); grava("moeda", fim_suave((np.sin(2*np.pi*2637*t) + .4*np.sin(2*np.pi*5274*t))*env(t,.002,.025)), .35)
n = SR; x = passa_alta(passa_baixa(rng.normal(0,1,n), 5200), 1500); x *= .6 + .4*np.abs(passa_baixa(rng.normal(0,1,n), 25))/.02*.3
grava("raspa", x, .5)
t = tempo(3.6); x = np.zeros((len(t), 2))
for k, m in enumerate((45,57,64,69,72,76,81,84)):
    for ch, det in ((0,.998),(1,1.002)):
        x[:, ch] += np.roll(serra(hz(m)*det, t, 6)*np.exp(-t/1.1)*np.minimum(t/.01,1), int(k*.03*SR))*.14
sub = passa_alta(rng.normal(0,1,len(t)), 2500)*np.exp(-t/.5)*.12
grava("final", x*np.linspace(1,0,len(t))[:,None]**.5 + sub[:,None], .8)
