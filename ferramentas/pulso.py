"""Músicas escuras e pulsantes das rodadas, todas sintetizadas. Uso: python3 pulso.py SAIDA [id ...]
Lá menor, 80 bpm e 64 batidas, como o tema: o laço, a maré e os golpes não mudam. O golpe do jogo cai em cada bumbo."""
import sys, json, wave
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import temas as T, arcade as A
SR, L, TOT = A.SR, A.L, 64
B = L/SR/TOT
MUSICAS = [
# pulso: desenho do baixo em semicolcheias (x forte, o fraco, 8 oitava acima, . silêncio); corte: faixa do filtro do baixo, em Hz
dict(id='pulso', nome='Pulso escuro', pulso="xoooxoooxoooxoo8", corte=(260, 1300), bumbo=(0, 1, 2, 3), caixa=(1, 3), lead='sino', tique=.5,
     ac="Am Am F F Am Am Dm E F F Dm Dm Am Am Bb E",
     mel="r:1 E5:.5 F5:.5 E5:2 | r:4 | r:1 C5:.5 E5:.5 C5:2 | r:4 | r:1 E5:.5 F5:.5 E5:1 C5:1 | A4:3 r:1 | r:1 F4:.5 A4:.5 D5:2 | B4:2 G#4:2 | "
         "r:1 A4:.5 C5:.5 F5:2 | E5:3 r:1 | r:1 F4:.5 A4:.5 D5:2 | C5:3 r:1 | r:1 E5:.5 F5:.5 E5:1 C5:1 | B4:1 A4:3 | Bb4:1.5 D5:.5 F5:2 | E5:2 G#4:2"),
dict(id='subsolo', nome='Subsolo', pulso="..x...x...x...xo", corte=(200, 900), bumbo=(0, 1, 2, 3), caixa=(3,), lead='metal', tique=.25, golpe=(.75, 1.5, 3.25),
     ac="Am Am Am Bb Am Am C Bb Dm Dm Am Am Bb Bb E E",
     mel="r:2 A4:.25 r:.25 A4:.25 r:.25 E4:1 | r:4 | r:2 A4:.25 r:.25 A4:.25 r:.25 C5:1 | Bb4:2 r:2 | r:2 A4:.25 r:.25 A4:.25 r:.25 E4:1 | r:4 | r:2 G4:.25 r:.25 G4:.25 r:.25 C5:1 | Bb4:2 r:2 | "
         "r:2 D5:.25 r:.25 D5:.25 r:.25 A4:1 | r:4 | r:2 C5:.25 r:.25 C5:.25 r:.25 A4:1 | r:4 | r:2 D5:.25 r:.25 D5:.25 r:.25 Bb4:1 | r:4 | r:2 E5:.25 r:.25 E5:.25 r:.25 B4:1 | G#4:2 r:2"),
dict(id='circuito', nome='Circuito', pulso="x...x...x...x...", corte=(200, 700), bumbo=(0, 2), caixa=(2,), lead='voz', tique=.5, sequencia=True,
     ac="Am Am Dm E Am F Dm E F C Dm Bb Am Am Bb E",
     mel="A4:3 C5:1 | E5:4 | D5:3 C5:1 | B4:4 | A4:3 C5:1 | F5:4 | E5:2 D5:2 | E5:4 | C5:3 D5:1 | E5:4 | F5:3 E5:1 | D5:4 | C5:2 B4:2 | A4:4 | Bb4:2 A4:2 | G#4:4"),
dict(id='choro-escuro', nome='Choro no escuro', pulso="xooxooxoxooxoox8", corte=(240, 1100), bumbo=(0, 1, 2, 3), caixa=(1, 3), lead='voz', tique=.5, oitava=-12,
     ac="Am Am F E Dm G C E Dm C Bm7b5 E Am Dm Am,E Am", mel=A.CHORO),
# Fundo do rio e Passos no corredor alternam com a Pulso escuro nas rodadas: a mesma batida e o mesmo sino, só mudam a melodia e os acordes
dict(id='vigilia', nome='Vigília', pulso="x.oox.oox.oox.oo", corte=(280, 1100), onda='quadrada', bumbo=(0, 1, 2, 3), caixa=(1, 3), lead='corda', tique=.5,
     ac="Am Am F F Dm Dm E E Am Am F C Dm Bb E E",
     mel="A4:.5 C5:.5 E5:1 D5:.5 C5:.5 B4:1 | A4:3 r:1 | A4:.5 C5:.5 F5:1 E5:.5 D5:.5 C5:1 | A4:3 r:1 | F4:.5 A4:.5 D5:1 C5:.5 A4:.5 F4:1 | D5:3 r:1 | E4:.5 G#4:.5 B4:1 D5:.5 C5:.5 B4:1 | G#4:3 r:1 | "
         "A4:.5 C5:.5 E5:1 G5:.5 E5:.5 D5:1 | E5:3 r:1 | F5:1.5 E5:.5 C5:1 A4:1 | G4:1 C5:1 E5:2 | F5:1 E5:.5 D5:.5 A4:2 | Bb4:1 D5:1 F5:2 | E5:1.5 D5:.5 B4:2 | G#4:3 r:1"),
dict(id='fundo', nome='Fundo do rio', pulso="xoooxoooxoooxoo8", corte=(260, 1300), bumbo=(0, 1, 2, 3), caixa=(1, 3), lead='sino', tique=.5,
     ac="Am Am Em Em F F Dm E Am Am C G F Dm E E",
     mel="E5:1.5 A4:1.5 C5:1 | B4:1 A4:2 r:1 | E5:1.5 G4:1.5 B4:1 | A4:1 G4:2 r:1 | C5:1.5 F4:1.5 A4:1 | G4:1 F4:2 r:1 | D5:1.5 A4:1.5 F4:1 | E4:2 G#4:2 | "
         "E5:1.5 A4:1.5 C5:1 | C5:1 D5:1 E5:2 | G5:1.5 E5:1.5 C5:1 | D5:1 B4:3 | C5:1.5 A4:1.5 F4:1 | A4:1 D5:3 | B4:1.5 G#4:1.5 E4:1 | r:4"),
dict(id='fio', nome='Fio de cobre', pulso="xoxoxoxoxoxoxoxo", corte=(300, 1800), bumbo=(0, 1, 2, 3), caixa=(3,), lead='voz', tique=.25, sequencia=True, oitava=-12,
     ac="Am Bb Am Bb Am Bb C E Dm Dm Am Am Bb Bb E E",
     mel="E5:4 | F5:2 D5:2 | E5:4 | D5:2 Bb4:2 | C5:2 A4:2 | D5:2 F5:2 | E5:2 G5:2 | G#4:4 | A4:2 D5:2 | F5:4 | E5:2 C5:2 | A4:4 | Bb4:2 D5:2 | F5:4 | E5:2 B4:2 | G#4:4"),
dict(id='passos', nome='Passos no corredor', pulso="xoooxoooxoooxoo8", corte=(260, 1300), bumbo=(0, 1, 2, 3), caixa=(1, 3), lead='sino', tique=.5,
     ac="Am G F E Am G F E Dm C Bb Am Dm F E E",
     mel="A4:.75 A4:.75 C5:.5 B4:1 A4:1 | G4:.75 G4:.75 B4:.5 A4:1 G4:1 | F4:.75 F4:.75 A4:.5 G4:1 F4:1 | E4:2 G#4:1 B4:1 | C5:.75 C5:.75 E5:.5 D5:1 C5:1 | B4:.75 B4:.75 D5:.5 C5:1 B4:1 | A4:.75 A4:.75 C5:.5 B4:1 A4:1 | G#4:3 r:1 | "
         "D5:.75 D5:.75 F5:.5 E5:1 D5:1 | C5:.75 C5:.75 E5:.5 D5:1 C5:1 | Bb4:.75 Bb4:.75 D5:.5 C5:1 Bb4:1 | A4:3 r:1 | D5:2 F5:2 | A5:2 F5:2 | E5:2 D5:2 | B4:2 G#4:2"),
]
def poe(P, x, t, g=1., pan=0.):
    i = int(round(t*B*SR)); np.add.at(P, (np.arange(len(x))+i) % L, x[:,None]*g*np.array([1-max(0, pan), 1+min(0, pan)]))
