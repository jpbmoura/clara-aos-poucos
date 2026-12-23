"""Pinturas PROVISÓRIAS de A Praia (288x162 por tela, 3x3 pixels por bloco). Um panorama só, cortado em duas telas vizinhas.
Usa a paleta e os ajudantes do estudo de arte (cena.py). Uso: python3 gerar_praia.py  (precisa de google-chrome, numpy, pillow)"""
import subprocess, random, tempfile, numpy as np
from pathlib import Path
from PIL import Image
from cena import P, el, re, ln, poly, rgb, BAY
P.update(fita="#e5322d", fita2="#a81c2a", grama="#7fae6a", gr2="#5c8f5e", gr3="#3f7057", ceu1="#8fd0c0", ceu2="#cfe3b4", areia="#f0c98a", areia2="#dba468", areia3="#c08350", mar="#4fb8b8", mar2="#2f8f98")
OUT = Path(__file__).resolve().parent.parent / "arte"; W, H = 1152, 648
AZUIS = [rgb(c) for c in ("#0c1a2b", "#17304a", "#264a6d", "#3c668f", "#5f8db8", "#8db5d8", "#bcd6ee", "#e2effa")]
def g(x, y, s, k=1): return f'<g transform="translate({x} {y}) scale({k})">' + ''.join(s) + '</g>'
def laco(k=1): return [f'<g transform="scale({k})">', poly('M0 0 Q-10 -22 -34 -18 Q-40 0 -32 16 Q-12 16 0 0Z','fita'), poly('M0 0 Q10 -22 34 -18 Q40 0 32 16 Q12 16 0 0Z','fita'), el(0,0,8,9,'fita2'), '</g>']

def cabana(x, c, c2):
    s = [re(x, 210, 120, 150, 'cr')]
    s += [re(x+k*30, 210, 15, 150, c) for k in range(4)]
    s += [poly(f'M{x-12} 214 L{x+60} 150 L{x+132} 214Z', c2), poly(f'M{x+60} 150 L{x+132} 214 L{x+108} 214Z', 'vinho'), re(x+38, 262, 46, 98, c2), el(x+76, 312, 4, 4, 'am'), re(x-6, 356, 132, 10, 'ferr')]
    return s

def adulto(homem):
    """De frente, andando. Origem entre os pés; o braço de dentro (x positivo) vai para o vão."""
    s = []
    if homem:
        s += [poly('M-46 -230 L-52 -10 L-14 -10 L-4 -190 L8 -190 L20 -22 L56 -22 L46 -230Z','cr2'), poly('M8 -190 L20 -22 L56 -22 L46 -230 L30 -230Z','cr3')]
        s += [re(-54,-26,42,10,'cr3'), el(-34,-6,26,12,'p2'), el(40,-16,26,12,'p3')]
        s += [poly('M-62 -372 Q-30 -392 0 -390 Q30 -392 62 -372 L54 -216 L-54 -216Z','te2'), poly('M30 -388 Q50 -384 62 -372 L54 -216 L22 -216Z','tp')]
        s += [poly('M-16 -390 L0 -350 L16 -390Z','cr'), re(-54,-226,108,12,'ameixa')]
        s += [ln('M-56 -356 Q-84 -300 -74 -236','te2',30), ln('M-74 -240 L-70 -206','p2',19)]
        s += [ln('M54 -356 Q92 -316 108 -262','tp',30), ln('M108 -262 L122 -222','p2',19), el(125,-214,13,13,'p1')]
    else:
        s += [ln('M-22 -90 L-26 -14','p2',20), ln('M22 -90 L28 -22','p3',20), el(-28,-6,24,11,'p1'), el(32,-15,24,11,'p2')]
        s += [poly('M-40 -230 Q-66 -140 -84 -66 Q0 -40 88 -72 Q62 -150 40 -230Z','cr'), poly('M14 -230 Q46 -140 44 -54 Q70 -60 88 -72 Q62 -150 40 -230Z','cr2'), poly('M-22 -200 Q-36 -120 -40 -58 L-28 -56 Q-20 -130 -12 -200Z','cr2')]
        s += [poly('M-52 -366 Q-26 -382 0 -382 Q26 -382 52 -366 L42 -222 L-42 -222Z','am'), poly('M22 -380 Q42 -376 52 -366 L42 -222 L14 -222Z','lar'), re(-43,-238,86,16,'terra')]
        s += [ln('M-48 -352 Q-78 -300 -66 -242','am',24), ln('M-68 -246 L-60 -210','p1',17)]
        s += [ln('M48 -352 Q90 -312 106 -262','lar',24), ln('M106 -262 L122 -224','p2',17), el(125,-214,12,12,'p1')]
    # cabeça
    s += [re(-14,-412,28,34,'p3')]
    if not homem: s.append(poly('M-54 -470 Q-62 -396 -40 -388 L40 -388 Q62 -396 54 -470Z','ferr'))
    s += [poly('M-44 -480 Q-48 -424 -26 -406 Q0 -390 26 -406 Q48 -424 44 -480 Q0 -520 -44 -480Z','p1'), poly('M44 -480 Q48 -424 26 -406 Q12 -397 2 -396 Q30 -420 30 -486Z','p2')]
    if homem:
        s += [el(0,-500,74,13,'cr2'), poly('M-44 -504 Q-44 -556 0 -556 Q44 -556 44 -504Z','cr2'), poly('M20 -554 Q44 -548 44 -504 L24 -504Z','cr3'), re(-45,-518,90,12,'tp'), re(-46,-492,9,26,'ameixa'), re(37,-492,9,26,'ameixa')]
        s += [poly('M-24 -430 Q-8 -446 0 -440 Q8 -446 24 -430 Q8 -430 0 -433 Q-8 -430 -24 -430Z','ameixa')]
    else:
        s += [poly('M-56 -452 Q-62 -530 0 -532 Q62 -530 56 -452 Q46 -478 40 -494 Q0 -504 -40 -494 Q-46 -478 -56 -452Z','ferr'), poly('M-44 -494 Q-36 -524 0 -528 Q-24 -512 -26 -496Z','terra')]
        s += [ln('M-10 -424 Q0 -416 11 -425','vinho',5)]
    for d in (-1, 1): s += [re(d*18-4,-468,8,11,'ameixa'), ln(f'M{d*18-10} -480 Q{d*18} -486 {d*18+10} -480','ameixa' if homem else 'vinho',5), el(d*27,-448,9,6,'ros' if not homem else 'p2')]
    return s

