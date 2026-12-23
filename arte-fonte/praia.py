from motor import *
laco0=laco
def g(x,y,s,kx=1,ky=None): return f'<g transform="translate({x} {y}) scale({kx} {ky or abs(kx)})">'+''.join(s)+'</g>'
def nuvens():
    s=[]
    for x,y,w in((60,40,150),(420,150,120),(560,40,90),(930,140,150),(1090,36,110),(1210,150,90),(1480,44,120),(1560,92,60),(1880,44,110),(1960,190,60),(2080,60,70)):      # fiapos
        s+= [re(x,y,w,4,'ceu2' if x<900 else 'cr'),re(x+20,y+8,w*.5,4,'ceu2' if x<900 else 'cr2'),re(x-16,y-6,w*.3,4,'ceu2' if x<900 else 'cr')]
    for x,y,k in((230,92,1.15),(790,64,.85),(1300,84,.8),(2050,128,1.15)):
        s+= [el(x,y+3*k,96*k,18*k,'cr3'),el(x,y,92*k,17*k,'cr2'),el(x-34*k,y-14*k,42*k,22*k,'cr2'),el(x+26*k,y-18*k,50*k,26*k,'cr2'),el(x+6*k,y-6*k,84*k,14*k,'cr'),el(x-28*k,y-18*k,36*k,18*k,'cr'),el(x+32*k,y-24*k,44*k,20*k,'cr'),el(x-52*k,y+2*k,20*k,7*k,'cr'),ln(f'M{x-20*k} {y+4*k} q{16*k} {-12*k} {34*k} {-2*k} M{x+26*k} {y-2*k} q{12*k} {-10*k} {28*k} 0','cr3',4),re(x-130*k,y+16*k,70*k,4,'cr2'),re(x+70*k,y+14*k,60*k,4,'cr2')]
    return s
def sol(): return [el(1728,190,122,122,'luz'),el(1728,190,96,96,'cr')]
def horizonte():
    """serra e vila ao longe, claras por causa da distância"""
    s=[poly('M0 300 L0 226 Q90 196 170 214 Q260 176 360 214 Q470 188 560 222 Q650 178 760 206 Q860 170 960 210 Q1080 182 1180 224 Q1290 202 1400 244 Q1500 262 1580 288 L1580 340 L0 340Z','ceu2'),poly('M0 320 L0 256 Q120 226 240 250 Q400 226 560 252 Q700 224 860 250 Q1010 232 1160 258 Q1320 246 1460 288 L1460 340 L0 340Z','grama')]
    s+= [poly('M1880 320 Q1990 250 2090 262 Q2200 232 2304 250 L2304 340 L1880 340Z','ceu2'),poly('M1930 320 Q2040 276 2304 280 L2304 340 L1930 340Z','grama')]
    R=random.Random(12)
    for i in range(34): x=R.choice([R.uniform(560,1440),R.uniform(1960,2130)]); y=262+R.uniform(-6,12)+max(0,(x-1200)*.1 if x<1500 else 12); s+= [el(x,y,R.uniform(9,16),R.uniform(7,11),'gr2'),re(x-6,y-6,8,4,'grama')]
    for x,y,w,h,t in((1006,236,28,24,'terra'),(1040,228,24,32,'ferr'),(1070,240,32,22,'terra'),(1108,232,24,30,'terra'),(1138,244,28,20,'ferr'),(1208,250,26,20,'terra'),(616,240,26,22,'terra'),(2010,266,26,20,'terra'),(2050,262,28,24,'ferr')):
        s+= [re(x,y,w,h,'cr2'),re(x+w-8,y,8,h,'cr3'),poly(f'M{x-5} {y+1} L{x+w/2} {y-14} L{x+w+5} {y+1}Z',t),re(x+5,y+8,5,6,'uva')]
    return s+[re(1086,190,20,60,'cr2'),re(1100,190,6,60,'cr3'),poly('M1082 192 L1096 160 L1110 192Z','ferr'),re(1093,204,6,10,'uva'),re(1094,150,4,12,'vinho')]
def cercadunas():
    """cerca torta de ripas que segura a areia das dunas"""
    s=[]; R=random.Random(4)
    for a,b,y0,y1 in((566,650,326,346),(1000,1260,322,340),(2010,2150,318,334)):
        n=int((b-a)/20); f=lambda x:y0+(y1-y0)*(x-a)/(b-a)
        s+= [ln(f'M{a} {f(a)-22:.0f} L{b} {f(b)-22:.0f} M{a} {f(a)-8:.0f} L{b} {f(b)-8:.0f}','palha2',4)]
        for k in range(n+1): x=a+k*20; t=R.uniform(-4,4); s+= [ln(f'M{x} {f(x)+4:.0f} L{x+t:.0f} {f(x)-36+R.uniform(-5,5):.0f}','palha',7),ln(f'M{x+3} {f(x)+4:.0f} L{x+t+3:.0f} {f(x)-32:.0f}','palha2',3.7)]
    return s
