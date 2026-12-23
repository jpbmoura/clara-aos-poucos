"""10. O Ateliê, 1945: um cômodo só em três telas vizinhas, de noite. À esquerda a janela de O Colo; no meio Inês, de costas; à direita o que ela pinta e o lugar da modelo."""
from motor import *
import baile, colo
from baile import g,folha,carimba,ROSTOS
from colo import aro,mistura
from escola import cabelo
T=3*W; PISO=492; JX=812; IX,PY,K=2176,612,1.2                     # janela e Inês
CX,CY,CL,CA=2516,292,344,392                                      # tela do cavalete: centro, largura, altura
BX,RX,RY=3150,3150,196; LX,TX=2812,1424                           # cadeirinha, retrato, lâmpada do teto e lampião da mesa
desloca=lambda s:[g(JX-colo.JX,0,s)]
# ---------- cômodo
def madeirame():
    s=[re(0,0,T,40,'ferr'),re(0,0,T,8,'terra'),re(0,34,T,8,'ameixa')]
    for x in range(180,T,384): s+= [re(x-17,0,34,58,'terra'),re(x-17,0,8,58,'lar'),re(x+9,0,8,58,'ferr'),re(x-17,54,34,6,'ameixa'),re(x-6,20,5,5,'preto')]
    for x in(1180,2936): s+= [re(x-20,40,40,PISO-40,'terra'),re(x-20,40,9,PISO-40,'lar'),re(x+10,40,10,PISO-40,'ferr'),re(x-26,PISO-26,52,26,'ferr'),ln(f'M{x-20} 128 L{x-88} 42 M{x+20} 128 L{x+88} 42','terra',17),ln(f'M{x-22} 136 L{x-98} 42 M{x+22} 136 L{x+98} 42','ameixa',4)]+[ln(f'M{x+a} {y} q3 20 -1 {h}','ferr',3.7) for a,y,h in((-4,170,60),(3,270,84),(-6,390,50))]
    s+= [re(0,PISO-24,T,24,'ferr'),re(0,PISO-24,T,5,'terra'),re(0,PISO-5,T,5,'ameixa')]
    return s
def reboco():
    R=random.Random(11); s=[]
    for x,y in((60,120),(1040,420),(1930,110),(2250,400),(2830,430),(3390,150)): s+= [re(x-24+a,y+j*9-3,n*20+8,14,'cin2') for j,(a,n) in enumerate(((14,2),(0,4),(8,3)))]+[re(x-20+a+k*20,y+j*9,17,6,('ferr','terra')[(k*2+j)%3==0]) for j,(a,n) in enumerate(((14,2),(0,4),(8,3))) for k in range(n)]
    return s+[ln(f'M{x} {y} l{a} {b} l{c} {d}','cin2',3.7) for x,y,a,b,c,d in((420,60,12,40,-14,30),(1096,60,-10,34,12,30),(1890,300,14,30,-8,34),(3330,60,-12,44,16,24),(2980,60,10,30,-12,30))]
def lua(): return desloca([t for t in colo.noite() if '<ellipse' in t])       # pista: a mesma lua de O Colo
def noite(): return desloca([t for t in colo.noite() if '<ellipse' not in t])
def telas_viradas():
    """pista: três telas viradas para a parede, só o avesso à mostra"""
    s=[]
    for x,y,w,h,k in((48,562,196,272,0),(220,576,148,206,0),(346,592,190,150,0)):
        q=[re(5,-h+5,w,h,'ameixa'),re(0,-h,w,h,'palha'),re(0,-h,w,5,'papel2'),re(13,-h+13,w-26,h-26,'cr3'),re(13,-h+13,w-26,7,'cin'),re(13,-h+13,7,h-26,'cin'),re(w/2-7,-h+13,14,h-26,'palha'),re(w/2+3,-h+13,4,h-26,'palha2'),re(13,-h/2-7,w-26,14,'palha'),re(13,-h/2+3,w-26,4,'palha2'),re(w-5,-h,5,h,'palha2'),re(0,-5,w,5,'palha2')]
        q+= [poly(f'M{a} {b} L{a+c*22} {b} L{a} {b+d*22}Z','palha2') for a,b,c,d in((13,-h+13,1,1),(w-13,-h+13,-1,1),(13,-13,1,-1),(w-13,-13,-1,-1))]+[re(u,-h+4,4,4,'cin2') for u in range(20,int(w)-12,26)]+[re(u,-8,4,4,'cin2') for u in range(20,int(w)-12,26)]
        s+= [el(x+w/2,y+3,w*.56,7,'ameixa'),g(x,y,q)]
    return s
