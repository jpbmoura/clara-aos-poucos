"""5. O Quintal, 1926: um quintal só em três telas vizinhas (0-1152, 1152-2304 e 2304-3456)."""
from motor import *
T=3*W
def g(x,y,s,kx=1,ky=None,rot=0): return f'<g transform="translate({x} {y}) rotate({rot}) scale({kx} {ky or abs(kx)})">'+''.join(s)+'</g>'
def folha(x,y,rx,ry,c,a): return el(f'{x:.0f}',f'{y:.0f}',f'{rx:.0f}',f'{ry:.0f}',c,f'transform="rotate({a:.0f} {x:.0f} {y:.0f})"')
SOL=1700                                                          # x do sol, na segunda tela
# ---------- longe
def nuvens():
    s=[]
    for x,y,k in((620,96,1),(980,54,.7),(1330,120,.9),(2080,84,1.1),(2350,84,.7)):
        s+= [el(x,y+3*k,96*k,15*k,'cr3'),el(x,y,92*k,14*k,'cr2'),el(x-34*k,y-14*k,40*k,20*k,'cr2'),el(x+26*k,y-18*k,48*k,24*k,'cr2'),el(x-28*k,y-18*k,34*k,16*k,'cr'),el(x+32*k,y-24*k,42*k,18*k,'cr'),el(x+6*k,y-6*k,80*k,11*k,'cr'),re(x-130*k,y+14*k,70*k,4,'cr2'),re(x+70*k,y+12*k,64*k,4,'cr')]
    for x,y,w in((500,170,90),(860,140,120),(1180,60,130),(1500,70,100),(1900,150,110),(2230,150,90)): s+= [re(x,y,w,4,'cr'),re(x+20,y+8,w*.5,4,'cr2')]
    return s
def serra():
    s=[el(SOL,214,88,88,'luz'),el(SOL,214,68,68,'cr')]
    s+= [poly(f'M0 330 L0 238 Q160 196 360 232 Q560 190 760 226 Q980 186 1180 232 Q1400 262 1600 250 Q1820 216 2040 236 Q2260 190 2480 228 Q2700 196 2920 232 Q3200 206 {T} 236 L{T} 330Z','ceu1'),poly(f'M0 360 L0 276 Q240 236 480 268 Q760 232 1000 270 Q1240 292 1500 284 Q1780 262 2020 276 Q2300 240 2560 274 Q2840 246 3100 276 L{T} 262 L{T} 360Z','grama')]
    s+= [poly('M420 300 Q600 262 800 290 L820 340 L400 340Z','palha'),poly('M1880 300 Q2080 268 2260 292 L2280 340 L1860 340Z','palha'),poly('M2440 300 Q2600 266 2740 296 L2740 340 L2430 340Z','gr2')]       # roças
    s+= [ln(f'M{a} {b} q60 -14 120 -4','palha2',4) for a,b in((470,296),(610,288),(500,310),(650,302),(1930,300),(2070,292),(1960,314),(2110,306))]
    R=random.Random(8)
    for i in range(70):
        x=R.uniform(440,3440); y=282+R.uniform(-8,16); k=R.uniform(.7,1.2)
        if abs(x-SOL)<110: continue
        s+= [el(round(x),round(y),round(17*k),round(13*k),'gr2'),el(round(x-5),round(y-5),round(9*k),round(6*k),'verd'),el(round(x+6),round(y+5),round(10*k),round(6*k),'gr3')]
    for x,y,w,h,t in((1240,262,28,24,'terra'),(1276,256,24,30,'ferr'),(1310,264,30,24,'terra'),(1960,258,28,24,'ferr'),(2000,262,24,20,'terra')): s+= [re(x,y,w,h,'cr2'),re(x+w-8,y,8,h,'cr3'),poly(f'M{x-5} {y+1} L{x+w/2} {y-14} L{x+w+5} {y+1}Z',t),re(x+5,y+8,5,6,'uva')]
    s+= [re(1346,212,20,70,'cr2'),re(1359,212,7,70,'cr3'),poly('M1341 214 L1356 180 L1371 214Z','ferr'),re(1352,224,7,10,'uva'),re(1354,170,4,12,'vinho')]
    # moinho de vento
    x,y=2436,206; s+= [ln(f'M{x-20} 300 L{x-4} {y} M{x+20} 300 L{x+4} {y} M{x-16} 276 L{x+13} 252 M{x+16} 276 L{x-13} 252 M{x-10} 236 L{x+8} 222','cin2',4)]+[ln(f'M{x} {y} L{x+26*math.cos(a):.0f} {y+26*math.sin(a):.0f}','cr2',6) for a in [k*math.pi/4+.2 for k in range(8)]]+[el(x,y,6,6,'terra'),poly(f'M{x+8} {y-4} L{x+38} {y-12} L{x+38} {y+10} L{x+8} {y+3}Z','terra')]
    return s
def cerca():
    s=[re(0,342,T,9,'cr3'),re(0,384,T,9,'cr3')]; R=random.Random(3)
    for x in range(430,T,44):
        h=R.choice([0,0,2,-2,4]); s+= [poly(f'M{x} 408 L{x} {328+h} L{x+11} {312+h} L{x+22} {328+h} L{x+22} 408Z','cr2'),re(x,328+h,6,80,'cr'),re(x+17,328+h,5,80,'cr3'),re(x+9,344,4,4,'cin'),re(x+9,386,4,4,'cin')]
        if R.random()<.4: s.append(re(x+7,R.randint(354,372),4,12,'cr3'))
    return s
