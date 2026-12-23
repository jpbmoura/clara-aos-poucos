"""7. O Baile, 1936: um salão só em três telas vizinhas: o palco e as mesas, os pares sob o lustre e o clarão no meio da pista."""
from motor import *
from escola import g,folha,cabelo,PELE
T=3*W; LX,BX=1728,2824; CHAO=600                                  # lustre e clarão
PISO=488
# ---------- salão
def papel():
    """papel de parede com losangos e frisos dourados"""
    s=[]
    for j in range(9):
        for x in range(-10+(j%2)*24,T,48): y=34+j*36; s+= [poly(f'M{x} {y-13} Q{x+3} {y-3} {x+10} {y} Q{x+3} {y+3} {x} {y+13} Q{x-3} {y+3} {x-10} {y} Q{x-3} {y-3} {x} {y-13}Z','uva')]
    return s
def frisos():
    s=[re(0,0,T,22,'cr2'),re(0,18,T,8,'am'),re(0,26,T,5,'palha2')]+[el(x+14,13,10,7,'cr3') for x in range(0,T,36)]+[re(x+30,6,5,12,'cr') for x in range(0,T,36)]
    s+= [re(0,368,T,120,'ferr'),re(0,362,T,10,'am'),re(0,370,T,5,'palha2'),re(0,474,T,14,'vinho'),re(0,474,T,4,'terra')]
    for x in range(12,T,96): s+= [re(x,388,76,74,'terra'),re(x+5,393,66,64,'ferr'),re(x+5,393,66,5,'vinho'),re(x+12,404,52,46,'terra'),re(x+12,446,52,4,'lar')]
    return s
def pilastra(x): return [re(x-22,30,44,458,'cr2'),re(x-22,30,10,458,'cr'),re(x+12,30,10,458,'cr3'),re(x-5,86,4,350,'cr3'),re(x-32,30,64,16,'am'),re(x-32,42,64,5,'palha2'),el(x-20,56,9,9,'am'),el(x+20,56,9,9,'am'),re(x-22,54,44,14,'palha'),re(x-28,466,56,22,'cr3'),re(x-28,466,56,5,'cr')]
def janela(x):
    """janelão com a noite lá fora e cortina presa"""
    s=[poly(f'M{x-62} 362 L{x-62} 130 Q{x} 58 {x+62} 130 L{x+62} 362Z','cr2'),poly(f'M{x-54} 356 L{x-54} 134 Q{x} 70 {x+54} 134 L{x+54} 356Z','tpp')]
    s+= [poly(f'M{x-54} 356 L{x-54} 306 Q{x-20} 290 {x+4} 308 Q{x+30} 286 {x+54} 304 L{x+54} 356Z','gr4')]+[re(x+a,b,4,4,c) for a,b,c in((-34,150,'cr'),(18,126,'luz'),(34,190,'cr'),(-16,212,'ceu1'),(-40,250,'luz'),(12,248,'cr'),(-6,160,'ceu1'))]+[re(x+a,b,7,9,'am') for a,b in((-26,322),(26,316))]
    s+= [re(x-3,78,6,280,'cr2'),re(x-54,204,108,5,'cr2'),re(x-54,284,108,5,'cr2')]
    for d in(-1,1): s+= [poly(f'M{x+d*76} 74 L{x+d*10} 74 Q{x+d*30} 190 {x+d*62} 250 Q{x+d*52} 310 {x+d*56} 372 L{x+d*82} 372Z','ros'),poly(f'M{x+d*76} 74 L{x+d*48} 74 Q{x+d*60} 180 {x+d*70} 250 Q{x+d*64} 310 {x+d*68} 372 L{x+d*82} 372Z','uva'),ln(f'M{x+d*28} 80 Q{x+d*44} 180 {x+d*62} 244','uva',4),re(x+d*66-14,246,28,8,'am'),ln(f'M{x+d*58} 254 L{x+d*56} 270','am',5)]
    s+= [poly(f'M{x-84} 62 L{x+84} 62 L{x+84} 92 Q{x+63} 112 {x+42} 92 Q{x+21} 112 {x} 92 Q{x-21} 112 {x-42} 92 Q{x-63} 112 {x-84} 92Z','ros'),re(x-88,56,176,11,'am')]+[ln(f'M{x+k*42} 70 L{x+k*42} 90','uva',4) for k in(-1,0,1)]
    return s
