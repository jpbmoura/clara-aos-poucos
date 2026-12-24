"""Monta o trailer com o que captura.gd filmou. É um só, em inglês, para todas as línguas da loja (Jota). Ver LEIAME.md.
Uso: python3 trailer.py <pasta das capturas em inglês> <pasta de saída> [--provas]   (--provas: só quadros soltos, sem codificar)"""
import re, subprocess, sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'arte-fonte'))
from loja import RAIZ, CREME, FITA, FITA2, Image, ImageDraw, amplia, apara, linha, logo_ate

W, H, FPS = 1920, 1080, 60
COMP = 0.7531760204081632 * 4 * FPS                 # quadros por compasso da música
# palavras do "Sobre este jogo", que Jota aprovou; sem explicar controles nem o que se descobre jogando
FRASES = dict(manchas='Pop the stains.', limpo='What you clean stays clean.', pigmento='Collect pigment. Get stronger.', dez='Ten paintings, one family.', quem='Who is Clara?')
ABRE = 1                                            # compassos do laço sozinho no preto, antes da primeira cena
VIRA = 42                                           # quadros que a primeira cena leva para tomar a tela, a partir do laço
# o laço de Clara: alça esquerda (a direita é o espelho), nó e pontas
LACO = """.AAAAA......|.....
AADDAAAA....|.....
ADDAAAAAAA..|.....
ADAAAAAAAAA.|.AAA.
AAAAACCCAAAA|ADDAA
AAAACCCCCCAA|ADAAB
AAAACCCCCCCC|AAAAB
AAAACCCCCBBA|AAAAB
AAAAACCBBAAA|AAABB
BAAAABBAAAAB|.BBB.
BBAAAAAAABBA|B...B
.BBBBBBB..AA|B...B
.........AAB|.....
........AAAB|.....
.......AAAB.|.....
......AAAAB.|.....
......AAAB..|.....
.....AAAAB..|.....
.....AA.AB..|.....
.....A...B..|....."""
TINTAS = dict(A=FITA, B=FITA2, C=(104, 16, 36), D=(255, 122, 98))
# (captura, compasso ou quadro de onde parte, quantos compassos, frase, quando a frase entra e sai em compassos)
ROTEIRO = [
    ('casamento', 1, 2, 'manchas', .3, 1.9),
    ('berco', 2, 2, 'limpo', .3, 1.9),
    ('bancada', .25, 2, 'pigmento', .3, 1.9),
    ('praia1', 2, 3, 'dez', .3, 1.9),
    ('no_praia', 1, 1, None, 0, 0),
    ('fecho_praia', 'q60', 2, 'quem', .75, 1.5),
]
PARA = 290                                          # fecho_praia congela aqui, ainda azul: quem é, só jogando
MEIO = {'bancada': .335}                             # centro da legenda na tela; na bancada, longe do botão de comprar
FIM = 2                                             # compassos do cartão final
TOTAL = ABRE + sum(r[2] for r in ROTEIRO) + FIM
# volume de cada camada do Choro: (compasso depois da abertura, valores). No laço, só o piano, com o fim da volta que leva ao começo do tema
MISTURA = [(-ABRE, dict(piano=.7)), (0, dict(melodia=1, harmonia=1, batida=1, brilho=.5)), (4, dict(melodia=1, harmonia=1, batida=.55, brilho=.2)), (6, dict(melodia=1, harmonia=1, batida=1, brilho=.7)),
           (10, dict(melodia=1, harmonia=.35, batida=0, brilho=0)), (12, dict(melodia=1, harmonia=1, batida=0, brilho=.9)), (13, dict(melodia=.5, harmonia=.6, batida=0, brilho=.6, piano=.8))]

def f(b): return round(b * COMP)
def marcas(cap, cena): return [int(q) for q in re.findall(r'MARCA quadro=(\d+)', (cap / f'{cena}.txt').read_text())]
def inicio(cap, r):
    if isinstance(r[1], str): return int(r[1][1:])
    m = marcas(cap, r[0]); return m[0] + round(r[1] * COMP) if r[1] % 1 else m[int(r[1])]
def corre(*a): subprocess.run(['ffmpeg', '-v', 'error', '-y', *map(str, a)], check=True)