def miudezas_janela():
    x=1052; s=[el(x+4,592,60,9,'ameixa'),poly(f'M{x-44} 530 L{x+48} 530 L{x+40} 592 L{x-36} 592Z','cin'),poly(f'M{x+16} 530 L{x+48} 530 L{x+40} 592 L{x+14} 592Z','cin2'),el(x+2,530,46,9,'cin2'),el(x+2,531,38,6,'te2'),ln(f'M{x-42} 528 Q{x+2} 470 {x+46} 528','cin2',4)]        # balde
    s+= [poly(f'M{x-64} 520 Q{x-30} 508 {x-16} 526 L{x-22} 574 L{x-44} 566 L{x-60} 580Z','cr2'),re(x-50,532,12,8,'te'),re(x-34,548,10,8,'lar')]          # pano sujo de tinta
    return s
# ---------- mesa de tintas
def prateleira():
    s=[re(1246,232,470,11,'palha'),re(1246,241,470,5,'palha2')]+[poly(f'M{x} 246 L{x+26} 246 L{x} 280Z','palha2') for x in(1280,1660)]
    for x,w,h,c,d,t in((1264,30,56,'te2','tp',0),(1302,24,74,'gr3','gr4',1),(1334,36,44,'cr2','cr3',0),(1380,22,66,'terra','ferr',1)): s+= [re(x,232-h,w,h,c),re(x+w-8,232-h,8,h,d),re(x+4,232-h+6,4,h-14,'cr')]+([re(x+w/2-5,232-h-14,10,14,c),re(x+w/2-6,232-h-20,12,7,'palha')] if t else [re(x-3,232-h-6,w+6,8,'palha')])
    s+= [re(1428,176,13,56,'uva'),re(1443,166,16,66,'tp'),re(1461,182,12,50,'lar'),re(1475,172,14,60,'cin2')]+[re(x,186,w,4,'am') for x,w in((1428,13),(1443,16),(1475,14))]
    x=1548; s+= [poly(f'M{x-24} 232 L{x-18} 184 L{x+18} 184 L{x+24} 232Z','cr2'),poly(f'M{x+6} 184 L{x+18} 184 L{x+24} 232 L{x+8} 232Z','cr3')]+[ln(f'M{x} 186 Q{x+a*.4:.0f} 150 {x+a} {b}','gr4',4) for a,b in((-34,130),(-12,112),(10,108),(32,126))]+[el(x+a,b,10,9,c) for a,b,c in((-34,126,'pes'),(-12,108,'lar'),(10,104,'pes'),(32,122,'lar'))]      # flores secas
    return s+[el(1636,204,22,26,'cr2'),el(1642,208,15,21,'cr3'),re(1626,226,24,6,'cr3'),el(1684,216,18,16,'lar'),el(1679,211,7,6,'pes')]
