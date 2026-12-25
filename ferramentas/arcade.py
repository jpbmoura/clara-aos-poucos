"""Músicas arcade das rodadas, todas sintetizadas. Uso: python3 arcade.py SAIDA [id ...]
O pulso é de 160 bpm, o dobro exato do tema (80): o laço, a maré e os golpes não mudam, e a troca com o tema não perde a batida."""
import sys, json, wave
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
from functools import lru_cache
import numpy as np
import temas as T
SR, L, TOT = 44100, 2125764, 128          # L: as amostras do tema; TOT: batidas a 160 bpm
B = L/SR/TOT
CHORO = ("E4:.5 A4:.5 B4:.5 C5:2.5 | r:2 B4:1 A4:1 | E4:.5 A4:.5 B4:.5 E5:2.5 | r:2 D5:1 B4:1 | A4:.5 D5:.5 E5:.5 F5:2.5 | r:1 E5:.5 F5:.5 G5:1 D5:1 | E5:2.5 D5:.5 C5:1 | B4:3 r:1 | "
         "A5:1.5 F5:.5 E5:.5 F5:1.5 | G5:1.5 E5:.5 D5:.5 E5:1.5 | F5:1.5 D5:.5 C5:.5 D5:1.5 | E5:1 D5:.5 C5:.5 B4:2 | E4:.5 A4:.5 B4:.5 C5:2.5 | r:1 D5:.5 E5:.5 F5:2 | E5:1.5 C5:.5 B4:1 G#4:1 | A4:3 r:1")
FA = ("E5:.75 E5:.75 D5:.5 C5:.5 D5:.5 E5:1 | A5:1.5 G5:.5 E5:2 | F5:.75 F5:.75 E5:.5 D5:.5 E5:.5 F5:1 | D5:1.5 B4:.5 G4:1 B4:1 | "
      "E5:.75 E5:.75 D5:.5 C5:.5 D5:.5 E5:1 | A5:1.5 C6:.5 B5:1 A5:1 | A5:.75 G5:.75 F5:.5 E5:1 C5:1 | B4:1.5 D5:.5 E5:1 G#5:1 | ")
FB = ("C6:1.5 A5:.5 F5:1 A5:1 | B5:1.5 G5:.5 D5:1 G5:1 | A5:1 E5:.5 A5:.5 C6:1 B5:.5 A5:.5 | G5:3 r:1 | A5:1.5 G5:.5 F5:1 C5:1 | B5:1.5 A5:.5 G5:1 D5:1 | ")
NA = ("r:.5 A4:.5 C5:.5 E5:1 D5:.5 C5:.5 D5:.5 | E5:2.5 r:1.5 | r:.5 A4:.5 C5:.5 F5:1 E5:.5 C5:.5 A4:.5 | C5:2.5 r:1.5 | "
      "r:.5 D5:.5 F5:.5 A5:1 G5:.5 F5:.5 E5:.5 | F5:2.5 E5:.5 D5:1 | E5:1.5 D5:.5 B4:1 G#4:1 | B4:3 r:1 | ")
BONUS = ("G5:.5 E5:.5 C5:.5 G5:1 E5:.5 G5:1 | A5:.5 G5:.5 D5:.5 G5:1.5 r:1 | E5:.5 C5:.5 A4:.5 E5:1 C5:.5 E5:1 | F5:.5 E5:.5 C5:.5 A4:1.5 r:1 | "
         "G5:.5 E5:.5 C5:.5 G5:1 E5:.5 G5:1 | B5:.5 A5:.5 G5:.5 D5:1.5 r:1 | A5:.5 A5:.5 F5:.5 A5:1 C6:.5 A5:1 | G5:2 B5:1 D6:1 | "
         "C6:1.5 B5:.5 A5:1 E5:1 | A5:1.5 G5:.5 F5:1 C5:1 | G5:1 E5:.5 G5:1.5 C6:1 | B5:2 G5:1 r:1 | "
         "C6:1.5 B5:.5 A5:1 C6:1 | A5:.5 F5:.5 A5:.5 C6:1.5 A5:1 | F5:1 A5:1 D6:1 C6:1 | B5:1.5 G5:.5 D5:1 r:1")