def menina():
    """Três anos, de mãos dadas com os dois, cabeça erguida, cantando."""
    s = [ln('M-13 -60 L-17 -12','p1',17), ln('M13 -60 L20 -20','p2',17), el(-19,-6,19,9,'p1'), el(23,-14,19,9,'p2')]
    s += [ln('M-26 -146 Q-48 -178 -60 -206','te',17), ln('M26 -146 Q48 -178 60 -206','te2',17), ln('M-54 -192 L-67 -216','p1',14), ln('M54 -192 L67 -216','p2',14)]
    s += [poly('M-30 -156 Q-44 -90 -58 -48 Q0 -32 58 -50 Q44 -90 30 -156Z','te'), poly('M10 -156 Q30 -90 28 -40 Q46 -44 58 -50 Q44 -90 30 -156Z','te2'), poly('M-58 -56 Q0 -40 58 -58 L60 -48 Q0 -30 -60 -46Z','cr'), poly('M-26 -160 Q0 -136 26 -160 L20 -168 L-20 -168Z','cr'), re(-9,-178,18,14,'p3')]
    s += ['<g transform="translate(0 -218)">', poly('M-52 -8 Q-60 44 -40 56 L40 56 Q60 44 52 -8Z','ferr'), poly('M-42 -14 Q-46 28 -24 42 Q0 54 24 42 Q46 28 42 -14 Q0 -46 -42 -14Z','p1'), poly('M42 -14 Q46 28 24 42 Q12 48 4 49 Q32 26 30 -24Z','p2')]
    s += [poly('M-53 8 Q-60 -54 0 -58 Q60 -54 53 8 Q44 -14 38 -24 Q0 -32 -38 -24 Q-44 -14 -53 8Z','ferr'), poly('M-42 -24 Q-34 -50 0 -54 Q-22 -40 -24 -26Z','terra')]
    for d in (-1, 1): s += [ln(f'M{d*19-9} -2 Q{d*19} -11 {d*19+9} -2','ameixa',5), el(d*27,13,9,6,'ros')]
    s += [el(0,24,10,12,'vinho'), el(0,30,6,5,'ros'), '<g transform="translate(26 -52) rotate(12)">', *laco(1.0), '</g>', '</g>']
    return s

