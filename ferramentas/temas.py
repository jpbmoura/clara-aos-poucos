"""Quatro candidatas a tema. Uso: python3 temas.py PASTA_DAS_AMOSTRAS SAIDA [A B C D]
Amostras, todas CC0 (domínio público, sem exigência de crédito). Clone na mesma pasta:
github.com/sgossner/VCSL (piano Steinway B), github.com/sgossner/VSCO-2-CE (violino, violoncelos e contrabaixo)
e github.com/freepats/spanish-classical-guitar (violão)."""
import sys, re, json, wave, subprocess
from pathlib import Path
from functools import lru_cache
from concurrent.futures import ProcessPoolExecutor
import numpy as np, mido
SR = 44100
PC = {'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def nota(s):
    m = re.match(r"([A-G])([#bs]?)(-?\d)$", s); return PC[m[1]] + {'':0,'#':1,'s':1,'b':-1}[m[2]] + 12*(int(m[3])+1)
QUAL = {'':(0,4,7),'m':(0,3,7),'m7':(3,7,10),'m9':(3,7,10,14),'madd9':(2,3,7),'maj7':(4,7,11),'maj9':(4,7,11,14),'7':(4,7,10),'7b9':(4,10,13),
 '13':(4,10,14,21),'7sus':(5,7,10),'m7b5':(3,6,10),'mM7':(3,7,11),'m6':(3,7,9),'add9':(2,4,7),'6':(4,7,9)}
def cifra(s):
    s, _, bx = s.partition('/'); m = re.match(r"([A-G][#b]?)(.*)$", s); r = nota(m[1]+'3') % 12; b = nota((bx or m[1])+'3') % 12
    return b, r, sorted({(r+i) % 12 for i in QUAL[m[2]]}), {(r+i) % 12 for i in QUAL[m[2]]+(0,)} | {b}
T = dict(
A=dict(nome="Choro-canção", bpm=76, comp=4, lead='piano', dobra='cello',
 ac="Amadd9 Am7/G Fmaj7 E7b9 Dm9 G13 Cmaj7 Bm7b5,E7b9 Amadd9 A7b9/C# Dm9 Dm6/F Am/E B7b9/D# E7sus,E7 Amadd9",
 mel="r:.5 E4:.5 A4:.5 B4:.5 C5:1.5 B4:.5 | E5:2.5 D5:.5 C5:.5 B4:.5 | C5:1.5 B4:.5 A4:1 E4:1 | G#4:3 r:.5 B4:.5 | D5:1.5 E5:.5 F5:1 A5:1 | G5:1.5 F5:.5 E5:1 D5:1 | E5:2 r:.5 G4:.5 C5:.5 D5:.5 | F5:1.5 E5:.5 D5:1 G#4:1 | r:.5 E4:.5 A4:.5 B4:.5 C5:1.5 B4:.5 | E5:1.5 G5:.5 Bb5:1 A5:1 | A5:1.5 G5:.5 F5:2 | r:.5 D5:.5 E5:.5 F5:.5 A5:1 F5:1 | E5:2.5 D5:.5 C5:.5 A4:.5 | C5:1.5 B4:.5 A4:1 F#4:1 | A4:1 B4:1 D5:1 G#4:1 | C5:.5 B4:.5 A4:3"),
B=dict(nome="Pulso noturno", bpm=100, comp=4, lead='piano', dobra=None,
 ac="Cm9 Abmaj7 Ebmaj7 Bb/D Cm9 Abmaj7 Fm9 G7sus,G7 Abmaj7 Bbadd9 Cm9 Gm7 Abmaj7 Fm9 Dm7b5 G7b9 Cm9 Abmaj7 Ebmaj7 Bb/D Cm9 Abmaj7 Fm9 Cmadd9",
 mel="r:.75 G4:.25 G5:1 F5:.5 Eb5:.5 D5:1 | r:.75 Eb4:.25 Eb5:1 D5:.5 C5:.5 G4:1 | r:.75 G4:.25 D5:1 C5:.5 Bb4:.5 G4:1 | r:.75 F4:.25 C5:1.5 Bb4:.5 F4:1 | r:.75 G4:.25 Bb5:1 G5:.5 F5:.5 D5:1 | r:.75 Eb4:.25 G5:1 F5:.5 Eb5:.5 C5:1 | r:.75 C5:.25 Ab5:1 G5:.5 F5:.5 Eb5:.5 C5:.5 | D5:2 C5:1 B4:1 | C5:1 Eb5:1 G5:2 | F5:1.5 Eb5:.5 D5:2 | Eb5:1 G5:1 C6:2 | Bb5:1.5 G5:.5 F5:1 D5:1 | Eb5:3 C5:1 | G5:1.5 F5:.5 Eb5:1 C5:1 | Ab5:1.5 F5:.5 D5:2 | r:.5 F5:.5 Eb5:.5 D5:.5 B4:2 | r:.75 G4:.25 G5:1 F5:.5 Eb5:.5 D5:1 | r:.75 Eb4:.25 Eb5:1 D5:.5 C5:.5 G4:1 | r:.75 G4:.25 D5:1 C5:.5 Bb4:.5 G4:1 | r:.75 F4:.25 C5:1.5 Bb4:.5 F4:1 | r:.75 G4:.25 Bb5:1 G5:.5 F5:.5 D5:1 | r:.75 Eb4:.25 G5:1 F5:.5 Eb5:.5 C5:1 | r:.75 C5:.25 Ab5:1 G5:.5 F5:.5 Eb5:.5 C5:.5 | D5:1 C5:3"),
C=dict(nome="Canto de violoncelo", bpm=84, comp=4, lead='cello', dobra=None,
 ac="Dmadd9 Bbmaj7/D Gm9 A7sus,A7 Dm/C Bm7b5 Bbmaj7 A7 Fmaj7 C/E Dm7 Bbmaj7 Gm9 Dm/F Em7b5,A7 Dmadd9",
 mel="A3:3 Bb3:.5 A3:.5 | D4:3 C4:.5 Bb3:.5 | A3:2 G3:1 Bb3:1 | D4:2 C#4:2 | F4:3 E4:.5 D4:.5 | A4:2 F4:1 D4:1 | F4:1.5 E4:.5 D4:2 | E4:2 C#4:1 A3:1 | A4:3 G4:.5 F4:.5 | G4:2 E4:1 C4:1 | F4:2 A4:1 D5:1 | D5:1.5 C5:.5 A4:2 | Bb4:2 A4:1 G4:1 | F4:2 D4:1 A3:1 | Bb3:1 D4:1 C#4:1 E4:1 | D4:4"),
D=dict(nome="Valsa do ateliê", bpm=132, comp=3, lead='piano', dobra='violin',
 ac="Em EmM7/D# Em7/D C#m7b5 Cmaj7 Am7 F#m7b5 B7 Em EmM7/D# G/D Cmaj7 Am6 B7 Em Em G D/F# Em7 Bm7 Cmaj7 G/B Am7 B7 Em EmM7/D# G/D Cmaj7 Am6 B7 Em Em",
 mel="B4 E5 F#5 | G5:2 F#5 | B5:2 A5 | G5 E5:2 | E5 F#5 G5 | C6:2 B5 | A5 F#5 C5 | B4:2 D#5 | B4 E5 F#5 | G5:2 B5 | D6:1.5 C6:.5 B5 | G5:2 E5 | C5 E5 A5 | G5 F#5 D#5 | E5:3 | r:3 | D5:2 B4 | A5:2 F#5 | G5 F#5 E5 | F#5 D5:2 | E5:2 C5 | G5:1.5 F#5:.5 D5 | C5 E5 G5 | F#5:2 A5 | B4 E5 F#5 | G5:2 B5 | D6:1.5 C6:.5 B5 | G5:2 E5 | C5 E5 A5 | G5 F#5 D#5 | E5:3 | r:3"),
)
def ler(q):
    out, t = [], 0.
    for k, comp in enumerate(q['mel'].split('|')):
        t0 = t
        for tok in comp.split():
            n, _, d = tok.partition(':'); d = float(d or 1)
            if n != 'r': out.append((t, nota(n), d))
            t += d
        assert abs(t-t0-q['comp']) < 1e-9, (q['nome'], k+1, t-t0)
    return out, t
def harmonia(q):          # [(início, duração, baixo, fundamental, classes da voz, todas)]
    r = []
    for k, c in enumerate(q['ac'].split()):
        cs = c.split(','); d = q['comp']/len(cs)
        for j, s in enumerate(cs): r.append((k*q['comp']+j*d, d, *cifra(s)))
    return r
PAS = {}
# instrumento: pasta, final do nome do arquivo e oitavas que faltam no nome da gravação
FONTES = {
'p4': ('vcsl/Chordophones/Zithers/Grand Piano, Steinway B/Sus', '_vl2_rr1', 0), 'p8': ('vcsl/Chordophones/Zithers/Grand Piano, Steinway B/Sus', '_vl3_rr1', 0),
'p12': ('vcsl/Chordophones/Zithers/Grand Piano, Steinway B/Sus', '_vl4_rr1', 0), 'cello': ('vsco-2-ce/Strings/Cello Section/susvib', '_v1_1', 1),
'violin': ('vsco-2-ce/Strings/Solo Violin/Arco Vib', '_f', 0), 'bass': ('vsco-2-ce/Strings/Solo Contrabass/SusVib', '_v1_rr1', 1),
'guitar': ('spanish-classical-guitar/samples', '', 0)}
def achar(base):
    for nome, (pasta, fim, oit) in FONTES.items():
        for f in sorted((Path(base)/pasta).iterdir()):
            m = re.search(r"(?:^|_)([A-G]#?\d)"+fim+"$", f.stem)
            if m: PAS.setdefault(nome, {})[nota(m[1])+12*oit] = str(f)
        assert nome in PAS, f"faltam as gravações de {nome} em {pasta}"
# Ganho em dB por oitava (125 Hz a 8 kHz), para o equilíbrio de graves e agudos ficar igual ao da versão que Jota aprovou.
EQ = {'p4': (2.9, .3, .6, -3, -5.9, -4.7, -4.7), 'p8': (2.8, .2, .8, -2.6, -4.4, -5.5, -6), 'p12': (2.5, .2, 1.1, -2.4, -2.9, -3.4, -6),
'guitar': (-2, 0, 1, 7, 9, 7, 0), 'cello': (2, 2.7, -1, -1, 4.4, 6, 6)}
def equilibra(inst, x):
    if inst not in EQ: return x
    n = len(x); f = np.fft.rfftfreq(n, 1/SR)[:,None]; g = np.interp(np.log2(np.maximum(f, 1)/125), range(7), EQ[inst]); return np.fft.irfft(np.fft.rfft(x, axis=0)*10**(g/20), n, axis=0)
@lru_cache(None)
def amostra(inst, m):
    raw = subprocess.run(['ffmpeg','-loglevel','error','-i',PAS[inst][m],'-f','f32le','-ac','2','-ar',str(SR),'-'], capture_output=True, check=True).stdout
    x = equilibra(inst, np.frombuffer(raw, '<f4').reshape(-1, 2).astype(np.float64)); a = np.abs(x).max(1); i = int(np.argmax(a > a.max()*.03)); x = x[max(0, i-60):]
    cents = 0.
    if inst in ('cello','violin','bass','guitar','flute','harmonium'):          # corrige a afinação de cada gravação
        s = x[int(.15*SR):int(1.2*SR)].mean(1); N = 1 << 19; S = np.abs(np.fft.rfft(s*np.hanning(len(s)), N)); f0 = 440*2**((m-69)/12); best = (0, 0)
        for c in np.arange(-60, 61, 2.):
            e = sum(S[int(round(f0*h*2**(c/1200)*N/SR))]/h**.3 for h in range(1, 6)); best = max(best, (e, c))
        cents = best[1]
    k = x[int(.05*SR):int(.9*SR)]; return x/np.sqrt((k**2).mean()+1e-12)*.1, cents
def som(inst, m, dur, vel):
    """vel 0..1. O piano mistura três camadas de força, então o timbre muda junto com o volume."""
    if inst == 'piano':
        cam = [('p4',.25),('p8',.55),('p12',.85)]; i = 0 if vel < .4 else 1 if vel < .7 else 2; inst = cam[i][0]
    
    for perto in sorted(PAS[inst], key=lambda k: (abs(k-m), k)):      # pula gravações desafinadas demais
        x, ce = amostra(inst, perto)
        if abs(ce) <= 40: break
    r = 2**((m-perto-ce/100)/12)
    arco = inst in ('cello','violin','flute','harmonium'); solta = .22 if arco else .35
    n = int((dur+solta)*SR); disp = int((len(x)-2)/r)
    if arco and n > disp:                                    # nota mais longa que a gravação: repete o miolo com fusão
        a, b, f = int(len(x)*.35), int(len(x)*.72), int(len(x)*.12); y = x[:b].copy(); rp = np.linspace(0, 1, f)[:,None]
        while (len(y)-2)/r < n: tr = x[a-f:b]; y[-f:] = y[-f:]*np.sqrt(1-rp)+tr[:f]*np.sqrt(rp); y = np.concatenate([y, tr[f:]])
        x = y; disp = int((len(x)-2)/r)
    n = min(n, disp); p = np.arange(n)*r; i = p.astype(int); f = (p-i)[:,None]; y = x[i]*(1-f)+x[i+1]*f
    e = np.ones(n); s = min(int(solta*SR), n); e[-s:] *= np.cos(np.linspace(0, np.pi/2, s))
    if arco: at = min(int(.07*SR), n); e[:at] *= np.sin(np.linspace(0, np.pi/2, at)); t = np.arange(n)/SR; e *= .82+.18*np.sin(np.pi*np.clip(t/dur, 0, 1))
    return y*e[:,None]*vel**1.5*1.6
def sala(x, dur, mix):
    rng = np.random.default_rng(5); k = int(dur*SR*1.3); t = np.arange(k)/SR; h = rng.normal(0,1,(k,2))*np.exp(-t*6.9/dur)[:,None]*np.minimum(t/.02,1)[:,None]
    N = 1 << int(np.ceil(np.log2(len(x)+k))); f = np.fft.rfftfreq(N, 1/SR)[:,None]; H = np.fft.rfft(h, N, axis=0)/np.sqrt((h**2).sum(0)); H *= (f/220)**2/(1+(f/220)**2)/(1+(f/4200)**2)
    X = np.fft.rfft(x, N, axis=0); X *= f**4/(f**4+28**4); return np.fft.irfft(X*(1+mix*2*H), N, axis=0)[:len(x)]
def sint(m, dur, brilho):    # arpejo eletrônico macio, no espírito do Nodebuster
    t = np.arange(int((dur+.25)*SR))/SR; f = 440*2**((m-69)/12); y = 0
    for h in range(1, 9): y = y+np.sin(2*np.pi*f*h*t)/h*np.exp(-t*(3+h*(9-6*brilho)))
    return y*np.minimum(t/.004, 1)*np.minimum((dur+.25-t)/.05, 1)
def fazer(k, amostras, out):
    achar(amostras); q = T[k]; mel, tot = ler(q); har = harmonia(q); C = q['comp']; B = 60/q['bpm']; rng = np.random.default_rng(11)
    entra = 8*C; tam = int((tot*B+5)*SR); P = {n: np.zeros((tam,2)) for n in ('lead','acomp','cordas','run')}; ev = {n: [] for n in ('melodia','acordes','baixo')}
    def poe(parte, x, t, g=1., pan=0., hum=.007):
        i = max(0, int((t*B+.05+rng.normal(0, hum))*SR)); n = min(len(x), tam-i)
        if n <= 0: return
        P[parte][i:i+n] += (x if x.ndim == 2 else np.stack([x,x],1))[:n]*g*np.array([1-max(0,pan), 1+min(0,pan)])
    ac_em = lambda t: next(h for h in reversed(har) if h[0] <= t+1e-9)
    alto = max(m for _, m, _ in mel); baixo_m = min(m for _, m, _ in mel)
    for j, (t, m, d) in enumerate(mel):           # fraseado: cresce ao subir, apoia o tempo forte, solta o fim
        v = .5+.22*(m-baixo_m)/(alto-baixo_m)+(.07 if t % C == 0 else 0)-(.06 if d <= .5 else 0)
        if t >= entra: v += .06
        fim = j+1 == len(mel) or mel[j+1][0] > t+d+.1; dur = d*B*(1.0 if fim else 1.06)
        ev['melodia'].append((t, m, d, v)); poe('lead', som(q['lead'], m, dur+(.25 if q['lead'] == 'piano' else 0), v), t+(.02 if d >= 1 else 0), 1.25)
        if q['dobra'] and t >= entra: poe('lead', som(q['dobra'], m-(12 if q['dobra'] == 'cello' else 0), dur, v), t, .5, .25)
    ant = None
    for t, d, b, r, vz, _ in har:
        cen = 57 if q['lead'] == 'piano' else 62; cands = [min((m for m in range(cen-9, cen+10) if m % 12 == c), key=lambda m: abs(m-cen)+(0 if ant is None else .6*min(abs(m-a) for a in ant))) for c in vz]
        ns = ant = sorted(cands); bm = 36+(b-0) % 12; bm = bm if bm >= 38 else bm+12; cheio = t >= entra
        ev['acordes'] += [(t, m, d, .4) for m in ns]; ev['baixo'].append((t, bm, d, .5)); lim = lambda x: x*B+.3      # pedal: soa até trocar o acorde
        if C == 3:
            poe('acomp', som('piano', bm, lim(d), .5), t, .9)
            for s in (1,2):
                for m in ns: poe('acomp', som('piano', m, .55*B, .33), t+s, .6)
        else:
            poe('acomp', som('piano', bm, lim(d), .46), t, .9)
            seq = [bm+12 if (bm+12) < ns[0] else ns[0]]+ns+ns[-2:0:-1]; passo = .5
            for i in range(1, int(d/passo)):
                m = seq[(i-1) % len(seq)]; poe('acomp', som('piano' if k != 'A' else 'guitar', m, lim(d-i*passo), .32+.05*(i % 2 == 0)), t+i*passo, .75 if k != 'A' else .55, -.15)
        if cheio or k == 'C':
            for i, m in enumerate([bm+12]+ns): poe('cordas', som('cello' if m < 60 else 'violin', m+(12 if i == len(ns) else 0) if k != 'C' else m, d*B+.1, .4), t, .32 if cheio else .18, (-.3,.3)[i % 2], .02)
        if cheio:
            if C == 3: poe('run', som('bass', bm if bm >= 31 else bm+12, 1.6*B, .6), t, .9)
            else:
                for i in range(int(d*2)): poe('run', som('bass', bm+(12 if i % 4 == 3 else 0), .42*B, .62 if i % 2 == 0 else .48), t+i*.5, .8, 0, .002)
            pt = .5 if C == 3 else .25; arp = [n+12 for n in ns]+[ns[0]+24]
            for i in range(int(d/pt)):
                pr = (t-entra+i*pt)/(tot-entra); poe('run', sint(arp[[0,2,1,3,2,1,3,2][i % 8] % len(arp)], pt*B, .2+.5*np.sin(np.pi*pr)), t+i*pt, .06*(1.25 if i % 4 == 0 else .9), .35*(-1)**i, .001)
    tt = np.arange(int(.34*SR))/SR; bum = np.sin(2*np.pi*(46*tt+115*.032*(1-np.exp(-tt/.032))))*np.exp(-tt/.12)*np.minimum((.34-tt)/.02, 1)
    ch = rng.normal(0,1,int(.06*SR)); ch = np.diff(ch, prepend=0)*np.exp(-np.arange(len(ch))/SR/.014)
    fim = int(tot)-C
    for b in range(entra, fim): poe('run', bum, b, .42 if b % C == 0 else .33, 0, 0)
    for i in range(entra*2, fim*2):
        if i % 2: poe('run', ch, i/2, .03, .2, .002)
    x = sala(P['lead'], 2.6, .26)+1.5*sala(P['acomp'], 2.2, .2)+1.7*sala(P['cordas'], 3, .4)+.85*sala(P['run'], .8, .06)
    x[-3*SR:] *= np.linspace(1,0,3*SR)[:,None]; g = .115/np.sqrt((x[int(entra*B*SR):int(tot*B*SR)]**2).mean()); x *= g; pic = np.abs(x).max()
    x = np.where(np.abs(x) > .75, np.sign(x)*(.75+.22*np.tanh((np.abs(x)-.75)/.22)), x)
    out = Path(out); out.mkdir(exist_ok=True)
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-q:a','2',str(out/f"tema-{k}.mp3")], input=(x*32000).astype('<i2').tobytes(), check=True)
    mf = mido.MidiFile(ticks_per_beat=480); tr = mido.MidiTrack(); mf.tracks.append(tr); tr.append(mido.MetaMessage('set_tempo', tempo=int(6e7/q['bpm']))); tr.append(mido.MetaMessage('time_signature', numerator=C, denominator=4))
    for c, (n, es) in enumerate(ev.items()):
        tr = mido.MidiTrack(); mf.tracks.append(tr); tr.append(mido.MetaMessage('track_name', name=n)); tr.append(mido.Message('program_change', channel=c, program=42 if (q['lead'] == 'cello' and c == 0) else 0)); z = []
        for t, m, d, v in es: z += [(round(t*480),1,'note_on',m,int(v*127)),(round((t+d)*480)-5,0,'note_off',m,0)]
        u = 0
        for a, _, ty, m, v in sorted(z): tr.append(mido.Message(ty, channel=c, note=m, velocity=v, time=a-u)); u = a
    mf.save(out/f"tema-{k}.mid")
    r = lambda y: float(np.sqrt((y[int(entra*B*SR):int(tot*B*SR)]**2).mean())*g)
    N = "C C# D D# E F F# G G# A A# B".split(); fora = []
    for t, m, d in mel:
        h = ac_em(t)
        if m % 12 not in h[5] and d >= 1: fora.append(f"c{int(t//C)+1}t{t%C:g}:{N[m%12]}({d:g})")
    afin = {i: [round(amostra(i, n)[1]) for n in sorted(PAS[i])] for i in ({q['lead'], q['dobra'], 'cello', 'violin', 'bass'}-{'piano', None})} if k in 'AC' else {}
    return dict(k=k, nome=q['nome'], bpm=q['bpm'], comp=C, dur=round(tam/SR,1), entra=round(entra*B+.05,2), batidas=tot, mel=[list(e[:3]) for e in ev['melodia']]), f"{k} {tam/SR:.0f}s pico {pic:.2f} lead {r(P['lead']):.3f} acomp {1.5*r(P['acomp']):.3f} cordas {1.7*r(P['cordas']):.3f} run {.85*r(P['run']):.3f} | fora do acorde: {fora} "
if __name__ == "__main__":
    ks = sys.argv[3:] or list(T)
    with ProcessPoolExecutor(4) as ex: rs = list(ex.map(fazer, ks, [sys.argv[1]]*len(ks), [sys.argv[2]]*len(ks)))
    for _, l in rs: print(l)
    json.dump([d for d, _ in rs], open(Path(sys.argv[2])/'temas.json','w'), separators=(',',':'))
