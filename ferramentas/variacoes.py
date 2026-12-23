"""Variações do Choro-canção, uma por quadro, em camadas de laço perfeito, mais a Despedida (sem laço).
Uso: python3 variacoes.py PASTA_DAS_AMOSTRAS SAIDA [id ...]     (usa temas.py, na mesma pasta)
Sai por quadro: melodia, harmonia, batida, brilho e abafada em WAV, e musica.json no formato que scripts/musica.gd lê."""
import sys, json, wave
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.fft import next_fast_len
import temas as T
SR = 44100
# O tema aprovado, em lá menor. As variações trocam só os compassos indicados.
TEMA = [c.strip() for c in T.T['A']['mel'].split('|')]
SOL = {4:"G4:3 r:.5 B4:.5", 8:"F5:1.5 E5:.5 D5:1 G4:1", 16:"C5:.5 B4:.5 G4:3"}      # sem a sensível de lá menor
def var(**k): return k
V = [
var(id='casamento', nome='O Casamento', bpm=80, tr=2, est='maxixe', lead='guitar', voz=0, som=1.0,
    ac="Fmaj7 Cmaj7/E Am7 Em7 Dm9 G13 Cmaj7 Dm7,G7 Fmaj7 Cmaj7 Fmaj7 Dm7 Cmaj7/E Dm7 G13 Cmaj7",
    m={**SOL, 10:"E5:1.5 G5:.5 B5:1 A5:1", 14:"C5:1.5 B4:.5 A4:1 F4:1", 15:"A4:1 B4:1 D5:1 G4:1"}),
var(id='berco', nome='O Berço', bpm=72, tr=-2, est='ninar', lead='piano', voz=1, som=.92,
    ac="C6 Em7 Fmaj7 C/E Dm7 G13 Cmaj7/E Dm7,G7 C6 C7 Fmaj7 Dm7/F C/G Am7 Dm7,G7 Cmaj9",
    m={**SOL, 14:"C5:1.5 B4:.5 A4:1 E4:1", 15:"A4:1 F4:1 D5:1 G4:1"}),
var(id='praia', nome='A Praia', bpm=76, tr=4, est='bossa', lead='piano', voz=1, som=1.0,
    ac="Fmaj7 Em7 Dm9 G13 Fmaj7 Em7 Am7 Dm7,G13 Fmaj7 Em7 Dm7 Fmaj7 Cmaj7/G D7 Dm7,G13 Cmaj9",
    m={**SOL, 10:"E5:1.5 G5:.5 B5:1 A5:1", 15:"A4:1 F4:1 D5:1 G4:1"}),
var(id='batizado', nome='O Batizado', bpm=72, tr=-3, est='coral', lead='piano', voz=1, som=.95,
    ac="Am7 Em7 Fmaj7 C/G Dm7 Em7 Am7 Fmaj7,G7 Am7 C6 Fmaj7 Dm7 C/G Fmaj7 G7sus,G7 C",
    m={**SOL, 10:"E5:1.5 G5:.5 A5:1 G5:1", 14:"C5:1.5 B4:.5 A4:1 F4:1", 15:"C5:1 D5:1 D5:1 B4:1"}),
var(id='quintal', nome='O Quintal', bpm=76, tr=-5, est='balanco', lead='piano', voz=1, som=.95,
    ac="Fmaj7 C/E Am7 Em7 Dm7 G13 Cmaj7 Fm6 Fmaj7 C7 Fmaj7 Fm6 C/G D7 Fm6,G7 Cmaj7",
    m={4:SOL[4], 12:"r:.5 D5:.5 E5:.5 F5:.5 Ab5:1 F5:1", 15:"Ab4:1 C5:1 D5:1 B4:1", 16:"C5:.5 B4:.5 E4:3"}),
var(id='escola', nome='A Escola', bpm=76, tr=-5, est='passo', lead='piano', voz=2, som=.95, ac=T.T['A']['ac'], m={}),
var(id='baile', nome='O Baile', bpm=90, comp=3, tr=3, est='valsa', lead='piano', dobra='cello', voz=2, som=1.0, ac=T.T['A']['ac'],
    mel="E4:.5 A4:.5 B4:.5 C5:1 B4:.5 | E5:2 D5:.5 C5:.5 | C5:1 B4:.5 A4:1 E4:.5 | G#4:2.5 B4:.5 | D5:1 E5:.5 F5:.5 A5:1 | G5:1.5 F5:.5 D5:1 | E5:2 C5:.5 D5:.5 | F5:1 D5:1 G#4:1 | E4:.5 A4:.5 B4:.5 C5:1 B4:.5 | E5:1 G5:.5 Bb5:1 A5:.5 | A5:1 G5:.5 F5:1.5 | D5:.5 E5:.5 F5:1 A5:1 | E5:2 D5:.5 C5:.5 | C5:1 B4:.5 A4:.5 F#4:1 | A4:1 D5:1 G#4:1 | C5:.5 B4:.5 A4:2"),
var(id='estacao', nome='A Estação', bpm=80, tr=2, est='trem', lead='cello', voz=2, som=1.0,
    ac="Amadd9 Am7/G Fmaj7 E7b9 Dm9 Em7 Fmaj7 Bm7b5,E7b9 Amadd9 A7b9/C# Dm9 Dm6/F Am/E Fmaj7 E7sus,E7 Fmaj7",
    m={14:"C5:1.5 B4:.5 A4:1 F4:1"}),
var(id='colo', nome='O Colo', bpm=70, tr=-2, est='colo', lead='piano', voz=2, som=.85,
    ac="Fmaj7 C/E Dm7 E7 Dm9 G7 Cmaj7 Fm6 Am7 A7b9/C# Dm9 Fm6 C/G Am6 Fm6,E7 Amadd9",
    m={12:"r:.5 D5:.5 E5:.5 F5:.5 Ab5:1 F5:1", 15:"Ab4:1 C5:1 D5:1 B4:1"}),
var(id='atelie', nome='O Ateliê', bpm=68, tr=0, est='vazio', lead='piano', voz=0, som=.72,
    ac="Amadd9 Am7/G Fmaj7 E7b9 Dm9 Dm6/F Am/E Bm7b5,E7b9 Amadd9 A7b9/C# Dm9 Dm6/F Am/E B7b9/D# E7sus,E7 E7sus",
    m={5:"D5:1.5 E5:.5 F5:2", 6:"r:2 A5:1 F5:1", 7:"E5:2 r:2", 11:"A5:1.5 G5:.5 F5:2", 12:"r:4", 13:"E5:3 r:1", 14:"C5:1.5 B4:.5 A4:2", 16:"B4:.5 A4:.5 r:3"}),
var(id='despedida', nome='A Despedida', bpm=66, tr=0, est='fim', lead='piano', voz=1, som=.8,
    ac="Aadd9 F#m7 Dmaj7 E7sus,E7 Bm7 C#m7 F#m7 Bm7,E7 Aadd9 A7/C# Dmaj7 Dm6 A/E F#m7 Bm7,E7 Aadd9",
    mel="r:.5 E4:.5 A4:.5 B4:.5 C#5:1.5 B4:.5 | E5:2.5 D5:.5 C#5:.5 B4:.5 | C#5:1.5 B4:.5 A4:1 F#4:1 | A4:2 G#4:1.5 B4:.5 | D5:1.5 E5:.5 F#5:1 A5:1 | G#5:1.5 F#5:.5 E5:1 C#5:1 | E5:2 r:.5 A4:.5 C#5:.5 E5:.5 | F#5:1.5 E5:.5 D5:1 G#4:1 | r:.5 E4:.5 A4:.5 B4:.5 C#5:1.5 B4:.5 | E5:1.5 G5:.5 B5:1 A5:1 | A5:1.5 G#5:.5 F#5:2 | r:.5 D5:.5 E5:.5 F5:.5 A5:1 F5:1 | E5:2.5 D5:.5 C#5:.5 A4:.5 | C#5:1.5 B4:.5 A4:1 F#4:1 | A4:1 B4:1 D5:1 G#4:1 | C#5:.5 B4:.5 A4:3"),
]
def preparar(q):
    q = dict(q); q.setdefault('comp', 4); q.setdefault('mel', ' | '.join(q.get('m', {}).get(i+1, c) for i, c in enumerate(TEMA))); tr = q['tr']
    mel, tot = T.ler(q); har = T.harmonia(q)
    mel = [(t, m+tr, d) for t, m, d in mel]
    har = [(t, d, (b+tr) % 12, (r+tr) % 12, sorted((c+tr) % 12 for c in vz), {(c+tr) % 12 for c in h}) for t, d, b, r, vz, h in har]
    return q, mel, har, tot