def castelo():
    x,y=470,520; s=[el(x+6,y+4,92,11,'areia3')]
    s+= [poly(f'M{x-76} {y+4} L{x-62} {y-34} L{x+62} {y-34} L{x+78} {y+4}Z','areia2'),poly(f'M{x+22} {y-34} L{x+62} {y-34} L{x+78} {y+4} L{x+30} {y+4}Z','areia3'),poly(f'M{x-76} {y+4} L{x-62} {y-34} L{x-50} {y-34} L{x-60} {y+4}Z','luz')]
    for u,h,w in((-48,38,28),(0,62,34),(46,38,28)):
        X=x+u-w/2; Y=y-30-h; s+= [re(X,Y,w,h,'areia2'),re(X,Y,6,h,'luz'),re(X+w-9,Y,9,h,'areia3')]+[re(X-4+k*(w+8-9)/2,Y-10,9,11,('luz','areia2','areia3')[k]) for k in range(3)]+[re(X-4,Y-1,w+8,5,'areia2'),re(X+w/2-3,Y+14,6,10,'vinho')]
    s+= [el(x,y-6,11,16,'vinho'),re(x-11,y-6,22,12,'vinho'),ln(f'M{x} {y-102} L{x} {y-134}','ferr',4),poly(f'M{x+2} {y-134} L{x+28} {y-126} L{x+2} {y-116}Z','lar'),re(x-40,y-20,8,4,'areia3'),re(x+34,y-20,8,4,'terra')]
    u,v=x+126,y+12; s+= [el(u+4,v,34,7,'areia3'),ln(f'M{u-29} {v-56} Q{u} {v-98} {u+29} {v-56}','cr2',5),poly(f'M{u-32} {v-56} L{u+32} {v-56} L{u+24} {v} L{u-24} {v}Z','te'),poly(f'M{u+16} {v-56} L{u+32} {v-56} L{u+24} {v} L{u+13} {v}Z','te2'),el(u,v-56,32,7,'tp'),re(u-32,v-52,64,4,'ceu1')]                # baldinho
    return s+[ln(f'M{x-122} {y-34} L{x-104} {y+2}','palha2',5),poly(f'M{x-112} {y-4} L{x-98} {y-10} L{x-88} {y+10} L{x-100} {y+14}Z','lar'),re(x-130,y-40,14,6,'palha2')]
def pegadas():
    s=[]
    for i in range(15):
        x=1190+i*24; y=476+math.sin(i*.6)*10+(i%2)*13; s+= [el(x,y,7,3.8,'areia3'),re(x+7,y-3,4,4,'areia2')]
    for i in range(12):
        x=2010+i*25; y=470+math.sin(i*.5)*9+(i%2)*12; s+= [el(x,y,7,3.8,'areia3'),re(x-10,y-3,4,4,'areia2')]
    for x,y,c in((90,470,'terra'),(150,520,'cin'),(196,440,'cr2'),(590,480,'cin'),(1000,470,'cr2'),(1090,560,'cin'),(1420,470,'cin'),(1456,476,'terra'),(2080,520,'cin'),(2120,440,'terra'),(2230,500,'cin'),(2256,506,'cr3')): s+= [el(x+3,y+4,11,4,'areia3'),el(x,y,8,6,c),re(x-5,y-5,5,4,'cr')]   # seixos
    for x,y in((100,560),(2190,556)): s+= [ln(f'M{x} {y} L{x+15*math.cos(a):.0f} {y+11*math.sin(a):.0f}','terra',7) for a in [k*1.257-1.57 for k in range(5)]]+[el(x,y,6,5,'lar')]     # estrelas-do-mar
    return s
def algas():
    s=[]
    for x,y in((330,574),(700,578),(980,570),(1430,580),(2060,580),(2262,572)): s+= [ln(f'M{x-22} {y} q10 -10 20 -2 t22 -2','gr4',5),ln(f'M{x-8} {y+4} q8 -10 18 -6','gr3',4),el(x+16,y+2,4,4,'gr2')]
    return s