def sala(x, dur, mix, corte=2600):
    r = np.random.default_rng(5); k = int(dur*SR*1.3); t = np.arange(k)/SR; h = r.normal(0, 1, (k, 2))*np.exp(-t*6.9/dur)[:,None]*np.minimum(t/.03, 1)[:,None]
    fr = np.fft.rfftfreq(L, 1/SR)[:,None]; H = np.fft.rfft(h, L, axis=0)/np.sqrt((h**2).sum(0)); H *= (fr/200)**2/(1+(fr/200)**2)/(1+(fr/corte)**2)
    return np.fft.irfft(np.fft.rfft(x, axis=0)*(1+mix*2*H), L, axis=0)
def varre(x, baixo, alto):          # filtro que abre e fecha devagar, duas vezes por laço
    a = .5-.5*np.cos(2*np.pi*2*np.arange(L)/L); meio = (baixo*alto)**.5; F = [A.filtra(x, c, 6) for c in (baixo, meio, alto)]; p = a*2
    return F[0]*np.clip(1-p, 0, 1)[:,None]+F[1]*(1-np.abs(p-1))[:,None]+F[2]*np.clip(p-1, 0, 1)[:,None]
def metal(m, dur, indice, razao, cai):
    t = np.arange(int((dur+.1)*SR))/SR; f = 440*2**((m-69)/12)
    return np.sin(2*np.pi*f*t+indice*np.exp(-t/(cai*.6))*np.sin(2*np.pi*f*razao*t))*np.exp(-t/cai)*np.minimum(t/.003, 1)*np.clip((dur+.1-t)/.1, 0, 1)