def camadas(q, amostras):
    T.achar(amostras); q, mel, har, tot = preparar(q); C, e, fim = q['comp'], q['est'], q['est'] == 'fim'
    def som(inst, *a):                      # o ataque do violão é muito mais alto que o corpo da nota: arredonda
        x = T.som(inst, *a)
        if inst == 'guitar': p = 2.2*np.sqrt((x[:int(.4*SR)]**2).mean())+1e-9; x = np.tanh(x/p)*p
        return x
    meio = tot/2
    L = next_fast_len(round(tot*60/q['bpm']*SR), real=True); B = L/SR/tot; N = L if not fim else next_fast_len(L+7*SR, real=True); rng = np.random.default_rng(11)
    P = {n: np.zeros((N, 2)) for n in ('lead','voz','acomp','cordas','batida','brilho')}
    def poe(p, x, t, g=1., pan=0., hum=.007):
        i = int(((t+(.0 if not fim else .1))*B+rng.normal(0, hum))*SR); x = x if x.ndim == 2 else np.stack([x, x], 1)
        np.add.at(P[p], (np.arange(len(x))+i) % N, x*g*np.array([1-max(0, pan), 1+min(0, pan)]))
    ac_em = lambda t: next(h for h in reversed(har) if h[0] <= t % tot+1e-9)
    dedo = q.get('dedo', 'guitar')                    # quem dedilha o acompanhamento
    har_em = lambda t: ac_em(t)[5]
    bal = lambda t: t+(.12 if e == 'balanco' and abs(t % 1-.5) < 1e-6 else 0)       # colcheia arrastada, vaivém do balanço
    ms = [m for _, m, _ in mel]; alto, baixo = max(ms), min(ms); suave = {'colo':-.07,'vazio':-.12,'fim':-.12,'ninar':-.06,'coral':-.03}.get(e, 0)
    for j, (t, m, d) in enumerate(mel):
        v = .5+.22*(m-baixo)/(alto-baixo)+(.07 if t % C == 0 else 0)-(.06 if d <= .5 else 0)+(.05 if t >= meio else 0)+suave
        lig = j+1 < len(mel) and mel[j+1][0] <= t+d+.1; dur = d*B*(1.06 if lig else 1.); tt = bal(t)+(.02 if d >= 1 else 0)
        inst = q['lead']; mm = m-12 if inst in ('cello','harmonium') else m
        poe('lead', som(inst, mm, dur+(0 if inst == 'cello' else .25), v+(.12 if inst == 'guitar' else 0)), tt, 1.25)
        if inst == 'harmonium': poe('lead', som('guitar', m, dur+.25, v+.1), tt, .8, -.1)       # a sanfona soa uma oitava abaixo; o violão dá o ataque
        if inst != 'piano' and t >= meio: poe('lead', som('piano', m, dur+.25, v-.08), tt, .8, -.1)
        if (inst == 'piano' and t >= meio and e in ('passo','coral','colo','fim') and q.get('dobra', 1)) or q.get('dobra'): poe('lead', som('cello', m-12, dur, v), t, .5 if e != 'colo' else .35, .25)
        # O violino é a presença de Clara. voz=1: canta junto, abaixo da melodia. voz=2: só chega depois, como eco.
        if q['voz'] == 1 and d >= 1 and (not fim or t >= meio):
            cl = ac_em(t)[5]; poe('voz', som('violin', next(x for x in range(m-3, m-13, -1) if x % 12 in cl), d*B*1.02, .5), t, .75, .3, .015)
        if q['voz'] == 2 and d >= 1:
            te = t+(2 if C == 4 else 3)
            if m % 12 in ac_em(te)[5]: poe('voz', som('violin', m, min(d, 2)*B, .42), te, .65, .4, .015)
    for t, m, d in T.ler(dict(nome=q['nome'], comp=C, mel=q['resp']))[0] if 'resp' in q else []:   # o piano responde nos silêncios da melodia
        poe('lead', som('piano', m+q['tr'], d*B+.3, .4), t, .8, .2)
    if 'oitava' in q:                                 # na segunda metade a melodia ganha a oitava de cima
        for t, m, d in mel:
            if t >= meio: poe('lead', som('piano', m+12, d*B+.2, .42), t+.01, q['oitava'], .1)
    ant = None
    for t, d, b, r, vz, _ in har:
        cands = [min((m for m in range(48, 67) if m % 12 == c), key=lambda m: abs(m-57)+(0 if ant is None else .6*min(abs(m-a) for a in ant))) for c in vz]
        ns = ant = sorted(cands); bm = 36+b % 12; bm = bm if bm >= 38 else bm+12; seq = [bm+12 if bm+12 < ns[0] else ns[0]]+ns+ns[-2:0:-1]; pn = lambda s, m, du, v, g, pan=0.: poe('acomp', som('piano', m, du*B, v), t+s, g, pan); vi = lambda s, m, du, v, g: poe('acomp', som(dedo, m, du*B, v*(.8 if dedo == 'piano' else 1)), bal(t+s), g, -.15)
        dentro = lambda xs: [x for x in xs if (x[0] if isinstance(x, tuple) else x) < d]
        if e == 'maxixe':
            pn(0, bm, d, .44, .8)
            for s in dentro((.75,1.5,2,2.75,3.5)):
                for k, m in enumerate(ns): vi(s+k*.015, m, .4, .5 if s in (1.5,3.5) else .42, .5)
        elif e == 'bossa':
            pn(0, bm, d, .42, .8)
            for s in dentro((0,1,1.5,2.5,3)):
                for k, m in enumerate(ns): vi(s+k*.012, m, .7, .42, .45)
        elif e == 'ninar':
            pn(0, bm, d, .4, .8); alt = [x+12 for x in ns]
            for i in range(1, int(d*2)): pn(i*.5, (seq[(i-1) % len(seq)] if i < 4 else alt[(i-4) % len(alt)]), d-i*.5+.3, .27, .7, .15)
        elif e == 'coral':
            for m in [bm]+ns: pn(0, m, d, .36, .75)
            if d > 2:
                for m in ns: pn(2, m, d-2, .28, .7)
        elif e == 'passo':
            for i in range(int(d)): vi(i, [bm, ns[0], bm+12, ns[-1]][i % 4], .35, .52, .75)
            for i in range(int(d)):
                for m in ns: vi(i+.5, m, .25, .36, .4)
        elif e == 'tango':                                       # habanera: baixo 1, 2e, 3, 4; acorde seco no contratempo
            for s in dentro((0,1.5,2,3)): pn(s, bm+(7 if s == 3 and (bm+7) % 12 in har_em(t) else 0), 1.2 if s != 1.5 else .5, .5 if s == 0 else .42, .85)
            for s in dentro((.5,1.5,2.5,3.5)):
                for k, m in enumerate(ns): vi(s+k*.01, m, .35, .5 if s == 1.5 else .42, .5)
        elif e == 'galope':                                      # violão em galope, piano no baixo
            pn(0, bm, d, .5, .85)
            if d > 2: pn(2, bm+12, 2, .4, .7)
            for s in dentro((0,.5,.75,1,1.5,1.75,2,2.5,2.75,3,3.5,3.75)):
                for k, m in enumerate(ns if s % 1 == 0 else ns[1:]): vi(s+k*.01, m, .4, .46 if s % 1 == 0 else .36, .42)
        elif e == 'baiao':                                       # baixo do baião (1 e o contratempo), violão nos vazios
            for s in dentro((0,.75,2,2.75)): pn(s, bm, .7, .5 if s % 1 == 0 else .42, .85)
            for s in dentro((.5,1,1.5,2.5,3,3.5)):
                for k, m in enumerate(ns): vi(s+k*.01, m, .35, .48 if s in (1,3) else .38, .45)
        elif e == 'onda':                                        # arpejo que sobe e desce como água, crescendo até o meio do compasso
            pn(0, bm, d, .46, .85); esc = sorted({bm+12, *ns, *[x+12 for x in ns]}); vai = esc+esc[-2:0:-1]; n = int(d*4)
            for i in range(1, n): pn(i*.25, vai[(i-1) % len(vai)], .6, .24+.13*np.sin(np.pi*i/n)+(.04 if i % 4 == 0 else 0), .62, -.15+.3*(vai[(i-1) % len(vai)]-bm)/40)
        elif e == 'valsa':
            pn(0, bm, d, .48, .9)
            for s in dentro((1, 2)) if d == 3 else dentro((.5, 1)):
                for m in ns: pn(s, m, .6, .33, .6)
        elif e == 'trem':
            pn(0, bm, d, .46, .85)
            for i in range(int(d*4)): pn(i*.25, (seq[1:]+[ns[0]+12])[[0,2,1,2][i % 4] % len(seq)], .3, .36 if i % 4 == 0 else .27, .6, -.15)
        elif e in ('colo', 'fim'):
            pn(0, bm, d, .38, .85)
            for i in range(1, int(d)+1):
                if i < d: pn(i, ns[(i-1) % len(ns)]+(12 if i == 3 else 0), d-i+.4, .28, .75)
            if d > 2: pn(1.5, ns[-1], 2, .24, .7)
        elif e == 'vazio':
            pn(0, bm, d, .36, .85)
            if d > 2: pn(2, ns[0], 2, .22, .7); pn(2.5, ns[-1], 1.5, .2, .7)
        else:                                                    # o acompanhamento aprovado: baixo no piano, violão dedilhado
            pn(0, bm, d+.3, .46, .9)
            for i in range(1, int(d*2)): vi(i*.5, seq[(i-1) % len(seq)], d-i*.5+.3, .32+.05*(i % 2 == 0), .55)
        cor = q['cor'] if 'cor' in q and t >= meio else 0 if 'cor' in q else {'coral':.42,'vazio':0,'passo':0 if t < meio else .24,'colo':.22}.get(e, .3 if t >= meio else 0)
        if cor:
            for i, m in enumerate([bm+12]+ns): poe('cordas', som('cello' if m < 60 else 'violin', m+(12 if i == len(ns) else 0), d*B+.1, .4), t, cor, (-.3,.3)[i % 2], .02)
        if fim: continue
        if C == 3: poe('batida', som('bass', bm, min(d, 1.6)*B, .6), t, .9, 0, .002)
        else:
            ps = {'maxixe':(0,.75,1.5,2,2.75,3.5),'bossa':(0,1.5,2,3.5),'vazio':(0,2),'colo':(0,1.5,2,3)}.get(e, [i*.5 for i in range(8)])
            for i, s in enumerate(dentro(ps)): poe('batida', som('bass', bm+(12 if len(ps) == 8 and i % 4 == 3 else 0), (.42 if len(ps) > 4 else .9)*B, .62 if s % 1 == 0 else .48), t+s, .8, 0, .002)
        arp = [n+12 for n in ns]+[ns[0]+24]; pt = .5 if C == 3 or e in ('colo','vazio') else .25
        for i in range(int(d/pt)): poe('brilho', T.sint(arp[[0,2,1,3,2,1,3,2][i % 8] % len(arp)], pt*B, .45), t+i*pt, .06*(1.25 if i % 4 == 0 else .9)*(.7 if e == 'vazio' else 1), .35*(-1)**i, .001)
    if not fim:
        x = np.arange(int(.34*SR))/SR; bum = np.sin(2*np.pi*(46*x+115*.032*(1-np.exp(-x/.032))))*np.exp(-x/.12)*np.minimum((.34-x)/.02, 1)
        ch = rng.normal(0, 1, int(.06*SR)); ch = np.diff(ch, prepend=0)*np.exp(-np.arange(len(ch))/SR/.014); aro = np.sin(2*np.pi*1700*x[:2200])*np.exp(-x[:2200]/.012)
        f = {'colo':.8,'vazio':.45}.get(e, 1)
        for b in range(int(tot)):
            poe('batida', bum, b, (.42 if b % C == 0 else .33)*f, 0, 0)
            if e != 'vazio': poe('batida', ch, b+.5, .03*f, .2, .002)
            if e in ('maxixe','bossa','trem'):
                for s in (.25,.75): poe('batida', ch, b+s, .014, -.3, .003)
        if e in ('maxixe','bossa'):
            for c in range(int(tot/4)):
                for s in ((.75,1.5,2.75,3.5) if e == 'maxixe' else (0,1.5,3)): poe('batida', aro, c*4+s, .05, .25, .003)
    def roda(x, dur, mix):
        r = np.random.default_rng(5); k = int(dur*SR*1.3); t = np.arange(k)/SR; h = r.normal(0,1,(k,2))*np.exp(-t*6.9/dur)[:,None]*np.minimum(t/.02,1)[:,None]
        fr = np.fft.rfftfreq(N, 1/SR)[:,None]; H = np.fft.rfft(h, N, axis=0)/np.sqrt((h**2).sum(0)); H *= (fr/220)**2/(1+(fr/220)**2)/(1+(fr/4200)**2)
        X = np.fft.rfft(x, axis=0); X *= fr**4/(fr**4+28**4); return np.fft.irfft(X*(1+mix*2*H), N, axis=0)
    ec = .5 if q['voz'] == 2 else .4
    S = dict(melodia=roda(P['lead'], 2.6, .26 if e != 'vazio' else .34)+roda(P['voz'], 3.2, ec), harmonia=1.5*roda(P['acomp'], 2.2, .2)+1.7*roda(P['cordas'], 3, .4))
    if not fim: S['batida'] = .85*roda(P['batida'], .8, .06); S['brilho'] = .85*roda(P['brilho'], .8, .06)
    cheia = S['melodia']+S['harmonia']; tudo = sum(S.values()); g = .09*q['som']/np.sqrt((cheia**2).mean()); pic = np.percentile(np.abs(tudo), 99.97)*g; g *= min(1, .95/pic)
    if not fim: S['abafada'] = np.fft.irfft(np.fft.rfft(cheia, axis=0)/np.sqrt(1+(np.fft.rfftfreq(N, 1/SR)[:,None]/1100)**4), N, axis=0)
    inf = f"{q['id']:10} {N/SR:5.1f}s melodia {g*np.sqrt((roda(P['lead'],2.6,.26)**2).mean()):.3f} voz {g*np.sqrt((P['voz']**2).mean()):.3f}"
    for n in S: S[n] = S[n]*g; inf += f" {n[:5]} {np.sqrt((S[n]**2).mean()):.3f}"
    S = {n: np.where(np.abs(x) > .8, np.sign(x)*(.8+.18*np.tanh((np.abs(x)-.8)/.18)), x) for n, x in S.items()}
    if fim: S['melodia'][-2*SR:] *= np.linspace(1,0,2*SR)[:,None]; S['harmonia'][-2*SR:] *= np.linspace(1,0,2*SR)[:,None]
    inf += f" | pico {np.abs(tudo*g).max():.2f} emenda {max(np.abs(x[0]-x[-1]).max() for x in S.values()):.4f}"
    return S, dict(nome=q['nome'], batida=B, batidas=tot, compasso=C, golpes_por_batida=1, camadas={n: f"res://audio/{q['id']}-{n}.ogg" for n in S},
        acordes=[dict(em=t, notas=sorted(h)) for t, _, _, _, _, h in har]), mel, N, inf
