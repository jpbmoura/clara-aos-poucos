from motor import *
laco0=laco
def g(x,y,s,kx=1,ky=None): return f'<g transform="translate({x} {y}) scale({kx} {ky or abs(kx)})">'+''.join(s)+'</g>'
def nuvens():
    s=[]
    for x,y,k in((230,92,1.15),(790,64,.85),(1300,84,.8),(2050,128,1.15)):
        s+= [el(x,y+3*k,96*k,18*k,'cr3'),el(x,y,92*k,17*k,'cr2'),el(x-34*k,y-14*k,42*k,22*k,'cr2'),el(x+26*k,y-18*k,50*k,26*k,'cr2'),el(x+6*k,y-6*k,84*k,14*k,'cr'),el(x-28*k,y-18*k,36*k,18*k,'cr'),el(x+32*k,y-24*k,44*k,20*k,'cr'),re(x-130*k,y+16*k,70*k,4,'cr2'),re(x+70*k,y+14*k,60*k,4,'cr2')]
    return s
def sol(): return [el(1728,190,122,122,'luz'),el(1728,190,96,96,'cr')]
def dunas():
    R=random.Random(5); s=[poly('M0 292 Q150 238 330 276 Q520 214 760 280 Q1010 246 1290 292 Q1500 322 1728 310 Q1960 296 2304 226 L2304 660 L0 660Z','areia2'),poly('M0 300 Q160 262 330 292 Q230 300 160 330 L0 340Z','areia3'),poly('M540 262 Q640 238 760 280 Q700 300 640 330 Q600 290 540 262Z','areia3'),poly('M2080 270 Q2200 244 2304 226 L2304 330 L2150 340 Q2130 300 2080 270Z','areia3')]
    s.append(poly('M0 356 Q300 330 620 352 Q900 326 1152 346 Q1500 366 1800 350 Q2060 330 2304 340 L2304 660 L0 660Z','areia'))
    for i in range(170):
        x=R.choice([R.uniform(560,1200),R.uniform(1200,1420),R.uniform(1980,2304)]); y=300+R.uniform(-22,38); s.append(ln(f'M{x:.0f} {y:.0f} q{R.uniform(-4,4):.0f} -18 {R.uniform(-16,16):.0f} {-R.uniform(24,46):.0f}',R.choice(['gr2','gr3','gr3','grama']),4.6))
    return s
def farol():
    s=[poly('M2140 272 Q2210 246 2290 268 L2296 286 L2130 288Z','areia3'),poly('M2170 270 L2184 96 L2236 96 L2250 270Z','cr'),poly('M2216 96 L2236 96 L2250 270 L2222 270Z','cr3')]
    for k in range(4): s+= [poly(f'M{2182-k*3.4} {120+k*42} L{2238+k*3.4} {120+k*42} L{2240+k*3.4} {142+k*42} L{2180-k*3.4} {142+k*42}Z','te2'),poly(f'M{2218+k*1.6} {120+k*42} L{2238+k*3.4} {120+k*42} L{2240+k*3.4} {142+k*42} L{2219+k*1.6} {142+k*42}Z','tp')]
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
        s+= [poly(f'M{x-14} 216 L{x+60} 148 L{x+134} 216Z',t),poly(f'M{x+60} 148 L{x+134} 216 L{x+104} 216Z',ts),poly(f'M{x-14} 216 L{x+134} 216 L{x+128} 224 L{x-8} 224Z',ts),el(x+60,192,9,9,'cr2'),el(x+60,192,5,5,'ameixa')]
        s+= [re(x+36,258,50,102,ts),re(x+40,262,42,98,t),re(x+46,270,30,34,ts),re(x+46,314,30,40,ts),el(x+77,310,4.4,4.4,'am'),re(x-6,354,132,12,'ferr'),re(x-6,354,132,4,'terra')]
    return s
