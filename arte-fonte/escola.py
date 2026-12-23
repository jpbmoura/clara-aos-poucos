"""6. A Escola, 1929: uma rua só em três telas vizinhas. A fila anda da direita para a esquerda, até o portão."""
from motor import *
T=3*W; CHAO=606
def g(x,y,s,kx=1,ky=None,rot=0): return f'<g transform="translate({x} {y}) rotate({rot}) scale({kx} {ky or abs(kx)})">'+''.join(s)+'</g>'
def folha(x,y,rx,ry,c,a): return el(f'{x:.0f}',f'{y:.0f}',f'{rx:.0f}',f'{ry:.0f}',c,f'transform="rotate({a:.0f} {x:.0f} {y:.0f})"')
MURO=338                                                          # alto do muro
# ---------- longe
def nuvens():
    s=[]
    for x,y,k in((930,80,1),(1330,130,.8),(1720,66,1.15),(2210,120,.9),(2560,64,.7)):
        s+= [el(x,y+3*k,96*k,15*k,'cr3'),el(x,y,92*k,14*k,'cr2'),el(x-34*k,y-14*k,40*k,20*k,'cr2'),el(x+26*k,y-18*k,48*k,24*k,'cr2'),el(x-28*k,y-18*k,34*k,16*k,'cr'),el(x+32*k,y-24*k,42*k,18*k,'cr'),el(x+6*k,y-6*k,80*k,11*k,'cr'),re(x-130*k,y+14*k,70*k,4,'cr2'),re(x+70*k,y+12*k,64*k,4,'cr')]
    for x,y,w in((800,180,90),(1120,60,110),(1500,190,100),(1980,56,130),(2400,180,120),(2700,150,90)): s+= [re(x,y,w,4,'cr'),re(x+20,y+8,w*.5,4,'cr2')]
    return s
def cidade():
    """telhados, torre e morros atrás do muro"""
    s=[poly(f'M700 350 L700 250 Q900 206 1120 240 Q1400 196 1640 236 Q1900 206 2180 244 Q2480 200 2760 236 Q3060 210 {T} 236 L{T} 360 L700 360Z','ceu1'),poly(f'M780 360 L780 290 Q1000 256 1240 286 Q1520 262 1800 290 Q2100 262 2400 288 Q2700 262 3000 286 L{T} 280 L{T} 360Z','grama')]
    R=random.Random(9)
    for x,w,h,t in((880,86,74,'terra'),(980,70,96,'ferr'),(1064,96,66,'terra'),(1390,84,86,'ferr'),(1486,100,70,'terra'),(1770,78,92,'terra'),(1860,92,70,'ferr'),(1970,70,84,'terra'),(2250,90,78,'ferr'),(2350,76,92,'terra'),(2620,84,64,'ferr')):
        y=MURO+10-h; c=R.choice(['cr2','ceu2','luz','cr2']); s+= [re(x,y,w,h,c),re(x+w-14,y,14,h,'cr3'),poly(f'M{x-8} {y+2} L{x+12} {y-24} L{x+w-12} {y-24} L{x+w+8} {y+2}Z',t),re(x-8,y,w+16,4,'vinho')]+[re(x+u,y+14,10,16,'uva') for u in range(12,w-22,24)]+[re(x+u,y+14,10,4,'am' if R.random()<.3 else 'vinho') for u in range(12,w-22,24)]
        for j in range(2): s+= [el(x+12+k*13+(j*6),y-16+j*10,7,5,('ferr','lar','terra')[(k+j+x)%3]) for k in range(int((w-20)/13))]
    x=1240; s+= [re(x,176,58,180,'cr2'),re(x+40,176,18,180,'cr3'),re(x-6,172,70,9,'cr'),poly(f'M{x-6} 172 L{x+29} 92 L{x+64} 172Z','ferr'),poly(f'M{x+29} 92 L{x+64} 172 L{x+40} 172Z','vinho'),re(x+27,70,4,24,'vinho'),re(x+20,77,18,4,'vinho'),el(x+27,212,14,14,'cr'),el(x+27,212,11,11,'luz'),ln(f'M{x+27} 212 L{x+27} 204 M{x+27} 212 L{x+33} 214','ameixa',3.7),poly(f'M{x+16} 280 L{x+16} 252 Q{x+27} 240 {x+38} 252 L{x+38} 280Z','uva')]      # torre
    for x in(842,1160,1340,1590,1700,2080,2170,2470,2560,2720):       # copas atrás do muro
        for i in range(9): a=R.uniform(0,6.28); d=R.uniform(0,28); s.append(el(round(x+d*math.cos(a)),round(MURO-14+d*math.sin(a)*.7),19,14,('gr3','gr2','gr2')[i%3]))
        s+= [el(x-10,MURO-32,14,8,'verd'),el(x+12,MURO-24,9,6,'verd')]
    return s
