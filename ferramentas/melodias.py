"""Melodias novas em lo-fi, só piano, em três estágios de melancolia. Uso: python3 melodias.py PASTA_DAS_AMOSTRAS SAIDA [id ...]
Tudo tem 80 bpm e 64 batidas, como o Choro com refrão, para trocar de quadro sem parar a música.
Estágio 1: ritmo cheio e acordes mais claros. 2: baixo que desce e metade do ritmo. 3: quase só a melodia, com pausas."""
import sys, json, wave
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import temas as T
SR, BPM, C, TOT, L = 44100, 80, 4, 64, 2125764            # L: o mesmo número de amostras do tema da run
B = L/SR/TOT
TEMAS = [
dict(id='poeira', nome='Poeira de luz',
 mel="r:.5 A4:.5 C5:.5 E5:1.5 D5:.5 C5:.5 | G5:1.5 E5:2.5 | r:.5 G4:.5 C5:.5 D5:1.5 C5:.5 B4:.5 | D5:1.5 B4:2.5 | r:.5 A4:.5 C5:.5 E5:1.5 D5:.5 C5:.5 | A5:1.5 G5:.5 E5:2 | F5:1.5 E5:.5 D5:1 C5:1 | B4:3 r:1 | "
     "C6:1.5 B5:.5 A5:2 | B5:1.5 A5:.5 G5:2 | G5:1.5 E5:.5 D5:2 | E5:3 r:1 | A5:1.5 G5:.5 E5:2 | F5:1.5 E5:.5 C5:2 | D5:1.5 B4:.5 G#4:2 | A4:3 r:1",
 ac=["Am9 Fmaj7 Cmaj9 G Am9 Fmaj7 Dm9 E7sus,E7 Fmaj7 G Em7 Am9 Fmaj7 Dm9 E7sus,E7 Am9",
     "Am9 Em7/G Fmaj7 E7 Am9 Fmaj7 Dm9 E7 Dm9 Em7 Cmaj9 Am9 Fmaj7 Dm9 E7sus,E7 Am9",
     "Am9 Fmaj7/A Dm7/A G/B Am9 Fmaj7/A Dm9 E7/G# Fmaj7 Em7 Em7/G Am/C Fmaj7 Fm6 E7sus,E7 Am9"]),
dict(id='recado', nome='Recado', tr=-5,            # escrita em ré menor

 mel="D5:.5 D5:.5 r:.5 E5:.5 F5:1 A4:1 | D5:.5 D5:.5 r:.5 C5:.5 A4:2 | Bb4:.5 Bb4:.5 r:.5 C5:.5 D5:1 F5:1 | E5:2 C#5:1 r:1 | D5:.5 D5:.5 r:.5 E5:.5 F5:1 A4:1 | D5:.5 D5:.5 r:.5 F5:.5 A5:2 | Bb5:1 A5:.5 G5:.5 F5:1 D5:1 | E5:3 r:1 | "
     "A5:1 A5:.5 G5:.5 F5:2 | G5:1 G5:.5 F5:.5 E5:2 | E5:1 E5:.5 D5:.5 C5:2 | D5:3 r:1 | D5:1 F5:1 A5:2 | Bb5:1.5 A5:.5 F5:2 | G5:1 E5:1 C#5:2 | D5:3 r:1",
 ac=["Dm9 Bbmaj7 Gm9 A7sus,A7 Dm9 Bbmaj7 Gm9 A7 Bbmaj7 C Am7 Dm9 Bbmaj7 Gm9 Em7b5,A7 Dm9",
     "Dm9 Dm7/C Bbmaj7 A7sus,A7 Dm9 Dm7/C Gm7/Bb A7 Bbmaj7 C7/E Am7 Dm9 Bbmaj7 Gm9 Em7b5,A7 Dm9",
     "Dm9 Bbmaj7/D Gm9/D A7/C# Dm9 Bbmaj7/D Gm9 A7 Dm/F C/E Am7 Bbmaj7 Gm9 Bbmaj7 Em7b5,A7 Dm9"]),
dict(id='tarde', nome='Fim de tarde', tr=-7,   # escrita em mi menor

 mel="B5:1.5 F#5:.5 G5:2 | E5:1.5 D5:.5 B4:2 | C5:.5 E5:.5 A5:1 G5:2 | F#5:3 r:1 | B5:1.5 F#5:.5 G5:2 | E5:1.5 G5:.5 B5:2 | C6:1 B5:.5 A5:.5 G5:1 E5:1 | F#5:2 D#5:1 r:1 | "
     "r:.5 E5:.5 G5:.5 B5:2.5 | r:.5 D5:.5 G5:.5 B5:1.5 A5:1 | r:.5 C5:.5 E5:.5 A5:1.5 G5:1 | G5:1 F#5:.5 E5:.5 B4:2 | E5:1.5 G5:.5 B5:2 | C6:1.5 B5:.5 G5:2 | A5:1 F#5:1 D#5:2 | E5:3 r:1",
 ac=["Em9 Cmaj7 Am9 Bm7 Em9 Cmaj7 Am9 B7sus,B7 Cmaj7 G/B Am9 Em9 Cmaj7 Am9 B7sus,B7 Em9",
     "Em9 Em7/D Cmaj7 B7 Em9 Em7/D Am9 B7sus,B7 Am9 Bm7 Am7 Em9 Cmaj7 Am9 B7sus,B7 Em9",
     "Em9 Cmaj7/E Am9/E B7/D# Em9 Cmaj7/E Am9 B7 Cmaj7 G/B Am9 Cmaj7 Am9 Cmaj7 B7sus,B7 Em9"]),
]
def roda(x, dur, mix, corte=4200):
    r = np.random.default_rng(5); k = int(dur*SR*1.3); t = np.arange(k)/SR; h = r.normal(0,1,(k,2))*np.exp(-t*6.9/dur)[:,None]*np.minimum(t/.02,1)[:,None]
    fr = np.fft.rfftfreq(L, 1/SR)[:,None]; H = np.fft.rfft(h, L, axis=0)/np.sqrt((h**2).sum(0)); H *= (fr/220)**2/(1+(fr/220)**2)/(1+(fr/corte)**2)
    X = np.fft.rfft(x, axis=0); X *= fr**4/(fr**4+30**4); return np.fft.irfft(X*(1+mix*2*H), L, axis=0)