def gato(): return [el(216,356,24,16,'preto'),el(208,362,18,9,'ameixa'),el(238,332,14,13,'preto'),poly('M226 326 L227 306 L238 320Z','preto'),poly('M250 326 L249 306 L238 320Z','preto'),re(231,329,4.4,4.4,'am'),re(241,329,4.4,4.4,'am'),ln('M194 360 Q174 352 182 328','preto',7)]
def guardasol():
    s=[poly('M640 562 L1010 548 L1030 574 L700 602Z','areia3')]
    s+= [poly('M640 520 L930 500 L1000 566 L690 592Z','cr'),poly('M640 520 L712 515 L766 586 L690 592Z','te'),poly('M786 510 L858 505 L922 573 L844 579Z','te'),poly('M690 592 L1000 566 L1000 572 L692 599Z','te2')]
    s+= [ln('M826 540 L800 262','vinho',10),ln('M823 540 L797 262','uva',4),poly('M640 330 Q660 214 796 206 Q930 206 972 304 Q930 292 890 316 Q846 292 806 322 Q764 300 722 332 Q684 312 640 330Z','am'),poly('M722 332 Q734 240 796 206 Q820 250 806 322 Q764 300 722 332Z','cr'),poly('M890 316 Q872 240 796 206 Q930 206 972 304 Q930 292 890 316Z','lar'),poly('M806 322 Q820 250 796 206 Q872 240 890 316 Q846 292 806 322Z','pes'),poly('M640 330 Q650 268 700 232 Q672 280 664 319Z','luz'),poly('M930 296 Q912 236 846 212 Q940 224 972 304 Q950 298 930 296Z','terra'),el(796,204,7,7,'vinho')]
    s+= [poly('M850 490 L936 484 L926 540 L862 544Z','palha'),poly('M912 486 L936 484 L926 540 L908 541Z','palha2'),ln('M858 488 Q892 430 930 484','palha2',8),re(856,500,76,5,'palha2'),re(858,514,72,5,'palha2'),re(861,528,66,5,'palha2'),poly('M856 490 Q880 474 910 480 L932 486Z','cr')]
    s+= [re(700,528,44,10,'vinho'),re(700,524,44,6,'cr2'),re(700,520,44,5,'uva')]
    return s
def caranguejo():
    s=['<g transform="translate(0 -34)">',el(300,560,40,6,'areia3'),el(300,540,34,22,'terra'),el(300,534,27,14,'lar'),el(292,530,10,5,'pes')]
    for d in(-1,1): s+= [ln(f'M{300+d*26} 548 q{d*22} -2 {d*26} 18','terra',6),ln(f'M{300+d*20} 554 q{d*14} 0 {d*18} 12','ferr',5),ln(f'M{300+d*28} 536 q{d*22} -18 {d*18} -36','terra',7),el(300+d*48,496,13,11,'lar'),poly(f'M{300+d*48} 496 L{300+d*42} 482 L{300+d*54} 482Z','areia'),re(300+d*10-3,512,7,11,'ameixa'),re(300+d*10-3,512,4,4,'cr')]
    return s+['</g>']
def barco():
    s=[poly('M1010 516 L1290 508 Q1330 520 1300 530 L1030 534Z','areia3'),poly('M976 414 L1340 404 Q1310 500 1262 512 L1050 516 Q1000 500 976 414Z','tp'),poly('M994 460 L1322 450 Q1300 500 1262 512 L1050 516 Q1012 504 994 460Z','tpp'),poly('M976 414 L1340 404 Q1336 422 1330 438 L986 446 Q980 432 976 414Z','te'),poly('M982 438 L1332 430 L1329 440 L986 448Z','te2'),poly('M1000 416 L1316 408 L1306 420 L1012 428Z','ameixa'),ln('M1000 478 L1312 468','te2',4)]
    return s+[ln('M1060 400 L1226 516','cr3',9),ln('M1062 398 L1200 494','cr2',4),poly('M1216 500 L1250 516 L1262 540 L1238 538 L1212 516Z','cr3'),re(1118,408,24,44,'lar'),re(1118,408,8,44,'pes'),re(1080,410,60,6,'palha')]