def dunas():
    R=random.Random(5); s=[poly('M0 292 Q150 238 330 276 Q520 214 760 280 Q1010 246 1290 292 Q1500 322 1728 310 Q1960 296 2304 226 L2304 660 L0 660Z','areia2'),poly('M0 300 Q160 262 330 292 Q230 300 160 330 L0 340Z','areia3'),poly('M540 262 Q640 238 760 280 Q700 300 640 330 Q600 290 540 262Z','areia3'),poly('M2080 270 Q2200 244 2304 226 L2304 330 L2150 340 Q2130 300 2080 270Z','areia3')]
    s.append(poly('M0 356 Q300 330 620 352 Q900 326 1152 346 Q1500 366 1800 350 Q2060 330 2304 340 L2304 660 L0 660Z','areia'))
    for x,y,w in((40,318,110),(210,306,90),(640,304,90),(1060,300,120),(1240,322,90),(2140,306,110),(700,330,120),(2010,336,90),(1100,328,60)): s+= [ln(f'M{x} {y} q{w/3} -9 {w} 2','areia',4),ln(f'M{x+14} {y+9} q{w/3} -8 {w*.7} 1','areia3',4)]
    s+=cercadunas()
    for i in range(170):
        x=R.choice([R.uniform(560,1200),R.uniform(1200,1420),R.uniform(1980,2304)]); y=300+R.uniform(-22,38); s.append(ln(f'M{x:.0f} {y:.0f} q{R.uniform(-4,4):.0f} -18 {R.uniform(-16,16):.0f} {-R.uniform(24,46):.0f}',R.choice(['gr2','gr3','gr3','grama']),4.6))
        if i%9==0: s+= [el(x+R.uniform(-9,9),y-R.uniform(30,46),4.4,4.4,R.choice(['cr','am','pes']))]
    return s
def farol():
    s=[poly('M2140 272 Q2210 246 2290 268 L2296 286 L2130 288Z','areia3'),poly('M2170 270 L2184 96 L2236 96 L2250 270Z','cr'),poly('M2216 96 L2236 96 L2250 270 L2222 270Z','cr3')]
    for k in range(4): s+= [poly(f'M{2182-k*3.4} {120+k*42} L{2238+k*3.4} {120+k*42} L{2240+k*3.4} {142+k*42} L{2180-k*3.4} {142+k*42}Z','te2'),poly(f'M{2218+k*1.6} {120+k*42} L{2238+k*3.4} {120+k*42} L{2240+k*3.4} {142+k*42} L{2219+k*1.6} {142+k*42}Z','tp')]
    for y in(138,180,222): s+= [re(2196,y-14,10,16,'vinho'),re(2196,y-14,4,16,'am')]
    s+= [re(2256,216,48,56,'cr2'),re(2256,216,8,56,'cr'),poly('M2246 220 L2264 186 L2304 186 L2304 220Z','terra'),poly('M2246 220 L2250 212 L2304 212 L2304 220Z','ferr'),re(2282,170,14,24,'ferr'),re(2272,234,14,16,'uva'),re(2272,234,14,4,'am')]+[ln(f'M{2262+k*12} 210 L{2268+k*10} 188','ferr',3.6) for k in range(4)]
    s+= [ln('M2166 78 L2254 78 M2166 88 L2166 74 M2182 88 L2182 78 M2238 88 L2238 78 M2254 88 L2254 74','ameixa',4)]
    return s+[re(2172,86,76,12,'ameixa'),re(2172,86,76,4,'uva'),re(2190,50,40,36,'am'),re(2198,54,8,28,'cr'),re(2208,50,5,36,'ameixa'),poly('M2182 52 L2210 24 L2238 52Z','vinho'),re(2207,14,6,12,'ameixa'),re(2204,222,16,30,'vinho')]
def graos():
    R=random.Random(9); s=[]
    for i in range(330):
        x,y=R.uniform(0,2304),R.uniform(380,556); s.append(re(round(x/4)*4,round(y/4)*4,R.choice([4,8,12]),4,R.choice(['areia2','areia2','luz','areia3'])))
    for x,y,w in((60,452,120),(420,470,150),(560,420,90),(1300,440,140),(1990,470,160),(2140,420,110)): s.append(ln(f'M{x} {y} q{w/4} -7 {w/2} 0 t{w/2} 0','areia2',4))
    return s