def espelho(x): return [el(x,206,58,92,'palha2'),el(x,206,54,88,'am'),el(x,206,44,78,'ceu1'),el(x+6,214,36,68,'ceu2'),ln(f'M{x-28} 190 L{x-4} 144 M{x-26} 224 L{x+14} 150','cr',5),el(x,114,20,11,'am'),el(x,112,8,7,'cr'),el(x,300,20,10,'am')]
def arandela(x): return [ln(f'M{x} 236 Q{x-2} 262 {x-20} 246 M{x} 236 Q{x+2} 262 {x+20} 246','am',5),el(x,232,8,12,'am')]+[t for d in(-20,20) for t in(re(x+d-4,222,8,22,'cr'),el(x+d,212,6,11,'am'),el(x+d,214,3.5,6,'cr'))]
def bandeirolas():
    """fios de bandeirinhas e balões de papel"""
    s=[]
    for a,b in((780,1240),(1240,1610),(2310,2700),(2950,T+20)):
        n=int((b-a)/34); f=lambda t:38+4*54*t*(1-t); s.append(ln(f'M{a} 38 Q{(a+b)/2} 146 {b} 38','cr3',3.7))
        for k in range(1,n): t=k/n; x=a+(b-a)*t; y=f(t); s.append(poly(f'M{x-11:.0f} {y:.0f} L{x+11:.0f} {y:.0f} L{x+11:.0f} {y+24:.0f} L{x:.0f} {y+15:.0f} L{x-11:.0f} {y+24:.0f}Z',('am','te','cr','pes','te2')[k%5]))
    for x,y,c,c2 in((1130,150,'lar','pes'),(1310,140,'te2','te'),(3190,146,'te2','te')):
        s+= [ln(f'M{x} {y-60} L{x} {y-26}','cr3',3.7),el(x,y,27,30,c),el(x-6,y-3,13,24,c2),re(x-12,y-32,24,6,'ameixa'),re(x-12,y+27,24,6,'ameixa')]+[ln(f'M{x-25} {y+k} Q{x} {y+k+6} {x+25} {y+k}',c,3.7) for k in(-12,0,12)]
    return s
def lustre():
    x=LX; s=[ln(f'M{x} 0 L{x} 60','am',6),el(x,30,11,13,'palha'),el(x,62,22,15,'am'),el(x,58,12,7,'luz'),re(x-6,70,12,68,'palha'),el(x,142,27,20,'am'),el(x-6,136,13,8,'luz'),el(x,166,9,10,'palha2')]
    for r,y,q in((164,132,16),(112,96,12),(58,166,10)):
        for d in(-1,1):
            s+= [ln(f'M{x} {y+14} Q{x+d*r*.55:.0f} {y+q+24} {x+d*r} {y}','am',6),ln(f'M{x} {y+2} Q{x+d*r*.5:.0f} {y-22} {x+d*r*.72:.0f} {y+12}','palha',4)]
            for u in((1,.62) if r>100 else(1,)): X=x+d*r*u; Y=y+(0 if u==1 else 13); s+= [el(X,Y+2,13,5,'palha'),re(X-5,Y-22,10,23,'cr'),el(X,Y-33,8,14,'am'),el(X,Y-31,4.5,9,'cr')]+[re(X-2,Y+7,4,9,'ceu1'),el(X,Y+20,4.5,6,'cr')]
    for k in range(-7,8): y=178-abs(k)*4.5; s+= [ln(f'M{x+k*17} {y-34+abs(k)*3} L{x+k*17} {y:.0f}','ceu2',3.7),el(x+k*17,round(y+5),4.5,7,('cr','ceu1')[k%2])]
    return s
def flores():                                                     # pista: as flores do casamento, num festão entre duas pilastras
    R=random.Random(4); s=[]; C=[('cr','am'),('pes','luz'),('cr','am'),('am','cr')]; f=lambda t:(1874+408*t,52+4*62*t*(1-t)); s.append(ln('M1874 52 Q2078 176 2282 52','tp',9))
    for k in range(58): x,y=f(k/57); s+= [folha(x+R.uniform(-8,8),y+R.uniform(-12,14),17,8,('tp','te2','tpp')[k%3],R.uniform(0,180))]
    for k in range(14):
        x,y=f((k+.5)/14); x=round(x/4)*4; y=round((y+(-5,6)[k%2])/4)*4; c,c2=C[k%4]; s+= [el(x+11*math.cos(b),y+11*math.sin(b),8.5,8.5,c) for b in [q*1.257-.3 for q in range(5)]]+[el(x,y,6,6,c2)]
    for x in(1874,2282): s+= [poly(f'M{x} 50 L{x-15} 112 L{x-2} 102 L{x+4} 116 L{x+9} 50Z','cr'),poly(f'M{x} 50 L{x-20} 36 L{x-20} 62Z M{x} 50 L{x+20} 36 L{x+20} 62Z','cr'),el(x,50,6,6,'cr3')]
    return s
