"""O Choro com refrão em cada quadro. Uso: python3 quadros_musica.py PASTA_DAS_AMOSTRAS SAIDA [id ...]
Todas as variações têm o andamento e a duração do tema (80 bpm, 64 batidas), para trocar de quadro sem parar a música.
Quadros 1 a 5: a mesma melodia sobre dó maior, o tom vizinho de lá menor. O violino (voz=1) é a presença de Clara."""
import sys, json
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import variacoes as W, ganchos as G
TEMA = [c.strip() for c in next(v for v in W.V if v['id'] == 'choro')['mel'].split('|')]
def quadro(id, nome, est, lead, voz, som, ac, m={}, **k):
    m = {15: "E5:1.5 C5:.5 B4:1 G4:1", 16: "C5:3 r:1", **m}       # fecha em dó: sem a sensível de lá menor
    return W.var(id=id, nome=nome, bpm=80, tr=0, est=est, lead=lead, voz=voz, som=som, ac=ac, mel=' | '.join(m.get(i+1, c) for i, c in enumerate(TEMA)), **k)
V = lambda *c: ' | '.join(c)
N = "r:4"
# Jota pediu tudo no piano (2026-12-23). O violino baixinho, a presença de Clara, fica só onde O Berço já tinha.
W.V[:] = [
quadro('casamento', 'O Casamento', 'maxixe', 'piano', 0, .88,
    "Fmaj7 Cmaj7/E Am7 G7 Dm9 G13 Cmaj7 G7 Dm9 Cmaj7 G7/B Em7 Fmaj7 Dm9 Cmaj7/G,G7 Cmaj7", dedo='piano', cor=0, oitava=.6,
    resp=V(N, "E5:.25 G5:.5 E5:.25 C5:.5 G5:.5 r:2", N, "F5:.25 D5:.5 B4:.25 D5:.5 F5:.5 r:2", N, N, N, "r:1 G4:.25 D5:.5 F5:.25 D5:.5 F5:.5 G5:1",
           N, N, N, "r:2 E5:.25 G5:.5 B5:.25 G5:1", N, "A4:.25 D5:.5 A4:.25 r:3", N, "r:1 E5:.25 G5:.5 C6:.25 B5:.5 G5:.5 E5:1")),
quadro('berco', 'O Berço', 'ninar', 'piano', 1, .92,
    "C6 Em7 C/E G/D Fmaj7 Dm7,G7 C/E G7 Fmaj7 C/E Dm7 Em7 C6 Fm6 C/G,G7 Cmaj9"),
quadro('praia', 'A Praia', 'onda', 'piano', 1, 1.0,
    "Fmaj7 Em7 Am7 G13 Dm9 G13 Cmaj9 G13 Fmaj7 Em7 Dm7 Em7 Fmaj7 Dm9 Cmaj7/G,G7 Cmaj9", cor=.2, oitava=.7,
    resp=V(N, "E5:.5 G5:.5 B5:.5 G5:.5 r:2", N, "B5:.5 D6:.5 E6:.5 D6:.5 r:2", N, "A5:.5 B5:.5 r:3", N, "r:1 D6:.5 B5:.5 A5:.5 G5:.5 E5:.5 D5:.5",
           N, N, N, "r:2 G5:.5 B5:.5 D6:.5 E6:.5", N, "A5:.5 F5:.5 r:3", N, "r:1 G5:.5 B5:.5 E6:1 D6:1")),
quadro('batizado', 'O Batizado', 'coral', 'piano', 1, .78,
    "Am7 Em7 Fmaj7 G Dm7 G7/B C Em7 Dm7 C/E Bm7b5 E7 Am7 Dm7/F C/G,G7 Am7", cor=.2, dobra=0),
]
if __name__ == "__main__":
    W.conferir(); am, out = sys.argv[1:3]; Path(out).mkdir(parents=True, exist_ok=True); ids = sys.argv[3:]; js = [(q, am, out) for q in W.V if not ids or q['id'] in ids]
    with ProcessPoolExecutor(3) as ex: rs = list(ex.map(W.fazer, js))
    [print(r[4]) for r in rs]
    json.dump({r[0]: r[1] for r in rs}, open(f"{out}/musica.json", 'w'), ensure_ascii=False, indent=1)
    json.dump([dict(id=i, nome=j['nome'], dur=N/W.SR, batida=j['batida'], batidas=j['batidas'], comp=j['compasso'], mel=m) for i, j, m, N, _ in rs], open(f"{out}/pagina.json", 'w'), separators=(',',':'))