CHEFE = ("A4:.5 r:.5 A4:.5 C5:.5 r:.5 A4:.5 E5:1 | D#5:.5 E5:.5 r:.5 C5:.5 A4:2 | Bb4:.5 r:.5 Bb4:.5 D5:.5 r:.5 Bb4:.5 F5:1 | E5:1.5 C5:.5 A4:2 | "
         "A4:.5 r:.5 A4:.5 C5:.5 r:.5 A4:.5 E5:1 | A5:.5 G#5:.5 r:.5 E5:.5 C5:2 | F5:.5 r:.5 F5:.5 A5:.5 r:.5 F5:.5 C6:1 | B5:1 G#5:1 E5:2 | "
         "D5:.5 F5:.5 A5:.5 D6:1.5 C6:.5 Bb5:.5 | A5:2 F5:1 D5:1 | C5:.5 E5:.5 A5:.5 C6:1.5 B5:.5 A5:.5 | E5:3 r:1 | "
         "F5:.5 A5:.5 C6:.5 F6:1.5 E6:.5 C6:.5 | A5:2 C6:1 A5:1 | B5:.5 G#5:.5 E5:.5 B5:1.5 D6:1 | E6:1 D6:1 B5:1 G#5:1")
RECADO = ("A4:.5 A4:.5 r:.5 B4:.5 C5:1 E4:1 | A4:.5 A4:.5 r:.5 G4:.5 E4:2 | F4:.5 F4:.5 r:.5 G4:.5 A4:1 C5:1 | B4:2 G#4:1 r:1 | A4:.5 A4:.5 r:.5 B4:.5 C5:1 E4:1 | A4:.5 A4:.5 r:.5 C5:.5 E5:2 | F5:1 E5:.5 D5:.5 C5:1 A4:1 | B4:3 r:1 | "
          "E5:1 E5:.5 D5:.5 C5:2 | D5:1 D5:.5 C5:.5 B4:2 | B4:1 B4:.5 A4:.5 G4:2 | A4:3 r:1 | A4:1 C5:1 E5:2 | F5:1.5 E5:.5 C5:2 | D5:1 B4:1 G#4:2 | A4:3 r:1")
# Bateria e baixo de cada estilo, em batidas dentro do compasso. O golpe do jogo cai em 0 e 2, sempre com bumbo.
BUMBO = dict(ficha=(0, 1, 2, 3), chip=(0, 2, 2.5), neon=(0, 1.5, 2, 3.25), festa=(0, 1, 2, 3), chefe=(0, .5, 2, 2.5), breque=(0, .5, 2, 2.75))
FANTASMA = dict(neon=(1.75, 2.75), breque=(1.75, 2.25, 3.75), chefe=(3.5, 3.75))
ABERTO = dict(ficha=(.5, 1.5, 2.5, 3.5), festa=(.5, 1.5, 2.5, 3.5))
PICADO = dict(chip=(0, 1.5, 3), ficha=(.5, 1.5, 2.5, 3.5), festa=(0, .75, 1.5, 2.5, 3.25), breque=(0, 1.5, 2.5))
BAIXO = dict(ficha=[(i*.5, 12*(i % 2), .42) for i in range(8)], chip=[(i*.5, 12*(i % 2), .42) for i in range(8)], neon=[(i*.25, 12*(i % 4 > 1), .21) for i in range(16)],
             festa=[(i+.5, 0, .4) for i in range(4)]+[(3.75, 12, .2)], chefe=[(i+x, 0, .22) for i in range(4) for x in (0, .5, .75)], breque=[(0, 0, 1.3), (1.5, 0, .45), (2.5, 12, .4), (3, 0, .9)])