# ---------- palco
def palco():
    s=[re(0,22,770,420,'ros')]
    for x in range(0,770,44): s+= [re(x+26,22,14,420,'uva'),re(x+38,22,6,420,'vinho'),re(x+6,22,4,420,'pes')]
    s+= [re(0,22,770,10,'vinho')]+[poly(f'M{x} 26 L{x+110} 26 Q{x+104} 92 {x+55} 96 Q{x+6} 92 {x} 26Z','ros') for x in range(0,770,110)]+[ln(f'M{x+3} 34 Q{x+10} 90 {x+55} 94 Q{x+100} 90 {x+107} 34','am',5) for x in range(0,770,110)]+[ln(f'M{x+16} 34 Q{x+24} 70 {x+55} 74 M{x+34} 34 Q{x+40} 50 {x+58} 52','uva',4) for x in range(0,770,110)]+[t for x in range(0,771,110) for t in(re(x-5,28,10,34,'am'),el(x,66,8,11,'palha'))]
    s+= [re(0,436,784,12,'lar'),re(0,446,784,5,'terra'),re(0,450,784,82,'vinho'),re(0,524,784,10,'palha2')]
    for x in range(10,770,86): s+= [re(x,462,70,54,'am'),re(x+4,466,62,46,'uva'),poly(f'M{x+35} 472 L{x+48} 489 L{x+35} 506 L{x+22} 489Z','am'),el(x+35,489,5,6,'ros')]
    for x in range(40,770,72): s+= [poly(f'M{x-14} 436 Q{x} 410 {x+14} 436Z','palha'),poly(f'M{x-8} 436 Q{x} 420 {x+8} 436Z','luz')]
    return s
def perna(x,y,c='ameixa'): return [ln(f'M{x} {y} L{x} -12',c,19),el(x+3,-6,17,9,'preto')]
def terno(c,c2,h,peito='cr',grav='uva'):
    """tronco de paletó, de frente; origem nos pés, h = altura dos ombros"""
    return [poly(f'M-20 {-h} Q-42 {-h+6} -42 {-h+34} L-36 {-h+152} Q0 {-h+162} 36 {-h+152} L42 {-h+34} Q42 {-h+6} 20 {-h}Z',c),poly(f'M8 {-h} L20 {-h} Q42 {-h+6} 42 {-h+34} L36 {-h+152} Q26 {-h+157} 14 {-h+158}Z',c2),poly(f'M-15 {-h-3} L15 {-h-3} L1 {-h+66}Z',peito),poly(f'M-10 {-h+4} L0 {-h+10} L10 {-h+4} L10 {-h+17} L0 {-h+11} L-10 {-h+17}Z',grav),re(-8,-h-16,17,18,'p3')]
def cabelo2(t,c,ch,p='a'):
    """penteados de 1936, virados para a esquerda; origem no meio do rosto"""
    p1,p2,p3=PELE[p]; f=[poly('M-31 -14 Q-34 14 -20 30 Q-6 41 8 34 Q28 22 31 -8 Q4 -42 -31 -14Z',p1),poly('M31 -8 Q28 22 8 34 Q2 37 -4 37 Q16 20 14 -20Z',p2),el(-14,13,7,5,'ros' if p!='d' else 'terra')]
    if t=='ondas': return [el(36,8,13,14,c),el(33,24,13,11,c)]+f+[poly('M-34 -8 Q-38 -50 4 -50 Q48 -48 45 4 Q46 24 36 33 L22 28 Q28 8 18 -10 Q6 -10 0 -22 Q-18 -12 -34 -8Z',c),ln('M-22 -28 Q-6 -42 8 -30 Q22 -20 32 -30 M26 -4 Q36 -12 42 -2 M28 14 Q36 8 42 16',ch,4.4)]
    if t=='pai': return f+[poly('M-28 -10 L-24 -34 L20 -34 L30 -4Z',p1),el(23,4,6,9,p2),poly('M-31 -14 Q-36 -46 4 -47 Q42 -46 38 0 Q36 14 29 18 L25 -6 Q16 -8 14 -24 L-18 -26 Q-28 -22 -31 -14Z',c),poly('M25 -6 L38 -8 Q38 10 29 18Z','cin'),ln('M-20 -34 Q0 -44 20 -36','cin',4.4)]
    if t=='moca': return [poly('M-4 -44 Q48 -48 45 6 Q50 48 40 72 Q22 80 8 64 L8 0Z',c),ln('M34 18 Q40 44 34 66',ch,4.4)]+f+[poly('M-34 2 Q-40 -50 4 -52 Q48 -50 45 8 Q45 32 40 52 L25 46 Q29 8 18 -12 Q2 -16 -6 -34 Q-20 -14 -34 2Z',c),poly('M-28 -18 Q-24 -42 0 -47 Q-12 -36 -16 -26Z',ch)]
    if t=='careca': return f+[el(23,4,6,9,p2),poly('M-30 -14 Q-28 -46 4 -46 Q36 -44 33 -8Z',p1),poly('M24 -12 Q38 -12 36 6 Q34 16 28 18 L25 0Z',c),ln('M-12 -34 Q0 -40 10 -36','cr',4)]
CB={'curto':'preto'}
ROSTOS=[]                                                         # (camada, x, y, pele, lado, tipo): preenchido ao montar a cena
def cara(cam,x,y,hair,pele='a',d=-1,tipo='',k=1):
    """cabeça pronta e registro do rosto a carimbar; hair: (tipo, cor[, luz])"""
    t,c,*ch=hair; ROSTOS.append((cam,x,y,pele,d,tipo)); s=cabelo2(t,c,ch[0] if ch else 'uva',pele) if t in('ondas','pai','moca','careca') else cabelo(*PELE[pele],t,c)
    return g(x,y,s,-d*k,k)