def legenda(texto, k=3):
    """frase sobre uma faixa de blocos sujos, como a parede"""
    a = amplia(apara(linha(texto, CREME)), k); h, w = a.shape[:2]; b = 18
    pw, ph = -(-(w + 60) // b) * b, -(-(h + 44) // b) * b; p = np.zeros((ph, pw, 4), np.uint8); p[...] = (22, 19, 27, 235)
    p[::b], p[:, ::b] = (9, 8, 12, 235), (9, 8, 12, 235); y, x = (ph - h) // 2, (pw - w) // 2; s = p[y:y + h, x:x + w]; s[:] = np.where(a[..., 3:] > 0, a, s)
    return Image.fromarray(p)

def laco(quadro, k=8):
    """o laço no centro do preto: nasce do nó para as pontas, entre os quadros 8 e 40"""
    g = np.array([list(e + n + e[::-1]) for e, n in (l.split('|') for l in LACO.split('\n'))]); h, w = g.shape; y, x = np.mgrid[:h, :w]
    luz = np.clip((quadro - 8 - np.hypot(x - w // 2, y - 6) * 1.6) / 6, 0, 1); luz = np.ceil(luz * 3) / 3; a = np.zeros((h, w, 3), np.uint8)
    for c, cor in TINTAS.items(): a[g == c] = cor
    a = amplia((a * luz[..., None]).astype(np.uint8), k); r = np.zeros((H, W, 3), np.uint8); t, e = (H - h * k) // 2, (W - w * k) // 2; r[t:t + h * k, e:e + w * k] = a; return r
def cortina(quadro, bl=24):
    """o preto com o laço, furado bloco a bloco do centro para fora; vai por cima da primeira cena"""
    bh, bw = -(-H // bl), -(-W // bl); y, x = np.mgrid[:bh, :bw]; o = np.hypot(x - bw / 2 + .5, y - bh / 2 + .5) / np.hypot(bw, bh) * 1.5 + np.random.RandomState(3).rand(bh, bw) * .25
    t = (quadro + 1) / VIRA; m = (o >= t).repeat(bl, 0).repeat(bl, 1)[:H, :W]; return Image.fromarray(np.dstack([laco(999), m.astype(np.uint8) * 255]))

def cartao(quadro):
    """o cartão final, sem e com o nome do jogo: a pintura ainda azul, com a sujeira da parede à esquerda. O título é o inglês em todas as línguas (Jota)"""
    p = np.array(Image.fromarray(quadro).crop((96, 54, 1824, 1026)).resize((W, H), 0)); a = np.zeros_like(p); a[:, 430:] = p[:, :W - 430]; b = 24
    o = np.random.RandomState(5).rand(-(-H // b), 1) * 7 + np.random.RandomState(6).rand(-(-H // b), W // b) * 4 + np.arange(W // b)[None]
    m = (o < 46).repeat(b, 0).repeat(b, 1)[:H]; g = np.full_like(p, (30, 28, 38)); g[::b], g[:, ::b] = (14, 13, 19), (14, 13, 19); a[m] = g[m]
    l = logo_ate('en', 14, 8, W * .47); c = a.copy(); y = (H - l.shape[0]) // 2; s = c[y:y + l.shape[0], 60:60 + l.shape[1]]; s[:] = np.where(l[..., 3:] > 0, l[..., :3], s)
    return a, c
def troca(a, b, t, bl=24, semente=2):
    """a vira b bloco a bloco, da esquerda para a direita com um pouco de acaso; t de 0 a 1"""
    bh, bw = -(-H // bl), -(-W // bl); o = np.random.RandomState(semente).rand(bh, bw) * .45 + np.linspace(0, .55, bw)[None]
    m = (o < t * 1.001).repeat(bl, 0).repeat(bl, 1)[:H, :W, None]; claro = ((o < t) & (o > t - .05)).repeat(bl, 0).repeat(bl, 1)[:H, :W]
    r = np.where(m, b, a); r[claro] = (r[claro].astype(np.uint16) + 510) // 3; return r

def le_audio(arq, de=0., dura=None):
    c = ['ffmpeg', '-v', 'error', '-ss', str(de), *(['-t', str(dura)] if dura else []), '-i', str(arq), '-f', 'f32le', '-ac', '2', '-ar', '48000', '-']
    return np.frombuffer(subprocess.run(c, check=True, capture_output=True).stdout, np.float32).reshape(-1, 2).copy()
def trilha(cap, roteiro, saida, mistura=MISTURA, total=TOTAL, efeitos=.55):
    sr = 48000; n = round(f(total) / FPS * sr); r = np.zeros((n, 2), np.float32); t = np.arange(n) / sr * FPS / COMP
    for c in ('melodia', 'harmonia', 'batida', 'brilho', 'piano'):
        x = le_audio(RAIZ / f'audio/choro-{c}.ogg'); x = np.concatenate([x[-round(f(ABRE) / FPS * sr):], x, x])[:n]; pts = []
        for i, (b, v) in enumerate([(b + ABRE, v) for b, v in mistura]): pts += [(b - (.02 if i else 0), pts[-1][1] if pts else v.get(c, 0)), (b + (.12 if i else 0), v.get(c, 0))]
        r += x * np.interp(t, [p[0] for p in pts], [p[1] for p in pts])[:, None].astype(np.float32)
    b = ABRE
    for q in roteiro:
        d = (f(b + q[2]) - f(b)) / FPS; x = le_audio(cap / f'{q[0]}.avi', inicio(cap, q) / FPS, d); k = 960; x[:k] *= np.linspace(0, 1, k)[:, None]; x[-k:] *= np.linspace(1, 0, k)[:, None]; i = round(f(b) / FPS * sr); r[i:i + len(x)][:] += x[:n - i] * efeitos; b += q[2]
    s = min(n, round(1.6 * sr)); r[-s:] *= np.linspace(1, 0, s)[:, None] ** 1.5
    cru = str(saida) + '.cru.wav'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', '48000', '-ac', '2', '-i', '-', '-c:a', 'pcm_f32le', cru], input=r.tobytes(), check=True)
    m = subprocess.run(['ffmpeg', '-hide_banner', '-i', cru, '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr; lufs = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', m)[-1])
    corre('-i', cru, '-af', f'volume={-15 - lufs:.2f}dB,alimiter=limit=0.84:level=false', '-c:a', 'pcm_s16le', saida); Path(cru).unlink(); print('som:', lufs, 'LUFS antes do ajuste')

def codifica(quadros, n, saida, filtro=''):
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(FPS), '-i', '-', '-vf', filtro + 'format=yuv420p', '-c:v', 'libx264', '-preset', 'ultrafast', '-qp', '8', str(saida)], stdin=subprocess.PIPE)
    for k in range(n): p.stdin.write(quadros(k).tobytes())
    p.stdin.close(); assert p.wait() == 0

def monta(cap, dest):
    tmp = dest / '.rascunho'; tmp.mkdir(parents=True, exist_ok=True); b = ABRE; partes = [tmp / 'laco.mkv']; tarefas = []
    codifica(laco, f(ABRE), partes[0])
    for k in range(VIRA): cortina(k).save(tmp / f'cortina{k:02d}.png', compress_level=1)
    for i, q in enumerate(ROTEIRO):
        n = f(b + q[2]) - f(b); ini = inicio(cap, q); ent = ['-ss', f'{ini / FPS:.5f}', '-i', cap / f'{q[0]}.avi']; v = f'[0:v]fps={FPS},tpad=stop_mode=clone:stop_duration=4,trim=end_frame={n},setpts=PTS-STARTPTS'
        if q[0] == 'fecho_praia': ent = ['-ss', f'{ini / FPS:.5f}', '-to', f'{PARA / FPS:.5f}', '-i', cap / f'{q[0]}.avi']      # congela no último quadro azul
        if q[3]:
            legenda(FRASES[q[3]]).save(tmp / f'{i}.png'); e, s = f(q[4]) / FPS, f(q[5]) / FPS
            ent += ['-loop', '1', '-framerate', FPS, '-t', f'{n / FPS:.4f}', '-i', tmp / f'{i}.png']; v += f'[v];[1:v]format=rgba,fade=in:st={e:.3f}:d=0.15:alpha=1,fade=out:st={s - .15:.3f}:d=0.15:alpha=1[l];[v][l]overlay=W*{MEIO.get(q[0], .5)}-w/2:H-h-96:eof_action=pass'
        if i == 0: ent += ['-framerate', FPS, '-i', tmp / 'cortina%02d.png']; v += '[c];[c][2:v]overlay=eof_action=pass'
        p = tmp / f'{i}.mkv'; tarefas.append(['ffmpeg', '-v', 'error', '-y', *map(str, ent), '-filter_complex', v + ',format=yuv420p', '-an', '-frames:v', str(n), '-c:v', 'libx264', '-preset', 'ultrafast', '-qp', '8', '-threads', '2', str(p)]); partes.append(p); b += q[2]
    for i in range(0, len(tarefas), 3):
        ps = [subprocess.Popen(t) for t in tarefas[i:i + 3]]; assert not any(p.wait() for p in ps)
    corre('-ss', (PARA - 2) / FPS, '-i', cap / 'fecho_praia.avi', '-frames:v', 1, tmp / 'ultimo.png'); ult = np.array(Image.open(tmp / 'ultimo.png').convert('RGB')); a, c = cartao(ult); n = f(TOTAL) - f(b)
    def fim(k): return troca(ult, a, k / 45) if k < 45 else a if k < 60 else troca(a, c, (k - 60) / 55) if k < 116 else c
    codifica(fim, n, tmp / 'fim.mkv', f'fade=out:st={(n - 40) / FPS:.3f}:d=0.6,'); partes.append(tmp / 'fim.mkv')
    (tmp / 'lista.txt').write_text(''.join(f"file '{p.name}'\n" for p in partes)); trilha(cap, ROTEIRO, tmp / 'som.wav')
    corre('-f', 'concat', '-i', tmp / 'lista.txt', '-i', tmp / 'som.wav', '-vf', 'scale=in_color_matrix=bt601:out_color_matrix=bt709', '-c:v', 'libx264', '-preset', 'veryfast', '-b:v', '18M', '-maxrate', '24M', '-bufsize', '36M', '-profile:v', 'high', '-pix_fmt', 'yuv420p', '-g', FPS, '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', dest / 'trailer_en.mp4')

def provas(cap, dest):
    """um quadro no meio de cada compasso, para conferir antes de codificar"""
    fo = Image.new('RGB', (4 * 640, 5 * 360)); i = 0
    corre('-ss', inicio(cap, ROTEIRO[0]) / FPS, '-i', cap / f'{ROTEIRO[0][0]}.avi', '-frames:v', 1, dest / 'p.png'); cena = Image.open(dest / 'p.png').convert('RGB')
    for im in (Image.fromarray(laco(28)), Image.fromarray(laco(999)), cortina(14)):
        base = cena.copy(); base.paste(im, (0, 0), im if im.mode == 'RGBA' else None); fo.paste(base.resize((640, 360), 1), (i % 4 * 640, i // 4 * 360)); i += 1
    for q in ROTEIRO:
        for k in range(q[2]):
            for h in ((.5,) if q[0] != 'fecho_praia' else (.6,)):
                n = inicio(cap, q) + f(k + h); n = min(n, PARA - 2) if q[0] == 'fecho_praia' else n; corre('-ss', n / FPS, '-i', cap / f'{q[0]}.avi', '-frames:v', 1, dest / 'p.png'); im = Image.open(dest / 'p.png').convert('RGB')
                if q[3] and q[4] < k + h < q[5]: l = legenda(FRASES[q[3]]); im.paste(l, (round(W * MEIO.get(q[0], .5)) - l.width // 2, H - l.height - 96), l)
                fo.paste(im.resize((640, 360), 1), (i % 4 * 640, i // 4 * 360)); i += 1
    ult = np.array(Image.open(dest / 'p.png').convert('RGB')); a, c = cartao(ult)
    for im in (troca(ult, a, .5), c): fo.paste(Image.fromarray(im).resize((640, 360), 1), (i % 4 * 640, i // 4 * 360)); i += 1
    fo.save(dest / 'provas.jpg', quality=88); (dest / 'p.png').unlink()

if __name__ == '__main__':
    cap, dest = Path(sys.argv[1]), Path(sys.argv[2]); dest.mkdir(parents=True, exist_ok=True); (provas if '--provas' in sys.argv else monta)(cap, dest)