def fazer(a):
    q, am, out = a; S, j, mel, N, inf = camadas(q, am)
    for n, x in S.items():
        with wave.open(f"{out}/{q['id']}-{n}.wav", 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32000).astype('<i2').tobytes())
    return q['id'], j, mel, N, inf
def conferir():
    nn = "C C# D D# E F F# G G# A A# B".split()
    for v in V:
        q, mel, har, tot = preparar(v); ruim = []
        for t, m, d in mel:
            h = next(h for h in reversed(har) if h[0] <= t+1e-9)
            if m % 12 not in h[5] and (d > 1 or (d == 1 and any((m-c) % 12 == 1 for c in h[5]))): ruim.append(f"c{int(t//q['comp'])+1}b{t % q['comp']:g} {nn[m%12]} sobre {'/'.join(nn[c] for c in sorted(h[5]))}")
        print(q['id'], min(m for _,m,_ in mel), max(m for _,m,_ in mel), ruim)
if __name__ == "__main__":
    conferir(); am, out = sys.argv[1:3]; Path(out).mkdir(parents=True, exist_ok=True); ids = sys.argv[3:]
    with ProcessPoolExecutor(3) as ex: rs = list(ex.map(fazer, [(q, am, out) for q in V if not ids or q['id'] in ids]))
    for r in rs: print(r[4])
    json.dump({r[0]: r[1] for r in rs}, open(f"{out}/musica.json", 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(id=i, nome=j['nome'], dur=N/SR, batida=j['batida'], batidas=j['batidas'], comp=j['compasso'], mel=m) for i, j, m, N, _ in rs], open(f"{out}/pagina.json", 'w'), separators=(',',':'))