def fig(cam,x,y,k,corpo,hx,hy,hair,pele='a',d=-1,tipo=''): return [g(x,y,corpo,k),cara(cam,x+hx*k,y+hy*k,hair,pele,d,tipo,k)]
def musicos():
    n='músicos'; Y=440; s=[]
    # piano de armário e pianista, de lado
    s+= [re(20,268,54,172,'ferr'),re(20,268,10,172,'terra'),re(66,268,8,172,'vinho'),re(14,258,68,12,'terra'),re(74,350,52,14,'vinho'),re(76,344,50,8,'cr')]+[re(x,344,4,5,'preto') for x in range(82,124,9)]+[re(114,364,9,76,'ferr'),re(28,290,34,48,'vinho'),re(32,294,26,40,'ferr'),re(26,240,12,18,'cr'),el(32,232,6,11,'am'),el(32,234,3.5,6,'cr')]
    s+= [re(168,382,66,9,'terra'),re(174,390,8,50,'ferr'),re(220,390,8,50,'ferr')]
    s+= [ln('M196 372 L150 370 L146 428','ameixa',20),el(138,432,18,9,'preto'),poly('M176 256 Q214 252 222 296 L222 380 L176 380 Q166 300 176 256Z','ameixa'),poly('M206 258 Q222 272 222 296 L222 380 L206 380Z','preto'),re(188,238,17,20,'p3'),poly('M178 256 L190 262 L198 252 L190 248Z','cr'),ln('M192 280 L158 318 L122 338','ameixa',17),el(114,340,9,7,'p2'),cara(n,192,204,('curto','preto'),'b',-1)]
    # violão, sentado
    x=338; s+= [re(x-34,382,72,9,'terra'),re(x-30,390,8,50,'ferr'),re(x+26,390,8,50,'ferr'),ln(f'M{x-12} 372 L{x-34} 380 L{x-30} 428','tp',21),ln(f'M{x+14} 372 L{x+36} 384 L{x+30} 428','tpp',21),el(x-34,433,17,8,'preto'),el(x+34,433,17,8,'preto'),g(x,Y,terno('tp','tpp',188,'cr','ros'))]
    s+= [el(x-20,350,34,28,'terra'),el(x+12,342,26,22,'terra'),el(x-22,350,27,21,'lar'),el(x+11,342,20,16,'lar'),el(x-6,346,9,9,'ameixa'),re(x-40,342,6,16,'vinho'),poly(f'M{x+30} 330 L{x+92} 298 L{x+97} 307 L{x+34} 342Z','vinho'),poly(f'M{x+90} 292 L{x+108} 284 L{x+113} 298 L{x+96} 308Z','ferr'),ln(f'M{x-36} 350 L{x+94} 301','cr2',3)]
    s+= [ln(f'M{x-34} 276 L{x-50} 316 L{x-14} 338','tp',17),el(x-8,342,9,8,'p3'),ln(f'M{x+34} 276 L{x+60} 306 L{x+64} 312','tpp',17),el(x+68,312,9,8,'p3'),cara(n,x,204,('crespo','preto'),'c',1)]
    # flauta, em pé
    x=482; s+= [g(x,Y,[*perna(-14,-170),*perna(16,-170,'preto'),*terno('uva','vinho',282,'cr','ameixa')]),ln(f'M{x+34} 184 L{x+46} 222 L{x+16} 204','vinho',17),ln(f'M{x-36} 184 L{x-62} 212 L{x-58} 150','uva',17),ln(f'M{x-76} 146 L{x+4} 134','cr',6),ln(f'M{x-76} 149 L{x+4} 137','cin',3),el(x-58,142,9,8,'p1'),el(x-20,142,9,8,'p2'),cara(n,x,122,('curto','ferr'),'a',-1,'flauta')]
    # pandeiro, em pé
    x=606; s+= [g(x,Y,[*perna(-14,-164,'cin2'),*perna(16,-164,'ameixa'),*terno('cr2','cr3',270,'cr','te2')]),ln(f'M{x-34} 196 L{x-44} 236 L{x-12} 244','cr2',17),ln(f'M{x+34} 196 L{x+54} 226 L{x+44} 206','cr3',17),el(x+10,238,34,34,'palha'),el(x+10,238,27,27,'cr'),el(x+16,243,18,17,'cr2')]+[el(x+10+31*math.cos(a),238+31*math.sin(a),5,5,'am') for a in [k*1.047+.3 for k in range(6)]]+[el(x-14,250,9,8,'p3'),el(x+42,208,10,9,'p3'),cara(n,x,134,('careca','cin2'),'c',1)]
    return s
def partitura():                                                  # pista: partitura vazia na estante
    x=712; return [poly(f'M{x-40} 292 L{x-3} 298 L{x-3} 350 L{x-40} 344Z','cr'),poly(f'M{x+34} 292 L{x-3} 298 L{x-3} 350 L{x+34} 344Z','cr2'),re(x-5,298,4,52,'cr3')]
