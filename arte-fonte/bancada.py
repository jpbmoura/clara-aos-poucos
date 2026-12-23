"""A bancada do ateliê, vista de cima, na grade de 480x270 (4 pixels da tela por pixel).
Uso: python3 bancada.py   grava bancada.png e bilhete.png em ../arte e os .aseprite aqui."""
import os
import numpy as np
from PIL import Image
from ase import grava

AQUI = os.path.dirname(os.path.abspath(__file__))
TRAMA = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0
L, A = 480, 270
TOPO, FICHA = 21, 325          # fim da prateleira das moedas; começo do painel do quadro
Y, X = np.mgrid[0:A, 0:L]
cor = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
MADEIRA = ["1c0e18", "24121f", "3a1c27", "57302e", "693b31", "744334"]


def degraus(k, tons):
    n = np.clip((k + TRAMA[Y & 3, X & 3]).astype(int), 0, len(tons) - 1)
    return np.array([cor(t) for t in tons], np.uint8)[n]


def pinta(im, m, c):
    im[m & (X < FICHA) & (Y >= TOPO)] = cor(c)


def elipse(x, y, rx, ry, g=0.0):
    c, s = np.cos(np.radians(g)), np.sin(np.radians(g))
    u, v = (X - x) * c + (Y - y) * s, -(X - x) * s + (Y - y) * c
    return (u / rx) ** 2 + (v / ry) ** 2 <= 1


def traco(x0, y0, x1, y1, r0, r1=None):
    """Haste reta que pode afinar de uma ponta à outra."""
    r1 = r0 if r1 is None else r1
    d = np.hypot(x1 - x0, y1 - y0)
    t = np.clip(((X - x0) * (x1 - x0) + (Y - y0) * (y1 - y0)) / d ** 2, 0, 1)
    return np.hypot(X - x0 - t * (x1 - x0), Y - y0 - t * (y1 - y0)) <= r0 + (r1 - r0) * t


def mesa():
    """Tábuas largas com veios, nós e pregos; a luz da luminária cai no meio."""
    r = np.random.default_rng(7)
    k = 4.3 * np.exp(-(np.hypot((X - 162) * 0.8, (Y - 128) * 1.1) / 105.0) ** 2) + 0.95
    tabua = (Y - TOPO) // 41
    k += np.array([0.0, 0.22, -0.12, 0.16, -0.05, 0.12, 0.0, 0.0])[np.clip(tabua, 0, 7)]
    onda = Y + 2.2 * np.sin(X / 37.0 + tabua * 2.1) + 1.2 * np.sin(X / 13.0 + tabua)
    for x, y in [(58, 82), (247, 119), (112, 205), (286, 236), (206, 40)]:      # nós da madeira
        d = np.hypot((X - x) / 2.1, Y - y)
        onda += 7.0 * np.exp(-(d / 6.0) ** 2) * np.sign(Y - y + 0.1)
        k -= np.where(d < 2.2, 1.0, np.where(abs(d - 4.0) < 0.6, 0.5, 0.0))
    k -= np.where(np.sin(onda * 1.55) > 0.93, 0.5, 0.0) * (np.sin(X / 23.0 + tabua * 3 + onda) > -0.25)
    im = degraus(k, MADEIRA)
    for i in range(1, 7):
        y = TOPO + i * 41
        if y < A:
            im[y] = cor("170c16")
            claro = (np.arange(L) + i * 7) % 5 > 0
            im[y + 1 if y + 1 < A else y][claro] = np.minimum(im[y + 1 if y + 1 < A else y][claro].astype(int) + 14, 255)
    for i in range(7):                                                          # emendas e pregos
        x, y = [208, 74, 262, 131, 40, 226, 160][i], TOPO + i * 41
        im[y + 1:y + 41, x] = cor("1c0e18")
        for a, b in [(x - 5, y + 7), (x + 5, y + 7), (x - 5, y + 34), (x + 5, y + 34)]:
            if b < A - 1:
                im[b:b + 2, a:a + 2] = cor("170c16")
                im[b, a] = cor("8a6652")
    for _ in range(46):                                                         # respingos antigos de tinta seca
        x, y, t = r.integers(6, FICHA - 6), r.integers(TOPO + 4, A - 4), r.integers(1, 3)
        im[y:y + t, x:x + t + r.integers(0, 2)] = cor(["7d5a34", "4b5a56", "7a4a48", "6e6352", "3f4a66"][r.integers(0, 5)])
    return im


def sombra(im, m, dx=2, dy=3):
    pinta(im, np.roll(np.roll(m, dy, 0), dx, 1), "1c0e18")


