"""Camada do menu: o Choro com refrão só no piano, com a mesma duração das outras camadas.
Uso: python3 piano.py PASTA_DAS_AMOSTRAS SAIDA.wav      (usa ganchos.py, variacoes.py e temas.py)"""
import sys, wave
import numpy as np
import temas as T, variacoes as W, ganchos  # ganchos preenche W.V
_som = T.som
def so_piano(inst, m, dur, vel):
    if inst == 'piano': return _som('piano', m, dur, vel)
    if inst == 'guitar': return _som('piano', m, dur, vel*.85)      # o dedilhado do violão passa para o piano
    return np.zeros((8, 2))                                          # sem cordas, contrabaixo nem violoncelo
T.som = so_piano
q = next(v for v in W.V if v['id'] == 'choro'); S, _, _, N, _ = W.camadas(q, sys.argv[1])
x = S['melodia']+S['harmonia']; x *= .085/np.sqrt((x**2).mean())
x = np.where(np.abs(x) > .8, np.sign(x)*(.8+.18*np.tanh((np.abs(x)-.8)/.18)), x)
print(N, 'nível %.3f pico %.2f emenda %.4f melodia/acomp %.1f dB' % (np.sqrt((x**2).mean()), np.abs(x).max(), np.abs(x[0]-x[-1]).max(), 10*np.log10((S['melodia']**2).mean()/(S['harmonia']**2).mean())))
with wave.open(sys.argv[2], 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(W.SR); w.writeframes((x*32000).astype('<i2').tobytes())