def nota(P, lead, m, t, d):
    s = d*B
    if lead == 'sino': poe(P, metal(m, s+.5, 1.6, 2, .5)+.4*metal(m-12, s+.5, .8, 1, .7), t, 1, .15)
    elif lead == 'metal': poe(P, metal(m, s+.2, 2.6, 1.41, .22)+.5*metal(m-12, s+.2, 1.5, 1, .3), t, 1, -.2)
    elif lead == 'corda':
        for c, pan in ((-6, -.3), (6, .3)): poe(P, A.tom('pulso', m-12, s+.3, 1500, .004, .35, .25, .3, 0, c), t, .7, pan)
        poe(P, metal(m, s+.3, 1, 1, .35), t, .35)
    else:
        for c, pan in ((-8, -.35), (8, .35)): poe(P, A.tom('serra', m, s, 1500, .06, .8, .8, .25, .005, c), t, .5, pan)
        poe(P, A.tom('triangulo', m-12, s, 900, .04, .8, .8, .2), t, .4)
def camadas(q):
    mel, tot = T.ler(dict(nome=q['nome'], comp=4, mel=q['mel'])); har = T.harmonia(dict(comp=4, ac=q['ac'])); assert tot == TOT == har[-1][0]+har[-1][1], (q['nome'], tot)
    mel = [(t, m+q.get('oitava', 0), d) for t, m, d in mel]; rng = np.random.default_rng(7); P = {n: np.zeros((L, 2)) for n in ('melodia','harmonia','baixo','bateria','caixa','brilho')}
    for t, m, d in mel: nota(P['melodia'], q['lead'], m, t, d)
    for t, d, b, r, vz, h in har:
        bx = 33+(b-9) % 12; bx -= 12 if bx > 41 else 0; ns = sorted(min((m for m in range(50, 65) if m % 12 == c), key=lambda m: abs(m-57)) for c in vz)
        for i, m in enumerate(ns):
            for c in (-10, 9): poe(P['harmonia'], A.tom('serra', m, d*B, 620, .5, 1, 1, .6, 0, c), t, .3, (-1)**i*.45)
        for s in (c+x for c in range(0, int(d), 4) for x in q.get('golpe', ()) if c+x < d):
            for i, m in enumerate(ns): poe(P['harmonia'], A.tom('quadrada', m, .12*B, 1300, .003, .06, .15, .08), t+s, .7, (-1)**i*.3)
        for i in range(int(d*4)):
            c = q['pulso'][int(t*4+i) % 16]
            if c != '.': poe(P['baixo'], A.tom(q.get('onda', 'serra'), bx+(12 if c == '8' else 0), .2*B, 4000, .004, .09, .45, .03)+.8*A.tom('triangulo', bx, .2*B, 400, .004, .12, .6, .03), t+i*.25, 1 if c == 'x' else .62)
        seq = [bx+24, ns[0], ns[1], ns[-1], ns[1], ns[0]+12, ns[1], ns[-1]]
        for i in range(int(d*4)):
            if q.get('sequencia'): poe(P['harmonia'], A.tom('pulso', seq[i % 8], .16*B, 1700, .003, .07, .2, .04), t+i*.25, .8 if i % 4 == 0 else .5, .3*(-1)**i)
            else: poe(P['brilho'], metal(seq[i*3 % 8]+12, .1, 1.2, 3, .06), t+i*.25, .5, .5*(-1)**i)
            if q.get('sequencia') and i % 2: poe(P['brilho'], metal(seq[i*3 % 8]+12, .1, 1.2, 3, .06), t+i*.25, .5, -.5)
    x = np.arange(int(.34*SR))/SR; bum = np.sin(2*np.pi*(44*x+120*.028*(1-np.exp(-x/.028))))*np.exp(-x/.13)*np.minimum((.34-x)/.03, 1)
    y = np.arange(int(.3*SR))/SR; cx = np.convolve(rng.normal(0, 1, len(y)), np.ones(4)/4, 'same')*np.exp(-y/.07)*.9+np.sin(2*np.pi*165*y)*np.exp(-y/.06)*.5; tq = A.ruido(rng, .04, .009)
    for c in range(0, TOT, 4):
        for s in q['bumbo']: poe(P['bateria'], bum, c+s, 1)
        if len(q['bumbo']) == 2: poe(P['bateria'], bum, c+1, .45); poe(P['bateria'], bum, c+3, .45); poe(P['bateria'], bum, c+3.5, .3)
        for s in q['caixa']: poe(P['caixa'], cx, c+s, .34)
        for i in range(int(4/q['tique'])): poe(P['bateria'], tq, c+i*q['tique'], .1 if i % 2 else .055, .25*(-1)**i)
        if c % 16 == 12: poe(P['caixa'], cx, c+3.5, .2); poe(P['caixa'], cx, c+3.75, .26)
    respira = 1-.6*np.exp(-(np.arange(L)/SR/B % 1)/.16)[:,None]          # tudo abaixa um pouco a cada bumbo: é o que faz pulsar
    M = dict(melodia=sala(A.eco(P['melodia'], 1.5, .45, .4), 3.2, .45), harmonia=sala(P['harmonia']*respira, 2.6, .3), brilho=sala(A.eco(P['brilho'], 1.5, .5, .5), 2.5, .5))
    bx = varre(P['baixo'], *q['corte'])*respira; n = lambda x: x/np.sqrt((x**2).mean()); M['batida'] = n(bx)*1.05+n(P['bateria'])+n(sala(P['caixa'], 1.6, .5))*.42
    alvo = dict(melodia=.036, harmonia=.040, batida=.088, brilho=.010); fr = np.fft.rfftfreq(L, 1/SR)[:,None]
    S = {k: np.fft.irfft(np.fft.rfft(n(M[k])*alvo[k], axis=0)*fr**4/(fr**4+30**4), L, axis=0) for k in alvo}
    S['batida'] /= (1+(np.abs(S['batida'])/.62)**6)**(1/6)               # segura só a ponta dos bumbos
    S['abafada'] = n(A.filtra(S['melodia']+S['harmonia']+n(bx)*.03, 650))*.062
    j = dict(nome=q['nome'], batida=B, batidas=TOT, compasso=4, golpes_por_batida=1, camadas={k: f"res://audio/{q['id']}-{k}.ogg" for k in S}, acordes=[dict(em=t, notas=sorted(h)) for t, _, _, _, _, h in har])
    return S, j, mel
def fazer(a):
    q, out = a; S, j, mel = camadas(q)
    for n, x in S.items():
        with wave.open(f"{out}/{q['id']}-{n}.wav", 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32767).astype('<i2').tobytes())
    print(f"{q['id']:13}", ' '.join(f"{n[:5]} {np.sqrt((x**2).mean()):.3f}/{np.abs(x).max():.2f}" for n, x in S.items()), f"| pico da run {np.abs(sum(S[n] for n in ('melodia','harmonia','batida','brilho'))).max():.2f} emenda {max(np.abs(x[0]-x[-1]).max() for x in S.values()):.3f}", flush=True)
    return q['id'], j, mel
if __name__ == "__main__":
    out, ids = sys.argv[1], sys.argv[2:]; Path(out).mkdir(parents=True, exist_ok=True)
    with ProcessPoolExecutor(3) as ex: rs = list(ex.map(fazer, [(q, out) for q in MUSICAS if not ids or q['id'] in ids]))
    json.dump({i: j for i, j, _ in rs}, open(f"{out}/musica.json", 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(id=i, nome=j['nome'], mel=m) for i, j, m in rs], open(f"{out}/pagina.json", 'w'), separators=(',',':'))