def panorama(falsa):
    R = random.Random(5); s = []
    s += [el(1728,190,120,120,'luz'), el(1728,190,96,96,'cr')]
    for x, y, k in ((230,90,1.1),(820,130,.9),(1310,80,.8),(2080,120,1.2)):
        s += [el(x,y,90*k,18*k,'cr'), el(x-30*k,y-14*k,42*k,20*k,'cr'), el(x+26*k,y-18*k,50*k,24*k,'cr'), el(x,y+10*k,80*k,8*k,'cr2')]
    # dunas
    s.append(poly('M0 300 Q180 240 420 290 Q640 236 900 296 Q1080 262 1290 302 Q1500 330 1728 316 Q1960 300 2304 236 L2304 660 L0 660Z','areia2'))
    s.append(poly('M0 356 Q300 330 620 352 Q900 326 1152 346 Q1500 366 1800 350 Q2060 330 2304 340 L2304 660 L0 660Z','areia'))
    for i in range(150):
        x = R.choice([R.uniform(560,1200), R.uniform(1200,1420), R.uniform(1980,2304)]); y = 300 + R.uniform(-22, 34); s.append(ln(f'M{x:.0f} {y:.0f} q{R.uniform(-4,4):.0f} -18 {R.uniform(-16,16):.0f} {-R.uniform(24,46):.0f}', R.choice(['gr2','gr3','grama']), 5))
    # farol
    s += [poly('M2170 270 L2184 96 L2236 96 L2250 270Z','cr'), poly('M2216 96 L2236 96 L2250 270 L2222 270Z','cr3')]
    s += [poly(f'M{2182-k*2} {120+k*44} L{2238+k*2} {120+k*44} L{2240+k*2} {142+k*44} L{2180-k*2} {142+k*44}Z','tp') for k in range(4)]
    s += [re(2176,86,68,12,'ameixa'), re(2190,52,40,34,'am' if not falsa else 'uva'), re(2206,52,6,34,'ameixa'), poly('M2184 54 L2210 28 L2236 54Z','vinho')]
    if not falsa: s += [poly('M2190 58 L1990 30 L1990 84 L2190 78Z','luz')]
    # areia: grãos, conchas, brilho molhado
    for i in range(240):
        x, y = R.uniform(0,2304), R.uniform(384,560); s.append(re(round(x/4)*4, round(y/4)*4, R.choice([8,12]), 4, R.choice(['areia2','areia2','luz','areia3'])))
    for x, c, c2 in ((70,'te','tp'),(250,'am','terra'),(430,'uva','vinho')): s += cabana(x, c, c2)
    # guarda-sol, toalha e cesta
    s += [poly('M640 520 L930 500 L1000 566 L690 592Z','cr'), poly('M640 520 L712 515 L766 586 L690 592Z','te'), poly('M786 510 L858 505 L922 573 L844 579Z','te')]
    s += [ln('M826 540 L800 262','vinho',10), poly('M640 330 Q660 214 796 206 Q930 206 972 304 Q930 292 890 316 Q846 292 806 322 Q764 300 722 332 Q684 312 640 330Z','am'), poly('M722 332 Q734 240 796 206 Q820 250 806 322 Q764 300 722 332Z','cr'), poly('M890 316 Q872 240 796 206 Q930 206 972 304 Q930 292 890 316Z','lar')]
    s += [poly('M850 490 L936 484 L926 540 L862 544Z','terra'), ln('M858 488 Q892 430 930 484','ferr',8), re(856,498,76,8,'ferr'), re(860,516,70,8,'ferr')]
    if not falsa:
        s += [el(760,244,14,12,'ceu1')]                                        # furo no guarda-sol
        s += ['<g transform="translate(0 -34)">', el(300,540,34,22,'terra'), el(300,534,26,13,'lar')] + [ln(f'M{300+d*26} {548} q{d*22} -2 {d*26} {18}','terra',7) for d in (-1,1)] + [ln(f'M{300+d*28} 536 q{d*22} -18 {d*18} -36','terra',7) for d in (-1,1)] + [el(300+d*48,496,12,10,'lar') for d in (-1,1)] + [re(300+d*10-3,514,6,10,'ameixa') for d in (-1,1)] + ['</g>']
        s += [el(214,352,24,17,'preto'), el(236,330,13,12,'preto'), poly('M225 322 L227 306 L236 319Z','preto'), poly('M247 322 L245 306 L236 319Z','preto'), re(231,328,4,4,'am'), re(239,328,4,4,'am'), ln('M194 358 Q176 350 182 330','preto',7)]   # gato
    # barco, que atravessa a emenda das duas telas
    s += [poly('M976 414 L1340 404 Q1310 500 1262 512 L1050 516 Q1000 500 976 414Z','tp'), poly('M976 414 L1340 404 Q1336 422 1330 438 L986 446 Q980 432 976 414Z','te'), poly('M1000 416 L1316 408 L1306 420 L1012 428Z','ameixa'), ln('M1060 402 L1230 520','cr3',10), re(1120,410,20,50,'lar')]
    for a, c in ((548,'areia2'),(570,'areia3')): s.append(poly(f'M0 {a} ' + ' '.join(f'Q{x+48} {a-14+(x//96%3)*8} {x+96} {a+(x//96%2)*6}' for x in range(0,2304,96)) + ' L2304 660 L0 660Z', c))
    # sombra e pegadas
    if not falsa: s += [el(1328,560,20,12,'cr2'), ln('M1328 570 L1318 552 M1328 570 L1328 550 M1328 570 L1338 552','ros',4)]
    for x in (1532,1924): s.append(el(x,594,86,12,'areia3'))
    s += [g(1532,592,adulto(True),.86), f'<g transform="translate(1924 592) scale(-.86 .86)">' + ''.join(adulto(False)) + '</g>']
    if not falsa:
        s += [el(1728,594,56,10,'areia3'), g(1728,592,menina(),1.06)]
        s += [ln('M1408 150 Q1424 132 1440 150 Q1456 132 1474 148','ameixa',7)]   # gaivota
    # mar na frente
    s.append(poly('M0 612 ' + ' '.join(f'Q{x+48} {598+(x//96%2)*20} {x+96} {612-(x//96%3)*4}' for x in range(0,2304,96)) + ' L2304 660 L0 660Z','cr'))
    s.append(poly('M0 624 ' + ' '.join(f'Q{x+48} {612+(x//96%2)*18} {x+96} {624-(x//96%3)*4}' for x in range(0,2304,96)) + ' L2304 660 L0 660Z','mar'))
    for i in range(40): x = R.uniform(0,2280); s.append(re(round(x/4)*4, R.choice([632,640]), 28, 4, R.choice(['ceu1','mar2'])))
    return s