def canteiro():
    """girassóis, malva-rosa e trepadeira encostados na cerca"""
    R=random.Random(6); s=[]
    for x in(1190,1236,1290,1338,1392,2010,2060): 
        h=R.uniform(120,176); y=414; s+= [ln(f'M{x} {y} Q{x+6} {y-h*.5:.0f} {x} {y-h:.0f}','gr3',6)]+[folha(x+d*17,y-h*f,17,8,('gr2','verd')[d>0],d*-24) for d,f in((1,.3),(-1,.42),(1,.58),(-1,.72))]
        s+= [folha(x+19*math.cos(a),y-h+19*math.sin(a),10,6,('am','papel2')[k%2],math.degrees(a)) for k,a in enumerate([k*.628 for k in range(10)])]+[el(x,f'{y-h:.0f}',12,12,'ferr'),el(x-3,f'{y-h-3:.0f}',6,5,'terra')]
    for x in range(440,T,30):
        if 560<x<1100 or R.random()<.35: continue
        k=R.uniform(.7,1.25); y=412; s+= [el(x,y-10*k,20*k,15*k,'gr3'),el(x-5,y-15*k,14*k,10*k,'gr2'),el(x-8,y-20*k,8*k,5*k,'verd')]
        if R.random()<.7: s+= [el(round(x+R.uniform(-14,14)),round(y-R.uniform(6,24)),5,5,R.choice(['pes','cr','ros','am'])) for _ in range(3)]
    return s