def palmeira(x,y,h):
    s=[poly(f'M{x-9} {y} L{x-6} {y-h} L{x+6} {y-h} L{x+10} {y}Z','cin'),poly(f'M{x+3} {y} L{x+2} {y-h} L{x+6} {y-h} L{x+10} {y}Z','cin2'),poly(f'M{x-7} {y-h+4} L{x-5} {y-h-26} L{x+5} {y-h-26} L{x+7} {y-h+4}Z','gr2')]+[re(x-8,y-k,16,3.7,'cin2') for k in range(20,h,26)]
    for a,c in((-160,'gr3'),(-20,'gr3'),(-185,'gr2'),(5,'gr2'),(-130,'gr3'),(-50,'gr3'),(-100,'gr2'),(-75,'verd'),(-150,'verd')):
        r=math.radians(a); ex,ey=x+62*math.cos(r),y-h-26+44*math.sin(r)+24; mx,my=x+40*math.cos(r),y-h-32+46*math.sin(r); s.append(ln(f'M{x} {y-h-24} Q{mx:.0f} {my:.0f} {ex:.0f} {ey:.0f}',c,8)); s+= [ln(f'M{x+(ex-x)*t:.0f} {y-h-26+(ey-y+h+26)*t*t+(my-y+h+26)*2*t*(1-t):.0f} l{(-6 if ex<x else 6)} 13',c,3.7) for t in(.45,.65,.85)]
    return s