def barracas():
    s=[]
    for x,c,cs,t,ts in((70,'te','te2','tp','tpp'),(250,'am','lar','terra','ferr'),(430,'uva','vinho','vinho','ameixa')):
        s+= [poly(f'M{x-6} 366 L{x+126} 366 L{x+206} 388 L{x+60} 388Z','areia3'),re(x,210,120,150,'cr'),re(x+92,210,28,150,'cr2')]
        s+= [re(x+k*30,210,15,150,c if k<3 else cs) for k in range(4)]
        s+= [poly(f'M{x-14} 216 L{x+60} 148 L{x+134} 216Z',t),poly(f'M{x+60} 148 L{x+134} 216 L{x+104} 216Z',ts),poly(f'M{x-14} 216 L{x+134} 216 L{x+128} 224 L{x-8} 224Z',ts),ln(f'M{x+32} 182 L{x+88} 182 M{x+14} 198 L{x+44} 198 M{x+76} 198 L{x+106} 198 M{x} 211 L{x+120} 211',ts,4)]+[ln(f'M{x+60+u} {v} l0 8',ts,4) for u,v in((-14,172),(12,172),(-34,188),(-20,188),(22,188),(36,188),(-52,202),(-36,202),(-8,202),(8,202),(34,202),(50,202))]+[ln(f'M{x-14} 215 L{x+60} 148',c,4),el(x+60,190,10,10,'cr2'),el(x+60,190,6,6,'ameixa'),re(x+57,142,6,12,'cr2'),el(x+60,142,5,5,'am')]
        s+= [re(x+36,258,50,102,ts),re(x+40,262,42,98,t),re(x+46,270,30,34,ts),re(x+46,314,30,40,ts),el(x+77,310,4.4,4.4,'am'),re(x-6,354,132,12,'ferr'),re(x-6,354,132,4,'terra')]
        s+= [ln(f'M{x+k} 230 L{x+k} 350','cr3',3.6) for k in(22,)]+[re(x+30,246,62,12,'cr2'),re(x+30,246,62,4,'cr'),re(x+50,248,20,8,ts)]+[re(x+k,361,4,8,'vinho') for k in(16,48,80,112)]
        s+= [re(x+28,362,64,10,'palha2'),re(x+28,362,64,4,'palha')]
    # bandeirinhas entre as barracas, boia e toalha penduradas
    for a,b in((130,310),(310,490)):
        s.append(ln(f'M{a} 150 Q{(a+b)//2} 206 {b} 150','vinho',3.7))
        for k in range(1,8): t=k/8; x=a+(b-a)*t; y=150+56*2*t*(1-t); s.append(poly(f'M{x-8:.0f} {y:.0f} L{x+8:.0f} {y:.0f} L{x:.0f} {y+17:.0f}Z',('am','te','cr','lar','cr','te','pes')[k-1]))
    s+= [el(354,300,17,17,'terra'),el(354,300,14,14,'cr'),el(354,300,7,7,'terra')]+[re(352+u-1,298+v-1,6,6,'lar') for u,v in((-12,0),(10,0),(0,-12),(0,10))]
    s+= [re(520,282,30,46,'te'),re(520,282,30,6,'cr'),re(520,300,30,6,'cr'),re(520,316,30,6,'cr'),re(544,282,6,46,'te2')]
    return s
def letra():                                                      # pista: letra C no baldinho
    u,v=596,532; return [ln(f'M{u+10} {v-38} Q{u-2} {v-46} {u-10} {v-36} L{u-10} {v-18} Q{u-2} {v-6} {u+10} {v-15}','cr',6)]