def pano(im):
    """Trapo de limpeza no canto de cima, com manchas de tinta."""
    borda = 34 + 3 * np.sin(Y / 5.0) + 2 * np.sin(Y / 2.3)
    m = (X < borda - (Y - 40) * 0.32) & (Y > TOPO) & (Y < 66 + 3 * np.sin(X / 4.0))
    sombra(im, m)
    pinta(im, m, "a08a74")
    for a, c in [(9, "8a7462"), (20, "8a7462"), (29, "b8a48a")]:
        pinta(im, m & (abs(X - a + (Y - 40) * 0.25 - 2 * np.sin(Y / 6.0)) < 1.3), c)
    for x, y, a, b, c in [(9, 34, 5, 4, "3f6f86"), (20, 47, 6, 3, "b06a3a"), (7, 55, 4, 3, "5f7a52"), (25, 32, 3, 2, "c09a4a")]:
        pinta(im, m & elipse(x, y, a, b, 20), c)
    pinta(im, m & ~np.roll(m, -1, 1), "c8b498")
    pinta(im, m & ~np.roll(m, -1, 0), "c8b498")


def copo(im):
    """Copo com água suja de tinta, visto de cima, e a marca que ele deixou na mesa."""
    d = np.hypot(X - 268, Y - 51)
    pinta(im, (abs(d - 11.5) < 0.8) & ((X * 3 + Y) % 11 > 2), "3a1c27")
    c = np.hypot(X - 300, Y - 45)
    sombra(im, c < 14, 3, 4)
    for r, t in [(14, "8fa0a0"), (12.6, "50666c"), (11.4, "3f6f86"), (7.5, "4a7f94")]:
        pinta(im, c < r, t)
    a = np.arctan2(Y - 45, X - 300)
    pinta(im, (abs(c - 13.2) < 0.9) & (a > -2.9) & (a < -1.4), "dfe8e0")
    pinta(im, (abs(c - 9.2) < 0.7) & (a > 0.3) & (a < 1.5), "7fb0ba")
    m = traco(294, 40, 317, 63, 1.4, 1.0)                                       # pincel fino apoiado dentro
    sombra(im, m & (c > 13), 1, 2)
    pinta(im, m, "c98a4a")
    pinta(im, m & (c < 7), "7a6a4a")


def paleta(im):
    """Paleta de madeira, metade para fora da mesa."""
    m = elipse(14, 232, 47, 31, -18) & ~elipse(38, 243, 5, 4, -18) & ~elipse(63, 243, 12, 9, 0)
    sombra(im, m, 2, 4)
    pinta(im, m, "9a6a42")
    pinta(im, m & (np.sin((Y - X * 0.32) * 0.9 + np.sin(X / 9.0)) > 0.86), "8a5a38")
    pinta(im, m & ~np.roll(m, 1, 0), "c08e5c")
    pinta(im, m & ~np.roll(m, -1, 0), "6a4230")
    for x, y, a, b, c, l in [(48, 216, 5, 4, "3f6f9c", "86b0d4"), (34, 209, 5, 4, "3aa99f", "8fe0d0"), (19, 208, 5, 4, "e3ad3c", "ffe08a"), (6, 213, 5, 4, "c4683f", "eea070"), (50, 229, 4, 3, "e6dcc4", "fff6e0"), (15, 226, 8, 4, "7d6a5a", "a08a74")]:
        pinta(im, elipse(x + 1, y + 1, a, b), "5a3626")
        pinta(im, elipse(x, y, a, b), c)
        pinta(im, elipse(x - 1.5, y - 1.5, a * 0.4, b * 0.35), l)


def pinceis(im):
    """Dois pincéis e um tubo de tinta no canto de baixo, perto do painel."""
    for x0, y0, x1, y1, cabo, luz, tinta, ponta in [(262, 268, 303, 209, "b8623a", "e09060", "3aa99f", "8fe0d0"), (283, 275, 314, 222, "c89a4a", "f0cc80", "e6dcc4", "ffffff")]:
        u = np.array([x1 - x0, y1 - y0]) / np.hypot(x1 - x0, y1 - y0)
        m = traco(x0, y0, x1, y1, 1.3, 2.3)
        p = traco(x1, y1, x1 + u[0] * 6, y1 + u[1] * 6, 2.4)
        q = traco(x1 + u[0] * 8, y1 + u[1] * 8, x1 + u[0] * 14, y1 + u[1] * 14, 3.1, 0.8)
        sombra(im, m | p | q)
        pinta(im, m, cabo)
        pinta(im, m & ~np.roll(m, 1, 1), luz)
        pinta(im, p, "9a9aa4")
        pinta(im, p & ~np.roll(p, 1, 1), "dcdce4")
        pinta(im, q, tinta)
        pinta(im, q & ~np.roll(q, 1, 1), ponta)


def prateleira(im):
    """Em cima, a borda da estante onde ficam as moedas."""
    im[:TOPO] = degraus(1.0 + 0.8 * np.exp(-((X - 160) / 170.0) ** 2) - (np.sin(Y * 1.3 + np.sin(X / 31.0)) > 0.9) * 0.4, MADEIRA)[:TOPO]
    for y, c in [(0, "3a1c27"), (TOPO - 3, "8a5a3a"), (TOPO - 2, "57302e"), (TOPO - 1, "120911")]:
        im[y] = cor(c)
    im[TOPO:TOPO + 3, :FICHA] = (im[TOPO:TOPO + 3, :FICHA] * 0.55).astype(np.uint8)