# ---------- escola
def escola():
    s=palmeira(716,470,330)+[re(0,150,640,360,'luz'),re(560,150,80,360,'pes'),re(0,150,640,8,'cr2')]
    s+= [poly('M-10 150 L-10 66 L560 66 L664 150Z','ferr'),poly('M560 66 L664 150 L640 150 L530 66Z','vinho')]
    for j in range(5): y=70+j*16; s+= [el(x+(j%2)*13,y+7,11,8,('terra','ferr','lar')[(x//26*7+j*3)%5%3]) for x in range(0,int(530+j*20),26)]+[ln(f'M-10 {y+16} L{556+j*20} {y+16}','vinho',3.7)]
    s+= [re(-10,146,680,12,'cr'),re(-10,156,680,5,'cr3'),re(-10,322,650,12,'cr2'),re(-10,332,650,5,'cr3')]
    # frontão com sino
    s+= [poly('M196 158 L196 70 L290 14 L384 70 L384 158Z','luz'),poly('M340 158 L340 44 L384 70 L384 158Z','pes'),ln('M190 72 L290 12 L390 72','cr',11),ln('M190 80 L290 20 L390 80','cr3',4),re(190,150,200,12,'cr'),poly('M264 132 L264 92 Q290 62 316 92 L316 132Z','cr'),poly('M271 132 L271 94 Q290 72 309 94 L309 132Z','uva'),poly('M278 122 Q280 96 290 94 Q300 96 302 122Z','am'),re(276,120,28,5,'palha2'),el(290,128,4,5,'palha2'),re(286,86,8,9,'palha2')]
    for x in(14,610): s+= [re(x-14,158,26,352,'cr2'),re(x-14,158,8,352,'cr')]+[re(x-14,y,26,4,'cr3') for y in range(180,510,28)]            # cunhais
    for x in(184,372): s+= [re(x,162,22,350,'cr2'),re(x,162,7,350,'cr'),re(x+17,162,5,350,'cr3')]
    # janelas altas, em dois andares
    for x in(48,118,226,300,412,488,548):
        for y,h in((186,112),(362,116)):
            if y>300 and x in(226,300): continue
            s+= [poly(f'M{x-6} {y+h} L{x-6} {y+6} Q{x+21} {y-22} {x+48} {y+6} L{x+48} {y+h}Z','cr'),poly(f'M{x} {y+h-4} L{x} {y+8} Q{x+21} {y-12} {x+42} {y+8} L{x+42} {y+h-4}Z','tp'),poly(f'M{x} {y+h-4} L{x} {y+50} L{x+42} {y+16} L{x+42} {y+40} L{x+10} {y+h-4}Z','te2'),re(x+19,y-2,5,h,'cr'),re(x,y+32,42,4,'cr'),re(x,y+68,42,4,'cr'),re(x-10,y+h-4,62,8,'cr2'),re(x-10,y+h+3,62,4,'cr3')]
    s+= [re(x,y,15,22,'am') for x,y in((118,222),(491,398))]
    # porta grande aberta, com quadro-negro lá dentro
    s+= [poly('M218 510 L218 388 Q290 326 362 388 L362 510Z','cr'),poly('M230 510 L230 392 Q290 342 350 392 L350 510Z','vinho'),re(256,404,68,44,'palha2'),re(261,409,58,34,'gr4'),ln('M268 420 L290 420 M268 430 L304 430','ceu2',3.7),re(230,470,120,40,'ferr'),poly('M230 510 L230 392 L250 376 L250 510Z','palha2'),poly('M350 510 L350 392 L330 376 L330 510Z','palha2')]
    R=random.Random(2)
    for i in range(24): x,y=R.randint(4,150)*4,R.randint(42,126)*4; s.append(re(x,y,R.choice([8,12,20]),4,'cr' if x<560 else 'lar')) if not(190<x<390) else None
    return s
def jardim():
    s=[poly('M0 520 L0 486 L640 486 L640 520Z','gr2')]; R=random.Random(5)
    for x in range(10,570,26):
        if 214<x<366: continue
        k=R.uniform(.8,1.3); s+= [el(x,494,21*k,17*k,'gr3'),el(x-5,488,15*k,11*k,'gr2'),el(x-7,482,8*k,5*k,'verd')]+[el(round(x+R.uniform(-14,14)),round(488-R.uniform(-6,14)),5,5,R.choice(['pes','cr','ros','am'])) for _ in range(3)]
    # mureta com gradil diante da escola
    s+= [re(0,492,590,40,'cr2'),re(0,492,590,6,'cr'),re(0,526,590,8,'cr3')]+[re(x,500+j*12,3.7,12,'cr3') for j in range(2) for x in range(10+j*22,590,44)]
    s+= [re(0,424,590,5,'palha2'),re(0,478,590,5,'palha2')]+[t for x in range(6,590,20) for t in(re(x,408,4.4,86,'palha'),poly(f'M{x-3} 412 L{x+2} 398 L{x+7} 412Z','palha'))]
    return s
def muro():
    R=random.Random(7); s=[re(820,MURO,T-820,186,'areia'),re(820,MURO+118,T-820,68,'terra'),re(820,MURO+114,T-820,6,'cr2'),re(820,MURO+178,T-820,8,'ferr')]
    s+= [re(812,MURO-12,T,16,'terra'),re(812,MURO+2,T,5,'ferr')]+[el(x,MURO-12,14,8,('ferr','lar','terra')[x//28%3]) for x in range(826,T,28)]
    for i in range(70): s.append(re(R.randint(206,860)*4,R.randint(87,110)*4,R.choice([12,20,32]),4,R.choice(['luz','areia2','areia2'])))      # caiação
    for x,y in((1040,392),(1500,370),(1760,408),(2040,380),(2270,400),(2690,396),(3190,392)):                                                            # reboco caído, tijolo à mostra
        s+= [re(x-24+a,y+j*9-3,n*20+8,14,'cr3') for j,(a,n) in enumerate(((14,2),(0,4),(8,3)))]+[re(x-20+a+k*20,y+j*9,17,6,('terra','ferr')[(k*2+j)%3==0]) for j,(a,n) in enumerate(((14,2),(0,4),(8,3))) for k in range(n)]
    for x in(1130,1620,2120,2610): s+= [re(x-18,MURO-6,36,192,'areia2'),re(x-18,MURO-6,9,192,'luz'),re(x-24,MURO-22,48,18,'cr2'),re(x-24,MURO-22,48,5,'cr'),el(x,MURO-32,15,13,'cr2'),el(x-4,MURO-36,6,5,'cr')]
    for x0,n in((880,34),(1790,40),(2480,44)):                                                                                                  # primavera debruçada
        for i in range(n): x=x0+R.uniform(-64,64); y=MURO-16+R.uniform(0,86)*(1-abs(x-x0)/74); s.append(folha(x,y,12,7,R.choice(['gr3','gr2','gr3','verd']),R.uniform(0,180)))
        for i in range(n): x=x0+R.uniform(-60,60); y=MURO-18+R.uniform(0,76)*(1-abs(x-x0)/70); s.append(el(round(x),round(y),6,5,R.choice(['ros','pes','ros'])))
    return s
def portao():
    s=[]
    for x in(604,800):
        s+= [re(x-22,276,44,260,'cr2'),re(x-22,276,12,260,'cr'),re(x+12,276,10,260,'cr3'),re(x-30,262,60,16,'cr'),re(x-30,274,60,5,'cr3'),re(x-28,516,56,20,'cr3'),re(x-28,516,56,5,'cr'),el(x,248,17,16,'cr2'),el(x-5,243,7,6,'cr')]+[re(x-22,y,44,3.7,'cr3') for y in range(306,516,34)]
    s+= [ln('M620 268 Q702 176 784 268','palha2',9),ln('M620 266 Q702 172 784 266','palha',5),ln('M640 262 Q702 204 764 262','palha2',4)]+[ln(f'M{x} {y} q10 -14 20 0','palha',4) for x,y in((640,236),(744,236))]
    # folhas do portão, abertas
    for x0,d in((628,1),(776,-1)):
        s+= [poly(f'M{x0} 292 L{x0+d*34} 306 L{x0+d*34} 548 L{x0} 530Z','palha2')]+[re(x0+d*k-2,298+k*.4,4.4,234+k*.2,'papel2') for k in(3,11,19,27)]+[re(min(x0,x0+d*34),y,34,5,'palha') for y in(330,420,500)]
    return s
def placa(): return [ln('M664 214 L664 238 M740 214 L740 238','palha2',4),re(634,232,136,42,'palha2'),re(639,237,126,32,'cr'),re(639,262,126,7,'cr2'),re(634,232,136,4,'palha')]   # pista: placa sem nome
def rua():
    """poste de luz, carrinho de pipoca, bicicleta e banco"""
    s=[]
    for x in(1096,2236): s+= [el(x,548,26,6,'cin2'),re(x-5,190,10,358,'tpp'),re(x-5,190,4,358,'tp'),re(x-12,524,24,24,'tpp'),re(x-9,300,18,6,'tpp'),ln(f'M{x} 206 Q{x+4} 172 {x+30} 176','tpp',6),poly(f'M{x+16} 178 L{x+46} 178 L{x+40} 218 L{x+22} 218Z','cr2'),poly(f'M{x+25} 184 L{x+37} 184 L{x+35} 212 L{x+27} 212Z','luz'),poly(f'M{x+12} 180 L{x+31} 160 L{x+50} 180Z','tpp')]
    x,y=1566,540; s+= [el(x,y+2,92,9,'cin2'),re(x-58,y-112,116,76,'te2'),re(x+36,y-112,22,76,'tp'),re(x-58,y-76,116,6,'am'),re(x-46,y-178,92,66,'ceu2'),re(x-46,y-178,92,66,'luz'),re(x-46,y-140,92,28,'cr')]+[el(x-40+k*11,y-140-(k%3)*4,8,7,('cr','luz')[k%2]) for k in range(9)]+[re(k,y-190,5,80,'palha2') for k in(x-50,x-3,x+45)]
    s+= [poly(f'M{x-70+k*20} {y-190} L{x-50+k*20} {y-190} L{x-54+k*22-2} {y-164} Q{x-65+k*22} {y-154} {x-76+k*22} {y-164}Z',('ros','cr')[k%2]) for k in range(7)]+[re(x-72,y-196,144,8,'vinho')]
    for u in(x-38,x+38): s+= [el(u,y-22,24,24,'ameixa'),el(u,y-22,18,18,'areia2'),ln(f'M{u-18} {y-22} L{u+18} {y-22} M{u} {y-40} L{u} {y-4}','ameixa',3.7),el(u,y-22,4.5,4.5,'am')]
    x,y=2040,536                                                      # bicicleta encostada
    for u in(x-44,x+44): s+= [f'<ellipse cx="{u}" cy="{y-30}" rx="28" ry="28" fill="none" stroke="{P["ameixa"]}" stroke-width="6"/>',ln(f'M{u-22} {y-30} L{u+22} {y-30} M{u} {y-52} L{u} {y-8}','cin',3.7),el(u,y-30,4.5,4.5,'cin2')]
    s+= [ln(f'M{x-44} {y-30} L{x-26} {y-76} L{x+24} {y-76} L{x-4} {y-30} L{x-44} {y-30} M{x-26} {y-76} L{x-4} {y-30} M{x+24} {y-76} L{x+44} {y-30} M{x+24} {y-76} L{x+20} {y-94}','terra',5),ln(f'M{x+8} {y-98} Q{x+24} {y-100} {x+32} {y-88}','ameixa',5),el(x-29,y-82,15,5,'vinho')]
    x=2934; s+= [re(x-70,486,140,9,'palha'),re(x-70,493,140,4,'palha2'),re(x-70,452,140,8,'palha'),re(x-70,468,140,8,'palha')]+[re(u,452,8,92,'tpp') for u in(x-62,x+54)]
    return s
def gato(): x,y=1908,MURO-18; return [el(x,y-12,30,14,'ameixa'),el(x-27,y-26,13,12,'ameixa'),poly(f'M{x-39} {y-30} L{x-37} {y-46} L{x-28} {y-37} L{x-20} {y-46} L{x-15} {y-30}Z','ameixa'),ln(f'M{x+26} {y-8} Q{x+44} {y+4} {x+36} {y+28}','ameixa',7),re(x-34,y-29,4,4,'am'),re(x-24,y-29,4,4,'am')]
def pombos():
    s=[]
    for x,y,d in((420,596,1),(466,606,-1),(1086,596,-1),(2700,606,1),(1690,MURO-20,-1),(1722,MURO-20,1)): s+= [el(x,y-2,12,3.5,'cin2') if y>400 else '',el(x,y-12,13,8,'cin'),el(x+d*11,y-20,5.5,6,'cin2'),poly(f'M{x-d*10} {y-14} L{x-d*24} {y-7} L{x-d*8} {y-7}Z','cin2'),re(x+d*16-2,y-20,4,4,'lar'),re(x-1,y-6,4,6,'lar')]
    return s
# ---------- crianças: pés em y=0, andando para a esquerda
PELE=dict(a=('p1','p2','p3'),b=('p2','p3','ferr'),c=('p3','ferr','vinho'),d=('ferr','vinho','ameixa'))
def crianca(h,pele,roupa,cor,cab,ccab,passo=1,item='',meia='cr'):
    """h: altura; roupa: saia ou calça; item: pasta, livros, maça, aberto"""
    p,p2,p3=PELE[pele]; c,c2=cor; q=.445*h; t=.77*h; o=.60*h; s=[el(2,3,46,8,'cin2')]          # quadril, ombro, cintura
    f,b=(-27,28) if passo==1 else(-15,17); k=1 if passo==1 else .4
    s+= [ln(f'M8 {-q} L{b*.55:.0f} {-q*.52:.0f}',p3,17),ln(f'M{b*.55:.0f} {-q*.52:.0f} L{b} {-18-6*k}','cr3' if meia=='cr' else p3,15),el(b-3,-9-5*k,17,9,'preto')]
    s+= [ln(f'M-6 {-q} L{f*.6:.0f} {-q*.5:.0f}',p2,18),ln(f'M{f*.6:.0f} {-q*.5:.0f} L{f} -18',meia if meia=='cr' else p2,16),el(f-6,-7,19,9,'ameixa')]
    if roupa=='saia': s+= [poly(f'M-26 {-o} L26 {-o} L43 {-q*.72:.0f} Q0 {-q*.62:.0f} -43 {-q*.72:.0f}Z',c),poly(f'M10 {-o} L26 {-o} L43 {-q*.72:.0f} Q30 {-q*.66:.0f} 18 {-q*.65:.0f}Z',c2)]+[ln(f'M{a} {-o+8} L{a*1.6:.0f} {-q*.7:.0f}',c2,4) for a in(-15,-3)]
    else: s+= [poly(f'M-26 {-o} L26 {-o} L31 {-q*.6:.0f} L4 {-q*.6:.0f} L0 {-q*.86:.0f} L-6 {-q*.6:.0f} L-31 {-q*.6:.0f}Z',c),poly(f'M10 {-o} L26 {-o} L31 {-q*.6:.0f} L10 {-q*.6:.0f}Z',c2)]
    if item=='pasta': s+= [re(14,-t+14,28,54,'terra'),re(34,-t+14,8,54,'ferr'),re(14,-t+30,28,5,'ferr')]
    s+= [poly(f'M-20 {-t} Q-29 {-t+8:.0f} -27 {-o+4} L27 {-o+4} Q30 {-t+8:.0f} 20 {-t}Z','cr'),poly(f'M8 {-t} L20 {-t} Q30 {-t+8:.0f} 27 {-o+4} L10 {-o+4}Z','cr3'),re(-26,-o,52,6,c2)]
    if roupa!='saia': s+= [ln(f'M-12 {-t+2} L-12 {-o}',c,4.5),ln(f'M13 {-t+2} L14 {-o}',c2,4.5)]
    s+= [re(-9,-t-14,18,18,p3),poly(f'M-18 {-t+1} L0 {-t+16} L18 {-t+1} L14 {-t-5} L-14 {-t-5}Z','cr'),poly(f'M-8 {-t+12} L8 {-t+12} L12 {-t+28} L0 {-t+22} L-12 {-t+28}Z',c)]
    if item=='pasta': s+= [ln(f'M-16 {-t+2} L-14 {-t+40} L6 {-t+50}','ferr',4.5)]
    return s+braco(h,p,p2,item)+[g(-1,-t-37,cabelo(p,p2,p3,cab,ccab))]
def braco(h,p,p2,item):
    t=.77*h
    if item=='aberto': return [ln(f'M-16 {-t+14} L-32 {-t+44}','cr2',15),ln(f'M16 {-t+14} L14 {-t+48}','cr3',15),ln(f'M14 {-t+50} L-8 {-t+50}',p2,11),ln(f'M-32 {-t+46} L-46 {-t+48}',p,11)]
    s=[ln(f'M14 {-t+14} L20 {-t+44}','cr2',16)]
    if item=='livros': return s+[ln(f'M20 {-t+46} L-2 {-t+56}',p,12),re(-30,-t+34,34,26,'tp'),re(-30,-t+34,34,5,'te2'),re(-26,-t+28,30,7,'lar'),el(-2,-t+54,8,7,p)]
    if item=='maca': return s+[ln(f'M20 {-t+46} L-12 {-t+34}',p,12),el(-20,-t+28,9,9,'ros'),el(-23,-t+25,4,4,'pes'),ln(f'M-20 {-t+20} L-17 {-t+14}','gr3',4),el(-14,-t+34,7,6,p)]
    if item=='aceno': return [ln(f'M15 {-t+14} L34 {-t+2}','cr2',16),ln(f'M34 {-t+2} L40 {-t-34}',p,12),el(41,-t-42,8,9,p)]
    return s+[ln(f'M20 {-t+46} L12 {-t+80}',p,12),el(11,-t+86,7,8,p2)]
def cabelo(p,p2,p3,t,c):
    """cabeça de três quartos, virada para a esquerda; origem no meio do rosto"""
    ch={'ameixa':'uva','ferr':'terra','palha2':'palha','preto':'ameixa','vinho':'ferr','terra':'lar','cin2':'cin'}[c]; s=[]
    if t=='tranca': s+= [ln('M27 10 Q40 34 34 62',c,12),el(34,46,6,4,ch),el(33,60,8,5,'am')]
    if t=='coque': s+= [el(24,-42,17,14,c)]
    if t=='longo': s+= [poly('M-6 -40 Q46 -46 42 6 Q46 46 38 66 Q22 72 12 58 L10 0Z',c)]
    s+= [poly('M-31 -14 Q-34 14 -20 30 Q-6 41 8 34 Q28 22 31 -8 Q4 -42 -31 -14Z',p),poly('M31 -8 Q28 22 8 34 Q2 37 -4 37 Q16 20 14 -20Z',p2),el(-14,13,7,5,'ros' if p!='ferr' else 'terra'),el(23,4,6,9,p2)]
    if t=='curto': s+= [poly('M-32 -10 Q-38 -46 2 -48 Q42 -46 38 0 Q36 14 29 18 L25 -6 Q14 -8 12 -20 L-20 -20 Q-28 -18 -32 -10Z',c),poly('M-24 -24 Q-22 -42 4 -43 Q-8 -36 -10 -24Z',ch)]
    if t=='bone': s+= [poly('M20 -18 L36 -14 Q38 8 29 18 L24 -2Z',c),poly('M-31 -16 Q-32 -52 6 -51 Q42 -48 38 -14Z','cin2'),poly('M10 -51 Q42 -48 38 -14 L22 -14 Q26 -40 10 -51Z','ameixa'),poly('M-26 -20 L-46 -13 Q-44 -8 -22 -10 L8 -14 L8 -19Z','ameixa')]
    if t=='crespo': s+= [el(3+31*math.cos(a),-16+27*math.sin(a),12,11,c) for a in [2.9+k*.42 for k in range(10)]]+[poly('M-26 -18 Q-24 -44 4 -44 Q34 -42 32 -4 L24 -8 Q16 -14 12 -22Z',c)]+[el(-10,-38,6,4,ch),el(8,-42,5,4,ch)]
    if t in('chanel','longo'): s+= [poly('M-33 -4 Q-40 -48 2 -50 Q46 -48 42 6 '+('Q43 28 36 34 L18 33 Q24 8 16 -14' if t=='chanel' else 'Q43 30 38 50 L24 44 Q26 8 16 -14')+' L-26 -16 Q-31 -12 -33 -4Z',c),poly('M-26 -20 Q-22 -43 4 -45 Q-8 -38 -8 -20Z',ch)]
    if t in('tranca','coque'): s+= [poly('M-32 -8 Q-38 -48 2 -49 Q42 -47 38 2 Q36 14 30 18 L25 -4 Q14 -10 8 -24 Q-18 -22 -32 -8Z',c),poly('M-24 -26 Q-20 -43 4 -44 Q-8 -38 -8 -27Z',ch)]
    return s
AZ1,AZ2=('tp','tpp'),('te2','tp')
# x, altura, pele, roupa, cor, cabelo, cor do cabelo, passo, item
FILA=[(700,306,'b','calca',AZ1,'curto','preto',1,'pasta'),(862,330,'a','saia',AZ1,'tranca','palha2',1,'livros'),(990,322,'c','calca',AZ1,'crespo','preto',2,''),
 (1206,312,'b','saia',AZ1,'chanel','preto',1,''),(1318,344,'a','calca',AZ1,'bone','ferr',2,'pasta'),(1450,300,'d','saia',AZ1,'crespo','preto',1,'maca'),(1700,338,'b','calca',AZ1,'curto','vinho',2,'aberto'),(1826,310,'a','saia',AZ1,'coque','ameixa',1,'livros'),(1946,328,'c','calca',AZ1,'curto','preto',1,''),(2150,346,'a','saia',AZ1,'tranca','ferr',2,'pasta'),
 (2350,316,'d','calca',AZ1,'crespo','preto',1,'livros'),(2478,340,'b','saia',AZ1,'chanel','ameixa',2,''),(2606,322,'a','calca',AZ1,'bone','palha2',1,'pasta')]
CX,CHC=2796,386                                                   # Clara, 11 anos
def fila(): return [g(x,CHAO+(i%2)*8,crianca(h,*r)) for i,(x,h,*r) in enumerate(FILA)]
def clara(): return [g(CX,CHAO+4,crianca(CHC,'a','saia',('te','te2'),'longo','ferr',1,'livros'))]
def fita(): return [laco(CX+14,CHAO+4-.77*CHC-37-46,.66,10)]
def livro(): x,y=1700,CHAO-.77*338+34; return [poly(f'M{x-68} {y-30} L{x-24} {y-27} L{x+20} {y-30} L{x+20} {y+21} L{x-24} {y+26} L{x-68} {y+21}Z','vinho'),poly(f'M{x-62} {y-26} Q{x-42} {y-34} {x-24} {y-24} L{x-24} {y+16} Q{x-42} {y+6} {x-62} {y+14}Z','cr'),poly(f'M{x-24} {y-24} Q{x-6} {y-34} {x+14} {y-26} L{x+14} {y+14} Q{x-6} {y+6} {x-24} {y+16}Z','luz'),ln(f'M{x-24} {y-24} L{x-24} {y+16}','cr3',4.5),ln(f'M{x-62} {y+17} Q{x-42} {y+10} {x-24} {y+20} Q{x-6} {y+10} {x+14} {y+17}','vinho',5)]     # pista: páginas em branco
def professora():
    """espera no portão, com o sino de mão"""
    s=[el(2,3,58,9,'cin2'),ln('M-14 -60 L-16 -14','cr3',14),ln('M14 -60 L16 -14','cr3',14),el(-20,-7,20,9,'ameixa'),el(18,-7,20,9,'preto'),poly('M-32 -262 L32 -262 L52 -62 Q0 -48 -52 -62Z','uva'),poly('M12 -262 L32 -262 L52 -62 Q36 -56 22 -55Z','vinho'),ln('M-14 -240 L-24 -62 M2 -240 L0 -58','vinho',4)]
    s+= [poly('M-26 -354 Q-40 -346 -36 -256 L36 -256 Q40 -346 26 -354Z','cr2'),poly('M10 -354 L26 -354 Q40 -346 36 -256 L14 -256Z','cr3'),re(-34,-264,68,8,'vinho'),re(-9,-372,18,20,'p3'),poly('M-18 -356 L0 -338 L18 -356 L12 -362 L-12 -362Z','cr'),el(0,-338,5,5,'te')]
    s+= [ln('M-30 -336 Q-46 -300 -34 -270 L-10 -262','cr2',17),el(-6,-262,9,8,'p1'),ln('M30 -336 L52 -304','cr3',17),ln('M52 -304 L62 -340','p2',12),el(63,-346,8,8,'p2'),re(60,-366,6,16,'palha2'),poly('M50 -366 Q52 -392 63 -394 Q74 -392 76 -366Z','am'),poly('M66 -394 Q74 -392 76 -366 L68 -366Z','palha2'),el(63,-364,4,4,'palha2')]
    return s+[g(0,-399,cabelo('p1','p2','p3','coque','vinho'),-1.0,1.0)]
# ---------- árvore e balanço
AX=3096; BX=3326
def tronco():
    s=[poly(f'M{AX-96} 604 Q{AX-52} 580 {AX-46} 500 Q{AX-36} 360 {AX-54} 230 L{AX-44} -10 L{AX+70} -10 Q{AX+50} 260 {AX+56} 480 Q{AX+62} 580 {AX+112} 604 Q{AX+60} 598 {AX+44} 618 Q{AX+8} 598 {AX-18} 620 Q{AX-40} 598 {AX-96} 604Z','ferr'),poly(f'M{AX+14} -10 L{AX+70} -10 Q{AX+50} 260 {AX+56} 480 Q{AX+62} 580 {AX+112} 604 Q{AX+60} 598 {AX+44} 618 L{AX+26} 606 Q{AX+34} 380 {AX+14} -10Z','vinho'),poly(f'M{AX-96} 604 Q{AX-52} 580 {AX-46} 500 Q{AX-36} 360 {AX-54} 230 L{AX-42} 210 Q{AX-22} 360 {AX-32} 500 Q{AX-40} 580 {AX-76} 602Z','terra')]
    s+= [poly(f'M{AX+20} 220 Q{AX+100} 150 {T+10} 122 L{T+10} 96 Q{AX+120} 104 {AX+20} 130Z','ferr'),poly(f'M{AX+20} 220 Q{AX+100} 150 {T+10} 122 L{T+10} 114 Q{AX+110} 134 {AX+20} 186Z','vinho'),poly(f'M{AX-20} 240 Q{AX-110} 150 {AX-300} 110 L{AX-302} 94 Q{AX-110} 104 {AX-10} 140Z','ferr'),poly(f'M{AX-20} 240 Q{AX-110} 150 {AX-300} 110 L{AX-301} 104 Q{AX-110} 132 {AX-14} 204Z','vinho')]
    R=random.Random(15)
    for i in range(34): y=R.uniform(240,570); x=AX+R.uniform(-36,46); h=R.uniform(14,40); s.append(ln(f'M{x:.0f} {y:.0f} q{R.uniform(-4,4):.0f} {h/2:.0f} {R.uniform(-3,3):.0f} {h:.0f}',('vinho' if x<AX+18 else 'ameixa') if i%3 else ('terra' if x<AX+18 else 'ferr'),4.3))
    # canteiro de pedra em volta da raiz
    return s+[re(AX-130+k*34,602+(k%2)*2,30,16,('cr3','cin','cr2')[k%3]) for k in range(8)]
def balanco():                                                    # pista: balanço igual ao do quintal
    s=[ln(f'M{BX+d*58} 112 L{BX+d*58} 456','cr3',6) for d in(-1,1)]+[ln(f'M{BX+d*58-1} 112 L{BX+d*58-1} 456','cr2',3) for d in(-1,1)]+[re(BX+d*58-9,102,18,16,'cr3') for d in(-1,1)]
    return s+[re(BX-74,450,148,9,'terra'),re(BX-74,457,148,7,'vinho'),el(BX-58,468,6,8,'cr3'),el(BX+58,468,6,8,'cr3')]
def copa(frente):
    R=random.Random(41+frente); s=[]
    if not frente: C=[(2640+i*46+R.uniform(-14,14),R.uniform(-14,46)+(16 if i>5 else 0),R.uniform(56,74)) for i in range(18)]
    else: C=[(2690,48,40),(2770,70,42),(2860,52,42),(2944,88,46),(3030,110,50),(3110,120,52),(3196,86,46),(3270,54,42),(3360,60,44),(3440,78,46),(3080,46,50),(3180,30,46)]
    for x,y,r in C:
        for i in range(int(r*.7)):                                # folhas redondas, em tufos
            a=R.uniform(0,6.28); d=R.uniform(.1,1)**.6*r; u,v=x+d*math.cos(a)*1.25,y+d*math.sin(a)*.8; k=(-(v-y)/r-(u-x)/r*.55)+R.uniform(-.5,.5); c=('tpp','gr4','gr3','gr3','gr2') if not frente else('gr4','gr3','gr2','verd','grama')
            s.append((k,folha(u,v,R.uniform(12,17),R.uniform(9,12),c[min(4,max(0,int((k+1.1)*2.1)))],R.uniform(0,180))))
    s=[t for _,t in sorted(s,key=lambda q:q[0])] if frente else [el(2640+i*46,R.randint(-14,30),50,40,'gr4') for i in range(19)]+[t for _,t in s]
    if frente:                                                    # flores amarelas de ipê
        for x,y,r in C: s+= [el(round(x+R.uniform(-r,r)*1.1),round(y+R.uniform(-r,r)*.7),6,5,R.choice(['am','papel2','am'])) for _ in range(5)]
    return s
def folhas_chao():
    R=random.Random(3); s=[]
    for i in range(60): x=R.uniform(2660,T); y=R.uniform(550,644); s.append(folha(x,y,7,4.5,R.choice(['am','papel2','am','gr2']),R.uniform(0,180)))
    x,y=2904,600; s+= [el(x,y+3,26,5,'cin2'),el(x,y-16,20,19,'lar'),poly(f'M{x-19} {y-20} Q{x} {y-30} {x+19} {y-20} L{x+20} {y-12} Q{x} {y-22} {x-20} {y-12}Z','cr'),el(x-7,y-26,5,4,'luz')]        # bola
    return s
C=[('céu',lambda:[]),('nuvens',nuvens),('morros e telhados',cidade),('muro',muro),('escola',escola),('calçada',lambda:[re(0,522,T,130,'cin')]),('jardim e gradil',jardim),('poste, pipoqueiro e bicicleta',rua),('gato',gato),('portão',portao),('pista: placa sem nome',placa),
 ('professora',lambda:[g(534,CHAO-6,professora())]),('copa do fundo',lambda:copa(0)),('tronco e galhos',tronco),('pista: balanço igual ao do quintal',balanco),('folhas e bola',folhas_chao),('pombos',pombos),('fila de crianças',fila),('pista: livro em branco',livro),('Clara, a última',clara),('fita de Clara',fita),('copa da frente',lambda:copa(1))]
nomes=[n for n,_ in C]; cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros',k='preto',f='ferr')
NO=[35,16,13,36]; SO=('pista: placa sem nome','pista: livro em branco','pista: balanço igual ao do quintal','Clara, a última','fita de Clara')
def luz(X,Y): return np.clip(1-np.hypot((X-2800)*.6,(Y-250)*1.1)/420,0,1)*2.3+np.clip(1-np.hypot((X-1000)*.45,(Y-260))/420,0,1)*1.8
def pinta(L,i):
    dx=i*W; y,x=np.mgrid[0:162,0:288]; X=x*4+dx; Y=y*4; b=BAY[y%4,x%4]
    L[0]=degrade(.35+luz(X,Y)+Y/300+(.5-b)*.25,('te','ceu1','ceu2','luz','luz'))
    # paralelepípedos: fileiras que crescem para perto, cada pedra com o seu tom
    k=nomes.index('calçada'); r=np.random.RandomState(4); q=np.zeros((162,288),int); yy=131; j=0
    while yy<162:
        h=3+(yy-131)//8; w=8+(yy-131)//3; off=(j%2)*(w//2)
        col=(x+i*288+off)//w; tom=r.uniform(0,1,2000); jy=(y>=yy)&(y<yy+h); lz=np.clip(1-np.abs(X-1500)/2400,0,1)*.5-np.clip(1-np.hypot((X-3080)/420,(Y-600)/90),0,1)*1.3
        v=1.55+tom[col]*1.3+lz+(.5-b)*.35; t=np.clip(np.floor(v+b*.5),0,3).astype(int); topo=(y==yy); junta=((x+i*288+off)%w==0)|(y==yy+h-1)
        t=np.where(junta,np.maximum(t-1,0),np.where(topo&(tom[col]>.6),np.minimum(t+1,3),t)); q=np.where(jy,t,q); yy+=h; j+=1
    ch=np.array([N().index(c) for c in('cin2','cin','cr3','cr2')])[q]; L[k]=np.where(L[k]>=0,ch,L[k])
def rosto(L,x,y,dx,pele='a',d=-1,feliz=1):
    """três quartos: d=-1 olha para a esquerda; x,y no meio do rosto, em unidades da cena"""
    cx,cy=int(x-dx)//4,int(y)//4; esc=pele in'cd'; e=['wa','aa','aa'] if not esc else ['wk','kk','kk']
    if not 9<cx<279: return
    f=lambda m,u,v: carimbo(L,m,cx+(u if d<0 else -u-len(m[0])+1),cy+v,cor,esp=False)
    f(e,-6,-1); f(e,0,-1); f(['vv' if not esc else 'kk'],-6,-3); f(['vv' if not esc else 'kk'],0,-3); f(['p' if not esc else 'v'],-3,2); f(['..v','vv.'] if d<0 else ['v..','.vv'],-4,5)
if __name__=='__main__':
    for i in range(3):
        dx=i*W; L=raster([f() for _,f in C],dx); pinta(L,i); c=L[nomes.index('fila de crianças')]
        for n,(x,h,p,*_) in enumerate(FILA): rosto(c,x-1,CHAO+(n%2)*8-.77*h-37,dx,p)
        rosto(L[nomes.index('Clara, a última')],CX-1,CHAO+4-.77*CHC-37,dx); rosto(L[nomes.index('professora')],534,CHAO-6-399,dx,'a',1)
        exporta(f'escola{i+1}',1929,nomes,L,SO,NO if i==2 else None)