def beira():
    s=[]
    for a,c in((546,'areia2'),(568,'areia3')): s.append(poly(f'M0 {a} '+' '.join(f'Q{x+48} {a-14+(x//96%3)*8} {x+96} {a+(x//96%2)*6}' for x in range(0,2304,96))+' L2304 660 L0 660Z',c))
    R=random.Random(3)
    for i in range(60): x=R.uniform(0,2290); y=R.choice([580,588,596]); s.append(re(round(x/4)*4,y,R.choice([12,20,32]),4,'luz' if 1560<x<1900 and R.random()<.7 else 'areia2'))
    return s
def concha():
    s=[el(1330,570,28,5,'palha2'),poly('M1330 570 L1300 548 Q1302 528 1316 530 Q1322 520 1330 526 Q1340 518 1346 530 Q1360 530 1360 548Z','cr'),poly('M1330 570 L1346 530 Q1360 530 1360 548Z','cr2')]
    return s+[ln(f'M1330 564 L{x} {y}','ros',3.6) for x,y in((1312,540),(1330,534),(1348,540))]+[re(1322,564,16,6,'pes')]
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
    return s
FU=[el(764,246,15,13,'ceu1'),ln('M753 238 L760 250','ferr',4)]
C=[('céu',lambda:[]),('sol',sol),('nuvens',nuvens),('gaivotas',gaivota),('dunas',dunas),('farol',farol),('areia',graos),('barracas',barracas),('pista: gato na sombra',gato),('guarda-sol e toalha',guardasol),('pista: furo no guarda-sol',lambda:FU),('caranguejo',caranguejo),('barco',barco),('beira da água',beira),('pista: concha',concha),('Augusto',lambda:[g(1532,592,pai(),.86)]),('Inês',lambda:[g(1924,592,mae(),-.86,.86)]),('Clara com a fita',lambda:[g(1728,592,clara(),1.06)]),('mar',mar)]
nomes=[n for n,_ in C]; so=('pista: gato na sombra','pista: furo no guarda-sol','pista: concha','Clara com a fita'); cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros',m='ameixa')
for i,dx in enumerate((0,W)):
    L=raster([f() for _,f in C],dx); y,x=np.mgrid[0:162,0:288]; X=x*4+dx
    ceu=degrade(np.clip(1-np.hypot((X-1728)*.55,(y*4-190)*1.1)/760,0,1)*4.4-.3,('ceu1','ceu1','ceu2','luz','am')); L[0]=ceu
    fr=L[4]; som=np.clip((y*4-400)/190,0,1)*.9-.05; q=degrade(som,('areia','areia2')); m=(fr==N().index('areia')); fr[m]=q[m]   # a areia escurece até a água
    if i==1:
        p,z,c=L[nomes.index('Augusto')],L[nomes.index('Inês')],L[nomes.index('Clara com a fita')]
        ox=95; 
        for x0 in(90,98): carimbo(p,['aw','aa','aa'] if x0<95 else ['wa','aa','aa'],x0,47,cor)
        carimbo(p,['aaaa.','..aaa'][:1],88,44,cor); carimbo(p,['aaaa'],98,44,cor); carimbo(p,['..aa.aa..','aaaaaaaaa','a.......a'],91,54,cor)
        for x0 in(188,196): carimbo(z,['aaa','.wa','.aa'] if x0<192 else ['aaa','aw.','aa.'],x0,47,cor)
        carimbo(z,['vvv'],188,45,cor); carimbo(z,['vvv'],196,45,cor); carimbo(z,['v...v','.vvv.'],190,56,cor); carimbo(z,['p.','pp'],192,51,cor)
        carimbo(c,['.aaa.','a...a'],136,88,cor); carimbo(c,['.aaa.','a...a'],147,88,cor); carimbo(c,['.vvv.','vwwwv','vvvvv','vrrrv','.vvv.'],141,94,cor)
    # os traços do pé de cada um ficam atrás da espuma do mar, que é a última camada
    exporta(f'praia{i+1}',1921,nomes,L,so,[41,22,15,29] if i else None)
