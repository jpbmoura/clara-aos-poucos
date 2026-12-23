from motor import *
def coracao(x,y,k,c): return poly(f'M{x} {y+20*k} Q{x-26*k} {y} {x-22*k} {y-12*k} Q{x-12*k} {y-24*k} {x} {y-10*k} Q{x+12*k} {y-24*k} {x+22*k} {y-12*k} Q{x+26*k} {y} {x} {y+20*k}Z',c)
def ramo(x,y,e=1):
    """motivo do papel de parede: flor aberta, haste curva e folhas"""
    return [ln(f'M{x} {y+34} Q{x-10*e} {y+18} {x} {y+2}','lar',4),el(x-9*e,y+22,7,4.4,'lar'),el(x+8*e,y+14,7,4.4,'lar'),el(x,y-6,11,10,'lar'),el(x,y-7,7,7,'pes'),el(x,y-7,3,3,'luz'),el(x+2*e,y+42,4,4,'pes')]
def retrato():
    """retrato de casamento em moldura oval: cartola e véu, bem pequenos"""
    x,y=904,232; s=[ln(f'M{x} {y-80} L{x-14} {y-52} M{x} {y-80} L{x+14} {y-52}','ferr',3.6),el(x,y-82,5,5,'vinho'),el(x+4,y+5,38,54,'lar'),el(x,y,38,54,'ferr'),el(x,y,34,50,'am'),el(x,y,28,43,'vinho'),el(x,y,25,40,'luz')]
    return s
def quarto():
    s=[]
    for i,x in enumerate(range(20,1152,64)):                      # papel de parede: listras com filete e ramos floridos
        s+= [re(x,0,20,430,'papel2'),re(x-4,0,4,430,'am' if x<700 else 'papel')]
        for j,y in enumerate(range(30-(i%2)*44,424,88)):
            if not(700<x+42<790 and y<150) and not(560<x+42<700 and 110<y<200): s+= ramo(x+42,y,1 if (i+j)%2 else -1)      # nada atrás do coração do móbile, que é pista
    s+= [re(0,0,1152,20,'lar'),re(0,0,1152,8,'terra'),re(0,8,1152,4,'pes'),re(0,20,1152,4,'ferr')]+[re(x,12,8,4,'ferr') for x in range(4,1152,20)]
    s+=retrato()
    s+= [re(0,416,1152,20,'lar'),re(0,416,1152,4,'pes'),re(0,428,1152,4,'ferr'),re(0,436,1152,44,'terra'),re(0,436,1152,4,'vinho')]
    for x in range(-24,1152,76): s+= [re(x,446,64,24,'ferr'),re(x+4,450,60,20,'lar'),re(x+4,450,56,16,'terra'),re(x+12,454,40,4,'lar')]   # almofadas de madeira
    s+= [re(0,472,1152,8,'vinho'),re(0,472,1152,3.9,'lar')]
    s.append(re(0,480,1152,168,'ferr'))
    return s