def estudos():
    """folhas presas na parede: flores e uma mão"""
    s=[]
    for x,y,w,h in((1756,120,76,96),(1846,146,66,78),(1772,232,84,62)): s+= [re(x+4,y+4,w,h,'ameixa'),re(x,y,w,h,'cr2'),re(x,y,w,5,'cr'),re(x+w/2-3,y-3,7,7,'te')]
    s+= [ln('M1794 200 Q1788 170 1794 150 M1794 186 Q1810 176 1816 166','cin2',4),el(1794,146,12,11,'pes'),el(1794,146,5,5,'am'),el(1818,162,7,6,'pes'),ln('M1864 208 L1864 184 Q1860 170 1868 166 M1872 184 L1874 160 M1882 184 L1886 164 M1890 190 L1896 174 M1864 208 L1888 208 L1892 190','cin2',3.7),ln('M1784 276 Q1800 250 1814 270 Q1830 288 1846 256','cin2',4)]
    return s
def mesa():
    s=[el(1530,594,300,7,'ameixa')]+[t for x in(1250,1794) for t in(re(x,404,20,186,'terra'),re(x+13,404,7,186,'ferr'))]+[re(1262,520,540,10,'ferr')]
    s+= [re(1300,478,96,44,'palha2'),re(1300,478,96,5,'palha')]+[t for k in range(3) for t in(el(1316+k*30,478,13,13,('cr2','cr3','cr2')[k]),el(1316+k*30,478,6,6,'cin2'))]+[re(1560,470,150,50,'lar'),re(1560,470,150,6,'pes'),re(1690,470,20,50,'terra'),re(1626,488,18,12,'am')]            # rolos e caixa
    s+= [re(1228,390,604,18,'palha'),re(1228,390,604,5,'papel2'),re(1228,406,604,8,'palha2'),re(1240,414,580,20,'terra'),re(1486,414,100,20,'ferr'),el(1536,424,5,5,'am')]
    # pote de pincéis
    s+= [ln(f'M{1286+a*.3:.0f} 352 L{1286+a} {b}',c,4.4) for a,b,c in((-26,282,'palha'),(-12,262,'lar'),(2,270,'palha2'),(16,256,'palha'),(30,284,'lar'))]+[poly(f'M{1286+a-5} {b} L{1286+a+5} {b} L{1286+a+2} {b-18} L{1286+a-1} {b-20}Z',c) for a,b,c in((-26,284,'te2'),(-12,264,'ferr'),(2,272,'am'),(16,258,'cr'),(30,286,'tp'))]+[re(1262,340,48,50,'cr3'),re(1262,340,10,50,'cr'),re(1298,340,12,50,'cin'),re(1262,358,48,8,'te2')]
    # lampião
    s+= [el(TX,386,34,7,'palha2'),poly(f'M{TX-26} 384 Q{TX-30} 356 {TX-10} 350 L{TX+10} 350 Q{TX+30} 356 {TX+26} 384Z','am'),poly(f'M{TX+8} 350 L{TX+10} 350 Q{TX+30} 356 {TX+26} 384 L{TX+12} 384Z','palha2'),re(TX-14,342,28,9,'palha2'),poly(f'M{TX-13} 342 Q{TX-30} 310 {TX-11} 284 L{TX-9} 262 L{TX+9} 262 L{TX+11} 284 Q{TX+30} 310 {TX+13} 342Z','luz'),el(TX,314,8,18,'cr'),el(TX,320,5,10,'am')]
    # potes de tinta abertos, nas cores dos quadros
    for k,(x,c) in enumerate(((1480,'am'),(1516,'cr2'),(1552,'te2'),(1588,'lar'),(1624,'gr3'))): y=390-(k%2)*3; s+= [re(x-15,y-28,30,30,'cr3'),re(x-15,y-28,7,30,'cr2'),el(x,y-29,15,5,'cin2'),el(x,y-29,11,4,c),re(x-13,y-18,26,8,c),re(x+5,y-24,5,10,c)]
    # paleta e bisnagas
    s+= [poly('M1650 386 Q1646 344 1690 336 Q1740 334 1738 366 Q1736 388 1704 386 Q1690 374 1682 386Z','lar'),poly('M1650 386 Q1646 344 1690 336 Q1704 334 1714 338 Q1664 346 1662 386Z','pes'),el(1720,370,6,6,'terra')]+[el(x,y,7,5,c) for x,y,c in((1668,366,'te'),(1678,352,'cr'),(1696,346,'am'),(1714,348,'uva'),(1692,364,'gr3'))]
    return s