def reduzir(s, dx):
    with tempfile.TemporaryDirectory() as t:
        Path(t,'a.html').write_text(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" shape-rendering="crispEdges"><g transform="translate({-dx} 0)">' + ''.join(s) + '</g></svg>')
        subprocess.run(['google-chrome','--headless','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1','--default-background-color=00000000',f'--window-size={W},{H+120}',f'--screenshot={t}/a.png',f'file://{t}/a.html'], check=True, capture_output=True)
        im = np.array(Image.open(f'{t}/a.png').convert('RGBA'))[:H,:W]
    cols = np.array([rgb(c) for c in P.values()]); d = np.full((H,W), 1<<30, np.int32); k = np.zeros((H,W), int)
    for i, c in enumerate(cols):
        e = ((im[...,:3].astype(np.int32)-c)**2).sum(-1); m = e < d; d[m] = e[m]; k[m] = i
    k[im[...,3] < 128] = -1
    b = k.reshape(162,4,288,4).swapaxes(1,2).reshape(162,288,16)
    r = np.stack([(b==i).sum(-1) for i in range(-1,len(P))],-1).argmax(-1)-1
    y, x = np.mgrid[0:162,0:288]; X, Y = (x+.5)*4+dx, (y+.5)*4
    q = np.clip(np.floor(np.clip(1-np.hypot((X-1728)*.55,(Y-190)*1.1)/760,0,1)*4.4 - .3 + BAY[y%4,x%4]).astype(int),0,4); N = list(P)
    return cols[np.where(r<0, np.array([N.index(n) for n in ('ceu1','ceu1','ceu2','luz','am')])[q], r)].astype(np.uint8)

def azular(im):
    l = (im @ np.array([.3,.59,.11]))/255; y, x = np.mgrid[0:162,0:288]
    return np.array(AZUIS, np.uint8)[np.clip(np.floor(l*7.2 - .35 + (BAY[y%4,x%4]-.5)*.35 + .5).astype(int),0,7)]

if __name__ == '__main__':
    v, f = panorama(False), panorama(True); vs = []
    for i, dx in enumerate((0, W)):
        a, b = reduzir(v, dx), azular(reduzir(f, dx)); vs.append(a)
        Image.fromarray(a).save(OUT/f'praia{i+1}_verdadeira.png'); Image.fromarray(b).convert('RGBA').save(OUT/f'praia{i+1}_falsa.png')