def sapatos(): return [re(1012,556,4,4,'areia3')]                 # pista: os três pares são carimbados pixel a pixel
PARES=[(['.ff...ff.','ffff.ffff','ffff.ffff','fllf.fllf','faaf.faaf','faaf.faaf','ffff.ffff','.aa...aa.'],251,131),(['.r...r.','rrr.rrr','rrr.rrr','rar.rar','rar.rar','rar.rar','.a...a.'],263,132),(['tt.tt','tt.tt','ww.ww','at.ta','tt.tt','ww.ww'],273,133)]
def guardasol():
    s=[poly('M640 562 L1010 548 L1030 574 L700 602Z','areia3')]
    s+= [poly('M640 520 L930 500 L1000 566 L690 592Z','cr'),poly('M640 520 L712 515 L766 586 L690 592Z','te'),poly('M786 510 L858 505 L922 573 L844 579Z','te'),poly('M690 592 L1000 566 L1000 572 L692 599Z','te2')]
    s+= [ln('M826 540 L800 262','vinho',10),ln('M823 540 L797 262','uva',4),poly('M640 330 Q660 214 796 206 Q930 206 972 304 Q930 292 890 316 Q846 292 806 322 Q764 300 722 332 Q684 312 640 330Z','am'),poly('M722 332 Q734 240 796 206 Q820 250 806 322 Q764 300 722 332Z','cr'),poly('M890 316 Q872 240 796 206 Q930 206 972 304 Q930 292 890 316Z','lar'),poly('M806 322 Q820 250 796 206 Q872 240 890 316 Q846 292 806 322Z','pes'),poly('M640 330 Q650 268 700 232 Q672 280 664 319Z','luz'),poly('M930 296 Q912 236 846 212 Q940 224 972 304 Q950 298 930 296Z','terra'),el(796,204,7,7,'vinho')]
    s+= [ln('M650 318 Q674 248 750 216','am',4),ln('M848 300 Q842 246 804 212','pes',4),ln('M912 298 Q890 238 820 210','terra',4),ln('M770 304 Q770 256 792 214','cr2',4)]
    for x,y in((648,330),(664,325),(684,322),(702,326),(720,332),(740,322),(764,312),(786,316),(806,322),(828,312),(848,304),(870,308),(890,316),(910,304),(934,298),(956,300)): s+= [el(x,y+3,6,7,('am','cr','pes','lar')[min(3,int((x-640)/84))])]
    s+= [ln('M808 332 L812 372','uva',4),re(816,420,14,6,'cr2')]
    s+= [poly('M850 490 L936 484 L926 540 L862 544Z','palha'),poly('M912 486 L936 484 L926 540 L908 541Z','palha2'),ln('M858 488 Q892 430 930 484','palha2',8),re(856,500,76,5,'palha2'),re(858,514,72,5,'palha2'),re(861,528,66,5,'palha2'),poly('M856 490 Q880 474 910 480 L932 486Z','cr')]
    s+= [ln('M668 540 L700 584 M676 526 L744 588','cr3',3.7),ln('M724 516 L776 582 M796 511 L858 576 M846 507 L908 572','cr2',3.7)]+[ln(f'M{x} {592-(x-690)*.084:.0f} l4 9','cr3',3.7) for x in range(696,1000,16)]
    s+= [ln('M868 496 L862 540 M884 494 L880 542 M900 492 L898 541 M916 490 L914 540','palha2',3.7),re(884,462,12,28,'gr3'),re(884,462,4,28,'gr2'),re(886,454,8,9,'palha'),el(908,482,13,8,'terra'),el(905,479,8,4,'pes'),el(870,486,7,7,'fita2') if 0 else el(870,486,7,7,'lar')]
    s+= [re(700,528,44,10,'vinho'),re(700,524,44,6,'cr2'),re(700,520,44,5,'uva')]
    return s
def caranguejo():
    s=['<g transform="translate(0 -34)">',el(300,560,40,6,'areia3'),el(300,540,34,22,'terra'),el(300,534,27,14,'lar'),el(292,530,10,5,'pes')]
    for d in(-1,1): s+= [ln(f'M{300+d*26} 548 q{d*22} -2 {d*26} 18','terra',6),ln(f'M{300+d*20} 554 q{d*14} 0 {d*18} 12','ferr',5),ln(f'M{300+d*28} 536 q{d*22} -18 {d*18} -36','terra',7),el(300+d*48,496,13,11,'lar'),poly(f'M{300+d*48} 496 L{300+d*42} 482 L{300+d*54} 482Z','areia'),re(300+d*10-3,512,7,11,'ameixa'),re(300+d*10-3,512,4,4,'cr')]
    return s+['</g>']
def barco():
    s=[poly('M1010 516 L1290 508 Q1330 520 1300 530 L1030 534Z','areia3'),poly('M976 414 L1340 404 Q1310 500 1262 512 L1050 516 Q1000 500 976 414Z','tp'),poly('M994 460 L1322 450 Q1300 500 1262 512 L1050 516 Q1012 504 994 460Z','tpp'),poly('M976 414 L1340 404 Q1336 422 1330 438 L986 446 Q980 432 976 414Z','te'),poly('M982 438 L1332 430 L1329 440 L986 448Z','te2'),poly('M1000 416 L1316 408 L1306 420 L1012 428Z','ameixa'),ln('M1000 478 L1312 468','te2',4)]
    s+= [ln('M990 452 L1326 442','te2',4),ln('M1012 496 L1296 486','vinho',4),ln('M984 432 L1330 423','ceu1',4)]+[re(x,456-(x-1000)*.03,5,5,'am') for x in range(1010,1320,34)]
    s+= [re(1262,414,8,18,'ferr'),ln('M1266 420 Q1330 440 1352 498 Q1356 520 1392 516','palha',5),el(1396,518,12,7,'cin2'),re(1392,500,6,16,'cin2')]
    for k in range(7): s+= [ln(f'M{1156+k*13} 414 q8 22 -4 34','cr3',3.7)]                             # rede no fundo do barco
    s+= [ln('M1152 424 Q1196 436 1244 420 M1154 438 Q1196 450 1240 434','cr3',3.7),el(1160,450,8,7,'lar'),el(1206,454,8,7,'am'),el(1240,446,8,7,'lar')]
    return s+[ln('M1060 400 L1226 516','cr3',9),ln('M1062 398 L1200 494','cr2',4),poly('M1216 500 L1250 516 L1262 540 L1238 538 L1212 516Z','cr3'),re(1118,408,24,44,'lar'),re(1118,408,8,44,'pes'),re(1080,410,60,6,'palha')]