MUSICAS = [
dict(id='choro-arcade', nome='Choro arcade', est='ficha', dobro=True, mel=CHORO,
     ac="Am Am/G F E7 Dm G7 C E7 Dm C Bm7b5 E7 Am Dm Am/E,E7 Am"),
dict(id='fliperama', nome='Fliperama', est='chip', mel=FA+FB+"E5:.5 G#5:.5 B5:.5 E6:1.5 D6:.5 B5:.5 | G#5:2 B5:1 r:1 | "+FA+FB+"E5:.5 G#5:.5 B5:1 D6:1 B5:1 | A5:3 r:1",
     ac="Am Am F G Am Am F E F G Am C F G E E7 Am Am F G Am Am F E F G Am C F G E7 Am"),
dict(id='neon', nome='Neon', est='neon', mel=NA+"A5:1 r:.5 A5:.5 G5:.5 F5:.5 E5:1 | C5:3 r:1 | B5:1 r:.5 B5:.5 A5:.5 G5:.5 D5:1 | G5:3 r:1 | C6:1 r:.5 C6:.5 B5:.5 A5:.5 E5:1 | A5:2 E5:1 C5:1 | B5:1.5 A5:.5 G5:1 E5:1 | G5:2 E5:2 | "
     +NA+"A5:1 r:.5 A5:.5 F5:.5 D5:.5 A4:1 | D5:3 r:1 | A5:1 r:.5 A5:.5 G5:.5 F5:.5 C5:1 | F5:2 A5:2 | G#5:1 r:.5 G#5:.5 B5:.5 G#5:.5 E5:1 | D5:2 B4:2 | A4:.5 C5:.5 E5:1 D5:1 C5:1 | A4:3 r:1",
     ac="Am9 Am9 Fmaj7 Fmaj7 Dm9 Dm9 E7 E7 Fmaj7 Fmaj7 G G Am9 Am9 Em7 Em7 Am9 Am9 Fmaj7 Fmaj7 Dm9 Dm9 E7 E7 Dm9 Dm9 Fmaj7 Fmaj7 E7 E7 Am9 Am9"),
dict(id='bonus', nome='Fase bônus', est='festa', mel=BONUS+' | '+BONUS, ac=' '.join(["C G Am F C G F G Am F C G Am F Dm G"]*2)),
dict(id='chefe', nome='Chefe', est='chefe', mel=CHEFE+' | '+CHEFE, ac=' '.join(["Am Am Bb Am Am Am F E7 Dm Dm Am Am F F E7 E7"]*2)),
dict(id='recado-arcade', nome='Recado arcade', est='breque', dobro=True, mel=RECADO, ac="Am9 Fmaj7 Dm9 E7 Am9 Fmaj7 Dm9 E7 Fmaj7 G Em7 Am9 Fmaj7 Dm9 Bm7b5,E7 Am9"),
]
@lru_cache(None)
def onda(tipo, m, brilho):
    """Um ciclo da onda, só com os harmônicos abaixo de 12 kHz, para não chiar."""
    f = 440*2**((m-69)/12); n = max(1, int(12000/f)); p = np.arange(2048)/2048; k = np.arange(1, n+1)
    if tipo == 'serra': a = 1/k
    elif tipo == 'triangulo': a = np.where(k % 2, 1/k**2, 0)*np.where(k % 4 == 3, -1, 1)
    else: a = 2/(np.pi*k)*np.sin(np.pi*k*{'quadrada': .5, 'pulso': .25, 'fino': .125}[tipo])
    a = a/np.sqrt(1+(k*f/brilho)**4); y = (np.sin(2*np.pi*np.outer(p, k)) if tipo != 'pulso' and tipo != 'fino' else np.cos(2*np.pi*np.outer(p, k)))@a
    return y/np.sqrt((y**2).mean())
def tom(tipo, m, dur, brilho=6000, ataque=.004, cai=.35, fica=.6, solta=.05, vibra=0, cents=0):
    n = int((dur+solta)*SR); t = np.arange(n)/SR; f = 440*2**((m-69+cents/100)/12)
    fase = f*t if not vibra else f*(t+vibra*np.maximum(t-.18, 0)/(1+np.maximum(t-.18, 0))*(1-np.cos(2*np.pi*5.5*t))/(2*np.pi*5.5))
    x = fase % 1*2048; i = x.astype(int); w = onda(tipo, m, brilho); y = w[i]*(1-(x-i))+w[(i+1) % 2048]*(x-i)
    return y*np.minimum(t/ataque, 1)*(fica+(1-fica)*np.exp(-t/cai))*np.clip((dur+solta-t)/solta, 0, 1)
def bumbo(forte=1.):
    t = np.arange(int(.26*SR))/SR; return np.sin(2*np.pi*(48*t+170*.022*(1-np.exp(-t/.022))))*np.exp(-t/.085)*np.minimum((.26-t)/.02, 1)*forte