def carretel():                                                   # pista: carretel ainda lacrado, com cinta e selo
    x,y=1784,390; return [el(x,y-1,24,5,'ameixa'),re(x-22,y-10,44,9,'papel2'),re(x-22,y-56,44,9,'papel2'),re(x-16,y-48,32,38,'te'),re(x+8,y-48,8,38,'te2')]+[re(x-16,y-44+k*7,32,2.6,'te2') for k in range(5)]+[re(x-18,y-38,36,17,'cr'),re(x-18,y-24,36,3.7,'cr3'),el(x,y-30,8,8,'am'),re(x-22,y-58,44,3.7,'luz')]
# ---------- Inês, de costas
def ines():
    s=[el(4,4,72,11,'ameixa'),ln('M-16 -80 L-18 -14','cr3',14),ln('M18 -80 L20 -14','cin',14),el(-18,-8,18,10,'preto'),el(21,-8,18,10,'preto')]
    s+= [poly('M-30 -236 L30 -236 L58 -62 Q0 -46 -58 -62Z','vinho'),poly('M10 -236 L30 -236 L58 -62 Q40 -54 24 -52Z','ameixa'),ln('M-16 -220 L-30 -58 M2 -214 L0 -52','ameixa',4)]
    s+= [ln('M-32 -300 L-54 -248 L-44 -206','vinho',20),el(-42,-196,10,10,'p2'),poly('M-66 -214 Q-24 -226 -22 -190 Q-30 -160 -62 -166 Q-84 -176 -80 -200Z','lar'),el(-34,-194,6,6,'terra')]+[el(a,b,5,4.5,c) for a,b,c in((-68,-198,'te'),(-58,-208,'cr'),(-46,-176,'am'),(-64,-180,'uva'))]                                              # paleta na mão esquerda
    s+= [poly('M-24 -320 Q-44 -312 -42 -280 L-34 -230 L34 -230 L42 -280 Q44 -312 24 -320Z','vinho'),poly('M12 -320 L24 -320 Q44 -312 42 -280 L34 -230 L16 -230Z','ameixa'),re(-9,-338,18,24,'p3'),poly('M-22 -322 Q0 -310 22 -322 L16 -330 L-16 -330Z','cr2')]
    s+= [ln('M-22 -316 L20 -236 M22 -316 L-20 -236','cr2',7),re(-34,-238,68,9,'cr2'),poly('M0 -234 L-24 -248 L-26 -222Z','cr'),poly('M0 -234 L24 -248 L26 -222Z','cr3'),poly('M-4 -230 L-16 -176 L-6 -180 L2 -230Z','cr'),poly('M2 -230 L12 -170 L20 -178 L8 -230Z','cr3'),poly('M-34 -230 L-30 -230 L-52 -80 L-57 -64Z','cr2'),poly('M34 -230 L30 -230 L52 -80 L57 -64Z','cr3')]          # avental amarrado atrás
    s+= [ln('M30 -300 L74 -250','vinho',21),ln('M26 -290 L68 -243','ameixa',7),ln('M74 -250 L122 -302','vinho',17),ln('M118 -298 L126 -307','cr2',18),ln('M126 -308 L136 -318','p2',12),el(140,-322,11,10,'p1')]
    s+= [poly('M8 -404 Q36 -402 38 -382 L46 -368 L38 -362 Q38 -344 20 -338 L4 -344Z','p1'),poly('M8 -404 Q22 -396 24 -372 Q24 -350 14 -340 L4 -344Z','p2'),re(33,-382,4,7,'ameixa'),el(-3,-374,31,38,'cin2'),poly('M2 -411 Q26 -406 28 -386 Q18 -384 19 -368 Q22 -350 8 -338 Q14 -370 2 -411Z','ameixa'),el(17,-366,6,9,'p2'),el(-6,-414,19,16,'cin2'),el(-1,-412,12,12,'ameixa'),el(-12,-419,8,6,'cin'),ln('M-20 -352 Q-26 -378 -12 -402 M-6 -344 Q-10 -374 -2 -400','cin',4)]
    return [g(IX,PY,s,K)]