# ---------- primeira tela
def casa():
    s=[poly('M-10 180 L404 180 L404 456 L-10 456Z','ceu1'),re(330,180,74,276,'te'),re(-10,424,414,34,'cr3'),re(-10,424,414,5,'cr2')]
    R=random.Random(2)
    for i in range(26): s.append(re(R.randint(0,80)*4,R.randint(52,104)*4,R.choice([8,12,20]),4,R.choice(['ceu2','ceu2','te'])))      # caiação gasta
    s+= [re(k,430+j*12,22,4,'cin') for j in range(2) for k in range(6+j*20,400,44)]
    # telhado de telhas em fileiras
    s+= [poly('M-10 40 L330 40 L440 188 L-10 188Z','ferr'),poly('M330 40 L440 188 L404 188 L300 40Z','vinho')]
    for j in range(8): y=44+j*18; s+= [el(x+(j%2)*13,y+8,11,9,('terra','ferr','lar')[(x//26*7+j*3)%5%3]) for x in range(0,int(322+j*13),26)]+[ln(f'M-10 {y+17} L{338+j*13} {y+17}','vinho',3.7)]
    s+= [re(-10,184,452,12,'cr2'),re(-10,192,452,5,'cr3'),re(226,0,48,74,'terra'),re(258,0,16,74,'vinho'),re(218,0,64,8,'cr3')]+[re(230+(j%2)*12,14+j*14,14,4,'ferr') for j in range(4)]
    # porta com degraus
    s+= [re(46,254,100,190,'cr'),re(56,264,80,180,'vinho'),re(62,270,68,170,'uva'),re(68,278,24,54,'luz'),re(100,278,24,54,'luz'),re(68,346,24,84,'vinho'),re(100,346,24,84,'vinho'),re(68,304,56,4,'cr'),re(78,278,4,54,'cr'),re(110,278,4,54,'cr'),el(124,366,5,5,'am'),re(30,440,132,12,'cr2'),re(18,452,156,14,'cr3'),re(18,452,156,4,'cr')]
    # janela com venezianas, cortina e jardineira
    s+= [re(214,250,112,112,'cr'),re(224,260,92,92,'vinho'),poly('M224 260 L262 260 Q256 320 224 340Z','cr2'),poly('M316 260 L278 260 Q284 320 316 340Z','cr2'),re(267,260,6,92,'cr'),re(224,302,92,5,'cr'),re(254,310,12,30,'am'),re(256,306,8,8,'luz')]
    for x in(178,326): s+= [re(x,250,38,112,'te2'),re(x,250,5,112,'te')]+[re(x+7,260+k*12,25,5,'tp') for k in range(8)]
    s+= [re(206,362,128,18,'terra'),re(206,374,128,6,'ferr')]
    for x in range(214,332,13): s+= [el(x,358,9,9,('gr2','gr3')[x%2]),el(x+(x%3)*2,350-(x%4)*2,5.5,5.5,('pes','cr','ros')[x%3])]
    # trepadeira na quina
    for i in range(80): t=R.random(); y=452-t*250; x=392+math.sin(t*9)*12+R.uniform(-14,14); s.append(folha(x,y,11,7,R.choice(['gr3','gr3','gr2','verd']),R.uniform(0,180)))
    for i in range(12): t=R.random(); s.append(el(round(392+math.sin(t*9)*12+R.uniform(-12,12)),round(452-t*250),5,5,'cr'))
    # banco com vaso
    return s+[re(222,418,96,9,'terra'),re(222,425,96,4,'ferr'),re(230,427,9,34,'ferr'),re(300,427,9,34,'ferr'),poly('M286 396 L312 396 L307 418 L291 418Z','lar'),el(299,390,17,11,'gr2'),el(294,385,8,6,'verd')]
def lencol(x,w,h,c,c2,y=252):
    s=[poly(f'M{x} {y} L{x+w} {y} Q{x+w+7} {y+h*.5} {x+w-2} {y+h} Q{x+w*.7} {y+h+11} {x+w*.45} {y+h-1} Q{x+w*.2} {y+h-9} {x+5} {y+h+5} Q{x-6} {y+h*.5} {x} {y}Z',c)]
    s+= [poly(f'M{x+w*f} {y} L{x+w*f+9} {y} Q{x+w*f+16} {y+h*.5} {x+w*f+6} {y+h-1} L{x+w*f-3} {y+h}Z',c2) for f in(.24,.52,.8)]
    return s+[re(x+k,y-9,5,15,'terra') for k in(5,w-10)]
def varal():
    s=[]
    for x in(486,1112): s+= [re(x-7,214,14,280,'palha2'),re(x-7,214,5,280,'palha'),re(x-34,222,68,11,'palha2'),re(x-34,222,68,4,'palha'),el(x,494,24,6,'gr3')]
    s.append(ln('M486 226 Q560 250 640 252 L960 252 Q1040 250 1112 226','cr3',4))
    s+= lencol(532,96,158,'cr','cr2',246)+lencol(1010,72,96,'luz','pes',246)
    # calça do pai
    return s+[poly('M912 252 L984 252 L994 396 L956 398 L948 300 L940 398 L902 396Z','cin'),poly('M966 252 L984 252 L994 396 L976 397Z','cin2'),re(912,252,72,8,'cin2'),ln('M924 268 L918 388','cr3',4),re(916,243,5,15,'terra'),re(974,243,5,15,'terra')]
def vestido(x,k):
    """vestido de menina, preso pelos ombros"""
    return g(x,252,[poly('M-24 0 L-9 0 Q0 9 9 0 L24 0 L42 34 L29 44 L22 34 L22 62 Q32 104 46 140 Q24 152 0 143 Q-24 150 -46 140 Q-32 104 -22 62 L-22 34 L-29 44 L-42 34Z','ros'),poly('M12 0 L24 0 L42 34 L29 44 L22 34 L22 62 Q32 104 46 140 Q34 147 22 147 Q16 80 12 0Z','ferr'),poly('M-13 0 Q0 24 13 0 L7 -1 Q0 9 -7 -1Z','cr'),re(-23,59,46,8,'cr'),poly('M-42 130 Q0 142 42 130 L46 140 Q24 152 0 143 Q-24 150 -46 140Z','cr'),ln('M-12 74 L-18 134 M8 74 L10 136','ferr',4/k),re(-22,-8,5,14,'terra'),re(17,-8,5,14,'terra')],k)
def vestidos(): return [vestido(706,1.12),vestido(828,.74)]        # pista
def terreiro():
    """bacia de lavar, cesto de roupa, galinhas e regador"""
    s=[el(640,520,92,13,'gr3'),poly('M566 456 L714 456 L700 520 L580 520Z','cin'),poly('M676 456 L714 456 L700 520 L668 520Z','cin2'),el(640,456,75,14,'cr3'),el(640,457,66,10,'te'),el(618,455,20,8,'cr'),el(642,452,16,9,'cr'),el(664,457,14,6,'cr2'),re(572,480,137,5,'cin2'),re(568,466,8,9,'cin2'),re(705,466,8,9,'ameixa')]
    s+= [poly('M664 404 L706 412 L694 464 L652 456Z','palha'),poly('M669 412 L700 418 L691 456 L660 450Z','cr3')]+[ln(f'M{668-k*2} {420+k*8} L{697-k*2} {426+k*8}','cin2',3.7) for k in range(4)]
    # cesto de roupa molhada
    s+= [el(880,528,76,11,'gr3'),poly('M816 474 L944 474 L930 528 L830 528Z','palha'),poly('M908 474 L944 474 L930 528 L902 528Z','palha2')]+[ln(f'M{819+j*3} {486+j*13} L{941-j*3} {486+j*13}','palha2',4) for j in range(3)]+[ln(f'M{x} 476 L{880+(x-880)*.84:.0f} 526','palha2',3.7) for x in range(830,940,16)]
    s+= [el(846,470,28,14,'cr'),el(884,464,34,18,'cr2'),el(922,470,22,12,'te'),el(874,458,16,7,'cr'),re(812,472,136,7,'palha'),ln('M866 470 Q876 456 900 466','cr3',4)]
    s+=galinha(300,560,1,'cr','cr3')+galinha(446,592,-1,'terra','ferr')+galinha(1040,574,-1,'cr2','cr3')
    for x,y,d in((232,592,1),(262,604,1),(356,600,-1),(1000,598,-1)): s+= [el(x,y+6,12,4,'gr3'),el(x,y,10,8,'am'),el(x+d*8,y-8,7,6,'am'),re(x+d*14-(2 if d>0 else 4),y-9,6,4,'lar'),re(x+d*9-2,y-11,4,4,'ameixa')]
    s+= [el(x,y,3,2,'am') for x,y in((330,586),(348,592),(374,588),(392,600),(322,602),(410,592))]     # milho
    # regador
    return s+[el(140,556,44,8,'gr3'),poly('M108 506 L162 506 L166 554 L104 554Z','te2'),poly('M146 506 L162 506 L166 554 L148 554Z','tp'),ln('M166 540 L200 504','te2',8),poly('M192 508 L206 492 L214 502 L202 514Z','tp'),ln('M112 506 Q134 470 158 506','tp',5),re(104,518,60,4,'te')]
def galinha(x,y,d,c,c2):
    p=lambda s:s
    return [el(x,y+2,38,6,'gr3'),ln(f'M{x-6} {y-20} L{x-6} {y} M{x+8} {y-20} L{x+8} {y}','lar',4.5),g(x,y,[poly('M-44 -66 Q-34 -40 -14 -46 Q8 -48 14 -70 Q16 -88 28 -88 Q40 -86 38 -66 Q40 -14 2 -14 Q-36 -14 -44 -66Z',c),poly('M-44 -66 Q-36 -14 2 -14 Q32 -14 37 -46 Q20 -24 -6 -28 Q-34 -34 -44 -66Z',c2),poly('M-20 -40 Q0 -46 14 -34 Q2 -22 -14 -28Z',c2),el(-44,-62,8,13,c),el(-36,-68,6,10,c2),el(26,-92,5,6,'ros'),el(33,-90,5,6,'ros'),el(37,-68,4,7,'ros'),poly('M39 -82 L52 -76 L39 -72Z','am'),re(28,-82,4.5,4.5,'ameixa')],d,1)]
def gato():
    """o gato preto da praia, no degrau da casa"""
    x,y=192,456; return [poly(f'M{x-20} {y} Q{x-24} {y-34} {x-4} {y-40} L{x-6} {y-60} L{x+3} {y-52} L{x+14} {y-52} L{x+22} {y-60} L{x+22} {y-38} Q{x+18} {y-30} {x+14} {y-28} L{x+16} {y}Z','ameixa'),ln(f'M{x-16} {y-6} Q{x-40} {y+4} {x-34} {y+34}','ameixa',7),re(x+4,y-46,4,4,'am'),re(x+14,y-46,4,4,'am')]
# ---------- segunda tela
def poco():
    x,y=2140,500; s=[el(x,y+2,98,13,'gr3'),re(x-78,y-84,156,84,'cr3')]
    for j in range(4):
        for i in range(5): u=x-78+i*32-(j%2)*14; a=max(u,x-78); b=min(u+28,x+78); s.append(re(a,y-82+j*21,b-a,17,('cr3','cin','cr2','cin')[(i*3+j)%4] if i<3 else ('cin','cin2')[(i+j)%2]))
    s+= [el(x,y-86,84,15,'cr2'),el(x,y-86,66,9,'ameixa'),re(x-70,y-222,11,138,'palha2'),re(x-70,y-222,4,138,'palha'),re(x+59,y-222,11,138,'palha2'),re(x-74,y-160,148,10,'palha'),re(x-74,y-153,148,4,'palha2'),el(x,y-155,20,10,'palha2'),ln(f'M{x} {y-150} L{x} {y-116}','cr2',4),poly(f'M{x-15} {y-116} L{x+15} {y-116} L{x+11} {y-86} L{x-11} {y-86}Z','terra'),re(x-15,y-108,30,4,'cin2')]
    s+= [poly(f'M{x-104} {y-206} L{x-64} {y-262} L{x+64} {y-262} L{x+104} {y-206}Z','ferr'),poly(f'M{x+40} {y-262} L{x+64} {y-262} L{x+104} {y-206} L{x+66} {y-206}Z','vinho')]
    for j in range(3): s+= [el(u+(j%2)*11,y-250+j*17,10,8,('terra','ferr','lar')[(u+j)%3]) for u in range(x-62-j*13,x+44+j*8,22)]
    return s+[re(x-104,y-210,208,7,'vinho'),ln(f'M{x+74} {y-155} L{x+90} {y-155} L{x+90} {y-134}','cin2',5)]
def carrinho():
    """carrinho de mão com flores"""
    x,y=1330,520; s=[el(x+6,y+4,96,11,'gr3'),ln(f'M{x+50} {y-52} L{x+124} {y-76}','palha2',8),ln(f'M{x+44} {y-34} L{x+58} {y}','palha2',8),poly(f'M{x-74} {y-76} L{x+66} {y-76} L{x+44} {y-26} L{x-44} {y-26}Z','terra'),poly(f'M{x+20} {y-76} L{x+66} {y-76} L{x+44} {y-26} L{x+10} {y-26}Z','ferr'),ln(f'M{x-66} {y-60} L{x+60} {y-60} M{x-56} {y-44} L{x+52} {y-44}','vinho',4)]
    s+= [el(x-60,y-20,23,23,'ameixa'),el(x-60,y-20,16,16,'palha'),ln(f'M{x-76} {y-20} L{x-44} {y-20} M{x-60} {y-36} L{x-60} {y-4}','ameixa',4.5),el(x-60,y-20,5,5,'am')]; R=random.Random(4)
    for i in range(30): a=x+R.uniform(-64,56); b=y-80-R.uniform(0,26)*(1-abs(a-x)/90); s.append(folha(a,b,12,7,R.choice(['gr3','gr2','verd']),R.uniform(0,180)))
    for i in range(20): a=x+R.uniform(-62,56); s.append(el(round(a),round(y-84-R.uniform(0,34)*(1-abs(a-x)/90)),6,6,R.choice(['pes','cr','am','ros'])))
    return s
def toalha():
    s=[poly('M1470 596 L1890 584 L1944 640 L1424 648Z','cr')]
    s+= [poly(f'M{1470+k*60} {596-k*1.7:.0f} L{1500+k*60} {595-k*1.7:.0f} L{1461+k*74} 648 L{1424+k*74} 648Z','pes') for k in range(7)]
    s+= [poly('M1454 612 L1908 602 L1920 614 L1442 626Z','lar')]+[poly(f'M{1485+k*60} 612 L{1514+k*60} 611 L{1510+k*61} 624 L{1477+k*61} 625Z','pes') for k in range(0,7)]
    # bule e xícara de brinquedo
    s+= [el(1484,600,22,17,'te'),el(1492,604,14,12,'te2'),re(1476,578,17,6,'te2'),el(1484,576,4,4,'am'),ln('M1504 602 L1518 588','te2',6),ln('M1463 592 Q1446 598 1464 610','te2',4.5),poly('M1520 612 L1546 612 L1540 628 L1526 628Z','cr2'),el(1533,612,13,4,'terra'),ln('M1546 615 Q1556 618 1544 624','cr3',4)]
    return s
def helena():
    """4 anos, sentada de costas, com o rosto virado para o balanço"""
    s=[poly('M-110 -10 Q0 26 118 -12 L112 6 Q0 34 -104 8Z','gr3'),el(104,-10,21,12,'ameixa'),re(80,-20,16,15,'cr'),poly('M-32 -122 Q-40 -74 -94 -16 Q0 18 94 -16 Q40 -74 32 -122 Q0 -132 -32 -122Z','lar'),poly('M-32 -122 Q-40 -74 -94 -16 Q-60 2 -26 5 Q-26 -60 -14 -126Z','terra'),ln('M8 -50 L16 2 M34 -48 L58 -4','terra',4.5)]
    s+= [ln('M-34 -108 Q-62 -86 -70 -54','lar',22),ln('M-70 -52 L-82 -18','p2',14),el(-84,-12,10,8,'p2'),ln('M34 -108 Q60 -84 68 -54','lar',22),ln('M69 -52 L80 -20','p1',14),el(83,-13,10,8,'p1')]
    s+= [re(-38,-70,77,12,'cr'),poly('M0 -64 L-28 -84 L-34 -58 L0 -58Z','cr'),poly('M0 -64 L28 -84 L34 -58 L0 -58Z','cr'),poly('M-4 -62 L-20 -20 L-8 -22 L2 -58Z','cr'),poly('M2 -62 L20 -22 L8 -22 L-2 -58Z','cr2'),el(0,-64,7,7,'cr3'),poly('M-30 -124 Q0 -110 30 -124 L24 -132 L-24 -132Z','cr')]
    s+= [re(-11,-142,22,18,'p3'),el(22,-172,23,30,'p1'),el(44,-166,5,5,'p1'),el(28,-156,8,5,'ros'),poly('M-42 -138 Q-54 -224 4 -226 Q46 -224 46 -190 Q32 -192 26 -180 Q26 -156 16 -138 Q-14 -126 -42 -138Z','ameixa'),poly('M-38 -142 Q-48 -196 -20 -216 Q-32 -176 -24 -136Z','preto'),poly('M2 -221 Q30 -220 40 -198 Q20 -204 2 -221Z','uva')]
    return s
def boneca():                                                     # pista: boneca de pano na grama
    s=[el(4,2,44,7,'gr3'),ln('M-10 -20 L-30 -4 M8 -20 L30 -6','cr',10),re(-29,-10,5,7,'ros'),re(22,-13,5,7,'ros'),el(-37,-3,8,6,'ameixa'),el(38,-5,8,6,'ameixa'),poly('M-12 -60 L12 -60 L26 -16 Q0 -8 -26 -16Z','te2'),poly('M4 -60 L12 -60 L26 -16 L12 -13Z','tp'),poly('M-10 -54 L10 -54 L14 -18 L-14 -18Z','cr'),ln('M-14 -54 L-30 -34 M14 -54 L30 -36','p1',9)]
    return s+[el(0,-78,20,19,'p1'),poly('M-22 -76 Q-24 -102 0 -101 Q24 -102 22 -76 Q12 -90 0 -91 Q-12 -90 -22 -76Z','am'),ln('M-22 -78 L-29 -54 M22 -78 L29 -54','papel2',8),el(-10,-71,4,3,'ros'),el(10,-71,4,3,'ros')]
# ---------- terceira tela
AX,BX=3290,2304+520                                               # tronco e balanço
def tronco():
    s=[poly(f'M{AX-150} 622 Q{AX-86} 590 {AX-80} 500 Q{AX-66} 330 {AX-88} 190 L{AX-70} -10 L{AX+110} -10 Q{AX+84} 260 {AX+92} 480 Q{AX+100} 590 {AX+176} 622 Q{AX+100} 612 {AX+76} 640 Q{AX+20} 610 {AX-24} 644 Q{AX-60} 612 {AX-150} 622Z','ferr')]
    s+= [poly(f'M{AX+20} -10 L{AX+110} -10 Q{AX+84} 260 {AX+92} 480 Q{AX+100} 590 {AX+176} 622 Q{AX+100} 612 {AX+76} 640 Q{AX+60} 620 {AX+40} 622 Q{AX+50} 400 {AX+20} -10Z','vinho'),poly(f'M{AX-150} 622 Q{AX-86} 590 {AX-80} 500 Q{AX-66} 330 {AX-88} 190 L{AX-70} 170 Q{AX-46} 330 {AX-60} 500 Q{AX-68} 590 {AX-120} 619Z','terra')]
    # galho que segura o balanço
    s+= [poly(f'M{AX-60} 236 Q{AX-180} 150 {BX-230} 118 L{BX-232} 100 Q{AX-190} 104 {AX-40} 130Z','ferr'),poly(f'M{AX-60} 236 Q{AX-180} 150 {BX-230} 118 L{BX-230} 112 Q{AX-180} 132 {AX-50} 200Z','vinho'),poly(f'M{BX-232} 100 Q{AX-190} 104 {AX-60} 128 L{AX-60} 136 Q{AX-190} 112 {BX-232} 106Z','terra')]
    s+= [poly(f'M{AX+60} 220 Q{AX+110} 130 {AX+190} 100 L{AX+190} 66 L{AX+60} 90Z','vinho')]
    R=random.Random(15)
    for i in range(46):
        y=R.uniform(230,590); x=AX+R.uniform(-62,78); h=R.uniform(16,48); s.append(ln(f'M{x:.0f} {y:.0f} q{R.uniform(-5,5):.0f} {h/2:.0f} {R.uniform(-3,3):.0f} {h:.0f}',('vinho' if x<AX+30 else 'ameixa') if i%3 else ('terra' if x<AX+30 else 'ferr'),4.5))
    s+= [el(AX+44,300,17,24,'ameixa'),el(AX+41,300,11,17,'preto'),ln(f'M{AX+30} 280 Q{AX+48} 268 {AX+62} 286','terra',5)]
    return s
def marcas():                                                     # pista: duas marcas de altura no tronco
    s=[]
    for y in(392,470): s+= [re(AX-42,y-8,48,5,'ameixa'),re(AX-46,y-4,52,8,'pes'),re(AX-42,y+4,44,4,'vinho')]
    return s
def copa(frente):
    R=random.Random(31+frente); s=[]
    if not frente: C=[(BX-330+i*52+R.uniform(-14,14),R.uniform(-6,70)+(18 if i>8 else 0),R.uniform(58,76)) for i in range(20)]
    else: C=[(BX-300,72,44),(BX-214,96,46),(BX-128,62,42),(BX+10,58,44),(BX+118,74,42),(BX+216,92,48),(BX+300,130,46),(BX+390,120,50),(AX-50,60,52),(AX+60,56,54),(AX+150,60,52),(AX+20,128,48),(AX+130,150,60)]
    for x,y,r in C:
        for i in range(int(r*.62)):                               # folhas compridas de mangueira, em tufos
            a=R.uniform(0,6.28); d=R.uniform(.1,1)**.6*r; u,v=x+d*math.cos(a)*1.25,y+d*math.sin(a)*.8; k=(-(v-y)/r-(u-x)/r*.55)+R.uniform(-.5,.5)
            c=('tpp','gr4','gr3','gr3','gr2') if not frente else ('gr4','gr3','gr2','verd','grama'); s.append(((k),folha(u,v,R.uniform(17,25),R.uniform(7,10),c[min(4,max(0,int((k+1.1)*2.1)))],math.degrees(a)*.5+R.uniform(40,120))))
    s=[t for _,t in sorted(s,key=lambda q:q[0])] if frente else [el(BX-330+i*50,R.randint(-10,46),52,44,'gr4') for i in range(21)]+[t for _,t in s]
    for x,y in(((BX-262,118),(BX-150,92),(BX+158,112),(BX+246,142),(BX+350,176),(AX+96,212)) if frente else ()): s+= [ln(f'M{x} {y-26} L{x} {y-8}','gr3',3.7),el(x,y+5,11,14,'lar'),el(x-3,y+2,7,9,'papel'),el(x+5,y+11,5,6,'ros')]      # mangas
    return s
def chao_balanco():
    s=[el(BX,604,150,20,'palha2'),el(BX-8,602,120,14,'palha'),el(BX+20,606,70,7,'palha2')]
    s+= [el(x,y+5,14,4,'gr4') for x,y in((2470,560),(3060,612),(3096,596),(2984,628))]+[t for x,y in((2470,552),(3060,604),(3096,588),(2984,620)) for t in(el(x,y,13,10,'lar'),el(x-3,y-3,8,5,'papel'),el(x+7,y+3,4,4,'ros'))]
    # cesto de mangas encostado na raiz
    x,y=3112,560; s+= [el(x,y+2,52,8,'gr4')]+[t for a,b in((-26,-50),(-6,-58),(14,-52),(28,-46)) for t in(el(x+a,y+b,13,12,'lar'),el(x+a-4,y+b-4,7,6,'papel'))]+[poly(f'M{x-46} {y-46} L{x+46} {y-46} L{x+36} {y} L{x-36} {y}Z','palha'),poly(f'M{x+18} {y-46} L{x+46} {y-46} L{x+36} {y} L{x+14} {y}Z','palha2'),re(x-48,y-49,96,7,'palha'),ln(f'M{x-42} {y-28} L{x+42} {y-28} M{x-38} {y-13} L{x+38} {y-13}','palha2',4),ln(f'M{x-40} {y-48} Q{x} {y-110} {x+40} {y-48}','palha2',5)]
    return s
def balanco():
    s=[ln(f'M{BX+d*78} 112 L{BX+d*78} 452','cr3',6) for d in(-1,1)]+[ln(f'M{BX+d*78-1} 112 L{BX+d*78-1} 452','cr2',3) for d in(-1,1)]
    s+= [re(BX+d*78-9,104,18,16,'cr3') for d in(-1,1)]
    return s+[re(BX-94,446,188,9,'terra'),re(BX-94,453,188,7,'vinho'),el(BX-78,464,6,8,'cr3'),el(BX+78,464,6,8,'cr3')]
def clara():
    """8 anos, no balanço, de frente, cantando; origem no assento"""
    s=[]
    for d,c,c2 in((-1,'p1','cr'),(1,'p2','cr3')): s+= [re(d*27-11,14,22,52,c),re(d*27-12,58,24,48,c2),re(d*27-12,58,24,5,'cr3'),el(d*29,116,19,12,'ameixa' if d<0 else 'preto'),re(d*27-12,100,24,9,'ameixa')]
    s+= [poly('M-31 -70 Q-44 -30 -66 6 Q-70 22 -62 34 Q0 48 62 34 Q70 22 66 6 Q44 -30 31 -70Z','te'),poly('M31 -70 Q44 -30 66 6 Q70 22 62 34 Q46 39 28 41 Q34 -20 14 -70Z','te2'),ln('M-16 -52 Q-30 -10 -32 32 M4 -52 Q4 0 2 36','te2',5),poly('M-63 24 Q0 39 63 24 L62 36 Q0 50 -62 36Z','cr')]
    s+= [poly('M-24 -146 Q-44 -142 -45 -126 L-32 -64 L32 -64 L45 -126 Q44 -142 24 -146Z','te'),poly('M10 -146 L24 -146 Q44 -142 45 -126 L32 -64 L16 -64Z','te2'),re(-33,-72,66,11,'cr'),re(-33,-65,66,4,'cr3')]
    for d,c,p in((-1,'te','p1'),(1,'te2','p2')): s+= [ln(f'M{d*56} -98 Q{d*74} -96 {d*77} -140',p,13),ln(f'M{d*36} -132 Q{d*54} -124 {d*56} -102',c,23),re(d*56-12,-96,24,6,'te2' if d<0 else 'tp'),el(d*78,-148,12,12,p),ln(f'M{d*71} -151 L{d*84} -151 M{d*71} -144 L{d*84} -144','p3',3)]
    return s+[poly('M-29 -146 Q0 -118 29 -146 L20 -154 L-20 -154Z','cr'),re(-10,-168,20,20,'p3')]
def cabeca_clara():
    """origem no meio do rosto; 8 anos: 88 de altura, do queixo ao alto do cabelo"""
    s=[poly('M-43 -6 Q-52 34 -46 62 Q-34 70 -24 58 L24 58 Q34 70 46 62 Q52 34 43 -6Z','ferr'),poly('M-37 -14 Q-39 18 -20 34 Q0 46 20 34 Q39 18 37 -14 Q0 -44 -37 -14Z','p1'),poly('M37 -14 Q39 18 20 34 Q12 40 2 41 Q26 20 24 -22Z','p2'),el(-24,14,7,5,'ros'),el(24,14,7,5,'ros')]
    return s+[poly('M-45 14 Q-54 -50 0 -54 Q54 -50 45 14 Q38 -6 34 -18 L-34 -18 Q-38 -6 -45 14Z','ferr'),poly('M-37 -18 Q-32 -45 0 -49 Q-20 -36 -22 -18Z','terra'),laco(24,-46,.72,12)]
LIVRE=((0,450,400,476),(540,730,400,530),(800,960,440,540),(2030,2250,400,510),(1240,1460,420,530),(2640,3010,560,650),(2700,2950,450,600),(3040,3180,480,570),(3130,3456,560,650),(240,360,450,570),(390,500,480,600),(980,1100,470,580))   # onde não nasce flor
def graminha():
    R=random.Random(11); s=[]
    for i in range(520):
        x,y=R.uniform(0,T),R.uniform(424,646); y=max(y,482) if x<440 else y; so=x>2500 and y>520; h=R.uniform(8,17)*(y/560); s.append(ln(f'M{x:.0f} {y:.0f} L{x+R.uniform(-5,5):.0f} {y-h:.0f}',R.choice(['gr3','gr4'] if so else ['gr3','gr2','ceu2','verd']),4))
    for i in range(110):
        x,y=R.uniform(0,T),R.uniform(436,640); c=R.choice(['cr','am','pes','cr']); 
        if any(a<x<b and c<y<d for a,b,c,d in LIVRE): continue
        s+= [ln(f'M{x:.0f} {y+4:.0f} L{x:.0f} {y+13:.0f}','gr3',4)]+[el(round(x+a),round(y+b),4.5,4.5,c) for a,b in((-5,0),(5,0),(0,-5),(0,5))]+[re(round(x)-2,round(y)-2,4,4,'papel2' if c!='am' else 'terra')]
    return s
def borboletas(): return [t for x,y,c in((1560,440,'am'),(1980,400,'pes'),(2560,410,'cr')) for t in(folha(x-8,y-5,9,6,c,40),folha(x+8,y-5,9,6,c,-40),folha(x-5,y+4,6,4,'lar',-30),folha(x+5,y+4,6,4,'lar',30),re(x-2,y-7,4,14,'ameixa'))]
HX,HY,KH=1690,622,1.22; CY=446                                    # Helena: posição e escala; altura do assento
FX,FY=BX-2,CY-202                                                 # rosto de Clara
C=[('céu',lambda:[]),('nuvens',nuvens),('sol, serra e vila',serra),('cerca',cerca),('grama',lambda:[poly(f'M0 412 Q400 398 900 410 Q1500 400 2100 410 Q2800 398 {T} 410 L{T} 660 L0 660Z','grama')]),('canteiro',canteiro),('casa',casa),('gato',gato),('varal',varal),('pista: dois vestidos no varal',vestidos),
 ('poço',poco),('carrinho de mão',carrinho),('capim e flores',graminha),('terreiro',terreiro),('toalha e louça de brinquedo',toalha),('Helena',lambda:[g(HX,HY,helena(),KH)]),('pista: boneca de pano',lambda:[g(1900,612,boneca(),1.0)]),
 ('copa do fundo',lambda:copa(0)),('tronco e galho',tronco),('pista: duas marcas no tronco',marcas),('chão do balanço',chao_balanco),('balanço',balanco),('Clara no balanço',lambda:[g(BX,CY,clara())]),('Clara com a fita',lambda:[g(FX,FY,cabeca_clara(),1,1,-5)]),('copa da frente',lambda:copa(1)),('borboletas',borboletas)]
nomes=[n for n,_ in C]; cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros',k='preto')
NO=[34,14,18,35]
SO=('pista: dois vestidos no varal','pista: boneca de pano','pista: duas marcas no tronco','Clara no balanço','Clara com a fita')
def luz(X,Y): return np.clip(1-np.hypot((X-SOL)*.62,(Y-214)*1.15)/560,0,1)*2.6+np.clip(1-np.hypot((X-BX)*.8,(Y-250)*1.1)/330,0,1)*1.7+np.clip(1-np.hypot((X-760)*.6,(Y-300))/420,0,1)*1.3
def pinta(L,i):
    dx=i*W; y,x=np.mgrid[0:162,0:288]; X=x*4+dx; Y=y*4; lz=luz(X,Y); b=BAY[y%4,x%4]
    L[0]=degrade(.35+lz+Y/420+(.5-b)*.25,('te','ceu1','ceu2','luz','luz'))
    # grama: faixas de tom, sol raso e sombra da mangueira
    r=np.random.RandomState(5); m=np.vstack([np.roll(np.repeat(r.uniform(-.5,.5,60),18),r.randint(0,18)) for _ in range(54)]).repeat(3,0); m=((m+np.roll(m,7,1)+np.roll(m,-5,1)+np.roll(m,3,0))/2.2)[:,i*288:(i+1)*288]
    so=np.clip(1-np.hypot((X-2990)/560,(Y-600)/150),0,1)*3.2+np.clip(1-np.hypot((X-200)/330,(Y-470)/70),0,1)*1.6
    gr=2.75+np.clip(1-np.abs(X-SOL)/900,0,1)*.7-(Y-420)/230+m-so+(.5-b)*.5+np.sin(Y/9+np.sin(X/90)*2)*.16
    ch=degrade(gr,('gr4','gr3','gr2','grama','ceu2')); k=nomes.index('grama'); L[k]=np.where(L[k]>=0,ch,L[k])
def rostos(L,dx):
    if dx==W:
        c=L[nomes.index('Helena')]; hx,hy=int(HX-dx+30*KH)//4,int(HY-172*KH)//4; carimbo(c,['a','a','a'],hx+1,hy-1,cor); carimbo(c,['vv'],hx,hy-4,cor)
        c=L[nomes.index('pista: boneca de pano')]; bx,by=(1900-dx)//4,(612-79)//4; carimbo(c,['a...a'],bx-3,by,cor); carimbo(c,['vvv'],bx-2,by+3,cor)
    if dx==2*W:
        c=L[nomes.index('Clara com a fita')]; cx,cy=(FX-dx)//4,FY//4
        carimbo(c,['.aa.','a..a'],cx-7,cy-1,cor); carimbo(c,['.aa.','a..a'],cx+3,cy-2,cor); carimbo(c,['vvv'],cx-6,cy-3,cor); carimbo(c,['vvv'],cx+3,cy-4,cor); carimbo(c,['pp'],cx-1,cy+2,cor); carimbo(c,['.vv.','vwwv','vrrv','.vv.'],cx-2,cy+4,cor)
if __name__=='__main__':
    for i in range(3):
        L=raster([f() for _,f in C],i*W); pinta(L,i); rostos(L,i*W)
        exporta(f'quintal{i+1}',1926,nomes,L,SO,NO if i==2 else None)
