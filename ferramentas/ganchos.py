"""Três temas novos com gancho curto (2026-12-23). Uso: python3 ganchos.py PASTA_DAS_AMOSTRAS SAIDA
Sai por tema: as cinco camadas em laço (ver variacoes.py) e ID-gancho.wav, só o começo da melodia no piano."""
import sys, json, wave
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import temas as T, variacoes as W
SR = W.SR
W.V[:] = [
W.var(id='pendulo', nome='Pêndulo', bpm=92, tr=0, est='arpejo', lead='flute', voz=0, som=1.0, gancho=4,
    ac="Em9 Cmaj7 Dadd9/F# Bm7 Em9 Cmaj7 Am9 B7sus,B7 Cmaj7 D Bm7 Em9 Cmaj7 Am9 B7sus,B7 Em9",
    mel="E5:1.5 B4:.5 F#5:2 | G5:1.5 B4:.5 E5:2 | D5:1.5 A4:.5 E5:2 | F#5:1.5 A4:.5 D5:2 | E5:1.5 B4:.5 F#5:2 | G5:1 A5:1 B5:2 | C6:1 B5:.5 A5:.5 E5:2 | F#5:2 D#5:1 r:1 | "
        "E5:.5 F#5:.5 G5:1.5 F#5:.5 E5:1 | F#5:.5 G5:.5 A5:2 r:1 | B5:1.5 A5:.5 F#5:1 D5:1 | E5:3 r:1 | E5:1.5 B4:.5 G5:2 | C6:1.5 E5:.5 B5:2 | A5:1 F#5:1 D#5:2 | E5:3 r:1"),
W.var(id='janela', nome='Luz da janela', bpm=80, tr=0, est='colo', lead='piano', voz=0, som=1.0, gancho=4,
    ac="Dmaj9 Em7 Bm9 F#m7 Gmaj7 A7 Bm9 Em7,A7sus Gmaj7 Gm6 Dmaj7/F# B7 Em9 A7sus,A7 Dmaj9 Bm9",
    mel="F#5:1 F#5:.5 C#5:.5 E5:2 | E5:1 E5:.5 B4:.5 D5:2 | D5:1 D5:.5 A4:.5 C#5:2 | r:1 A4:.5 B4:.5 C#5:2 | F#5:1 F#5:.5 D5:.5 A5:2 | E5:1 E5:.5 C#5:.5 G5:2 | F#5:1 D5:.5 C#5:.5 B4:2 | r:1 B4:.5 C#5:.5 D5:2 | "
        "B5:3 A5:.5 F#5:.5 | Bb5:2 A5:.5 G5:.5 E5:1 | A5:2.5 F#5:.5 D5:1 | F#5:3 r:1 | F#5:1 F#5:.5 B4:.5 G5:2 | E5:1 E5:.5 D5:.5 C#5:2 | F#5:1 F#5:.5 C#5:.5 E5:2 | D5:1 C#5:.5 A4:.5 B4:2"),
W.var(id='choro', nome='Choro com refrão', bpm=80, tr=0, est='choro', lead='piano', dobra='cello', voz=0, som=1.0, gancho=4,
    ac="Amadd9 Am7/G Fmaj7 E7 Dm9 G7 Cmaj7 E7 Dm9 Cmaj7 Bm7b5 E7 Amadd9 Dm9 Am/E,E7 Amadd9",
    mel="E4:.5 A4:.5 B4:.5 C5:2.5 | r:2 B4:1 A4:1 | E4:.5 A4:.5 B4:.5 E5:2.5 | r:2 D5:1 B4:1 | A4:.5 D5:.5 E5:.5 F5:2.5 | r:1 E5:.5 F5:.5 G5:1 D5:1 | E5:2.5 D5:.5 C5:1 | B4:3 r:1 | "
        "A5:1.5 F5:.5 E5:.5 F5:1.5 | G5:1.5 E5:.5 D5:.5 E5:1.5 | F5:1.5 D5:.5 C5:.5 D5:1.5 | E5:1 D5:.5 C5:.5 B4:2 | E4:.5 A4:.5 B4:.5 C5:2.5 | r:1 D5:.5 E5:.5 F5:2 | E5:1.5 C5:.5 B4:1 G#4:1 | A4:3 r:1"),
]
def gancho(a):
    q, am, out = a; T.achar(am); q, mel, _, _ = W.preparar(q); B = 60/q['bpm']; fim = q['gancho']*q['comp']; x = np.zeros((int((fim*B+2.5)*SR), 2))
    for t, m, d in mel:
        if t >= fim: break
        y = T.som('piano', m, d*B+.3, .62 if d >= 1 else .55); i = int((t*B+.05)*SR); y = y[:len(x)-i]; x[i:i+len(y)] += y
    x = T.sala(x, 2.4, .22); x *= .07/np.sqrt((x**2).mean()); x[-SR:] *= np.linspace(1, 0, SR)[:, None]; p = np.abs(x).max(); x *= min(1, .9/p)
    with wave.open(f"{out}/{q['id']}-gancho.wav", 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32000).astype('<i2').tobytes())
    return q['id'], len(x)/SR, p
if __name__ == "__main__":
    W.conferir(); am, out = sys.argv[1:3]; Path(out).mkdir(parents=True, exist_ok=True); js = [(q, am, out) for q in W.V]
    with ProcessPoolExecutor(3) as ex: g = list(ex.map(gancho, js)); rs = list(ex.map(W.fazer, js))
    print(g); [print(r[4]) for r in rs]
    json.dump({r[0]: r[1] for r in rs}, open(f"{out}/musica.json", 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(id=i, nome=j['nome'], dur=N/SR, batida=j['batida'], batidas=j['batidas'], comp=j['compasso'], mel=m) for i, j, m, N, _ in rs], open(f"{out}/pagina.json", 'w'), separators=(',',':'))