def pincel(): x,y=IX+140*K,PY-322*K; return [ln(f'M{x-20} {y+6} L{x+44} {y-10}','palha2',6),ln(f'M{x-20} {y+4} L{x+44} {y-12}','palha',3),ln(f'M{x+44} {y-10} L{x+58} {y-14}','cr3',8),poly(f'M{x+56} {y-20} L{x+58} {y-7} L{x+82} {y-19}Z','te2'),el(x-1,y,11,9,'p1')]
# ---------- cavalete
def cavalete():
    a,b,t,p=CX-CL/2,CX+CL/2,CY-CA/2,CY+CA/2; s=[el(CX,600,196,11,'ameixa'),ln(f'M{CX} 74 L{CX+30} 560','ferr',14),ln(f'M{CX-56} 84 L{CX-146} 598','terra',17),ln(f'M{CX+56} 84 L{CX+146} 598','ferr',17),ln(f'M{CX-61} 84 L{CX-151} 598','lar',4),re(CX-70,96,140,14,'terra'),re(CX-26,74,52,34,'terra'),re(CX-26,74,52,6,'lar'),el(CX,92,6,6,'am')]
    return s+[re(CX-128,540,256,12,'ferr'),re(a-16,p,CL+32,18,'terra'),re(a-16,p,CL+32,5,'lar'),re(a-16,p+16,CL+32,5,'ameixa')]
def tela():
    a,b,t,p=CX-CL/2,CX+CL/2,CY-CA/2,CY+CA/2; return [re(a+5,t+5,CL,CA,'ameixa'),re(a,t,CL,CA,'cr'),re(b-7,t,7,CA,'cr3'),re(a,p-6,CL,6,'cr3')]
SK=.8; SX,SY=CX,CY+CA/2+66                                       # o esboço de O Colo dentro da tela
esboco=lambda s:[g(SX-colo.PX*SK,SY-colo.PY*SK,s,SK)]
def poltrona_carvao():
    """a poltrona ainda é só carvão"""
    k=SK*colo.K; q=lambda d,w=5:ln(d,'cin',w/k)
    s=[q('M-112 -170 Q-128 -330 -106 -400 Q-84 -446 0 -448 Q84 -446 106 -400 Q128 -330 112 -170'),q('M-110 -392 Q-146 -376 -140 -300 L-134 -262 M110 -392 Q146 -376 140 -300 L134 -262'),q('M-104 -238 Q-106 -264 -134 -264 Q-164 -262 -162 -236 L-156 -28 L156 -28 L162 -236 Q164 -262 134 -264 Q106 -264 104 -238 L108 -60'),q('M-104 -238 L-108 -60 M-122 -136 L-74 -128 M78 -128 L122 -136 M-108 -60 L108 -60',4),q('M-140 -28 L-134 0 M140 -28 L134 0')]
    return [g(SX,SY,s,k)]
