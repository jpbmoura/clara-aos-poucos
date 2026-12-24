"""Os 42 ícones das conquistas da Steam, 256x256: a versão ganha, em cores, e a que falta ganhar, no azul que cobre os quadros.
Os de quadro são um detalhe da pintura, sem pista, sem a fita e sem ninguém da família. Os outros usam os potes e as manchas do jogo.
Uso: python3 conquistas.py <pasta de saída>   grava <ID>_ACHIEVED.png, <ID>_UNACHIEVED.png e provas.png, com todos lado a lado."""
import json
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
LADO, BORDA = 64, 6                                                  # em pixels da arte; cada um vira 4x4
DENTRO = LADO - 2 * BORDA
TRAMA = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
AZUL = ['0b1a33', '14294d', '1f3d6b', '2f5788', '4474a0', '6b98bf', '8db5d8', 'c3dcf0']
CREME, OURO, AGUA, BREU = '#fff1d6', '#ffd05c', '#4fcdbf', '#24121f'
# detalhe de cada pintura: arquivo e centro, em pixels da arte
DETALHES = {1: ('casamento', 144, 36), 2: ('berco', 247, 130), 3: ('praia1', 199, 62), 4: ('batizado1', 148, 42), 5: ('quintal2', 28, 70),
            6: ('escola1', 72, 30), 7: ('baile3', 206, 27), 8: ('estacao1', 100, 108), 9: ('colo2', 113, 134), 10: ('atelie2', 66, 78)}

rgb = lambda h: tuple(int(h.lstrip('#')[i:i + 2], 16) for i in (0, 2, 4))
clareia = lambda c, k: tuple(round(v + (255 - v) * k) for v in c)
escurece = lambda c, k: tuple(round(v * (1 - k)) for v in c)


def moldura(miolo):
    """A moldura de madeira e latão da bancada, com a luz vindo do alto e da esquerda."""
    im = Image.new('RGB', (LADO, LADO))
    d = ImageDraw.Draw(im)
    for n, (claro, escuro) in enumerate([('24121f', '24121f'), ('8a5238', '57302e'), ('6e3d31', '43222a'), ('57302e', '3a1c27'), ('e0ac52', 'a8722f'), ('24121f', '24121f')]):
        a, b = n, LADO - 1 - n
        d.line([(a, b), (a, a), (b, a)], fill=rgb(claro))
        d.line([(b, a), (b, b), (a, b)], fill=rgb(escuro))
    im.paste(miolo.convert('RGB').resize((DENTRO, DENTRO), 0) if miolo.width != DENTRO else miolo.convert('RGB'), (BORDA, BORDA))
    return im


