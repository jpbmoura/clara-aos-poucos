"""Fundos e objetos das telas do jogo, na grade de 320x180 (6 pixels da tela por pixel).
Uso: python3 interface.py   grava sala, mesa, envelope e luminária em ../arte e os .aseprite aqui."""
import os
import numpy as np
from PIL import Image
from ase import grava

AQUI = os.path.dirname(os.path.abspath(__file__))
TRAMA = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
cor = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def degraus(k, tons):
    """Transforma um valor contínuo em poucos tons, com pontilhado entre eles."""
    h, l = k.shape
    y, x = np.mgrid[0:h, 0:l]
    n = np.clip((k + TRAMA[y & 3, x & 3]).astype(int), 0, len(tons) - 1)
    return np.array([cor(t) for t in tons], np.uint8)[n]


def ramo(x, y):
    """Desenho do papel de parede: um raminho de 16x24, repetido em xadrez."""
    y = y + 12 * ((x // 16) % 2)
    x, y = x % 16, y % 24
    haste = (x == 8) & (y > 5) & (y < 19)
    folhas = ((abs(x - 5) + abs(y - 10) < 3) | (abs(x - 11) + abs(y - 14) < 3)) & (x != 8)
    flor = (abs(x - 8) + abs(y - 4) < 3) & ~((x == 8) & (y == 4))
    return haste | folhas | flor


def sala():
    h, l = 180, 320
    y, x = np.mgrid[0:h, 0:l]
    # a luminária fica sobre o quadro grande, à direita; um resto de luz alcança o título
    foco = np.hypot((x - 230) * 0.85, (y - 58) * 1.0)
    resto = np.hypot((x - 70) * 0.8, (y - 40) * 1.3)
    k = 4.3 * np.exp(-(foco / 92.0) ** 2) + 1.1 * np.exp(-(resto / 90.0) ** 2) + 0.25
    k += np.where((x // 8) % 2 == 0, 0.0, -0.22)
    k += np.where(ramo(x, y), 0.55, 0.0)
    im = degraus(k, ["170c18", "24121f", "35182a", "4c2034", "662c3c", "7e3c42"])
    # sanca de madeira no alto
    for a, b, tons in [(0, 3, "1c0e16"), (3, 5, "5a2f2b"), (5, 6, "8a4f35"), (6, 9, "43222a"), (9, 10, "140a12")]:
        im[a:b] = cor(tons)
    return Image.fromarray(im).convert("RGBA")


def mesa():
    h, l = 180, 320
    y, x = np.mgrid[0:h, 0:l]
    foco = np.hypot((x - 160) * 0.8, (y - 84) * 1.15)
    k = 5.2 * np.exp(-(foco / 84.0) ** 2) + 0.1
    r = np.random.default_rng(7)
    for _ in range(110):                    # veios
        a, b, c = r.integers(0, l), r.integers(0, h), r.integers(10, 60)
        k[b, a:a + c] -= 0.5
    im = degraus(k, ["120911", "24121f", "3a1c27", "57302e", "693b31", "7d4a37"])
    im[(y % 44) == 0] = cor("170c16")
    return Image.fromarray(im).convert("RGBA")


def envelope(aberto):
    """120x100: o corpo ocupa os 72 de baixo; aberto, a aba sobe."""
    im = np.zeros((100, 120, 4), np.uint8)
    y, x = np.mgrid[0:100, 0:120]
    corpo = (y >= 28)
    im[corpo] = (*cor("e6cfa4"), 255)
    im[corpo & ((x + y) % 4 == 0) & (y > 80)] = (*cor("d8bd8e"), 255)
    meio = abs(x - 59.5)
    fundo = 28 + (60 - meio) * 0.72         # linha das dobras
    if aberto:
        aba = (y < 28) & (y > 28 - (60 - meio) * 0.46)
        im[aba] = (*cor("c9a877"), 255)
        im[(y >= 28) & (y < 32)] = (*cor("7a5540"), 255)
        im[corpo & (abs(y - (100 - (60 - meio) * 0.62)) < 0.7)] = (*cor("bf9d6d"), 255)
    else:
        im[corpo & (y < fundo)] = (*cor("f3e2bd"), 255)
        im[corpo & (abs(y - fundo) < 0.9)] = (*cor("b9966a"), 255)
        # lacre cor de anil
        d = np.hypot(x - 59.5, y - 70)
        im[d < 7.5] = (*cor("33557c"), 255)
        im[d < 5.0] = (*cor("4f7fae"), 255)
        im[(d < 5.0) & (x + y < 126)] = (*cor("7fa9cf"), 255)
    borda = corpo & ((x == 0) | (x == 119) | (y == 99) | (y == 28))
    im[borda] = (*cor("a8845a"), 255)
    return Image.fromarray(im)


def luminaria():
    """64x14: haste de latão que sai de trás do quadro e a cúpula comprida."""
    im = np.zeros((14, 64, 4), np.uint8)
    im[4:14, 31:33] = (*cor("9c6a30"), 255)
    im[2:7, 6:58] = (*cor("c98c3e"), 255)
    im[2, 8:56] = (*cor("ffd98a"), 255)
    im[6, 6:58] = (*cor("7a4a28"), 255)
    im[7, 10:54] = (*cor("fff4cf"), 255)
    im[2:7, 6] = im[2:7, 57] = (*cor("7a4a28"), 255)
    return Image.fromarray(im)


def guardar(nome, im):
    """PNG para o jogo e .aseprite de uma camada para retocar."""
    im.save(os.path.join(AQUI, "..", "arte", nome + ".png"))
    q = np.array(im)
    cheio = q[..., 3] > 0
    cores, onde = np.unique(q[cheio][:, :3], axis=0, return_inverse=True)
    m = np.zeros(q.shape[:2], np.uint8)
    m[cheio] = onde.ravel() + 1
    paleta = [("transparente", (0, 0, 0))] + [(f"cor {i + 1}", tuple(int(v) for v in c)) for i, c in enumerate(cores)]
    grava(os.path.join(AQUI, nome + ".aseprite"), im.width, im.height, paleta, [(nome, 1, m, 0)])


if __name__ == "__main__":
    for nome, im in {"sala": sala(), "mesa": mesa(), "envelope": envelope(False), "envelope_aberto": envelope(True), "luminaria": luminaria()}.items():
        guardar(nome, im)