def ruido(rng, dur, cai, passo=1, alta=True):
    n = int(dur*SR); x = np.repeat(rng.normal(0, 1, n//passo+1), passo)[:n]; x = np.diff(x, prepend=0)*.7 if alta else x; return x*np.exp(-np.arange(n)/SR/cai)
def filtra(x, corta, ordem=4):
    fr = np.fft.rfftfreq(L, 1/SR)[:,None]; return np.fft.irfft(np.fft.rfft(x, axis=0)/np.sqrt(1+(fr/corta)**ordem), L, axis=0)
def eco(x, atraso, volta, mix):          # eco circular: a repetição do fim cai no começo do laço
    w = np.arange(L//2+1)[:,None]/L*2*np.pi*round(atraso*B*SR); H = np.exp(-1j*w)/(1-volta*np.exp(-1j*w)); return np.fft.irfft(np.fft.rfft(x, axis=0)*(1+mix*H), L, axis=0)
def camadas(q):
    k = 2 if q.get('dobro') else 1; mel, tot = T.ler(dict(nome=q['nome'], comp=4, mel=q['mel'])); har = T.harmonia(dict(comp=4, ac=q['ac'])); assert tot*k == TOT == (har[-1][0]+har[-1][1])*k, (q['nome'], tot, har[-1])
    mel = [(t*k, m, d*k) for t, m, d in mel]; har = [(h[0]*k, h[1]*k, *h[2:]) for h in har]; est = q['est']; rng = np.random.default_rng(7)
    P = {n: np.zeros((L, 2)) for n in ('melodia','harmonia','batida','brilho')}; ruidos = np.zeros((L, 2))
    def poe(p, x, t, g=1., pan=0.):
        i = int(round(t*B*SR)); np.add.at(P[p], (np.arange(len(x))+i) % L, x[:,None]*g*np.array([1-max(0, pan), 1+min(0, pan)]))
    acorde = lambda t: next(h for h in reversed(har) if h[0] <= t+1e-9)
    for t, m, d in mel:                                   # a melodia
        s = d*B*(.92 if d < 1 else .97)
        if est in ('neon', 'chefe'):
            for c, pan in ((-7, -.35), (7, .35)): poe('melodia', tom('serra', m, s, 3800 if est == 'neon' else 5200, .012 if est == 'neon' else .004, .5, .75, .12, .006, c), t, .5, pan)
            poe('melodia', tom('quadrada', m-12, s, 1800, .012, .5, .7, .12), t, .3)
        else:
            poe('melodia', tom('pulso' if est in ('chip', 'festa') else 'quadrada', m, s, 7000 if est == 'chip' else 5200, .003, .25, .62, .04, .006 if d >= 1.5 else 0), t, .8)
            if t >= TOT/2: poe('melodia', tom('fino', m+(12 if est in ('ficha', 'breque') else -12), s*.8, 6000, .003, .15, .3, .04), t+(.02 if est == 'ficha' else 0), .26, .3)
        if q.get('dobro') and d >= 3:                      # nas notas longas, o acorde responde em cascata
            ns = sorted(n for n in range(m-7, m+15) if n % 12 in acorde(t+2)[5])[:6]
            for i in range(int((d-2)*4)): poe('melodia', tom('pulso', ns[i % len(ns)], .22*B, 6000, .002, .06, .2, .02), t+2+i*.25, .32, .25*(-1)**i)
    for t, d, b, r, vz, h in har:
        ns = [min((m for m in range(55, 71) if m % 12 == c), key=lambda m: abs(m-62)) for c in vz]; ns.sort(); bx = 33+(b-9) % 12
        if est not in PICADO:                              # colchão que respira com o bumbo
            for i, m in enumerate(ns):
                for c in (-9, 8): poe('harmonia', tom('serra', m, d*B, 1500, .05, 1, 1, .15, 0, c), t, .3, (-1)**i*.4)
        else:                                              # acordes picados, como numa placa de som antiga
            for s in (c+x for c in range(0, int(d), 4) for x in PICADO[est] if c+x < d):
                for j, m in enumerate(ns): poe('harmonia', tom('quadrada', m, .38*B, 3000, .003, .09, .25, .03), t+s, .34, (-1)**j*.35)
        for s, oit, du in ((c+x, o, u) for c in range(0, int(d), 4) for x, o, u in BAIXO[est] if c+x < d):
            serra = est in ('neon', 'chefe', 'festa'); poe('batida', tom('serra' if serra else 'triangulo', bx+oit, du*B, 900 if serra else 2500, .003, .12 if du < 1 else .4, .55, .02), t+s, .3 if serra else .42)
        arp = [n+12 for n in ns]+[ns[0]+24]
        for i in range(int(d*4)): poe('brilho', tom('fino', arp[[0,1,2,3,2,1][i % 6] % len(arp)], .2*B, 7000, .002, .05, .15, .02), t+i*.25, .3, .4*(-1)**i)
    cx = ruido(rng, .22, .055, 3 if est in ('chip', 'ficha') else 1); tt = np.arange(len(cx))/SR; cx = cx*.5+np.sin(2*np.pi*195*tt)*np.exp(-tt/.045)*.55
    ch, ab = ruido(rng, .05, .014, 1), ruido(rng, .2, .07, 1)
    for c in range(0, TOT, 4):
        vira = (c//4) % 8 == 7
        for s in BUMBO[est]: poe('batida', bumbo(), c+s, .95 if s % 2 == 0 else .65)
        for s in (1, 3): poe('batida', cx, c+s, .6)
        for s in FANTASMA.get(est, ()): poe('batida', cx, c+s, .16)
        if vira: [poe('batida', cx, c+3+i*.25, .3+.1*i) for i in range(1, 4)]
        for i in range(8 if est in ABERTO else 16): p = .5 if est in ABERTO else .25; poe('batida', ch, c+i*p, .16 if i % 2 == 0 else .09, .2)
        for s in ABERTO.get(est, (3.5,)): poe('batida', ab, c+s, .11, .2)
    P['melodia'] = eco(P['melodia'], .75, .35, .3 if est == 'neon' else .2); P['brilho'] = eco(P['brilho'], .75, .4, .35)
    n = np.arange(L)/SR/B; P['harmonia'] *= (1-.45*np.exp(-(n % (2 if est == 'neon' else 1))/.22))[:,None]
    alvo = dict(melodia=.062, harmonia=.036, batida=.066, brilho=.014); S = {n: x*alvo[n]/np.sqrt((x**2).mean()) for n, x in P.items()}
    fr = np.fft.rfftfreq(L, 1/SR)[:,None]; S = {n: np.fft.irfft(np.fft.rfft(x, axis=0)*fr**4/(fr**4+28**4), L, axis=0) for n, x in S.items()}
    S['abafada'] = filtra(S['melodia']+S['harmonia']+.45*S['batida'], 700); S['abafada'] *= .06/np.sqrt((S['abafada']**2).mean())
    j = dict(nome=q['nome'], batida=2*B, batidas=TOT/2, compasso=4, golpes_por_batida=1, camadas={n: f"res://audio/{q['id']}-{n}.ogg" for n in S}, acordes=[dict(em=t/2, notas=sorted(h)) for t, _, _, _, _, h in har])
    fora = [f"c{int(t//4)+1}b{t % 4:g}:{m % 12} em {sorted(acorde(t)[5])}" for t, m, d in mel if d >= 1 and m % 12 not in acorde(t)[5]]
    return S, j, mel, fora
def fazer(a):
    q, out = a; S, j, mel, fora = camadas(q)
    for n, x in S.items():
        with wave.open(f"{out}/{q['id']}-{n}.wav", 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32767).astype('<i2').tobytes())
    print(f"{q['id']:13}", ' '.join(f"{n[:5]} {np.sqrt((x**2).mean()):.3f}/{np.abs(x).max():.2f}" for n, x in S.items()), f"| pico da run {np.abs(S['melodia']+S['harmonia']+S['batida']+S['brilho']).max():.2f} emenda {max(np.abs(x[0]-x[-1]).max() for x in S.values()):.3f}", fora, flush=True)
    return q['id'], j, mel
if __name__ == "__main__":
    out, ids = sys.argv[1], sys.argv[2:]; Path(out).mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(3) as ex: rs = list(ex.map(fazer, [(q, out) for q in MUSICAS if not ids or q['id'] in ids]))
    json.dump({i: j for i, j, _ in rs}, open(f"{out}/musica.json", 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(id=i, nome=j['nome'], mel=m) for i, j, m in rs], open(f"{out}/pagina.json", 'w'), separators=(',',':'))
