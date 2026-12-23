"""A moldura da run, na grade da arte (320x180, 6 pixels da tela por pixel), com buraco de 288x162 no meio.
As faixas de cima e de baixo têm cinco pixels lisos: é onde o painel (scripts/painel.gd) encaixa as barras.
Uso: python3 moldura.py   grava moldura.png em ../arte e o .aseprite aqui."""
import os
import numpy as np
from PIL import Image
from ase import grava

AQUI = os.path.dirname(os.path.abspath(__file__))
TRAMA = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
L, A, BX, BY = 320, 180, 16, 9
Y, X = np.mgrid[0:A, 0:L]
FX, FY = np.minimum(X, L - 1 - X), np.minimum(Y, A - 1 - Y)          # distância da borda de fora
DENTRO = (FX >= BX) & (FY >= BY)
LADO = FX * BY < FY * BX                                             # colunas dos lados; o resto é faixa
SOMBRA = np.where(LADO, X > L / 2, Y > A / 2)                        # a luz vem de cima e da esquerda
cor = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def tons(k, lista):
    n = np.clip((k + TRAMA[Y & 3, X & 3]).astype(int), 0, len(lista) - 1)
    return np.array([cor(t) for t in lista], np.uint8)[n]


def pinta(im, m, claro, escuro=None):
    im[m & ~SOMBRA] = cor(claro)
    im[m & SOMBRA] = cor(escuro or claro)


def veios(semente):
    """Fibra que corre ao longo de cada peça."""
    r = np.random.default_rng(semente)
    a, b = np.where(LADO, X, Y).astype(float), np.where(LADO, Y, X).astype(float)
    f = a + 1.3 * np.sin(b / 19.0 + r.uniform(0, 6)) + 0.6 * np.sin(b / 7.0)
    return np.where(np.sin(f * 2.1) > 0.55, 1.0, 0.0) * (np.sin(b / 15.0 + a * 2.4) > -0.2)


def nivel(n):
    """O contorno a n pixels da borda de fora na faixa; nos lados, contado a partir de dentro ou de fora."""
    return np.where(LADO, FX == n, FY == n)


def dentro(n):
    return np.where(LADO, FX == BX - 1 - n, FY == BY - 1 - n)


def canto(im, desenho):
    """Espelha um desenho de texto nos quatro cantos; '.' é vazio."""
    for y, linha in enumerate(desenho[0]):
        for x, c in enumerate(linha):
            if c != ".":
                for px, py in [(x, y), (L - 1 - x, y), (x, A - 1 - y), (L - 1 - x, A - 1 - y)]:
                    im[py, px] = cor(desenho[1][c])


def bancada():
    """A madeira escura da bancada, com filete e cantoneiras de latão."""
    im = tons(1.6 + 0.35 * np.sin(np.where(LADO, Y, X) / 40.0) - veios(3) * 0.9 - SOMBRA * 0.5, ["24121f", "3a1c27", "4a262b", "57302e"])
    im[~LADO & (FY >= 2) & (FY <= 6)] = cor("2b1522")
    im[(FX == 0) | (FY == 0)] = cor("140a10")
    pinta(im, nivel(1), "8a5136", "57302e")
    pinta(im, dentro(1), "d69246", "8a5136")
    pinta(im, dentro(0), "140a10")
    placa = ["OOOOOOOOOOOOOOOO", "OLLLLLLLLLLLLLSO", "OLMMMMMMMMMMMMSO", "OLMBLMMMMMMBLMSO", "OLMOBMMSSSSOBMSO",
             "OLMMMMSOOOOOOOOO", "OLMBLMSO........", "OLMOBMSO........", "OLMMMMSO........", "OLMMMMSO........",
             "OLMBLMSO........", "OLMOBMSO........", "OLSSSSSO........", "OOOOOOOO........"]
    canto(im, [placa, dict(O="140a10", L="ffd98a", M="d69246", S="8a5136", B="6b3a1c")])
    return im


if __name__ == "__main__":
    im = np.dstack([bancada(), np.where(DENTRO, 0, 255).astype(np.uint8)])
    im[DENTRO] = 0
    Image.fromarray(im, "RGBA").save(os.path.join(AQUI, "..", "arte", "moldura.png"))
    tabela, idx = np.unique(im.reshape(-1, 4), axis=0, return_inverse=True)      # o transparente (0,0,0,0) fica no índice 0
    grava(os.path.join(AQUI, "moldura.aseprite"), L, A, [(f"cor {i}", tuple(int(v) for v in c[:3])) for i, c in enumerate(tabela)],
          [("moldura", 1, idx.reshape(A, L).astype(np.uint8), 0)])