def clara_pintada(): ROSTOS.clear(); return esboco(colo.clara()+colo.bebe())
def fita_pintada(): return [laco(SX+20*colo.K*SK,SY-424*colo.K*SK,.62,14)]
def pano():
    a,b,t,p=CX-CL/2-20,CX+CL/2+20,CY-CA/2-18,CY+CA/2+64
    s=[poly(f'M{a+14} {t+14} Q{CX} {t-14} {b-14} {t+14} L{b+4} {p-40} Q{b-30} {p+6} {b-66} {p-24} Q{CX+50} {p+24} {CX} {p-14} Q{CX-60} {p+26} {CX-100} {p-18} Q{a+20} {p+16} {a-6} {p-36}Z','cr2'),poly(f'M{b-64} {t+4} L{b-14} {t+14} L{b+4} {p-40} Q{b-30} {p+6} {b-66} {p-24} Q{b-40} 300 {b-64} {t+4}Z','cr3')]
    s+= [ln(f'M{CX+u} {t+10} Q{CX+u*1.2+v} {CY} {CX+u*1.15} {p-28}',c,w) for u,v,c,w in((-130,10,'cr3',9),(-84,-14,'cr3',12),(-30,16,'cr3',9),(26,-12,'cr3',13),(74,10,'cin',9),(118,-8,'cin',8),(-108,6,'cr',8),(-56,-8,'cr',9),(0,8,'cr',8),(50,-6,'cr',7))]+[ln(f'M{a+16} {t+18} Q{CX} {t-8} {b-16} {t+18}','cr',6)]
    return s
# ---------- o lugar da modelo
def cadeirinha():
    """cadeira de criança, vazia"""
    x,y=BX,590; s=[el(x+4,y+6,82,10,'ameixa')]+[re(x+a,y-196,11,120,'palha') for a in(-52,41)]+[re(x+a+7,y-196,4,120,'palha2') for a in(-52,41)]+[el(x+a+5,y-200,8,8,'papel2') for a in(-52,41)]
    s+= [re(x-44,y-184,88,16,'palha'),re(x-44,y-184,88,5,'papel2'),re(x-44,y-132,88,12,'palha'),re(x-44,y-122,88,4,'palha2')]+[re(x+a,y-168,6,38,'palha2') for a in(-26,-3,20)]
    s+= [poly(f'M{x-50} {y-92} L{x+50} {y-92} L{x+64} {y-66} L{x-64} {y-66}Z','luz')]+[ln(f'M{x-50+k*12} {y-90} L{x-62+k*15} {y-68}','palha',3) for k in range(1,9)]+[ln(f'M{x-55} {y-83} L{x+55} {y-83} M{x-60} {y-75} L{x+60} {y-75}','palha',3),re(x-66,y-68,132,9,'palha'),re(x-66,y-60,132,4,'palha2')]
    return s+[re(x+a,y-58,11,60,'palha') for a in(-60,49)]+[re(x+a+7,y-58,4,60,'palha2') for a in(-60,49)]+[re(x-48,y-32,96,7,'palha2')]+[re(x+a,y-58,8,46,'ferr') for a in(-42,34)]
def fita_na_cadeira(): x,y=BX+46,590-182; return [ln(f'M{x-2} {y+4} Q{x-14} {y+34} {x-6} {y+66}','fita',7) if 'fita' in P else '',laco(x,y,.8,10)]
def retrato():
    """retrato pequeno da menina, com a tarja preta do luto"""
    x,y=RX,RY; s=[ln(f'M{x} {y-92} L{x-24} {y-64} M{x} {y-92} L{x+24} {y-64}','ferr',3.7),el(x,y-94,5,5,'preto'),re(x-52,y-64,112,136,'ameixa'),re(x-56,y-68,112,136,'palha2'),re(x-56,y-68,112,6,'am'),re(x-56,y-68,6,136,'am'),re(x-46,y-58,92,116,'am'),re(x-42,y-54,84,108,'luz')]
    s+= [poly(f'M{x-36} {y+54} Q{x-34} {y+30} {x-12} {y+26} L{x+12} {y+26} Q{x+34} {y+30} {x+36} {y+54}Z','te'),poly(f'M{x+12} {y+26} Q{x+34} {y+30} {x+36} {y+54} L{x+14} {y+54}Z','te2'),re(x-6,y+14,12,16,'p3'),poly(f'M{x-14} {y+26} L{x} {y+38} L{x+14} {y+26} L{x+8} {y+22} L{x-8} {y+22}Z','cr')]
    s+= [poly(f'M{x-28} {y+22} Q{x-34} {y-40} {x} {y-42} Q{x+34} {y-40} {x+28} {y+22} L{x+16} {y+20} L{x-16} {y+20}Z','ferr'),el(x,y-4,21,24,'p1'),poly(f'M{x-23} {y-8} Q{x-24} {y-32} {x} {y-34} Q{x+24} {y-32} {x+23} {y-8} L{x+20} {y-15} L{x-20} {y-15}Z','ferr'),ln(f'M{x-16} {y-28} Q{x-6} {y-34} {x+4} {y-33}','terra',4)]
    return s