def estojos():                                                    # estojos dos músicos encostados no palco
    return [el(300,592,170,9,'ferr'),poly('M168 588 Q160 540 206 540 Q232 540 246 554 Q262 542 290 548 L404 556 L404 580 L290 588Z','preto'),poly('M176 572 Q174 550 206 550 Q230 550 246 562 Q264 550 290 556 L396 562 L396 566 L176 576Z','ameixa'),re(268,552,8,34,'am'),re(330,556,8,26,'am'),re(214,536,24,5,'palha2'),re(520,564,92,22,'vinho'),re(520,564,92,5,'ros'),re(536,564,6,22,'am'),re(590,564,6,22,'am'),re(556,557,20,7,'palha2'),el(566,590,54,5,'ferr')]
def estante(): x=712; return [re(x-6,346,6,86,'palha2'),ln(f'M{x-3} 408 L{x-28} 440 M{x-3} 408 L{x+22} 440','palha2',5),poly(f'M{x-46} 298 L{x+40} 298 L{x+36} 354 L{x-42} 354Z','palha2'),re(x-48,350,90,7,'palha')]
# ---------- mesas
def mesa(x,y):
    s=[el(x,y+4,70,10,'ameixa'),poly(f'M{x-66} {y-96} L{x+66} {y-96} Q{x+74} {y-40} {x+60} {y-2} L{x+34} {y-10} L{x+16} {y} L{x-10} {y-10} L{x-32} {y} L{x-60} {y-4} Q{x-74} {y-40} {x-66} {y-96}Z','cr'),poly(f'M{x+24} {y-96} L{x+66} {y-96} Q{x+74} {y-40} {x+60} {y-2} L{x+34} {y-10} L{x+26} {y-5}Z','cr3'),ln(f'M{x-34} {y-84} L{x-36} {y-10} M{x} {y-84} L{x-2} {y-14}','cr2',5),el(x,y-97,69,13,'cr'),el(x+4,y-96,56,8,'cr2')]
    s+= [re(x-5,y-122,10,24,'palha'),poly(f'M{x-22} {y-120} L{x+22} {y-120} L{x+13} {y-146} L{x-13} {y-146}Z','am'),poly(f'M{x-16} {y-122} L{x+2} {y-122} L{x} {y-143} L{x-10} {y-143}Z','luz')]
    for d,c in((-38,'ros'),(40,'papel2')): s+= [poly(f'M{x+d-8} {y-126} L{x+d+8} {y-126} L{x+d+3} {y-112} L{x+d-3} {y-112}Z',c),re(x+d-2,y-113,4,13,'cr'),re(x+d-7,y-101,14,4,'cr'),re(x+d-8,y-129,16,4,'cr')]
    return s
def mulher_busto(c,c2): return [poly('M-18 -112 Q-38 -106 -40 -70 L-32 30 L32 30 L40 -70 Q38 -106 18 -112Z',c),poly('M8 -112 L18 -112 Q38 -106 40 -70 L32 30 L12 30Z',c2),poly('M-19 -114 L19 -114 L0 -86Z','p1'),re(-8,-128,17,18,'p3')]+[el(a,b,3.7,3.7,'cr') for a,b in((-12,-108),(-5,-99),(4,-98),(12,-107))]
def mesas():
    n='mesas e convidados'; s=[]
    for x,c,c2,h,pl,d,m in((856,'ameixa','preto',('curto','vinho'),'a',1,1),(978,'te2','tp',('ondas','palha2','palha'),'a',-1,0),(1062,'papel2','palha2',('ondas','preto','uva'),'b',1,0)):
        y=470; s+= [re(x-34,352,68,130,'ferr'),re(x-28,358,56,120,'vinho')]+[g(x,y,terno(c,c2,112) if m else mulher_busto(c,c2)),cara(n,x,y-150,h,pl,d)]
        s+= [ln(f'M{x+d*34} 390 L{x+d*50} 426 L{x+d*22} 440',c2 if d>0 else c,16) if m else ln(f'M{x+d*34} 390 L{x+d*46} 424 L{x+d*20} 440','p1' if pl=='a' else 'p2',12)]
    return s+mesa(916,556)+mesa(1078,566)
