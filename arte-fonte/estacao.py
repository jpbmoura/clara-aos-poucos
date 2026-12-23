"""8. A Estação, 1941: uma plataforma só em quatro telas vizinhas. O trem anda para a esquerda: locomotiva, tênder e três vagões de janelas vazias."""
from motor import *
import baile
from baile import g,folha,cara,perna,terno,mulher_busto,ROSTOS,carimba
T=4*W; CHAO=612; TR=500; PL=520                                    # pés, trilho e beira da plataforma
IX,CX,CY=2890,4100,250; K=1.17                                     # Inês, janela de Clara
# ---------- longe
def nuvens():
    s=[]
    for x,y,k in((620,60,.8),(4530,92,.8),(1420,40,.7)): s+= [el(x,y+3*k,96*k,15*k,'cr3'),el(x,y,92*k,14*k,'cr2'),el(x-28*k,y-14*k,36*k,18*k,'cr'),el(x+30*k,y-20*k,42*k,20*k,'cr'),el(x+6*k,y-5*k,80*k,11*k,'cr')]
    return s+[re(x,y,w,4,'cr') for x,y,w in((60,120,120),(420,176,90),(4490,170,100))]
def morros():
    s=[poly(f'M0 520 L0 300 Q200 230 420 280 Q640 220 860 290 Q1060 240 1240 300 L1240 520Z','ceu1'),poly('M0 520 L0 372 Q160 320 330 356 Q560 316 760 366 Q960 330 1240 372 L1240 520Z','grama'),poly('M0 520 L0 440 Q240 404 520 432 Q860 410 1240 440 L1240 520Z','gr2'),poly(f'M4420 520 L4420 270 Q4540 220 {T} 262 L{T} 520Z','ceu1'),poly(f'M4420 520 L4420 366 Q4530 330 {T} 356 L{T} 520Z','grama'),poly(f'M4420 520 L4420 440 Q4530 414 {T} 430 L{T} 520Z','gr2')]
    R=random.Random(3)
    for x,y,n in((36,430,9),(108,436,7),(4530,430,8),(4590,424,9)):
        for i in range(n): a=R.uniform(0,6.28); d=R.uniform(0,24); s.append(el(round(x+d*math.cos(a)),round(y-22+d*math.sin(a)*.8),17,13,('gr4','gr3','verd')[i%3]))
    for x,y in((60,352),(4504,348)): s+= [re(x,y,34,24,'cr2'),re(x+24,y,10,24,'cr3'),poly(f'M{x-5} {y+2} L{x+8} {y-12} L{x+26} {y-12} L{x+39} {y+2}Z','terra'),re(x+8,y+8,6,9,'uva')]
    for x in(20,250,4570): s+= [re(x,170,7,340,'palha2'),re(x-22,190,50,6,'palha2'),re(x-18,206,42,5,'palha2')]+[re(x+k,183,5,8,'cr') for k in(-20,-6,10,22)]       # telégrafo
    return s+[ln('M0 188 Q135 232 252 188 Q400 240 640 200 M0 204 Q135 248 252 204','ferr',3),ln(f'M4480 200 Q4530 214 4574 188 L{T} 200','ferr',3)]