def janela():
    s=[re(48,52,276,338,'ferr'),re(52,56,268,330,'cr3'),re(68,72,236,298,'am'),el(186,250,116,116,'luz'),el(186,250,92,92,'am'),el(186,250,84,84,'luz'),el(186,250,66,66,'cr')]
    for x,y,w in((84,104,56),(116,116,70),(214,96,60),(236,108,64),(76,168,40),(260,176,44)): s+= [re(x,y,w,8,'pes'),re(x+8,y-4,w-24,4,'cr'),re(x+12,y+8,w-20,4,'lar')]
    s+= [poly('M68 288 Q110 262 160 280 Q220 256 304 272 L304 370 L68 370Z','pes'),poly('M68 306 Q130 272 200 292 Q260 306 304 280 L304 370 L68 370Z','lar'),poly('M68 332 Q150 304 304 334 L304 370 L68 370Z','terra')]
    s+= [ln(f'M{186+d*.2:.0f} 316 L{186+d} 372','ferr',4) for d in range(-150,151,30)]                                   # sulcos da lavoura
    s+= [re(208,284,38,26,'cr2'),re(236,284,10,26,'cr3'),poly('M200 286 L226 264 L252 286Z','vinho'),re(236,262,8,16,'ferr'),re(214,292,8,8,'am'),re(226,292,8,18,'ferr')]
    for x,y in((104,300),(120,306),(150,298)): s+= [re(x-2,y,5,16,'vinho'),el(x,y-8,11,14,'gr3'),el(x-3,y-12,6,7,'gr2')]
    s+= [ln('M68 324 Q150 300 300 324','vinho',3.8)]+[re(x,304+abs(x-180)//12,4,16,'vinho') for x in range(76,300,24)]    # cerca
    s+= [re(180,72,12,298,'cr2'),re(68,206,236,12,'cr2'),re(180,72,4,298,'cr'),re(68,206,236,4,'cr'),re(188,72,4,298,'cr3'),re(52,56,268,8,'cr'),re(68,72,236,4,'cr3'),re(38,384,296,20,'cr2'),re(38,384,296,4,'cr'),re(38,400,296,8,'cr3'),re(52,408,268,4,'ferr'),re(172,196,8,12,'am')]
    s+= [poly('M16 40 L118 40 Q112 170 66 262 Q60 350 78 424 L16 424Z','te2'),poly('M356 40 L254 40 Q260 170 306 262 Q312 350 294 424 L356 424Z','te2')]
    for x in(34,60,88): s.append(ln(f'M{x} 48 Q{x} 180 {30+x*.45} 268 L{26+x*.5} 420','tp',9))
    for x in(338,312,284): d=372-x; s.append(ln(f'M{x} 48 Q{x} 180 {372-(30+d*.45)} 268 L{372-(26+d*.5)} 420','tp',9))
    for x,y in((46,96),(74,132),(48,176),(98,84),(66,216),(38,232),(34,300),(56,336),(34,372)):                             # florzinhas do tecido
        for X in(x,372-x): s+= [el(X,y,6,6,'te'),re(X-2,y-2,4,4,'luz')]
    s+= [re(16,408,62,16,'tp'),re(16,408,62,4,'am'),re(294,408,62,16,'tp'),re(294,408,62,4,'am')]+[re(x,424,4,8,'am') for x in(*range(18,78,8),*range(296,356,8))]
    s+= [ln('M106 48 Q100 170 62 250','te',6),ln('M266 48 Q272 170 310 250','te',6),re(20,252,52,16,'am'),re(20,264,52,4,'lar'),re(300,252,52,16,'am'),re(300,264,52,4,'lar'),ln('M60 268 L58 300','am',7),ln('M312 268 L314 300','am',7),re(52,296,12,12,'lar'),re(308,296,12,12,'lar')]
    for k in range(9): x=30+k*39; s+= [el(x,46,22,24,'te2'),el(x,42,19,20,'te'),el(x,38,20,16,'te2'),re(x-2,64,4,4,'am')]        # bandô ondulado
    s+= [re(4,24,364,16,'vinho'),re(4,24,364,5,'uva'),el(6,32,11,11,'ferr'),el(368,32,11,11,'ferr'),el(3,29,4,4,'lar'),el(365,29,4,4,'lar')]
    s+= [re(262,352,30,32,'ferr'),re(262,352,6,32,'terra'),re(258,348,38,9,'terra'),re(266,364,22,4,'am')]+[ln(f'M277 348 Q{277+a} 320 {277+b} {c}','gr3',6) for a,b,c in((-6,-22,312),(0,0,296),(8,22,314))]+[el(264,334,8,4.4,'gr2'),el(290,330,8,4.4,'gr2'),el(255,308,9,9,'pes'),el(277,292,10,10,'cr'),el(300,310,9,9,'pes'),el(277,292,4,4,'am'),el(255,308,3,3,'cr'),el(300,310,3,3,'cr')]
    s+= [re(100,364,46,20,'uva'),re(100,364,46,4,'cr2'),re(96,352,42,12,'te2'),re(96,352,42,4,'te'),re(132,356,6,4,'cr')]      # livros no peitoril
    return s
def urso():
    """urso de pano sentado perto da janela"""
    x,y=84,560; s=[el(x,y+46,56,9,'vinho'),el(x-20,y-62,12,12,'palha2'),el(x+20,y-62,12,12,'palha2'),el(x-20,y-61,6,6,'pes'),el(x+20,y-61,6,6,'pes'),el(x-30,y+4,11,22,'palha2'),el(x+30,y+4,11,22,'palha2'),el(x,y+12,31,34,'palha'),el(x,y+16,18,22,'papel2'),el(x-24,y+38,16,12,'palha'),el(x+24,y+38,16,12,'palha'),el(x-24,y+39,8,6,'pes'),el(x+24,y+39,8,6,'pes')]
    return s+[el(x,y-40,31,27,'palha'),el(x-8,y-48,16,10,'papel2'),el(x,y-30,14,10,'luz'),re(x-4,y-36,8,5,'ameixa'),re(x-2,y-31,4,6,'ameixa'),re(x-14,y-46,5,7,'ameixa'),re(x+10,y-46,5,7,'ameixa'),poly(f'M{x} {y-14} L{x-18} {y-22} L{x-18} {y-4}Z','te'),poly(f'M{x} {y-14} L{x+18} {y-22} L{x+18} {y-4}Z','te2'),re(x-3,y-17,6,8,'tp'),ln(f'M{x} {y-4} L{x} {y+34}','palha2',3.6)]
def tapete():
    s=[ln(f'M{620+332*math.cos(a):.0f} {586+50*math.sin(a):.0f} L{620+350*math.cos(a):.0f} {588+58*math.sin(a):.0f}','cr3',4) for a in [k/64*6.283 for k in range(64)]]      # franja
    s+= [el(620,590,336,50,'vinho'),el(620,584,332,50,'tp'),el(620,582,318,46,'am'),el(620,582,310,44,'vinho'),el(620,582,290,39,'te2'),el(620,582,236,30,'am'),el(620,582,229,28,'tp')]
    for i in range(40):
        a=i/40*6.283; s.append(el(620+263*math.cos(a),582+35*math.sin(a),8,4,('pes','cr')[i%2]))
        s.append(re(620+302*math.cos(a)-3,582+41*math.sin(a)-2,6,4,'lar'))
    return s
def cavalete():
    s=[el(1050,566,96,9,'vinho'),ln('M1000 90 L960 560','ameixa',13),ln('M1078 90 L1122 560','ameixa',13),ln('M997 96 L957 556','uva',4),ln('M1075 96 L1119 556','uva',4),ln('M1040 90 L1046 520','vinho',10),re(1012,112,56,22,'ameixa'),re(1012,112,56,6,'uva'),re(1034,118,12,10,'am')]
    s+= [ln('M974 470 L1106 470','ameixa',9),ln('M974 467 L1106 467','uva',4),re(944,372,190,14,'ameixa'),re(944,372,190,5,'uva')]
    s+= [re(958,132,164,240,'cin2'),re(958,132,158,236,'cr2'),re(958,132,158,232,'cr'),re(958,356,164,16,'cr3')]+[re(1116,y,6,4,'am') for y in range(144,350,28)]
    s+= [ln('M1096 360 L1112 322','ferr',4),ln('M1104 360 L1124 330','am',4),re(1110,314,6,10,'te2'),re(1122,322,6,10,'lar')]   # pincéis e potes na bandeja
    for x,c,d in((950,'te','te2'),(974,'lar','terra'),(1084,'cr2','cr3')): s+= [re(x,352,20,20,c),re(x+14,352,6,20,d),re(x-2,348,24,5,'cr'),re(x+4,360,8,6,'cr')]
    s+= [poly('M1030 386 L1070 386 L1074 436 L1062 428 L1052 446 L1042 430 L1032 440Z','cr2'),poly('M1058 386 L1070 386 L1074 436 L1062 428Z','cr3'),re(1040,404,8,6,'te'),re(1052,418,8,6,'lar'),re(1044,424,5,5,'am')]      # pano manchado
    for x,y,c in((1000,584,'te2'),(1090,590,'te'),(1106,584,'lar'),(946,576,'am'),(1078,606,'cr3')): s.append(el(x,y,7,3.8,c))
    return s
def esboco():                                                    # pista: a pintura começada
    return [poly('M978 300 Q1010 268 1042 290 Q1074 274 1096 296 L1096 330 Q1030 344 978 330Z','te'),el(1068,196,24,24,'am'),poly('M982 236 Q1006 200 1030 238 Q1016 250 982 236Z','pes'),ln('M1006 260 L1006 290 M1050 250 L1060 276','cin2',4),ln('M986 318 L1034 322','te2',5)]
def mobile():
    s=[re(622,0,5,34,'ameixa'),ln('M500 52 Q624 22 748 52','ameixa',7),ln('M560 34 Q624 60 690 34','uva',5)]
    for x,y in((502,96),(584,82),(666,86),(746,94)): s.append(ln(f'M{x} {44} L{x} {y-14}','vinho',3.6))
    s+= [poly('M480 96 Q492 78 510 88 L528 82 L520 100 Q504 112 480 96Z','te'),poly('M496 92 L506 74 L514 92Z','te2'),re(486,91,4,4,'ameixa')]
    s+= ['<path d="M590 74 Q564 78 566 94 Q570 112 592 110 Q578 100 578 90 Q578 80 590 74Z" fill="%s"/>'%P['cr'],ln('M584 44 L584 78','vinho',3.6),poly('M668 72 L674 86 L688 88 L678 97 L681 112 L668 104 L655 112 L658 97 L648 88 L662 86Z','cr')]
    return s
def enfeite(): return [coracao(746,100,.95,'lar'),coracao(742,97,.35,'pes')]        # pista
def berco():
    F='palha'; s=[]
    s+= [poly('M420 236 L826 236 L842 330 L404 330Z','ameixa'),poly('M428 250 L820 250 L830 330 L416 330Z','cr3'),poly('M428 262 L820 262 L832 330 L414 330Z','cr2')]
    s+= [poly('M438 300 Q430 262 470 256 L548 256 Q578 262 572 300 Q570 322 540 322 L464 322 Q440 320 438 300Z','cr'),ln('M446 306 Q460 318 540 316','cr3',5)]
    return s
BX,BY=612,232                                                     # centro do rosto da bebê
def bebe():
    """Clara com poucos meses, de frente, espiando por cima da grade"""
    x,y=BX,BY; s=[poly('M428 326 Q424 286 470 278 Q520 268 552 286 L676 286 Q720 262 772 272 Q818 280 818 326Z','te'),poly('M690 326 Q716 286 818 296 L818 326Z','te2'),ln('M476 284 Q466 300 474 322 M520 278 Q528 300 520 322','te2',5),ln('M744 274 Q734 290 740 312','tp',4)]
    for u,v in((448,300),(496,304),(538,296),(700,282),(724,304),(762,288),(788,308)): s+= [el(u,v,6,6,'cr'),re(u-2,v-2,4,4,'am')]      # manta florida
    s+= [poly(f'M{x-62} 326 Q{x-60} {y+46} {x-22} {y+40} L{x+22} {y+40} Q{x+60} {y+46} {x+62} 326Z','cr'),poly(f'M{x+62} 326 Q{x+60} {y+46} {x+22} {y+40} L{x+6} {y+40} Q{x+36} {y+56} {x+34} 326Z','cr3')]
    s+= [el(x-61,y+8,10,13,'p2'),el(x+61,y+8,10,13,'p3'),el(x-61,y+8,5,7,'ros')]                         # orelhas
    s+= [el(x,y-6,60,53,'p1'),el(x,y+16,62,38,'p1')]                                                     # cabeça grande, bochechas largas
    s+= [poly(f'M{x+38} {y-46} Q{x+64} {y-20} {x+62} {y+16} Q{x+58} {y+52} {x} {y+54} Q{x-14} {y+54} {x-26} {y+50} Q{x+30} {y+48} {x+46} {y+18} Q{x+54} {y-14} {x+38} {y-46}Z','p2')]
    s+= [poly(f'M{x-50} {y-34} Q{x-34} {y-64} {x} {y-62} Q{x+34} {y-64} {x+50} {y-34} Q{x+32} {y-52} {x+10} {y-50} Q{x+14} {y-40} {x+4} {y-32} Q{x} {y-42} {x-10} {y-48} Q{x-34} {y-48} {x-50} {y-34}Z','ferr'),poly(f'M{x-38} {y-46} Q{x-22} {y-60} {x} {y-58} L{x-4} {y-51} Q{x-24} {y-54} {x-38} {y-46}Z','terra')]      # cabelo ralo, com um cachinho na testa
    s+= [el(x-38,y+22,11,7,'ros'),el(x+38,y+22,11,7,'ros'),el(x-24,y-28,9,4,'cr') if 0 else '']
    s+= [poly(f'M{x-34} {y+52} Q{x} {y+68} {x+34} {y+52} L{x+40} {y+62} Q{x} {y+82} {x-40} {y+62}Z','cr2'),ln(f'M{x-36} {y+66} Q{x} {y+84} {x+36} {y+66}','cr3',4)]        # golinha
    s.append(laco(x+30,y-58,.95,10)); return s
def maozinhas():
    """as duas mãos seguram a grade"""
    s=[]
    for d,c in((-1,'cr'),(1,'cr2')):
        u=BX+d*78; s+= [ln(f'M{BX+d*50} 296 Q{BX+d*66} 274 {u} 284',c,20),el(u,293,16,13,'p1')]+[re(u-14+k*10,292,8,16,'p1') for k in range(3)]+[re(u-6+k*10-1,298,3.7,10,'p3') for k in range(2)]+[ln(f'M{u-12} 283 L{u+10} 281','cr3',4)]
    return s
def frente():
    s=[]
    # grades e painel da frente
    s+= [poly('M398 316 L848 316 L820 548 L426 548Z','palha'),poly('M398 316 L440 316 L462 548 L426 548Z','papel2')]
    for i in range(1,8): x=398+i*56.2; X=426+i*49.2; s.append(ln(f'M{x:.0f} 340 L{X:.0f} 540','palha2',4.5))
    s+= [poly('M396 312 L850 312 L848 336 L398 336Z','palha2'),poly('M396 308 L850 308 L850 322 L396 322Z','papel2'),re(396,308,454,5,'luz'),poly('M424 532 L822 532 L818 556 L428 556Z','palha2'),poly('M424 528 L822 528 L822 538 L424 538Z','palha')]
    for i,(x,y,h) in enumerate(((432,360,50),(470,400,90),(498,350,60),(540,470,50),(560,360,40),(676,470,50),(690,350,44),(724,400,80),(766,350,60),(784,430,70))): s.append(ln(f'M{x} {y} q5 {h/2:.0f} {(-2,2)[i%2]} {h}','palha2',3.7))      # veios
    for x,y in((486,486),(748,372),(782,500)): s+= [el(x,y,8,11,'palha2'),el(x,y,4,6,'ferr')]
    s+= [re(424,342,398,4,'palha2')]
    for k in range(12): x=424+k*35; s+= [el(x+8,324,9,5,'palha2'),el(x+8,323,5,3,'luz')]                       # friso entalhado
    # cabeceira e pé
    s+= [poly('M372 560 L372 196 Q372 164 398 160 Q424 164 424 196 L430 560Z','palha2'),poly('M372 560 L372 196 Q372 164 398 160 Q408 162 410 196 L412 560Z','palha'),poly('M372 560 L372 196 Q374 170 388 163 L386 560Z','papel2'),el(398,148,17,17,'palha'),el(393,143,8,8,'luz')]
    s+= [poly('M818 560 L824 246 Q826 220 848 216 Q872 220 872 246 L874 560Z','palha2'),poly('M818 560 L824 246 Q826 220 848 216 Q856 220 856 246 L856 560Z','palha'),el(848,204,16,16,'palha'),el(843,199,7,7,'luz')]
    for x,w,ys in((372,56,(214,226,330,342,500)),(820,54,(262,274,370,382,510))):                                # anéis torneados
        for y in ys: s+= [re(x-4,y,w+4,8,'palha2'),re(x-4,y,w-20,4,'papel2')]
    s+= [ln('M392 240 Q398 280 392 322','palha2',4),ln('M396 356 Q390 430 396 490','palha2',4),ln('M842 286 Q848 330 842 362','palha2',4),ln('M844 396 Q838 450 844 500','palha2',4)]
    s+= [poly('M330 566 Q620 640 916 566 L926 584 Q620 668 320 584Z','ameixa'),poly('M330 566 Q620 640 916 566 L920 573 Q620 650 326 573Z','uva'),re(376,552,54,20,'vinho'),re(818,552,56,20,'vinho')]
    return s
def talha(): return [coracao(622,434,1.75,'palha2'),coracao(624,438,1.45,'vinho'),coracao(624,440,1.2,'lar')]      # pista
def brinquedos():
    s=[el(1004,612,74,9,'vinho'),ln('M948 600 Q1004 624 1062 598','ferr',9)]                                      # cavalinho
    s+= [ln('M972 560 L966 604 M1034 560 L1042 602','cr2',11),poly('M960 520 Q1000 508 1036 520 Q1052 540 1040 566 L966 566 Q950 544 960 520Z','cr'),poly('M960 548 Q1000 560 1046 544 Q1048 558 1040 566 L966 566 Q958 560 960 548Z','cr3')]
    s+= [poly('M966 540 Q940 526 944 500 Q924 512 912 504 Q906 492 918 484 Q938 460 966 470 Q986 488 996 524Z','cr'),poly('M954 470 L962 452 L972 472Z','cr2'),poly('M964 470 Q994 484 1002 520 L986 524 Q978 494 958 478Z','ferr'),re(938,484,6,6,'ameixa'),poly('M984 512 L1020 512 L1024 534 L982 534Z','te2'),ln('M1040 528 Q1064 532 1060 562','ferr',9)]
    s+= [re(176,560,56,48,'te2'),re(176,560,56,7,'te'),re(220,567,12,41,'tp'),re(236,574,44,34,'lar'),re(236,574,44,6,'pes'),re(270,580,10,28,'terra'),re(196,520,46,40,'am'),re(196,520,46,6,'luz'),re(232,526,10,34,'papel2'),coracao(214,544,.55,'terra')]
    s+= [ln('M194 576 L204 594 L214 576','cr',4)]
    return s
def luzchao(): return [poly('M150 490 L238 486 L340 556 L236 562Z','lar'),poly('M250 485 L338 482 L446 550 L354 555Z','lar'),poly('M166 496 L230 492 L262 514 L192 518Z','pes'),poly('M262 491 L326 488 L362 510 L298 513Z','pes'),ln('M196 520 L400 512','terra',4)]
NO=[35,9,34,17]
C=[('quarto',quarto),('janela',janela),('luz no chão',luzchao),('urso',urso),('tapete',tapete),('cavalete',cavalete),('pista: pintura começada',esboco),('móbile',mobile),('pista: enfeite do móbile',enfeite),('brinquedos',brinquedos),('berço por dentro',berco),('bebê com a fita',bebe),('berço',frente),('mãozinhas na grade',maozinhas),('pista: coração entalhado',talha)]
L=raster([f() for _,f in C]); y,x=np.mgrid[0:162,0:288]
g=np.clip(1-np.hypot((x*4-190)*.62,y*4-230)/640,0,1)*2.7+.35; base=degrade(g,('lar','papel2','papel','am'))
L[0]=np.where(L[0]<0,base,L[0])
n0=[n for n,_ in C]
# assoalho: cada tábua com seu tom, veios compridos e luz vinda da janela
r=np.random.RandomState(8); fila=np.searchsorted([129,141,156],y,side='right'); jun=[[37,130,232],[15,97,252],[75,150,221],[45,170,262]]
tab=np.array([[np.searchsorted(jun[f],k,side='right') for k in range(288)] for f in range(4)])[fila,x]; tom=r.uniform(-.55,.45,(4,5))[fila,tab]
veio=np.repeat(r.normal(0,1,(162,40)),8,1)[:,:288]*.38; g=2.0+tom+veio-np.clip(np.hypot((x-70)*.5,(y-132)*1.4)/75,0,1)*1.25+.5
g=g+(.5-BAY[y%4,x%4])*.6; ch=degrade(g,('vinho','ferr','ferr','terra','lar'))
borda=np.isin(y,(129,141,156))|np.any([(fila==f)&np.isin(x,jun[f]) for f in range(4)],0); ch=np.where(borda,N().index('vinho'),ch)
L[0]=np.where((y>=120)&(L[0]==N().index('ferr')),ch,L[0])
carimbo(L[0],['..aaa......','..aaa......','..aaa..www.','.aaaaa.wfww','..ppp.wffww','..ppp.wppww','..vvp.wppww','..ppp.wppww','.aaaa..wwww','aaawaawwwww','aaawaawwwww','aaaaaawwwww','.aaaaawwww.'],221,51,dict(a='ameixa',w='cr',p='p1',v='vinho',f='ferr'))
b=L[n0.index('bebê com a fita')]; cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros'); cx,cy=BX//4,BY//4
olho=['.aa.','aaaa','awwa','aawa','.aa.'] if 0 else ['.aaa','aaaa','awwa','awaa','.aa.']
carimbo(b,['.aa.','awwa','awaa','aaaa','.aa.'],cx-9,cy-1,cor); carimbo(b,['.aa.','awwa','awaa','aaaa','.aa.'],cx+5,cy-1,cor)
carimbo(b,['vvv'],cx-8,cy-5,cor); carimbo(b,['vvv'],cx+5,cy-5,cor); carimbo(b,['pp'],cx-1,cy+4,cor); carimbo(b,['v....v','.vrrv.','..vv..'],cx-3,cy+7,cor)
exporta('berco',1918,[n for n,_ in C],L,('bebê com a fita','mãozinhas na grade','pista: pintura começada','pista: enfeite do móbile','pista: coração entalhado'),NO,.7,(50,25),4)
ver(['berco'])