# ---------- pares: ele à esquerda, ela à direita; pés em y=0
def par(cam,x,y,k,ele,ela,he,ha,pe='a',pa='a',d=1):
    """d=-1 espelha o par"""
    c,c2=ele; v,v2,v3=ela; p1,p2,p3=PELE[pa]; q1,q2,q3=PELE[pe]
    s=[el(6,4,104,13,'ameixa'),ln('M-62 -300 L-104 -318',c2,18),el(-114,-324,11,10,q1),el(-117,-334,9,7,p1)]                                          # mãos dadas, do outro lado
    s+= [poly('M-66 -200 L-18 -200 L-8 -14 L-34 -14 L-42 -150 L-58 -14 L-86 -14Z',c2),el(-80,-7,22,9,'preto'),el(-14,-7,22,9,'preto')]
    s+= [ln('M44 -70 L40 -16',p3 if pa in'cd' else 'cr3',12),ln('M66 -70 L80 -18',p2,12),el(34,-8,17,8,v3),el(84,-10,15,8,v3)]
    s+= [poly('M22 -236 Q6 -130 -4 -66 Q20 -44 46 -56 Q74 -38 124 -62 Q92 -140 60 -236Z',v),poly('M46 -236 Q64 -130 74 -50 Q100 -48 124 -62 Q92 -140 60 -236Z',v2),ln('M30 -220 Q20 -130 20 -58 M40 -220 Q42 -130 48 -60',v2,4.4),ln('M-4 -68 Q20 -46 46 -58 Q74 -40 124 -64',v3,6)]
    s+= [poly('M-52 -336 Q-76 -330 -74 -300 L-70 -186 Q-40 -178 -12 -188 L-8 -300 Q-10 -330 -28 -336Z',c),poly('M-52 -336 Q-76 -330 -74 -300 L-70 -186 L-54 -183 Q-58 -270 -46 -336Z',c2),re(-46,-352,17,20,q3),poly('M-50 -338 L-26 -340 L-20 -326 L-34 -322Z','cr')]
    s+= [poly('M22 -306 Q12 -300 14 -268 L22 -232 L60 -232 L64 -272 Q62 -300 48 -306Z',v),poly('M46 -306 Q62 -300 64 -272 L60 -232 L46 -232Z',v2),re(27,-322,16,20,p3),re(20,-240,42,8,v3)]
    s+= [ln('M44 -292 L14 -280 L-26 -318',p1,12),el(-32,-322,10,8,p1),ln('M-50 -312 L-32 -254 L10 -250',c,19),re(6,-260,7,20,'cr'),el(24,-250,13,10,q1)]
    return [g(x,y,s,d*k,k),cara(cam,x-d*36*k,y-388*k,he,pe,d,'',k),cara(cam,x+d*36*k,y-358*k,ha,pa,-d,'fecha' if ha[1]=='palha2' else '',k)]
def pares_fundo():
    n='pares ao fundo'; return par(n,1452,538,.86,('ameixa','preto'),('pes','lar','cr'),('curto','preto'),('ondas','ferr','terra'),'b','a')+par(n,1992,540,.86,('tp','tpp'),('luz','am','cr'),('careca','cin2'),('ondas','preto','uva'),'a','b',-1)+par(n,2414,540,.86,('uva','vinho'),('te2','tp','ceu1'),('curto','ferr'),('ondas','vinho','ros'),'a','a')
def pares_frente():
    n='pares na frente'; return par(n,1276,612,1,('cin2','ameixa'),('ceu1','te2','cr'),('curto','vinho'),('coque','ameixa'),'a','a',-1)+par(n,1716,614,1.02,('preto','ameixa'),('cr','cr3','am'),('crespo','preto'),('ondas','palha2','palha'),'c','a')+par(n,2166,614,1,('ferr','vinho'),('ros','uva','cr'),('curto','preto'),('crespo','preto'),'d','c')
# ---------- terceira tela
def cadeira(x,y=560): return [re(x-32,y-150,9,150,'palha'),re(x+23,y-150,9,150,'palha2'),re(x-32,y-152,64,9,'am'),el(x,y-116,18,22,'palha'),el(x,y-116,12,16,'ros'),re(x-34,y-74,68,14,'ros'),re(x-34,y-64,68,6,'uva'),re(x-34,y-58,68,5,'am'),re(x-32,y-56,7,56,'am'),re(x+25,y-56,7,56,'palha')]
def cadeiras(): return [t for x in(2596,3034,3114,3194,3274,3354) for t in cadeira(x)]
def bolsa(): x=3114; return [ln(f'M{x-14} 470 Q{x} 428 {x+14} 470','ameixa',5),poly(f'M{x-28} 466 L{x+28} 466 L{x+32} 494 Q{x} 502 {x-32} 494Z','tp'),poly(f'M{x+8} 466 L{x+28} 466 L{x+32} 494 Q{x+20} 499 {x+10} 499Z','tpp'),re(x-28,462,56,7,'am'),el(x,472,6,6,'luz')]      # pista: bolsa sozinha
def convidados():
    n='convidados na parede'; s=[]
    for x,y,k,c,c2,h,pl,d,m in((3234,548,.9,'te2','tp',('ondas','cin2','cin'),'a',-1,0),(3400,556,.95,'ameixa','preto',('curto','cin2'),'a',-1,1)):
        if m: s+= fig(n,x,y,k,[*perna(-15,-190,c),*perna(17,-190,c2),*terno(c,c2,318,'cr','te2'),ln('M-36 -290 L-46 -236 L-12 -224',c,17),el(-6,-224,9,8,'p1'),re(-11,-248,9,22,'papel2'),ln('M36 -290 L46 -226 L44 -200',c2,17),el(44,-190,9,9,'p2')],0,-356,h,pl,d)
        else: s+= fig(n,x,y,k,[ln('M-14 -60 L-14 -14','cr3',12),ln('M14 -60 L16 -14','cr3',12),el(-18,-7,18,8,'ameixa'),el(18,-7,18,8,'preto'),poly('M-30 -240 L30 -240 L50 -58 Q0 -44 -50 -58Z',c),poly('M10 -240 L30 -240 L50 -58 Q34 -50 20 -50Z',c2),*[t.replace('PLACE','') for t in [g(0,-210,mulher_busto(c,c2))]],ln('M-34 -290 L-44 -250 L-10 -238','p1',12),ln('M34 -290 L42 -250 L6 -234','p2',12),poly('M-22 -258 L6 -266 L-6 -232Z','cr'),re(-34,-244,68,9,'am')],0,-360,h,pl,d)
    return s
