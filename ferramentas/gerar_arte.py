"""Pinturas PROVISÓRIAS dos quadros 1 e 2 (96x54, um pixel = um bloco). Serão trocadas pelas do Aseprite.
*_falsa.png: onde é transparente não há tinta azul, e a sujeira sai direto na pintura verdadeira."""
from pathlib import Path
import json, math, random
from PIL import Image, ImageDraw
OUT = Path(__file__).resolve().parent.parent / "arte"
W, H = 96, 54
CR, AM, LA, FE, PL, UV, TE, TP = "#fff1d6", "#ffd05c", "#ff9a5e", "#c4683f", "#34142f", "#7a3a5c", "#4fcdbf", "#1e7079"
P1, P2, FITA = "#f0b48a", "#c98258", "#e5322d"          # vermelho só na fita da menina
AZUIS = ["#0c1a2b", "#17304a", "#264a6d", "#4474a0", "#8db5d8", "#e2effa"]

def tela(cor):
    im = Image.new("RGB", (W, H), cor); d = ImageDraw.Draw(im)
    return im, d, lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), fill=c)

def casamento(falsa=False):
    im, d, r = tela(LA)
    # parede da igreja e vitral redondo
    r(0, 0, 96, 8, FE)
    d.ellipse((31, -6, 65, 28), fill=AM); d.ellipse((35, -2, 61, 24), fill=CR)
    # arco de flores
    for k in range(0, 181, 9):
        a = math.radians(k); x, y = 48 + 27 * math.cos(a), 31 - 27 * math.sin(a)
        r(round(x) - 2, round(y) - 2, 4, 4, TP)
        if k % 18 == 0: r(round(x) - 1, round(y) - 1, 2, 2, (CR, AM)[k // 18 % 2])
    r(19, 31, 4, 16, TP); r(73, 31, 4, 16, TP)
    # bancos e convidados
    for x, roupa, pele, cab in ((2, TP, P2, PL), (11, UV, P1, FE), (79, FE, P1, PL), (88, TE, P2, UV)):
        r(x, 33, 7, 14, roupa); r(x + 1, 26, 5, 7, pele); r(x + 1, 25, 5, 3, cab)
    r(0, 41, 19, 2, PL); r(78, 41, 18, 2, PL)
    # chão e tapete
    r(0, 47, 96, 7, UV); r(30, 47, 38, 7, AM); r(32, 49, 34, 3, LA)
    # noivo, sempre de chapéu
    r(34, 25, 12, 14, PL); r(35, 39, 4, 9, PL); r(41, 39, 4, 9, PL)
    r(39, 25, 3, 7, CR); r(36, 15, 9, 10, P1); r(38, 19, 1, 2, PL); r(42, 19, 1, 2, PL); r(38, 22, 5, 1, PL)
    r(34, 14, 13, 2, PL); r(36, 8, 9, 6, PL); r(36, 12, 9, 1, TE)
    r(35, 27, 2, 2, AM)                                                            # flor na lapela
    # noiva, com véu
    r(50, 14, 12, 26, CR); r(52, 16, 8, 9, P1); r(51, 13, 10, 4, PL); r(51, 17, 1, 6, PL)
    r(54, 19, 1, 2, PL); r(58, 19, 1, 2, PL); r(54, 22, 4, 1, UV)
    d.polygon([(51, 26), (61, 26), (66, 47), (47, 47)], fill=CR)
    r(52, 31, 8, 1, AM)
    r(45, 31, 7, 2, P1)                                                            # mãos dadas
    r(60, 28, 6, 2, P1)
    if not falsa:
        r(66, 21, 2, 10, PL); r(65, 19, 4, 2, CR); r(65, 15, 4, 4, TE); r(66, 14, 2, 1, TE)               # o pincel de Inês
        r(57, 38, 2, 2, TE); r(59, 41, 2, 1, TE)                                     # tinta no vestido
    return im

def berco(falsa=False):
    im, d, r = tela(AM)
    for x in range(0, 96, 8): r(x, 0, 4, 40, "#ffc24a")                              # papel de parede
    # janela com sol baixo
    r(5, 5, 26, 27, CR); r(7, 7, 22, 23, LA); d.ellipse((11, 15, 24, 28), fill=CR)
    r(17, 7, 2, 23, CR); r(7, 17, 22, 2, CR)
    r(2, 3, 5, 32, TP); r(29, 3, 5, 32, TP); r(1, 2, 34, 2, PL)
    # chão e tapete
    r(0, 40, 96, 14, FE); d.ellipse((24, 43, 78, 53), fill=TE); d.ellipse((29, 45, 73, 51), fill=TP)
    # cavalete no canto
    r(80, 12, 2, 32, PL); r(92, 12, 2, 32, PL); r(78, 30, 18, 2, PL); r(79, 12, 16, 17, CR)
    r(82, 16, 5, 5, TE); r(87, 20, 4, 6, LA)
    # móbile
    r(64, 0, 1, 6, PL); r(56, 6, 17, 1, PL)
    for x, c in ((56, TE), (64, CR), (72, LA)): r(x, 7, 1, 3, PL); r(x - 1, 10, 4, 3, c)
    # berço
    d.polygon([(33, 22), (71, 22), (67, 44), (37, 44)], fill=UV)
    r(31, 14, 4, 26, PL); r(69, 18, 4, 22, PL); r(33, 21, 38, 2, PL)
    d.arc((30, 36, 74, 50), 15, 165, fill=PL, width=2)
    r(35, 23, 34, 5, CR)                                                           # lençol
    if not falsa:
        r(35, 18, 11, 5, CR)                                                         # travesseiro
        r(38, 13, 9, 9, P1); r(38, 12, 7, 2, PL); r(40, 17, 1, 1, PL); r(44, 17, 1, 1, PL); r(41, 19, 3, 1, UV)
        r(47, 18, 20, 7, TE); r(47, 22, 20, 1, CR)                                    # bebê sob a manta
        r(50, 13, 2, 5, P1); r(49, 12, 4, 2, P1)                                     # mãozinha
        r(43, 9, 2, 4, FITA); r(46, 9, 2, 4, FITA); r(45, 10, 1, 2, FITA)            # fita
    r(48, 31, 3, 3, AM); r(52, 31, 3, 3, AM); r(48, 32, 7, 3, AM); r(49, 35, 5, 1, AM); r(50, 36, 3, 1, AM); r(51, 37, 1, 1, AM)   # coração entalhado
    return im

def azular(im):
    g = im.convert("L"); out = Image.new("RGB", (W, H))
    cores = [tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) for c in AZUIS]
    lim = (62, 112, 165, 212, 236)
    out.putdata([cores[sum(v > l for l in lim)] for v in g.getdata()])
    return out

def cobrir(falsa, parte, cx, cy, semente, no):
    """Mantém a tinta azul só na parte mais perto do centro, com borda irregular."""
    rnd = random.Random(semente); fase = [rnd.uniform(0, 6.28) for _ in range(3)]
    def dist(x, y):
        a = math.atan2((y - cy) * 1.25, x - cx)
        onda = 1 + .10 * math.sin(3 * a + fase[0]) + .07 * math.sin(5 * a + fase[1]) + .04 * math.sin(9 * a + fase[2])
        return math.hypot((x - cx) * .8, (y - cy) * 1.15) / onda
    d = [(dist(x, y), x, y) for y in range(H) for x in range(W)]
    corte = sorted(d)[int(parte * W * H)][0]
    out = falsa.convert("RGBA")
    for v, x, y in d:
        dentro = no[0] <= x < no[0] + no[2] and no[1] <= y < no[1] + no[3]
        if v >= corte and not dentro: out.putpixel((x, y), (0, 0, 0, 0))
    return out

if __name__ == "__main__":
    folha = Image.new("RGB", (W * 16, H * 16))
    nos = {q["id"]: q["no"] for q in json.loads((OUT.parent / "dados/quadros.json").read_text())["quadros"]}
    for i, (nome, f, parte, cx, cy) in enumerate((("casamento", casamento, .5, 50, 27), ("berco", berco, .7, 50, 25))):
        v = f(); fa = cobrir(azular(f(True)), parte, cx, cy, i + 3, nos[nome])
        v.save(OUT / f"{nome}_verdadeira.png"); fa.save(OUT / f"{nome}_falsa.png")
        junto = v.copy(); junto.paste(fa, (0, 0), fa)
        folha.paste(v.resize((W * 8, H * 8), 0), (0, i * H * 8)); folha.paste(junto.resize((W * 8, H * 8), 0), (W * 8, i * H * 8))
    folha.save("/tmp/folha.png")
