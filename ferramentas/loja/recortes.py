"""Tira das capturas as imagens da loja, os vídeos curtos de "Sobre este jogo" e a miniatura do trailer. Ver LEIAME.md.
Uso: python3 recortes.py <pasta das capturas> <pasta de saída> <idioma>"""
import subprocess, sys
from pathlib import Path

FPS = 60
# (captura, quadro), na ordem em que aparecem na loja
FOTOS = [('casamento', 452), ('praia1', 820), ('bancada', 150), ('berco', 555), ('casamento', 700), ('berco', 378), ('fecho_praia', 508)]        # a última é a pintura pronta, com Clara; sem pistas, cartas, nós nem quadros depois de A Praia
# nome: (captura, primeiro quadro, último quadro)
CURTOS = {'casamento': ('casamento', 370, 535), 'berco': ('berco', 500, 680)}        # só a limpeza; maré e nó se descobrem jogando
MINIATURA = ('casamento', 452)
SUFIXO = {'pt': 'brazilian', 'en': 'english', 'es': 'latam', 'zh': 'schinese'}        # a Steam lê o idioma no nome do arquivo
LARGURA = 780
LIMITE = 5_000_000                                  # bytes por arquivo da descrição

def corre(*a): subprocess.run(['ffmpeg', '-v', 'error', '-y', *map(str, a)], check=True)
def foto(cap, cena, quadro, arq, *mais): corre('-ss', f'{quadro / FPS:.5f}', '-i', cap / f'{cena}.avi', '-frames:v', 1, *mais, arq)

def curto(cap, dest, nome, cena, de, ate):
    ent = ['-ss', f'{de / FPS:.5f}', '-t', f'{(ate - de) / FPS:.5f}', '-i', cap / f'{cena}.avi']; v = f'scale={LARGURA}:-2:flags=area'
    corre(*ent, '-an', '-vf', f'fps=30,{v},format=yuv420p', '-c:v', 'libx264', '-preset', 'slow', '-crf', '20', '-movflags', '+faststart', dest / f'{nome}.mp4')
    for larg, fps, cores in ((616, 20, 128), (616, 15, 96), (616, 12, 64), (520, 12, 64), (460, 10, 48)):          # o maior GIF que cabe no limite
        corre(*ent, '-an', '-filter_complex', f'fps={fps},scale={larg}:-2:flags=area,split[a][b];[a]palettegen=max_colors={cores}:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle', dest / f'{nome}.gif')
        if (dest / f'{nome}.gif').stat().st_size < LIMITE: break
    print(nome, *(f'{(dest / f"{nome}.{e}").stat().st_size / 1e6:.2f} MB {e}' for e in ('mp4', 'gif')), larg, fps)

if __name__ == '__main__':
    cap, dest, idi = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
    for d in ('capturas', 'sobre-este-jogo'): (dest / d).mkdir(parents=True, exist_ok=True)
    for i, (c, q) in enumerate(FOTOS, 1): foto(cap, c, q, dest / 'capturas' / f'{i:02d}_{c}_{SUFIXO[idi]}.png')
    for n, r in CURTOS.items(): curto(cap, dest / 'sobre-este-jogo', n, *r)
    foto(cap, *MINIATURA, dest / 'miniatura_do_trailer.jpg', '-q:v', 2)