def painel(im):
    """À direita, o painel de madeira escura onde o quadro está pendurado."""
    k = 1.55 + 1.1 * np.exp(-(np.hypot((X - 402) * 0.8, Y - 58) / 70.0) ** 2)
    k -= np.where(np.sin(X * 1.1 + 1.1 * np.sin(Y / 27.0)) > 0.93, 0.45, 0.0)
    m = X >= FICHA
    im[m] = degraus(k, ["1c0e18", "2c1521", "3a1c27", "482430"])[m]
    for x, c in [(FICHA, "120911"), (FICHA + 1, "8a5a3a"), (FICHA + 2, "57302e"), (FICHA + 3, "24121f"), (L - 1, "24121f"), (L - 2, "57302e")]:
        im[:, x] = cor(c)
    x0, y0, x1, y1 = 331, 16, 473, 97                                           # moldura do quadro; o retrato cobre o miolo
    im[y0 + 2:y1 + 4, x0 + 2:x1 + 3] = cor("170c16")
    for i, c in enumerate(["8a5a35", "d49a4a", "7a4a2a"]):
        im[y0 + i - 1:y1 + 2 - i, x0 + i - 1:x1 + 1 - i] = cor(c)
    for x, y in [(x0, y0), (x1 - 2, y0), (x0, y1 - 1), (x1 - 2, y1 - 1)]:
        im[y:y + 2, x:x + 2] = cor("ffdf9a")
    y = 150                                                                     # filete que separa o quadro da ficha
    im[y, FICHA + 8:L - 8] = cor("8a5a3a")
    im[y + 1, FICHA + 8:L - 8] = cor("24121f")
    im[y - 1:y + 2, 401:404] = cor("d49a4a")


def bilhete():
    """Papel de carta dobrado, preso por um alfinete; 296x46 com a sombra."""
    h, l = 46, 296
    y, x = np.mgrid[0:h, 0:l]
    im = np.zeros((h, l, 4), np.uint8)
    r = np.random.default_rng(3)
    dx, dy = np.repeat(r.random(7) > 0.7, 7)[:h].astype(int), np.repeat(r.random(20) > 0.72, 15)[:l].astype(int)
    papel = (x >= dx[:, None]) & (x < 290 - dx[:, None]) & (y >= dy[None]) & (y < 41 - dy[None])
    canto = (x - 290) + (y - 41) > -11
    papel &= ~canto
    som = np.roll(np.roll(papel, 3, 0), 3, 1)
    som[:3] = False
    im[som] = (*cor("170c16"), 170)
    im[papel] = (*cor("f3e6cb"), 255)
    im[papel & ((x * 7 + y * 13 + x * y) % 97 == 0)] = (*cor("e8d6b4"), 255)
    for dobra in (97, 194):
        im[papel & (x == dobra)] = (*cor("eadabb"), 255)
        im[papel & (x == dobra + 1)] = (*cor("f8eed8"), 255)
    im[papel & ~np.roll(papel, 1, 0)] = (*cor("fffaf0"), 255)
    im[papel & ~np.roll(papel, -1, 0)] = (*cor("d3bd96"), 255)
    im[(x >= 279) & (x < 290) & (y >= 30) & (y < 41) & ~canto & ((x - 279) + (y - 30) >= 0) & ((x - 290) + (y - 41) > -13)] = (*cor("c9b28a"), 255)
    d = np.hypot(x - 145.5, y - 3.5)
    im[d < 3.2] = (*cor("8a5a1c"), 255)
    im[d < 2.4] = (*cor("e3ad3c"), 255)
    im[2:4, 144:146] = (*cor("fff0b0"), 255)
    return im


def salva(im, nome):
    im = np.dstack([im, np.full(im.shape[:2], 255, np.uint8)]) if im.shape[2] == 3 else im
    Image.fromarray(im).save(os.path.join(AQUI, "..", "arte", nome + ".png"))
    cores, idx = np.unique(im.reshape(-1, 4), axis=0, return_inverse=True)
    vazio = [i for i, c in enumerate(cores) if c[3] == 0]
    ordem = np.full(len(cores), 0)
    tabela = [("transparente", (0, 0, 0))]
    for i, c in enumerate(cores):
        if i not in vazio:
            ordem[i] = len(tabela)
            tabela.append(("", tuple(int(v) for v in c[:3])))
    assert len(tabela) <= 256, len(tabela)
    grava(os.path.join(AQUI, nome + ".aseprite"), im.shape[1], im.shape[0], tabela, [(nome, 1, ordem[idx].reshape(im.shape[:2]).astype(np.uint8), 0)])
    print(nome, im.shape, len(tabela) - 1, "cores")


if __name__ == "__main__":
    fundo = mesa()
    for objeto in (pano, copo, paleta, pinceis, prateleira, painel):
        objeto(fundo)
    salva(fundo, "bancada")
    salva(bilhete(), "bilhete")