def fita(x):          # o piano de fita: agudos macios e uma oscilação leve de afinação que fecha no laço
    fr = np.fft.rfftfreq(L, 1/SR)[:,None]; x = np.fft.irfft(np.fft.rfft(x, axis=0)/np.sqrt(1+(fr/3800)**4), L, axis=0)
    n = np.arange(L); p = n+SR*(.0010*np.sin(2*np.pi*25*n/L)+.00035*np.sin(2*np.pi*113*n/L)); i = np.floor(p).astype(int); f = (p-i)[:,None]
    return x[i % L]*(1-f)+x[(i+1) % L]*f
def segura(x, teto):  # limitador com ganho suave, circular: só os ataques mais fortes descem
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    p = maximum_filter1d(np.abs(x).max(1), 1323, mode='wrap'); k = uniform_filter1d(np.minimum(1, teto/np.maximum(p, 1e-9)), 1323, mode='wrap'); return x*k[:,None]
def camadas(q, e):
    mel, tot = T.ler(dict(nome=q['nome'], comp=C, mel=q['mel'])); har = T.harmonia(dict(comp=C, ac=q['ac'][e-1])); assert tot == TOT and har[-1][0]+har[-1][1] == TOT
    k = q.get('tr', 0); mel = [(t, m+k, d) for t, m, d in mel]; har = [(t, d, (b+k) % 12, r, [(c+k) % 12 for c in vz], {(c+k) % 12 for c in h}) for t, d, b, r, vz, h in har]     # tudo em lá menor, o tom do Choro
    P = {n: np.zeros((L, 2)) for n in ('mel','aco','bat','bri')}; rng = np.random.default_rng(3)
    def poe(p, x, t, g=1., pan=0., hum=.006):
        x = x if x.ndim == 2 else np.stack([x, x], 1); i = int((t*B+rng.normal(0, hum))*SR)
        np.add.at(P[p], (np.arange(len(x))+i) % L, x*g*np.array([1-max(0, pan), 1+min(0, pan)]))
    pn = lambda p, m, t, d, v, g=1., pan=0.: poe(p, T.som('piano', m, d*B+.25, v), t, g, pan)
    alto = max(m for _, m, _ in mel); meio = TOT/2; forca = {1:0, 2:-.05, 3:-.1}[e]
    for t, m, d in mel:
        v = .5+forca+.16*(m-alto)/12+(.05 if d >= 1 else -.03)+(.04 if t >= meio else 0)
        pn('mel', m, t, d*1.05, v, 1.3)
        if e == 1 and t >= meio: pn('mel', m-12, t, d, v-.12, .7, -.1)       # refrão em oitavas
        if e == 3 and d >= 2: pn('mel', m-12, t+1, d-1, .26, .6, .3)          # um eco grave e tardio
    ant = None
    for t, d, b, r, vz, _ in har:
        ns = ant = sorted(min((m for m in range(50, 69) if m % 12 == c), key=lambda m: abs(m-59)+(0 if ant is None else .6*min(abs(m-a) for a in ant))) for c in vz)
        bm = 36+b % 12; bm = bm if bm >= 38 else bm+12; seq = [bm+12 if bm+12 < ns[0] else ns[0]]+ns+ns[-2:0:-1]
        if e == 1:                                   # acordes soltos
            pn('aco', bm, t, d, .44, .9)
            if d > 2: pn('aco', bm+12 if bm < 45 else bm, t+2.5, 1.4, .34, .8)
            for s, dd, v in ((.5, 1.4, .3), (2, .5, .27), (3, 1., .3)):
                if s < d:
                    for k, m in enumerate(ns): pn('aco', m, t+s+.02*k, min(dd, d-s), v, .7, -.12)
        elif e == 2:                                 # dedilhado contínuo
            pn('aco', bm, t, d, .42, .9)
            for i in range(1, int(d*2)): pn('aco', seq[(i-1) % len(seq)], t+i*.5, d-i*.5, .26+.05*(i % 2 == 0), .75, -.12)
        else:                                        # baixo e poucas notas, deixando silêncio
            pn('aco', bm, t, d, .36, .9)
            for s, m in ((1, ns[0]), (2, ns[-1]), (3, ns[len(ns)//2])):
                if s < d and not (s == 3 and int(t/4) % 2): pn('aco', m, t+s, d-s, .22, .75, -.12)
        for i in range(int(d*2)):                    # baixo em colcheias, igual ao do Choro com refrão
            poe('bat', T.som('bass', bm+(12 if i % 4 == 3 else 0), .42*B, .62 if i % 2 == 0 else .48), t+i*.5, .8, 0, .002)
        arp = [n+12 for n in ns]+[ns[0]+24]
        for i in range(int(d*4)): poe('bri', T.sint(arp[[0,2,1,3,2,1,3,2][i % 8] % len(arp)], .25*B, .45), t+i*.25, .06*(1.25 if i % 4 == 0 else .9), .35*(-1)**i, .001)
    x = np.arange(int(.34*SR))/SR; bum = np.sin(2*np.pi*(46*x+115*.032*(1-np.exp(-x/.032))))*np.exp(-x/.12)*np.minimum((.34-x)/.02, 1)
    chi = rng.normal(0, 1, int(.06*SR)); chi = np.diff(chi, prepend=0)*np.exp(-np.arange(len(chi))/SR/.014)
    for b in range(TOT):                             # bumbo em todo tempo e chocalho no contratempo, igual ao do Choro
        poe('bat', bum, b, .42 if b % C == 0 else .33, 0, 0); poe('bat', chi, b+.5, .03, .2, .002)
    S = dict(melodia=roda(fita(P['mel']), 2.4+.5*e, .2+.06*e), harmonia=1.05*roda(fita(P['aco']), 2.2+.3*e, .18+.04*e), batida=roda(P['bat'], .8, .06), brilho=roda(P['bri'], .8, .06))
    S['melodia'] = segura(S['melodia'], 7.5*np.sqrt((S['melodia']**2).mean()))
    cheia = S['melodia']+S['harmonia']; g0 = {1:.085, 2:.08, 3:.07}[e]/np.sqrt((cheia**2).mean()); 
    for n, v in (('batida', .042), ('brilho', .011)): S[n] *= v*{1:1, 2:.95, 3:.85}[e]/np.sqrt((S[n]**2).mean())/g0     # volume medido no Choro
    g = g0; tudo = sum(S.values()); picos = np.abs(tudo).max(); g *= min(1, .97/(picos*g))
    fr = np.fft.rfftfreq(L, 1/SR)[:,None]; S['abafada'] = np.fft.irfft(np.fft.rfft(cheia, axis=0)/np.sqrt(1+(fr/1100)**4), L, axis=0)
    S = {n: x*g for n, x in S.items()}; idt = f"{q['id']}-{e}"
    inf = f"{idt:13} "+' '.join(f"{n[:5]} {np.sqrt((x**2).mean()):.3f}" for n, x in S.items())+f" | pico {np.abs(tudo*g).max():.2f} emenda {max(np.abs(x[0]-x[-1]).max() for x in S.values()):.4f}"
    ruim = [f"c{int(t//4)+1}b{t%4:g}:{m%12} em {sorted(h)}" for t, m, d in mel for h in [next(h for h in reversed(har) if h[0] <= t+1e-9)[5]] if m % 12 not in h and d >= 1]
    return idt, S, inf, ruim, mel, dict(nome=q['nome'], batida=B, batidas=TOT, compasso=C, golpes_por_batida=1, camadas={n: f"res://audio/{idt}-{n}.ogg" for n in S}, acordes=[dict(em=t, notas=sorted(h)) for t, _, _, _, _, h in har])
def fazer(a):
    q, e, am, out = a; T.achar(am); idt, S, inf, ruim, mel, j = camadas(q, e)
    for n, x in S.items():
        with wave.open(f"{out}/{idt}-{n}.wav", 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32000).astype('<i2').tobytes())
    if e == 1:                                        # só a melodia, sem acompanhamento
        x = S['melodia'][:int(16*B*SR)].copy(); x[-SR:] *= np.linspace(1, 0, SR)[:,None]
        with wave.open(f"{out}/{q['id']}-gancho.wav", 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32000).astype('<i2').tobytes())
    return idt, inf, ruim, mel, j
if __name__ == "__main__":
    am, out = sys.argv[1:3]; ids = sys.argv[3:]; Path(out).mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(3) as ex: rs = list(ex.map(fazer, [(q, e, am, out) for q in TEMAS if not ids or q['id'] in ids for e in (1, 2, 3)]))
    for r in rs: print(r[1], r[2])
    json.dump({r[0]: r[4] for r in rs}, open(f"{out}/musica.json", 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(id=q['id'], nome=q['nome'], dur=L/SR, batida=B, batidas=TOT, mel=next(r[3] for r in rs if r[0] == q['id']+'-1')) for q in TEMAS if not ids or q['id'] in ids], open(f"{out}/pagina.json", 'w'), separators=(',',':'))