def beira():
    s=[]
    for a,c in((546,'areia2'),(568,'areia3')): s.append(poly(f'M0 {a} '+' '.join(f'Q{x+48} {a-14+(x//96%3)*8} {x+96} {a+(x//96%2)*6}' for x in range(0,2304,96))+' L2304 660 L0 660Z',c))
    R=random.Random(3)
    for i in range(60): x=R.uniform(0,2290); y=R.choice([580,588,596]); s.append(re(round(x/4)*4,y,R.choice([12,20,32]),4,'luz' if 1560<x<1900 and R.random()<.7 else 'areia2'))
    return s
def pezinhos(): return [re(1200,560,4,4,'palha2')]                # pista: pegadas de criança, que passam por trás do pai e param no vão entre os dois
PE=['.pp..p','ppppp.','.ppp.p']
def gaivota(): return [ln('M1330 196 Q1348 176 1364 196 Q1380 176 1400 194','ameixa',6),ln('M1990 76 Q2002 64 2012 76 Q2022 64 2034 74','ameixa',5)]
def pai():
    s=[el(8,4,76,11,'palha2'),poly('M-46 -230 L-50 -34 L-12 -34 L-4 -190 L8 -190 L20 -46 L58 -46 L46 -230Z','cr2'),poly('M10 -190 L20 -46 L58 -46 L46 -230 L26 -230Z','cr3'),ln('M-28 -216 L-32 -40','cr',5)]
    s+= [re(-54,-44,46,11,'cr3'),re(17,-56,44,11,'cr4'),re(-46,-34,26,28,'p2'),re(24,-46,26,28,'p3'),el(-34,-6,25,11,'p1'),el(38,-17,25,11,'p2')]
    s+= [poly('M-62 -372 Q-30 -392 0 -390 Q30 -392 62 -372 L54 -216 L-54 -216Z','te2'),poly('M26 -388 Q50 -384 62 -372 L54 -216 L18 -216Z','tp'),ln('M-34 -372 L-34 -230 M-12 -346 L-12 -230','te',4),poly('M-18 -390 L0 -346 L18 -390Z','cr'),poly('M0 -346 L18 -390 L6 -390Z','cr3'),re(-55,-228,110,13,'ameixa'),re(-7,-229,14,14,'am')]
    s+= [ln('M-56 -356 Q-84 -300 -74 -240','te2',29),ln('M-66 -350 Q-92 -300 -83 -240','te',5),re(-90,-250,32,12,'cr'),ln('M-74 -232 L-70 -204','p2',18),el(-70,-200,12,14,'p1')]
    s+= [ln('M54 -356 Q92 -316 106 -266','tp',29),poly('M92 -276 L122 -266 L118 -252 L90 -262Z','cr3'),ln('M109 -254 L121 -224','p2',18),el(125,-214,13,13,'p1')]
    s+= [re(-15,-414,30,36,'p3'),poly('M-44 -480 Q-48 -424 -26 -406 Q0 -388 26 -406 Q48 -424 44 -480 Q0 -520 -44 -480Z','p1'),poly('M44 -480 Q48 -424 26 -406 Q12 -396 2 -395 Q28 -420 28 -486Z','p2'),el(-46,-456,7,11,'p1'),el(46,-456,7,11,'p3')]
    s+= [re(-46,-494,10,28,'ameixa'),re(36,-494,10,28,'ameixa'),poly('M-46 -506 Q-48 -562 0 -562 Q48 -562 46 -506Z','palha'),poly('M14 -561 Q48 -556 46 -506 L20 -506Z','palha2'),ln('M-34 -536 Q-28 -554 -8 -556','luz',4),el(0,-502,78,12,'palha'),el(4,-498,72,7,'palha2'),re(-47,-522,94,13,'tpp'),re(-47,-522,40,13,'tp')]
    return s