def fita_retrato(): return [laco(RX+14,RY-38,.42,12)]
def tarja(): x,y=RX,RY; return [poly(f'M{x-60} {y+14} L{x+2} {y+76} L{x+36} {y+76} L{x-60} {y-20}Z','preto'),poly(f'M{x-60} {y-12} L{x+28} {y+76} L{x+36} {y+76} L{x-60} {y-20}Z','cin2')]
def lampada():
    x=LX; return [re(x-2,0,4,60,'preto'),re(x-7,54,14,14,'palha2'),poly(f'M{x-14} 66 L{x+14} 66 L{x+52} 96 L{x-52} 96Z','tp'),poly(f'M{x-14} 66 L{x-4} 66 L{x-22} 96 L{x-52} 96Z','te2'),re(x-54,94,108,6,'am'),el(x,102,16,12,'luz'),el(x,101,10,8,'cr')]
def respingos():
    R=random.Random(7); return [el(round(x),round(y),R.uniform(5,13),R.uniform(3,5),R.choice(['te2','am','cr2','lar','uva','gr3','te'])) for x,y in [(R.gauss(2320,300),R.uniform(520,642)) for _ in range(54)]]+[re(R.randint(1300,3100)//4*4,R.randint(500,644)//4*4,4,4,R.choice(['cr2','te','am','pes'])) for _ in range(50)]
C=[('parede',lambda:[]),('reboco',reboco),('madeirame',madeirame),('vão da janela',lambda:desloca(colo.janela())),('noite',noite),('pista: a lua de O Colo',lua),('caixilho',lambda:desloca(colo.caixilho())),('assoalho',lambda:[re(0,PISO,T,170,'ferr')]),('respingos de tinta',respingos),('cortinas',lambda:desloca(colo.cortina())),('pista: três telas viradas',telas_viradas),('balde e pano',miudezas_janela),
 ('prateleira',prateleira),('estudos na parede',estudos),('mesa de tintas',mesa),('pista: carretel lacrado',carretel),('lâmpada',lampada),('cavalete',cavalete),('tela',tela),('poltrona em carvão',poltrona_carvao),('Clara, ainda em esboço',clara_pintada),('fita pintada',fita_pintada),('retrato',retrato),('fita do retrato',fita_retrato),('tarja de luto',tarja),('cadeirinha',cadeirinha),('fita na cadeirinha',fita_na_cadeira),('Inês de costas',ines),('pincel',pincel)]
nomes=[n for n,_ in C]; baile.nomes=nomes; cor=baile.cor
NO=[0,5,79,47]; SO=('pista: a lua de O Colo','pista: três telas viradas','pista: carretel lacrado','poltrona em carvão','Clara, ainda em esboço','fita pintada','retrato','fita do retrato','tarja de luto','cadeirinha','fita na cadeirinha')
def pinta(L,i):
    dx=i*W; y,x=np.mgrid[0:162,0:288]; X=x*4+dx; Y=y*4; b=BAY[y%4,x%4]; e=lambda x0,y0,a,c,f=1:np.clip(1-np.hypot((X-x0)/a,(Y-y0)/c),0,1)*f; I=lambda n:nomes.index(n)
    lu=e(JX,300,820,600,2.8)+.45; lamp=e(TX,310,520,400,3.0)+e(LX+10,250,640,470,3.9)+e(IX+20,300,430,460,1.7); r=np.random.RandomState(3).uniform(-.25,.25,(20,60))[(Y//40).astype(int)%20,((X+(Y//40)*37)//88).astype(int)%60]
    L[0]=mistura((degrade(.35+lu+r+(.5-b)*.35,('ameixa','tpp','tp','te2','ceu1')),lu*.55+.2),(degrade(.55+lamp+r+(.5-b)*.35,('vinho','ferr','palha2','palha','papel2','luz')),lamp),b)
    k=I('vão da janela'); ceu=degrade(.5+e(JX+52,178,190,190,2.9)+Y/520+(.5-b)*.3,('ameixa','tpp','tp','te2','ceu1')); L[k]=np.where(L[k]==N().index('tp'),ceu,L[k])
    m=np.array([0,12,28,48,74,106,160]); fy=Y-PISO; t=np.clip(np.searchsorted(m,fy,'right')-1,0,5); lg=170+t*44; u=X+t*151; R=np.random.RandomState(9).uniform(-.35,.35,(6,60))[t,(u//lg).astype(int)%60]; junta=((fy-m[t]<4)&(fy>3))|((u%lg<4)&(fy>11))
    q=X-(JX-(fy-10)*1.15); vao=(fy>14)&(fy<148)&(np.abs(q)<166+fy*.5); cruz=(np.abs(q)<8)|(np.abs(np.abs(q)-(88+fy*.25))<5)|(np.abs(fy-62)<5)
    fr=.95+R+e(JX,560,760,170,.9)+np.where(vao&~cruz,2.0,0)-junta*.8; qt=e(TX+60,570,520,130,2.0)+e(LX,590,640,150,3.6)+e(IX+60,590,420,120,1.5)
    ch=mistura((degrade(fr+(.5-b)*.4,('ameixa','tpp','tp','te2','ceu1','cr2')),fr*.5+.15),(degrade(.7+qt+R-junta*.8+(.5-b)*.4,('vinho','ferr','terra','lar','pes')),qt),b); k=I('assoalho'); L[k]=np.where(L[k]>=0,ch,L[k])
    # Clara mal foi pintada: some no branco da tela de baixo para cima
    fora=(X<CX-CL/2)|(X>=CX+CL/2-8)|(Y<CY-CA/2)|(Y>=CY+CA/2-8)
    for n in('poltrona em carvão','Clara, ainda em esboço'): L[I(n)]=np.where(fora,-1,L[I(n)])
    k=I('Clara, ainda em esboço'); L[k]=np.where((L[k]==N().index('cr'))&(Y<SY-250),N().index('cr3'),L[k]); dens=np.clip((SY-90-Y)/190,.0,1)*.98+.04; L[k]=np.where((L[k]>=0)&(b>dens),-1,L[k])
def carimbos(L,dx):
    f=lambda c,m,x,y: carimbo(L[nomes.index(c)],m,int(x-dx)//4,int(y)//4,cor)
    if dx==2*W:
        x,y=SX-6*colo.K*SK,SY-374*colo.K*SK; c='Clara, ainda em esboço'; colo.rosto_clara(L[nomes.index(c)],int(x-dx)//4,int(y)//4)
        x,y=SX-57*colo.K*SK,SY-245*colo.K*SK; f(c,['aa.aa'],x-12,y); f(c,['v'],x-4,y+12); f(c,['r...r'],x-12,y+8)
        x,y=RX,RY; f('retrato',['wa..wa','aa..aa'],x-12,y-6); f('retrato',['p'],x-1,y+3); f('retrato',['r....r'],x-13,y+6); f('retrato',['vv'],x-4,y+12)
if __name__=='__main__':
    for i in range(3):
        dx=i*W; L=raster([f() for _,f in C]+[pano()],dx); sem=L.pop(); pinta(L,i); carimbos(L,dx); tr={}
        if i==2: k='tela'; tr={k:np.where(sem>=0,sem,L[nomes.index(k)])}
        v,f=exporta(f'atelie{i+1}',1945,nomes,L,SO,NO if i==2 else None,trocas=tr)