KC=1.17
def clara_e_pai():
    """dançam de mãos dadas; ele à esquerda, ela cantando à direita"""
    n='Clara e o pai'; s=[el(-74,4,70,11,'ferr'),el(82,4,78,11,'ferr')]
    # braços de trás, erguidos
    s+= [ln('M-46 -306 L-20 -340 L-2 -366','vinho',17),ln('M50 -284 L26 -318 L6 -360','p2',11)]
    # Augusto
    s+= [poly('M-102 -196 L-50 -196 L-34 -14 L-60 -14 L-74 -150 L-88 -14 L-116 -14Z','ameixa'),poly('M-62 -196 L-50 -196 L-34 -14 L-46 -14Z','preto'),el(-108,-7,23,10,'preto'),el(-38,-7,23,10,'preto'),ln('M-116 -10 L-104 -13 M-46 -10 L-34 -13','uva',4)]
    s+= [poly('M-90 -330 Q-114 -324 -113 -294 L-108 -180 Q-76 -170 -44 -182 L-38 -296 Q-40 -324 -62 -330Z','uva'),poly('M-90 -330 Q-114 -324 -113 -294 L-108 -180 L-92 -176 Q-98 -270 -84 -330Z','vinho'),re(-83,-346,17,20,'p3'),poly('M-90 -332 L-60 -333 L-58 -276Z','cr'),poly('M-74 -326 L-62 -326 L-58 -284 L-66 -290Z','ameixa'),poly('M-90 -332 L-98 -314 L-72 -262 L-66 -262Z','ros'),re(-104,-290,14,5,'cr'),re(-101,-296,7,7,'cr')]+[el(-58,b,4,4,'am') for b in(-248,-222)]
    # Clara, 18 anos
    s+= [ln('M66 -80 L56 -18','p2',13),ln('M92 -80 L106 -22','p2',13),el(50,-8,18,9,'cr'),el(110,-12,17,9,'cr3'),re(46,-22,20,5,'cr3')]
    s+= [poly('M58 -226 Q36 -140 14 -78 Q34 -52 62 -66 Q88 -44 116 -62 Q140 -52 164 -80 Q130 -150 100 -226Z','te'),poly('M84 -226 Q104 -130 112 -58 Q140 -52 164 -80 Q130 -150 100 -226Z','te2'),ln('M66 -210 Q50 -130 44 -66 M80 -210 Q82 -130 84 -60','te2',5),ln('M14 -80 Q34 -54 62 -68 Q88 -46 116 -64 Q140 -54 164 -82','cr',8)]
    s+= [poly('M62 -300 Q50 -294 52 -262 L58 -222 L100 -222 L106 -266 Q106 -294 92 -300Z','te'),poly('M88 -300 Q106 -294 106 -266 L100 -222 L86 -222Z','te2'),re(68,-316,17,20,'p3'),poly('M58 -302 L77 -284 L96 -302 L88 -308 L66 -308Z','cr'),re(56,-231,46,9,'cr'),el(54,-284,11,13,'te'),el(103,-284,11,13,'te2')]
    # braços da frente, mãos dadas embaixo
    s+= [ln('M-94 -300 L-74 -244 L-22 -238','uva',19),re(-26,-248,7,20,'cr'),ln('M100 -276 L78 -236 L14 -236','p1',12),el(-8,-238,12,10,'p1'),el(8,-236,11,9,'p1'),ln('M-4 -244 L4 -243','p3',3.6)]
    s+= [el(-4,-372,11,10,'p2'),el(6,-374,10,9,'p1')]
    x,y=BX,CHAO+10; return [g(x,y,s,KC),cara(n,x-72*KC,y-382*KC,('pai','cin2'),'a',1,'bigode',KC),cara(n,x+74*KC,y-352*KC,('moca','ferr','terra'),'a',-1,'canta',KC)]
def fita(): return [laco(BX+96*KC,CHAO+10-396*KC,.74,12)]
def brilhos():
    R=random.Random(6); s=[]
    for i in range(46): x,y=BX+R.gauss(0,150),R.uniform(60,560); s.append(re(round(x/4)*4,round(y/4)*4,4,4,R.choice(['cr','luz','am'])))
    for i in range(70): x=R.uniform(790,T); s.append(re(round(x/4)*4,round(R.uniform(500,644)/4)*4,R.choice([4,8]),4,R.choice(['am','te','cr','pes'])))     # confete
    return s