def mae():
    s=[el(4,4,84,11,'palha2'),ln('M-22 -90 L-26 -14','p1',20),ln('M22 -90 L28 -24','p3',20),el(-30,-6,24,11,'p1'),el(34,-16,24,11,'p2')]
    s+= [poly('M-40 -230 Q-66 -140 -84 -66 Q0 -40 88 -72 Q62 -150 40 -230Z','cr'),poly('M14 -230 Q46 -140 44 -54 Q70 -60 88 -72 Q62 -150 40 -230Z','cr2'),poly('M34 -220 Q66 -140 74 -66 L88 -72 Q62 -150 40 -230Z','cr3'),poly('M-22 -200 Q-36 -120 -40 -58 L-28 -56 Q-20 -130 -12 -200Z','cr2'),poly('M4 -200 Q8 -120 6 -54 L18 -54 Q18 -130 12 -200Z','cr2'),ln('M-82 -72 Q0 -46 86 -78','te2',5)]
    s+= [poly('M-52 -366 Q-26 -382 0 -382 Q26 -382 52 -366 L42 -222 L-42 -222Z','am'),poly('M20 -380 Q42 -376 52 -366 L42 -222 L12 -222Z','lar'),poly('M-20 -382 L0 -352 L20 -382Z','cr'),ln('M-28 -360 L-26 -248','luz',5),re(-44,-240,88,18,'ferr'),re(-44,-240,88,5,'terra')]+[re(-2,y,5,5,'ferr') for y in(-336,-312,-288,-264)]
    s+= [ln('M-48 -352 Q-78 -300 -66 -250','am',24),ln('M-68 -240 L-60 -210','p1',17),el(-59,-204,11,13,'p1'),re(-80,-256,28,10,'cr'),ln('M48 -352 Q90 -312 104 -268','lar',24),poly('M90 -276 L118 -268 L114 -254 L88 -262Z','cr2'),ln('M108 -256 L121 -226','p2',17),el(125,-214,12,12,'p1')]
    s+= [re(-13,-412,26,36,'p3'),el(0,-470,52,50,'ferr'),poly('M-44 -480 Q-48 -424 -26 -406 Q0 -388 26 -406 Q48 -424 44 -480 Q0 -520 -44 -480Z','p1'),poly('M44 -480 Q48 -424 26 -406 Q12 -396 2 -395 Q28 -420 28 -486Z','p2')]
    s+= [poly('M-56 -450 Q-64 -530 0 -532 Q64 -530 56 -450 Q50 -474 42 -484 Q14 -490 -4 -514 Q-20 -488 -42 -484 Q-50 -474 -56 -450Z','ferr'),poly('M-46 -488 Q-38 -524 -4 -526 Q-20 -510 -24 -498Z','terra'),el(4,-542,28,20,'ferr'),el(-4,-548,15,9,'terra'),ln('M10 -520 Q36 -512 46 -488','vinho',4)]
    s+= [el(-27,-444,9,6,'ros'),el(27,-444,9,6,'ros')]
    return s
def clara():
    s=[el(0,4,58,9,'palha2'),ln('M-13 -60 L-17 -12','p1',17),ln('M13 -60 L20 -20','p2',17),el(-19,-6,19,9,'p1'),el(23,-14,19,9,'p2')]
    s+= [ln('M-26 -146 Q-48 -178 -60 -206','te',17),ln('M26 -146 Q48 -178 60 -206','te2',17),ln('M-54 -192 L-67 -216','p1',14),ln('M54 -192 L67 -216','p2',14)]
    s+= [poly('M-30 -156 Q-44 -90 -58 -48 Q0 -32 58 -50 Q44 -90 30 -156Z','te'),poly('M10 -156 Q30 -90 28 -40 Q46 -44 58 -50 Q44 -90 30 -156Z','te2'),poly('M-12 -120 Q-20 -80 -24 -46 L-16 -44 Q-8 -80 -6 -120Z','te2'),poly('M-58 -56 Q0 -40 58 -58 L60 -46 Q0 -28 -60 -44Z','cr'),poly('M-26 -160 Q0 -134 26 -160 L20 -168 L-20 -168Z','cr'),re(-9,-178,18,14,'p3')]
    s+= ['<g transform="translate(0 -218)">',poly('M-54 -8 Q-64 40 -44 52 L44 52 Q64 40 54 -8Z','ferr'),poly('M-42 -14 Q-46 28 -24 42 Q0 54 24 42 Q46 28 42 -14 Q0 -46 -42 -14Z','p1'),poly('M42 -14 Q46 28 24 42 Q12 48 4 49 Q32 26 30 -24Z','p2'),poly('M-53 8 Q-60 -54 0 -58 Q60 -54 53 8 Q44 -14 38 -24 Q0 -32 -38 -24 Q-44 -14 -53 8Z','ferr'),poly('M-42 -24 Q-34 -50 0 -54 Q-22 -40 -24 -26Z','terra'),el(-28,14,9,6,'ros'),el(28,14,9,6,'ros'),laco0(28,-50,.98,12),'</g>']
    return s