def azulado(im):
    """O mesmo desenho só nos tons da tinta azul, com trama."""
    y = np.asarray(im.convert('L'), float) / 255.0
    f = np.tile(TRAMA, (y.shape[0] // 4 + 1, y.shape[1] // 4 + 1))[:y.shape[0], :y.shape[1]]
    n = np.clip((y * 0.8 * (len(AZUL) - 1) + f * 0.8).astype(int), 0, len(AZUL) - 1)
    return Image.fromarray(np.array([rgb(t) for t in AZUL], np.uint8)[n])


def fundo(tam, centro='6a3a3c', fora='2a1522'):
    y, x = np.mgrid[0:tam, 0:tam]
    k = np.clip(1.15 - np.hypot(x - tam / 2 + .5, y - tam / 2 + .5) / (tam * .62), 0, 1) * 4
    n = (k + np.tile(TRAMA, (tam // 4 + 1, tam // 4 + 1))[:tam, :tam]).astype(int).clip(0, 4) / 4.0
    a, b = np.array(rgb(fora), float), np.array(rgb(centro), float)
    return Image.fromarray((a + (b - a) * n[..., None]).astype(np.uint8)).convert('RGBA')


# ---------- peças do jogo ----------

ARVORE = json.load(open(os.path.join(RAIZ, 'dados', 'arvore.json'), encoding='utf-8'))
POTES = {u['id']: u for u in ARVORE['upgrades']}


def cor_do_pote(u):
    if u['moeda'] == 'tinta':
        return rgb(ARVORE['tintas'][min(max(int(u['faixa']) - 2, 0), len(ARVORE['tintas']) - 1)]['cor'])
    return rgb('7d57cf' if u['moeda'] == 'anil' else 'c4683f')


def simbolo(im, u, x, y, cor):
    for j, linha in enumerate(bytes.fromhex(u['icone'])):
        for i in range(8):
            if linha >> (7 - i) & 1:
                im.putpixel((x + i, y + j), cor + (255,))


def pote(u):
    """O pote comprado, 28x28, como em scripts/bancada.gd."""
    im, cor, r = Image.new('RGBA', (28, 28)), cor_do_pote(u), 11.0
    for y in range(28):
        for x in range(28):
            v = math.hypot(x - 13.5, y - 13.5)
            if math.hypot(x - 14.5, y - 15.5) <= r: im.putpixel((x, y), rgb(BREU) + (255,))
            if v <= r:
                c = rgb('e8d9bd') if v > r - 2 else rgb('a98f72') if v > r - 3 else cor
                luz = ((x - 13.5) * -0.6 + (y - 13.5) * -0.8) / max(v, .1)
                if v > r - 2 and abs(luz) > .55: c = clareia(c, .55) if luz > 0 else escurece(c, .28)
                im.putpixel((x, y), c + (255,))
    d = ImageDraw.Draw(im)
    for x, y, n, c in ((9, 5, 6, clareia(cor, .28)), (7, 6, 3, clareia(cor, .28)), (12, 22, 7, escurece(cor, .25)), (17, 21, 3, escurece(cor, .25))):
        d.line([(x, y), (x + n - 1, y)], fill=c)
    simbolo(im, u, 10, 10, rgb('fff6e0'))
    return im


def mancha(nome, lado, coluna=0, linha=0):
    f = Image.open(os.path.join(RAIZ, 'arte', 'manchas', nome + '.png')).convert('RGBA')
    return f.crop((coluna * lado, linha * lado, (coluna + 1) * lado, (linha + 1) * lado))


def poe(im, peca, cx, cy):
    t = Image.new('RGBA', im.size)
    t.paste(peca, (round(cx - peca.width / 2), round(cy - peca.height / 2)))
    im.alpha_composite(t)


# ---------- um desenho por conquista ----------

def primeiro_pote():
    im = fundo(26)
    poe(im, pote(POTES['respingo']), 13, 13)
    return im


def pote_cheio():
    im = fundo(DENTRO)
    poe(im, pote(POTES['frasco']), 26, 18)
    d = ImageDraw.Draw(im)
    for i in range(10):
        x, y = 8 + i % 5 * 8, 35 + i // 5 * 7
        d.rectangle((x - 1, y - 1, x + 5, y + 5), fill=BREU)
        d.rectangle((x, y, x + 4, y + 4), fill=OURO)
        d.line((x, y, x + 4, y), fill='#fff0b8')
    return im


def caixa_completa():
    im = fundo(DENTRO)
    d = ImageDraw.Draw(im)
    for i, u in enumerate([u for u in ARVORE['upgrades'] if u['moeda'] == 'tinta']):
        x, y, c = 2 + i % 3 * 17, 2 + i // 3 * 17, cor_do_pote(u)
        d.rounded_rectangle((x, y, x + 13, y + 14), 3, fill=BREU)
        d.rounded_rectangle((x, y, x + 13, y + 13), 3, fill=c, outline=rgb('e8d9bd'))
        simbolo(im, u, x + 3, y + 3, rgb('3a1c27') if max(c) > 217 else rgb('fff6e0'))
    return im


def mao_leve():
    im = fundo(DENTRO, '3b3350', '17121f')
    for x, y, c in ((7, 9, 0), (45, 7, 4), (6, 43, 8), (46, 44, 0)):
        poe(im, mancha('comum', 24, c), x, y)
    d = ImageDraw.Draw(im)
    d.rectangle((14, 14, 37, 37), outline='#ffffff', width=2)
    d.rectangle((22, 22, 29, 29), fill=BREU)
    d.rectangle((24, 24, 27, 27), fill='#ffffff')
    return im


def um_puxa_o_outro():
    im = fundo(DENTRO, '3b3350', '17121f')
    d = ImageDraw.Draw(im)
    pontos = [(8, 9), (22, 7), (37, 10), (45, 21), (33, 25), (19, 22), (7, 29), (14, 42), (29, 40), (44, 41)]
    d.line(pontos, fill=OURO, width=1)
    for i, (x, y) in enumerate(pontos):
        c = ['#a9cdf0', '#6fa8ff', '#4474a0'][i % 3]
        d.ellipse((x - 5, y - 5, x + 5, y + 5), fill='#0b1a33')
        d.ellipse((x - 4, y - 4, x + 4, y + 4), fill=c)
        d.rectangle((x - 2, y - 3, x - 1, y - 2), fill='#ffffff')
        d.point([(x + 6, y - 4), (x - 6, y + 4)], fill=c)
    return im


def casa_arrumada():
    im = fundo(DENTRO, '3f7f86', '1c3f52')
    d = ImageDraw.Draw(im)
    d.rectangle((0, 43, 51, 51), fill='#6d8f4e'); d.line((0, 43, 51, 43), fill='#a4bf6a')
    d.rectangle((35, 9, 39, 20), fill='#8a5238')
    d.rectangle((12, 24, 39, 43), fill=CREME); d.rectangle((36, 24, 39, 43), fill='#dcc6a0')
    for i in range(14):
        d.line((25 - i - 1, 10 + i, 26 + i + 1, 10 + i), fill='#c4683f' if i % 4 else '#94492f')
    d.rectangle((17, 30, 24, 43), fill='#57302e'); d.point((22, 37), fill=OURO)
    d.rectangle((28, 29, 34, 35), fill=OURO, outline='#57302e'); d.line((31, 29, 31, 35), fill='#57302e')
    for x, y, t in ((8, 14, 3), (45, 29, 3), (44, 7, 2)): brilho(d, x, y, t)
    return im


def brilho(d, x, y, t, cor='#ffffff'):
    d.line((x - t, y, x + t, y), fill=cor); d.line((x, y - t, x, y + t), fill=cor)


def achado():
    im = fundo(26, '6a4a2c', '2a1a22')
    poe(im, mancha('ouro', 24), 13, 13)
    d = ImageDraw.Draw(im)
    brilho(d, 4, 5, 1); brilho(d, 22, 20, 1)
    return im


def de_um_folego_so():
    im = fundo(DENTRO, '5b4a78', '1b1430')
    no = mancha('no_1', 86)
    poe(im, no.crop(no.getbbox()), 26, 27)
    d = ImageDraw.Draw(im)
    d.line((3, 46, 48, 5), fill=BREU, width=7)
    d.line((3, 46, 48, 5), fill=CREME, width=4)
    d.line((5, 43, 46, 5), fill='#ffffff', width=1)
    return im


def olho_atento():
    im = fundo(DENTRO, '3b5a66', '1a2233')
    y, x = np.mgrid[0:DENTRO, 0:DENTRO] - 25.5
    olho = (np.hypot(x, y - 14) < 25.5) & (np.hypot(x, y + 14) < 25.5)
    borda = (np.hypot(x, y - 14) < 28.5) & (np.hypot(x, y + 14) < 28.5)
    a = np.array(im); r = np.hypot(x, y)
    for m, c in ((borda, BREU), (olho, CREME), (olho & (y < -6), '#d8c6a6'), (r < 10.5, '#1c6f70'), (r < 9, AGUA), (r < 4.5, BREU)): a[m] = rgb(c) + (255,)
    im = Image.fromarray(a); d = ImageDraw.Draw(im)
    d.rectangle((28, 19, 31, 22), fill='#ffffff')
    for i in range(-2, 3): d.line((26 + i * 9, 10 + abs(i) * 3, 26 + i * 11, 4 + abs(i) * 4), fill=CREME, width=2)
    return im


def lupa(aro, vidro, dentro):
    im = fundo(DENTRO, '5a4440', '20131f')
    d = ImageDraw.Draw(im)
    d.line((32, 32, 45, 45), fill=BREU, width=9); d.line((32, 32, 45, 45), fill='#8a5238', width=6); d.line((33, 31, 45, 43), fill='#c08a5a', width=1)
    d.ellipse((4, 4, 37, 37), fill=BREU); d.ellipse((5, 5, 36, 36), fill=aro); d.ellipse((9, 9, 32, 32), fill=BREU); d.ellipse((10, 10, 31, 31), fill=vidro)
    dentro(d)
    d.arc((12, 12, 29, 29), 190, 250, fill='#ffffff')
    return im


def quem_procura():
    return lupa('#d3b492', '#2f5f70', lambda d: (brilho(d, 21, 21, 6, AGUA), brilho(d, 21, 21, 3, '#ffffff'), d.rectangle((19, 19, 23, 23), fill=AGUA), d.rectangle((20, 20, 22, 22), fill='#ffffff')))


def nada_escapa():
    def tres(d):
        for x, y in ((21, 15), (15, 24), (27, 24)):
            brilho(d, x, y, 3, AGUA); d.rectangle((x - 1, y - 1, x + 1, y + 1), fill='#ffffff')
    im = lupa(OURO, '#1d4a5c', tres)
    d = ImageDraw.Draw(im)
    for x, y, t in ((44, 9, 4), (9, 45, 3), (39, 3, 1)): brilho(d, x, y, t, OURO)
    return im


def quadro(n):
    nome, cx, cy = DETALHES[n]
    m = DENTRO // 2
    corte = (cx - m, cy - m, cx + m, cy + m)
    assert 0 <= corte[0] and corte[2] <= 288 and 0 <= corte[1] and corte[3] <= 162, nome
    return Image.open(os.path.join(RAIZ, 'arte', nome + '_verdadeira.png')).convert('RGB').crop(corte)


def tem_vermelho(im):
    """O vermelho da fita, que nenhum ícone pode ter."""
    h, s, v = np.asarray(im.convert('HSV')).astype(int).transpose(2, 0, 1)
    return int((((h < 8) | (h > 246)) & (s > 165) & (v > 162)).sum())


if __name__ == '__main__':
    saida = sys.argv[1]
    os.makedirs(saida, exist_ok=True)
    lista = json.load(open(os.path.join(RAIZ, 'dados', 'steam.json'), encoding='utf-8'))['conquistas']
    provas = Image.new('RGB', (7 * 276 + 20, 6 * 276 + 20), rgb('1b2838'))
    for i, c in enumerate(lista):
        miolo = quadro(int(c['valor'])) if c['quando'] == 'quadro' else globals()[c['id'].lower()]()
        for j, (parte, m) in enumerate((('ACHIEVED', miolo), ('UNACHIEVED', azulado(miolo.convert('RGB'))))):
            # o miolo de pixels grossos entra depois de ampliar, para a moldura ficar igual em todos
            im = moldura(m).resize((256, 256), 0)
            if m.width != DENTRO: im.paste(m.convert('RGB').resize((DENTRO * 4,) * 2, 0), (BORDA * 4,) * 2)
            if tem_vermelho(im): print('VERMELHO', c['id'], parte, tem_vermelho(im))
            im.save(os.path.join(saida, f"{c['id']}_{parte}.png"))
            provas.paste(im, (20 + i % 7 * 276, 20 + (i // 7 * 2 + j) * 276))
    provas.save(os.path.join(saida, 'provas.png'))
    print(len(lista) * 2, 'ícones em', saida)