def moldura_parede(): return [t for x in(800,1240,1610,1846,2310,2700,2950,3420) for t in pilastra(x)]
C=[('parede',lambda:[]),('papel de parede',papel),('janelas e espelhos',lambda:janela(1010)+janela(1424)+janela(2504)+espelho(1996)+espelho(2160)+janela(3100)+espelho(3276)),('pista: flores do casamento',flores),('frisos e lambris',frisos),('pilastras',moldura_parede),('arandelas',lambda:[t for x in(2078,2610) for t in arandela(x)]),('bandeirolas',bandeirolas),
 ('piso',lambda:[re(0,PISO,T,170,'ferr')]),('palco',palco),('músicos',musicos),('estante',estante),('pista: partitura vazia',partitura),('estojos',estojos),('mesas e convidados',mesas),('pares ao fundo',pares_fundo),('lustre',lustre),('cadeiras',cadeiras),('pista: bolsa sozinha',bolsa),('convidados na parede',convidados),('brilhos e confete',brilhos),('pares na frente',pares_frente),('Clara e o pai',clara_e_pai),('fita de Clara',fita)]
nomes=[n for n,_ in C]; cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros',k='preto',f='ferr',c='cin2',g='cin')
NO=[29,8,32,45]; SO=('pista: flores do casamento','pista: partitura vazia','pista: bolsa sozinha','Clara e o pai','fita de Clara')
def luz(X,Y): h=lambda x,y,r,f:np.clip(1-np.hypot((X-x)*.8,(Y-y))/r,0,1)*f; return h(LX,130,430,2.6)+h(BX,250,420,1.25)+h(380,240,420,1.5)+h(1010,330,260,.9)
def pinta(L,i):
    dx=i*W; y,x=np.mgrid[0:162,0:288]; X=x*4+dx; Y=y*4; b=BAY[y%4,x%4]; lz=luz(X,Y)
    L[0]=degrade(.75+lz+(.5-b)*.35,('ameixa','vinho','uva','ros','pes','luz')[1:])
    k=nomes.index('papel de parede'); L[k]=np.where((L[k]>=0),np.maximum(np.minimum(degrade(.2+lz*.9+(.5-b)*.35,('ameixa','vinho','uva','ros','pes')),99),0),-1)
    # assoalho em espinha, encerado: reflexo das luzes e sombra dos cantos
    m=np.array([0,8,18,30,46,66,92,124,170]); fy=Y-PISO; t=np.clip(np.searchsorted(m,fy,'right')-1,0,7); lg=90+t*26; u=X+t*137%lg*1.7; R=np.random.RandomState(8); r=R.uniform(-.38,.38,(8,64))[t,(u//lg).astype(int)%64]
    junta=((fy-m[t]<4)&(fy>3))|((u%lg<4)&(fy>18))
    e=lambda x0,y0,a,c,f:np.clip(1.25-np.hypot((X-x0)/a,(Y-y0)/c),0,1)*f
    gp=1.25+r+e(LX,570,420,80,1.0)+e(BX,596,330,70,3.0)+e(1010,570,200,60,.5)+(.5-b)*.45-np.clip((540-Y)/60,0,1)*.4; ch=degrade(gp,('vinho','ferr','terra','lar','pes','luz')); ch=np.where(junta,degrade(gp-.95,('vinho','ferr','terra','lar','pes')),ch); k=nomes.index('piso'); L[k]=np.where(L[k]>=0,ch,L[k])
def carimba(L,dx,cam,x,y,pele,d,tipo):
    cx,cy=int(x-dx)//4,int(y)//4; esc=pele in'cd'
    if not 9<cx<279: return
    c=L[nomes.index(cam)]; f=lambda m,u,v: carimbo(c,m,cx+(u if d<0 else -u-len(m[0])+1),cy+v,cor)
    ol='kk' if esc else 'vv'; e=['wk','kk','kk'] if esc else ['wa','aa','aa']
    if tipo in('fecha','canta'): f(['.aa','a..'] if d<0 else ['aa.','..a'],-7,0); f(['.aa.','a..a'],-1,0)
    else: f(e,-6,-1); f(e,0,-1)
    s=['ccc'] if tipo=='bigode' else [ol]; f(s,-7 if tipo=='bigode' else -6,-3); f(s,0,-3); f(['p' if not esc else 'v'],-3,2)
    if tipo=='bigode': f(['.cccc.','cccccc'],-6,4); f(['...v','vvv.'] if d<0 else ['v...','.vvv'],-5,6)
    elif tipo=='canta': f(['.vv.','vwwv','vrrv','.vv.'],-6,4)
    elif tipo=='flauta': f(['vv'],-5,5)
    else: f(['..v','vv.'] if d<0 else ['v..','.vv'],-4,5)
if __name__=='__main__':
    for i in range(3):
        dx=i*W; ROSTOS.clear(); L=raster([f() for _,f in C],dx); pinta(L,i)
        for r in list(ROSTOS): carimba(L,dx,*r)
        exporta(f'baile{i+1}',1936,nomes,L,SO,NO if i==2 else None)