def mar():
    R=random.Random(6); s=[]
    for a,b,c in((606,20,'cr'),(620,18,'mar'),(634,10,'mar2')): s.append(poly(f'M0 {a} '+' '.join(f'Q{x+48} {a-14+(x//96%2)*b} {x+96} {a-(x//96%3)*4}' for x in range(0,2304,96))+' L2304 660 L0 660Z',c))
    for i in range(46): x=R.uniform(0,2280); s.append(re(round(x/4)*4,R.choice([628,636]),R.choice([16,28]),4,'luz' if 1600<x<1860 else 'ceu1'))
    for i in range(26): x=R.uniform(0,2280); s.append(re(round(x/4)*4,644,24,4,'mar'))
    for i in range(90): x=R.uniform(0,2290); s.append(re(round(x/4)*4,R.choice([588,592,596]),R.choice([4,8]),4,'cr'))         # espuma solta
    for x in range(0,2304,64): s.append(ln(f'M{x} {618+(x//64%3)*3} q16 -9 32 0 t32 0','ceu1',3.7))
    return s
C=[('céu',lambda:[]),('sol',sol),('nuvens',nuvens),('serra e vila',horizonte),('gaivotas',gaivota),('dunas',dunas),('farol',farol),('areia',graos),('pegadas e seixos',pegadas),('barracas',barracas),('guarda-sol e toalha',guardasol),('castelo de areia',castelo),('pista: letra no baldinho',letra),('caranguejo',caranguejo),('barco',barco),('beira da água',beira),('algas',algas),('pista: três pares de sapatos',sapatos),('pista: pegadas pequenas',pezinhos),('Augusto',lambda:[g(1532,592,pai(),.86)]),('Inês',lambda:[g(1924,592,mae(),-.86,.86)]),('Clara com a fita',lambda:[g(1728,592,clara(),1.06)]),('mar',mar)]
nomes=[n for n,_ in C]; so=('pista: três pares de sapatos','pista: letra no baldinho','pista: pegadas pequenas','Clara com a fita'); cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros',m='ameixa',f='ferr',l='lar',t='te2')
for i,dx in enumerate((0,W)):
    L=raster([f() for _,f in C],dx); y,x=np.mgrid[0:162,0:288]; X=x*4+dx
    ceu=degrade(np.clip(1-np.hypot((X-1728)*.55,(y*4-190)*1.1)/760,0,1)*4.4-.3,('ceu1','ceu1','ceu2','luz','am')); L[0]=ceu
    fr=L[nomes.index('dunas')]; som=np.clip((y*4-380)/190,0,1)*1.15
    onda=np.sin(y*1.05+np.sin(X*.0105)*2.6+np.sin(X*.027+y*.12)*1.3); som=som+(onda>.72)*.55-(onda<-.8)*.35+(.5-BAY[y%4,x%4])*.62   # marcas do vento na areia
    q=degrade(som,('luz','areia','areia2','areia2') if 0 else ('areia','areia2','areia3')); m=(fr==N().index('areia')); fr[m]=q[m]   # a areia escurece até a água
    if i==0:
        k=L[nomes.index('pista: três pares de sapatos')]; k[:]=-1
        for m,u,v in PARES: carimbo(k,m,u,v,cor)
    if i==1:
        k=L[nomes.index('pista: pegadas pequenas')]; k[:]=-1
        for j in range(11): carimbo(k,PE[::-1] if j%2 else PE,10+j*11,141-j*2-(j%2)*5,dict(p='palha2'))
        p,z,c=L[nomes.index('Augusto')],L[nomes.index('Inês')],L[nomes.index('Clara com a fita')]
        ox=95; 
        for x0 in(90,98): carimbo(p,['aw','aa','aa'] if x0<95 else ['wa','aa','aa'],x0,47,cor)
        carimbo(p,['aaaa.','..aaa'][:1],88,44,cor); carimbo(p,['aaaa'],98,44,cor); carimbo(p,['..aa.aa..','aaaaaaaaa','a.......a'],91,54,cor)
        for x0 in(188,196): carimbo(z,['aaa','.wa','.aa'] if x0<192 else ['aaa','aw.','aa.'],x0,47,cor)
        carimbo(z,['vvv'],188,45,cor); carimbo(z,['vvv'],196,45,cor); carimbo(z,['v...v','.vvv.'],190,56,cor); carimbo(z,['p.','pp'],192,51,cor)
        carimbo(c,['.aaa.','a...a'],136,88,cor); carimbo(c,['.aaa.','a...a'],147,88,cor); carimbo(c,['.vvv.','vwwwv','vvvvv','vrrrv','.vvv.'],141,94,cor)
    # os traços do pé de cada um ficam atrás da espuma do mar, que é a última camada
    exporta(f'praia{i+1}',1921,nomes,L,so,[41,22,15,29] if i else None)