def leito():
    R=random.Random(8); s=[re(1100,400,3380,100,'gr4'),re(1100,452,3380,8,'gr3'),re(0,TR-14,T,40,'cin2')]+[re(R.randint(0,T//4)*4,TR-R.randint(-1,3)*4+4,8,4,R.choice(['cin','ameixa','cr3'])) for _ in range(640)]
    return s+[re(x,TR,26,8,'vinho') for x in range(0,T,52)]+[re(0,TR-5,T,5,'cr3'),re(0,TR,T,4,'ferr')]
# ---------- locomotiva, de perfil, para a esquerda
def aro(x,y,r,c,w): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{P[c]}" stroke-width="{w}"/>'
def roda(x,r,c='ros'):
    y=TR-5-r; return [el(x,y,r,r,'preto'),aro(x,y,r-5,'cin',4),aro(x,y,r-11,c,5)]+[ln(f'M{x-(r-10)*math.cos(a):.0f} {y-(r-10)*math.sin(a):.0f} L{x+(r-10)*math.cos(a):.0f} {y+(r-10)*math.sin(a):.0f}',c,4) for a in([k*math.pi/(5 if r>40 else 3)+.2 for k in range(5 if r>40 else 3)])]+[el(x,y,r*.24,r*.24,'am')]
def locomotiva():
    s=[re(150,418,650,22,'ameixa'),re(150,418,650,5,'ros')]                                                                       # longarina
    s+= [roda(236,30)+roda(738,34)][0]+roda(368,54)+roda(490,54)+roda(612,54)
    s+= [re(196,392,92,44,'tpp'),re(196,392,92,8,'te2'),re(196,392,7,44,'am'),re(281,392,7,44,'am'),re(204,428,76,8,'preto'),ln('M288 416 L372 440','cr3',7),ln('M366 452 L614 452','cr2',10),ln('M366 456 L614 456','cin',4)]+[el(x,452,9,9,'am') for x in(368,490,612)]
    # caldeira
    s+= [re(166,236,480,146,'tp'),re(166,236,480,14,'te2'),re(166,252,480,7,'te'),re(166,340,480,42,'tpp'),re(166,366,480,16,'ameixa')]+[t for x in(262,352,446,540,630) for t in(re(x,234,9,150,'am'),re(x,344,9,40,'palha2'),re(x,242,9,10,'luz'))]
    s+= [re(150,226,112,164,'ameixa'),re(150,226,112,12,'uva'),re(150,246,112,6,'cin2'),re(150,360,112,30,'preto'),re(140,240,12,136,'preto'),re(132,262,10,92,'cin2'),re(127,298,8,20,'am')]+[re(157,y,4,4,'cin') for y in range(244,384,18)]+[re(252,y,4,4,'cin') for y in range(244,384,18)]
    # chaminé, farol, sino, domos
    s+= [poly('M182 230 L188 176 L228 176 L234 230Z','ameixa'),poly('M214 230 L212 176 L228 176 L234 230Z','preto'),poly('M172 176 L160 136 L256 136 L244 176Z','ameixa'),poly('M226 176 L232 136 L256 136 L244 176Z','preto'),re(156,126,104,13,'am'),re(156,135,104,4,'palha2'),re(178,172,60,7,'am'),re(188,180,6,46,'uva')]
    s+= [re(110,192,44,46,'ameixa'),re(106,186,52,9,'am'),el(110,215,11,20,'cr'),el(107,215,7,14,'luz'),re(118,236,34,8,'palha2')]
    s+= [ln('M292 236 L292 196 Q314 180 336 196 L336 236','palha2',6),poly('M298 224 Q300 196 314 194 Q328 196 330 224Z','am'),poly('M304 220 Q306 202 312 200 L312 220Z','luz'),re(294,222,40,6,'palha2'),el(314,231,4,5,'palha2')]
    for x,w,h in((398,62,48),(500,76,62)): s+= [poly(f'M{x-w/2} 238 L{x-w/2+3} {238-h*.6} Q{x} {238-h*1.35} {x+w/2-3} {238-h*.6} L{x+w/2} 238Z','am'),poly(f'M{x+w*.16} 238 L{x+w*.18} {238-h*.94} Q{x+w*.4} {238-h*.84} {x+w/2-3} {238-h*.6} L{x+w/2} 238Z','palha2'),re(x-w*.3,238-h*.7,7,h*.45,'luz'),re(x-w/2-5,232,w+10,9,'palha')]
    s+= [re(566,196,9,42,'am'),el(570,194,10,6,'palha2'),ln('M262 292 L640 292','cr3',5),*[el(x,292,5,5,'am') for x in(304,398,492,588)]]
    s+= [re(262,384,540,9,'vinho'),re(262,384,540,4,'ros')]                                                                       # passadiço
    # cabine
    s+= [re(634,168,170,250,'tp'),re(634,168,10,250,'te2'),re(780,168,24,250,'tpp'),re(646,300,130,104,'tpp'),re(650,304,122,96,'tp'),re(646,188,76,96,'am'),re(652,194,64,84,'ameixa'),re(732,188,38,96,'am'),re(737,194,28,84,'ameixa'),poly('M612 170 Q716 128 826 170Z','ameixa'),re(608,166,222,11,'preto'),poly('M640 160 Q716 136 790 160Z','uva'),ln('M652 306 L770 306 L770 398 L652 398Z','am',4)]
    # limpa-trilhos e escadinha
    s+= [re(118,398,60,20,'ros'),re(118,398,60,5,'pes'),re(98,402,22,12,'cin2'),re(90,396,9,24,'cin'),poly('M150 418 L170 418 L170 492 L84 492Z','ameixa')]+[ln(f'M{152+k*4} 420 L{90+k*17} 490','ros',5) for k in range(5)]+[re(82,486,92,7,'ros'),re(796,430,8,56,'preto'),re(780,456,32,5,'preto'),re(780,482,32,5,'preto')]
    return s
def maquinista(): return [poly('M656 278 Q652 246 682 242 L700 242 Q722 248 716 278Z','te2'),re(677,232,16,14,'p3'),cara('locomotiva',684,214,('bone','cin2'),'b',1,'',.74),ln('M664 256 L650 282 L676 286','te2',12),el(680,285,8,7,'p2')]
def placa(): return [re(668,326,88,42,'palha2'),re(672,330,80,34,'am'),re(678,336,68,22,'cr')]+[re(x,y,4,4,'palha2') for x in(673,747) for y in(331,359)]      # pista: placa sem número
def tender():
    s=roda(884,32)+roda(960,32)+roda(1048,32)+[re(836,438,260,14,'ameixa'),re(806,424,40,9,'preto'),re(840,256,252,182,'tp'),re(840,256,252,12,'te2'),re(1064,256,28,182,'tpp'),re(840,414,252,24,'tpp'),re(834,248,264,11,'am'),ln('M860 288 L1050 288 L1050 402 L860 402Z','am',4)]
    s+= [el(x,250-h,19,h*.4+13,c) for x,h,c in((866,4,'ferr'),(900,16,'terra'),(936,24,'ferr'),(972,28,'terra'),(1006,22,'ferr'),(1040,12,'terra'),(1066,3,'ferr'),(884,2,'vinho'),(920,8,'lar'),(956,10,'vinho'),(990,8,'lar'),(1024,4,'vinho'))]+[el(x,y,6,5,'pes') for x,y in((900,234),(972,222),(920,242),(990,242))]
    return s+[re(840,256,252,8,'te2'),re(834,248,264,9,'am')]
def fumaca():
    """a fumaça sai da chaminé e corre para trás, por cima do trem"""
    R=random.Random(12); q=[]
    for k in range(92):
        t=k/91; x=208+1330*t**1.25; y=104-70*min(1,t*3.2)+20*math.sin(t*15); r=26+46*min(1,t*2.4)-26*t; q.append((x+R.uniform(-22,22)*(1+t),y+R.uniform(-26,26)*min(1,.25+t*3),r*R.uniform(.7,1.1)*(1 if t<.8 else (1-t)*4+.25)))
    o=lambda d,e,f,c:[el(round(x+d*r),round(y+e*r),round(r*f*1.12),round(r*f),c) for x,y,r in q]
    return o(.06,.16,1,'cin')+o(0,.02,.97,'cr3')+o(-.12,-.16,.78,'cr2')+[el(round(x-r*.22),round(y-r*.34),round(r*.5),round(r*.42),'cr') for x,y,r in q[::2]]
def vapor():
    R=random.Random(5); s=[]
    for x0,n,a in((190,26,90),(330,12,60),(1108,12,40),(2154,12,46),(3430,12,44)):
        q=[(x0+R.uniform(-a,a),TR+8-abs(R.gauss(0,16)),R.uniform(12,26)) for _ in range(n)]; s+= [el(round(x),round(y+4),round(r*1.4),round(r*.8),'cr3') for x,y,r in q]+[el(round(x-3),round(y),round(r*1.2),round(r*.66),'cr2') for x,y,r in q]+[el(round(x-6),round(y-4),round(r*.7),round(r*.36),'cr') for x,y,r in q]
    return s
# ---------- vagões
VAGOES=((1120,2140,(1256,1476,1784,2004)),(2170,3414,(2316,2536,2790,3010,3256)),(3446,4470,(3660,3880,4100,4320)))
JL,JA,JT=136,142,188                                              # janela: largura, altura, topo
def vagao(a,b,js,ultimo=0):
    m=(a+b)/2; s=[]
    for x in(a+130,b-130): s+= roda(x-46,30,'cin2')+roda(x+46,30,'cin2')+[re(x-84,446,168,14,'preto'),re(x-26,440,52,34,'ameixa'),re(x-20,446,40,5,'cin2')]
    s+= [re(m-120,452,240,30,'ameixa'),re(m-120,452,240,5,'cin2')]+[re(m-110+k*46,460,34,18,'preto') for k in range(5)]
    s+= [re(a,150,b-a,298,'luz'),re(a,150,b-a,196,'tp'),re(a,158,b-a,5,'te2'),re(a,150,b-a,8,'tpp'),re(a,172,b-a,3.7,'am'),re(a,334,b-a,12,'tpp'),re(a,346,b-a,6,'am'),re(a,354,b-a,4,'palha'),re(a,424,b-a,24,'tpp'),re(a,440,b-a,10,'ameixa'),re(a,412,b-a,5,'am')]
    s+= [re(x,358,4,54,'palha') for x in range(a+22,b-10,22)]+[re(x,360,3.7,50,'cr') for x in range(a+26,b-10,44)]
    s+= [re(a,150,12,298,'tpp'),re(b-16,150,16,298,'tpp'),re(a,150,5,298,'te2')]
    # teto com lanternim e ventiladores
    s+= [poly(f'M{a-14} 152 Q{a-10} 128 {a+22} 126 L{b-22} 126 Q{b+10} 128 {b+14} 152Z','vinho'),re(a-14,146,b-a+28,8,'ameixa'),re(a+8,128,b-a-16,4,'ros'),re(a+70,104,b-a-140,24,'ferr'),re(a+60,98,b-a-120,9,'cin2'),re(a+60,98,b-a-120,3.7,'cin')]+[re(x,110,30,12,'am' if (x//46)%3 else 'luz') for x in range(a+84,b-100,46)]
    for x in js:
        l=x-JL/2; s+= [re(l-10,JT-12,JL+20,JA+22,'palha2'),re(l-10,JT-12,JL+20,5,'am'),re(l,JT,JL,JA,'ameixa'),re(l-14,JT+JA+4,JL+28,9,'palha'),re(l-14,JT+JA+12,JL+28,4,'palha2')]
        if ultimo and x==CX: s+= [re(l,JT,JL,14,'vinho'),re(l,JT+JA-8,JL,8,'palha')]; continue      # aberta: só o escuro lá dentro
        s+= [re(l+4,JT+84,JL-8,58,'ferr'),re(l+4,JT+84,JL-8,5,'terra'),re(l+14,JT+70,42,20,'cr2'),re(l+80,JT+70,42,20,'cr2'),re(l,JT,JL,14,'vinho')]             # bancos vazios
        s+= [poly(f'M{l} {JT} L{l+40} {JT} Q{l+30} {JT+52} {l+10} {JT+72} L{l+13} {JT+JA} L{l} {JT+JA}Z','pes'),poly(f'M{l+JL} {JT} L{l+JL-40} {JT} Q{l+JL-30} {JT+52} {l+JL-10} {JT+72} L{l+JL-13} {JT+JA} L{l+JL} {JT+JA}Z','pes'),ln(f'M{l+14} {JT+4} Q{l+14} {JT+44} {l+5} {JT+66} M{l+JL-14} {JT+4} Q{l+JL-14} {JT+44} {l+JL-5} {JT+66}','lar',4.4),re(l,JT+68,12,6,'am'),re(l+JL-12,JT+68,12,6,'am')]
        s+= [ln(f'M{l+46} {JT+62} L{l+86} {JT+16} M{l+60} {JT+66} L{l+98} {JT+22}','cin2',5),re(l,JT+76,JL,6,'palha'),re(l,JT+81,JL,3.7,'palha2')]                                                          # vidraça fechada
    return s
def vagoes():
    s=[]
    for i,(a,b,js) in enumerate(VAGOES): s+= [re(a-34,424,40,10,'preto'),re(a-32,190,32,230,'ameixa')]+[re(a-32,y,32,4,'cin2') for y in range(200,420,14)]+vagao(a,b,js,i==2)
    # porta do primeiro vagão, com degraus
    x=1630; s+= [re(x-48,176,96,272,'palha2'),re(x-42,182,84,262,'ferr'),re(x-32,194,64,92,'ameixa'),ln(f'M{x-16} 262 L{x+12} 208','cin2',5),re(x-32,300,64,130,'terra'),re(x-26,306,52,118,'ferr'),el(x+28,312,5,6,'am'),re(x-62,250,5,170,'am'),re(x+57,250,5,170,'am'),re(x-50,452,100,8,'preto'),re(x-46,474,92,8,'preto'),re(x-50,452,100,3.7,'cin')]
    # varanda de trás do último vagão
    x=4470; s+= [re(x,436,86,10,'ameixa'),poly(f'M{x-6} 152 L{x-6} 128 L{x+76} 134 Q{x+88} 138 {x+88} 152Z','cin2'),re(x,146,90,8,'ameixa'),re(x+76,152,7,290,'am'),re(x,346,84,7,'am'),re(x,394,84,4,'am')]+[re(k,350,4.4,88,'palha2') for k in range(x+10,x+78,15)]+[re(x+84,372,20,28,'ameixa'),el(x+95,386,8,10,'luz'),re(x+20,446,10,42,'preto'),re(x+8,466,64,5,'preto'),re(x+8,484,64,5,'preto'),re(x+84,424,22,9,'cin2')]
    return s
# ---------- plataforma
COL=(1210,2380,3372)
def cobertura_ferro():
    """beiral de ferro da estação, com lambrequim e colunas"""
    a=1190; s=[re(a,0,T-a,34,'vinho'),re(a,26,T-a,8,'ros'),re(a,34,T-a,5,'ameixa')]
    for x in range(a,T,40): s+= [poly(f'M{x} 38 L{x+40} 38 L{x+40} 56 Q{x+34} 70 {x+20} 80 Q{x+6} 70 {x} 56Z','cr2'),poly(f'M{x+26} 38 L{x+40} 38 L{x+40} 56 Q{x+34} 70 {x+20} 80Z','cr3'),el(x+20,54,5,6,'vinho'),el(x+20,82,4,4,'cr2')]
    for x in range(a+20,T,80): s.append(re(x,6,5,18,'uva'))
    return s
def colunas():
    s=[]
    for x in COL: s+= [el(x,PL+12,30,7,'cin2'),re(x-8,70,16,460,'tpp'),re(x-8,70,5,460,'te2'),re(x-14,112,28,9,'tp'),re(x-12,300,24,8,'tp'),re(x-18,488,36,42,'tpp'),re(x-18,488,36,6,'te2'),re(x-22,522,44,10,'ameixa')]+[t for d in(-1,1) for t in(ln(f'M{x+d*8} 170 Q{x+d*20} 96 {x+d*92} 82','tpp',8),ln(f'M{x+d*8} 166 Q{x+d*18} 98 {x+d*88} 80','te2',3),aro(x+d*32,100,12,'tpp',5),aro(x+d*56,88,6,'tpp',4))]
    return s
def relogio(p=0):
    x,y=1784,112
    if p: return [el(x,y,42,42,'cr'),el(x+5,y+6,34,33,'cr2'),el(x-3,y-3,35,35,'cr')]+[ln(f'M{x+(26 if k%3 else 22)*math.cos(k*math.pi/6):.0f} {y+(26 if k%3 else 22)*math.sin(k*math.pi/6):.0f} L{x+35*math.cos(k*math.pi/6):.0f} {y+35*math.sin(k*math.pi/6):.0f}','ameixa',4.4 if k%3 else 7) for k in range(12)]+[el(x,y,5,5,'am')]
    return [re(x-4,30,8,40,'am'),el(x,y,54,54,'ameixa'),el(x,y,48,48,'am'),el(x,y,43,43,'palha2'),poly(f'M{x-16} {y+52} L{x+16} {y+52} L{x} {y+68}Z','am')]
def malas(x,y,L):
    s=[]; 
    for dx,dy,w,h,c,c2 in L: X,Y=x+dx,y-dy; s+= [re(X,Y-h,w,h,c),re(X,Y-h,w,5,'palha'),re(X+w-8,Y-h,8,h,c2),re(X+w*.2,Y-h,5,h,'am'),re(X+w*.74,Y-h,5,h,'am'),re(X+w/2-10,Y-h-6,20,6,'ameixa')]
    return s
def coisas():
    x,y=1046,586; s=[el(x,y+4,96,9,'cin2')]+malas(x-84,y-40,((0,0,150,52,'terra','ferr'),(12,52,70,40,'te2','tp'),(88,52,54,56,'lar','terra'),(20,92,56,24,'uva','vinho')))
    s+= [re(x-90,y-42,180,9,'palha2'),ln(f'M{x+86} {y-40} L{x+102} {y-136} L{x+116} {y-138}','palha2',7)]+[t for u in(x-56,x+52) for t in(el(u,y-16,19,19,'ameixa'),aro(u,y-16,12,'palha',4),el(u,y-16,4.5,4.5,'am'))]           # carrinho de bagagem
    x=2532; s+= [el(x,596,118,8,'cin2'),re(x-108,532,216,9,'palha'),re(x-108,540,216,5,'palha2')]+[re(x-108,472+k*17,216,11,('palha','papel2')[k%2]) for k in range(3)]+[t for u in(x-92,x+82) for t in(re(u,468,9,128,'tpp'),re(u-8,590,26,6,'tpp'))]       # banco vazio
    x=3560; s+= [el(x,610,36,7,'cin2'),poly(f'M{x-30} 556 L{x+30} 556 L{x+20} 610 L{x-20} 610Z','lar'),poly(f'M{x+8} 556 L{x+30} 556 L{x+20} 610 L{x+6} 610Z','terra'),re(x-34,550,68,10,'pes')]
    R=random.Random(9)
    for i in range(34): a=R.uniform(3.2,6.2); d=R.uniform(8,54); s.append(folha(x+d*math.cos(a),548+d*math.sin(a),12,7,R.choice(['gr3','gr2','verd']),math.degrees(a)))
    s+= [el(round(x+R.uniform(-36,36)),round(520+R.uniform(-24,20)),6,6,R.choice(['cr','pes','am'])) for _ in range(12)]
    return s+[poly('M4000 618 L4032 612 L4036 624 L4004 630Z','cr'),poly('M4000 618 L4010 616 L4014 628 L4004 630Z','te2')]                                       # passagem esquecida no chão
def bichos():
    s=[]
    for x,y,d in((2676,600,1),(2716,618,-1),(3730,604,-1),(3778,620,-1),(4380,606,1)): s+= [el(x,y-2,13,3.7,'cin2'),el(x,y-12,14,9,'cr'),el(x-d*4,y-12,9,5,'cin2'),el(x+d*11,y-21,6,7,'cr'),poly(f'M{x-d*10} {y-14} L{x-d*26} {y-7} L{x-d*8} {y-7}Z','cin2'),re(x+d*16-2,y-20,4,4,'lar'),re(x-1,y-6,4,6,'lar')]
    x,y=470,622; s+= [el(x+4,y,50,8,'cin2'),poly(f'M{x-12} {y-74} Q{x+40} {y-70} {x+42} {y-6} L{x-16} {y-4}Z','lar'),poly(f'M{x+18} {y-60} Q{x+40} {y-50} {x+42} {y-6} L{x+16} {y-5}Z','terra'),re(x-16,y-54,11,52,'lar'),re(x-2,y-46,10,44,'terra'),el(x-12,y-3,10,5,'cr'),el(x+2,y-3,9,5,'cr2'),ln(f'M{x+40} {y-10} Q{x+62} {y-14} {x+60} {y-36}','terra',8)]
    return s+[el(x-10,y-88,22,19,'lar'),el(x-28,y-82,13,9,'cr'),el(x-38,y-86,5,4.5,'ameixa'),poly(f'M{x-6} {y-104} Q{x+14} {y-106} {x+13} {y-78} Q{x+4} {y-76} {x} {y-88}Z','ferr'),re(x-19,y-94,4.4,5,'preto'),re(x-20,y-70,26,6,'te')]                                    # cachorro à espera
# ---------- gente: pés em y=0
def homem(cam,x,y,c,c2,cv,pele,d,extra=(),k=1,grav='uva',calca=None): return [g(x,y,[el(2,3,58,9,'cin2'),*perna(-15,-190,calca or c),*perna(17,-190,calca or c2),*terno(c,c2,318,'cr',grav),*extra],k),cara(cam,x,y-356*k,cv,pele,d,'',k)]
def vestido(c,c2,a='p1',b='p2',barra=None): return [el(2,3,54,9,'cin2'),ln('M-14 -80 L-15 -14',b,12),ln('M14 -80 L16 -14',b,12),el(-18,-7,18,8,'ameixa'),el(18,-7,18,8,'preto'),poly('M-28 -236 L28 -236 L54 -74 Q0 -58 -54 -74Z',c),poly('M8 -236 L28 -236 L54 -74 Q36 -64 20 -63Z',c2),ln('M-14 -224 L-26 -72 M2 -224 L0 -68',c2,4),g(0,-206,mulher_busto(c,c2)),re(-32,-240,64,8,barra or c2)]
def pessoas():
    n='gente da plataforma'; s=[]
    # chefe da estação, com apito e bandeira enrolada
    s+= homem(n,908,610,'ameixa','preto',('bone','cin2'),'a',-1,[ln('M36 -292 L46 -230 L44 -188','preto',17),el(44,-180,9,9,'p2'),ln('M44 -196 L52 -96','palha',5),poly('M42 -188 L56 -186 L60 -112 L50 -100Z','gr3'),ln('M-36 -292 L-54 -262 L-28 -314','ameixa',17),el(-25,-322,9,8,'p1'),re(-36,-332,14,7,'am')]+[el(a,b,4,4,'am') for a in(-9,9) for b in(-262,-236,-210)],1,'am')
    # abraço de despedida
    x,y=1356,612; s+= [g(x,y,[el(4,4,92,11,'cin2'),*perna(-46,-190,'cin2'),*perna(-20,-190,'ameixa'),ln('M34 -80 L32 -16','p2',12),ln('M58 -80 L64 -16','p3',12),el(26,-8,17,8,'vinho'),el(68,-8,17,8,'vinho'),poly('M20 -240 Q8 -140 0 -74 Q46 -56 98 -78 Q84 -160 62 -240Z','pes'),poly('M44 -240 Q60 -140 62 -64 L98 -78 Q84 -160 62 -240Z','lar'),
      poly('M-46 -326 Q-70 -320 -68 -288 L-62 -176 Q-34 -166 -4 -178 L2 -290 Q0 -320 -20 -326Z','cin2'),poly('M-46 -326 Q-70 -320 -68 -288 L-62 -176 L-46 -172 Q-52 -260 -40 -326Z','ameixa'),poly('M22 -306 Q10 -300 10 -268 L18 -232 L62 -232 L68 -274 Q66 -300 50 -306Z','pes'),poly('M48 -306 Q66 -300 68 -274 L62 -232 L48 -232Z','lar'),re(-39,-344,17,20,'p3'),re(26,-322,16,20,'p3'),
      ln('M50 -290 L10 -288 L-44 -300','pes',16),el(-50,-301,10,9,'p1'),ln('M-40 -300 L-20 -256 L40 -258','cin2',19),el(52,-260,12,10,'p1')]),cara(n,x-28,y-380,('curto','vinho'),'a',1,''),cara(n,x+36,y-352,('ondas','ferr','terra'),'a',-1,'fecha')]+malas(1196,608,((0,0,76,54,'terra','ferr'),))
    # senhor com o jornal
    s+= homem(n,1610,604,'palha2','ferr',('careca','cin2'),'a',-1,[ln('M-34 -292 L-54 -238 L-40 -224','palha2',17),ln('M34 -292 L46 -240 L28 -226','ferr',17),poly('M-66 -276 L-8 -268 L-8 -190 L-66 -198Z','cr'),poly('M50 -276 L-8 -268 L-8 -190 L50 -198Z','cr2')]+[re(a,b,w,3.7,'cin') for a,b,w in((-58,-262,40),(-58,-250,40),(-58,-238,18),(-34,-238,16),(-58,-226,18),(-34,-226,16),(2,-260,38),(2,-248,38),(2,-236,38),(2,-224,24))]+[re(-60,-216,20,12,'cin2'),el(-64,-228,8,8,'p1'),el(50,-228,8,8,'p2')],1,'uva','ameixa')
    # mãe com menino, dando adeus a ninguém que se veja
    x=2020; s+= [g(x,606,vestido('ros','uva','p2','p3')),g(x,606,[ln('M34 -292 L50 -238 L62 -196','p3',13),ln('M-32 -292 L-46 -244 L-30 -216','p2',13),re(-54,-216,48,34,'ferr'),re(-54,-216,48,5,'am')]),cara(n,x,606-360,('ondas','preto','uva'),'b',-1)]
    x=2106; h=250; s+= [g(x,610,__import__('escola').crianca(h,'b','calca',('tp','tpp'),'curto','preto',2,'aceno'))]; ROSTOS.append((n,x-1,610-.77*h-37,'b',-1,''))
    return s
def ines():
    """acena com o lenço para o último vagão; o casaco tem um bolso grande"""
    n='Inês'; s=[el(4,4,70,11,'cin2'),ln('M-16 -80 L-18 -14','cr3',14),ln('M18 -80 L22 -14','cr3',14),el(-12,-7,20,9,'ameixa'),el(30,-7,20,9,'preto')]
    s+= [poly('M-28 -236 L28 -236 L56 -66 Q0 -50 -56 -66Z','uva'),poly('M-28 -236 L-8 -236 L-24 -56 Q-42 -60 -56 -66Z','vinho'),ln('M14 -90 L16 -58','vinho',5)]
    s+= [poly('M-22 -318 Q-44 -310 -42 -278 L-34 -230 L34 -230 L42 -278 Q42 -310 20 -318Z','uva'),poly('M-22 -318 Q-44 -310 -42 -278 L-34 -230 L-14 -230 Q-22 -280 -10 -318Z','vinho'),re(-34,-240,68,10,'ameixa'),re(-2,-242,14,14,'am'),re(1,-239,8,8,'ameixa'),re(-8,-338,17,22,'p3'),poly('M-20 -320 L2 -296 L22 -320 L14 -328 L-14 -328Z','cr'),poly('M-20 -320 L2 -296 L-4 -290 L-26 -310Z','cr2')]+[el(6,b,4,4,'am') for b in(-282,-262,-212,-184)]
    s+= [ln('M-32 -300 L-52 -244 L-26 -218','vinho',19),el(-22,-216,10,9,'p2')]                                                          # braço de trás, junto do corpo
    s+= [re(8,-170,38,42,'vinho'),re(8,-170,38,7,'ros')]                                                                                    # bolso
    s+= [ln('M30 -300 L62 -312','uva',20),ln('M62 -312 L74 -368','uva',17),re(65,-378,18,9,'cr'),el(75,-388,10,11,'p1'),poly('M70 -396 Q88 -420 116 -408 L128 -424 Q134 -396 112 -388 Q96 -378 80 -386Z','cr'),poly('M92 -392 Q112 -400 128 -424 Q134 -396 112 -388Z','cr2')]
    return [g(IX,CHAO,s,K),cara(n,IX,CHAO-374*K,('coque','cin2'),'a',1,'triste',K)]
def carretel(): return [g(IX,CHAO,[re(16,-196,24,7,'papel2'),re(18,-190,20,19,'te'),re(32,-190,6,19,'te2'),re(18,-184,20,3.4,'te2'),re(14,-174,28,6,'papel2'),ln('M36 -186 Q58 -170 50 -140 Q44 -120 54 -100','te',3.6)],K)]            # pista: carretel no bolso
def clara():
    """debruçada na janela aberta"""
    x,b=CX,JT+JA-4; s=[poly(f'M{x-42} {b} Q{x-46} {b-46} {x-20} {b-52} L{x+22} {b-52} Q{x+48} {b-46} {x+46} {b}Z','te'),poly(f'M{x+12} {b-52} L{x+22} {b-52} Q{x+48} {b-46} {x+46} {b} L{x+20} {b}Z','te2'),re(x-8,b-68,18,22,'p3'),poly(f'M{x-20} {b-54} L{x} {b-34} L{x+22} {b-54} L{x+14} {b-62} L{x-14} {b-62}Z','cr'),cara('Clara na janela',x+4,CY,('moca','ferr','terra'),'a',-1,'sorri',1.02)]
    s+= [ln(f'M{x+36} {b-38} L{x+50} {b-6} L{x+4} {b+2}','te2',17),el(x-4,b+2,11,8,'p2')]                                               # apoio no parapeito
    return s+[ln(f'M{x-30} {b-38} L{x-62} {b-58}','te',18),ln(f'M{x-62} {b-58} L{x-76} {b-116}','p1',13),re(x-73,b-70,18,8,'cr'),el(x-78,b-126,10,12,'p1'),re(x-88,b-144,5,16,'p1'),re(x-80,b-150,5,20,'p1'),re(x-72,b-146,5,18,'p1'),re(x-68,b-128,9,5,'p1')]
def fita(): return [laco(CX+24,CY-46,.66,12)]
def petalas():
    R=random.Random(6); return [re(R.randint(300,T//4)*4,R.randint(133,161)*4,8,4,R.choice(['cr','cr2','pes'])) for _ in range(60)]
C=[('céu',lambda:[]),('nuvens',nuvens),('morros e telégrafo',morros),('leito dos trilhos',leito),('fumaça',fumaca),('locomotiva',lambda:locomotiva()+maquinista()),('pista: locomotiva sem número',placa),('tênder',tender),('vagões',vagoes),('Clara na janela',clara),('fita de Clara',fita),('vapor',vapor),
 ('plataforma',lambda:[re(0,PL,T,140,'cin')]),('beiral',cobertura_ferro),('colunas',colunas),('relógio',relogio),('pista: relógio sem ponteiros',lambda:relogio(1)),('papéis no chão',petalas),('bagagem, banco e vaso',coisas),('pombos e cachorro',bichos),('gente da plataforma',pessoas),('Inês',ines),('pista: carretel no bolso',carretel)]
nomes=[n for n,_ in C]; baile.nomes=nomes
NO=[45,11,17,22]; SO=('pista: locomotiva sem número','pista: relógio sem ponteiros','pista: carretel no bolso','Clara na janela','fita de Clara')
def pinta(L,i):
    dx=i*W; y,x=np.mgrid[0:162,0:288]; X=x*4+dx; Y=y*4; b=BAY[y%4,x%4]
    e=lambda x0,y0,a,c,f:np.clip(1-np.hypot((X-x0)/a,(Y-y0)/c),0,1)*f
    L[0]=degrade(.2+Y/150+e(700,330,700,300,1.0)+e(4560,330,400,300,1.0)+(.5-b)*.3,('te','ceu1','ceu2','luz','luz','pes'))
    # lajes da plataforma, com a beira clara e a sombra do beiral
    m=np.array([0,12,26,44,68,98,140]); fy=Y-PL; t=np.clip(np.searchsorted(m,fy,'right')-1,0,5); lg=70+t*26; u=X+t*61; R=np.random.RandomState(8); r=R.uniform(-.42,.42,(6,80))[t,(u//lg).astype(int)%80]
    sol=np.where((X-Y*1.4)%1170<330,.9,0)*(X>1190)+(X<=1190)*.8; gp=1.35+r+sol+(.5-b)*.35-np.clip((X-2000)/2600,0,.3); ch=degrade(gp,('cin2','cin','cr3','cr2','cr')); junta=((fy-m[t]<4)&(fy>3))|((u%lg<4)&(fy>11))
    ch=np.where(junta,degrade(gp-.95,('cin2','cin','cr3','cr2')),ch); ch=np.where(fy<8,N().index('cr'),np.where(fy<12,N().index('cin2'),ch)); k=nomes.index('plataforma'); L[k]=np.where(L[k]>=0,ch,L[k])
if __name__=='__main__':
    for i in range(4):
        dx=i*W; ROSTOS.clear(); L=raster([f() for _,f in C],dx); pinta(L,i)
        for r in list(ROSTOS): carimba(L,dx,*r)
        exporta(f'estacao{i+1}',1941,nomes,L,SO,NO if i==3 else None)
