from motor import *
def coracao(x,y,k,c): return poly(f'M{x} {y+20*k} Q{x-26*k} {y} {x-22*k} {y-12*k} Q{x-12*k} {y-24*k} {x} {y-10*k} Q{x+12*k} {y-24*k} {x+22*k} {y-12*k} Q{x+26*k} {y} {x} {y+20*k}Z',c)
def quarto():
    s=[]
    for i,x in enumerate(range(20,1152,64)):                      # papel de parede: listras e florzinhas
        s.append(re(x,0,20,430,'papel2'))
        for y in range(30+(i%2)*36,420,72): s+= [re(x+36,y,4,4,'lar'),re(x+44,y,4,4,'lar'),re(x+40,y-4,4,4,'lar'),re(x+40,y+4,4,4,'lar'),re(x+40,y,4,4,'cr')]
    s+= [re(0,424,1152,14,'lar'),re(0,424,1152,5,'pes'),re(0,438,1152,42,'terra'),re(0,438,1152,5,'ferr'),re(0,472,1152,8,'vinho')]
    s+= [re(x,443,4,29,'ferr') for x in range(40,1152,72)]
    s.append(re(0,480,1152,168,'ferr'))
    for y in(480,520,570,628): s.append(re(0,y,1152,4,'vinho'))
    for x,y,h in((150,484,36),(520,484,36),(930,484,36),(60,524,46),(1010,524,46),(300,574,54),(880,574,54)): s.append(re(x,y,4,h,'vinho'))
    for x,y,w in((180,500,60),(960,504,50),(100,546,70),(1050,550,60),(150,600,90),(930,602,80)): s.append(re(x,y,w,4,'terra'))
    return s
def janela():
    s=[re(52,56,268,330,'cr3'),re(68,72,236,298,'am'),el(186,250,92,92,'luz'),el(186,250,70,70,'cr')]
    s+= [poly('M68 300 Q130 268 200 290 Q260 304 304 276 L304 370 L68 370Z','lar'),poly('M68 326 Q150 300 304 330 L304 370 L68 370Z','terra'),re(214,284,34,24,'ferr'),poly('M208 286 L231 268 L254 286Z','vinho'),re(226,292,6,8,'luz')]
    s+= [re(180,72,12,298,'cr2'),re(68,206,236,12,'cr2'),re(180,72,4,298,'cr'),re(68,206,236,4,'cr'),re(52,56,268,8,'cr'),re(38,384,296,18,'cr2'),re(38,384,296,5,'cr'),re(38,398,296,6,'cr3')]
    s+= [poly('M16 40 L118 40 Q112 170 66 262 Q60 350 78 424 L16 424Z','te2'),poly('M356 40 L254 40 Q260 170 306 262 Q312 350 294 424 L356 424Z','te2')]
    for x,q in((34,1),(60,1),(88,.6)): s.append(ln(f'M{x} 48 Q{x} 180 {30+x*.45} 268 L{26+x*.5} 420','tp',9))
    for x in(338,312,284): d=372-x; s.append(ln(f'M{x} 48 Q{x} 180 {372-(30+d*.45)} 268 L{372-(26+d*.5)} 420','tp',9))
    s+= [ln('M106 48 Q100 170 62 250','te',6),ln('M266 48 Q272 170 310 250','te',6),re(20,254,52,12,'am'),re(300,254,52,12,'am'),re(4,28,364,16,'vinho'),re(4,28,364,5,'uva'),el(6,36,11,11,'ferr'),el(368,36,11,11,'ferr')]
    s+= [re(262,352,30,32,'ferr'),re(258,348,38,9,'terra')]+[ln(f'M277 348 Q{277+a} 320 {277+b} {c}','gr3',6) for a,b,c in((-6,-22,312),(0,0,296),(8,22,314))]+[el(255,308,9,9,'pes'),el(277,292,10,10,'cr'),el(300,310,9,9,'pes'),el(277,292,4,4,'am')]
    return s
def tapete():
    s=[el(620,588,330,50,'vinho'),el(620,584,330,50,'tp'),el(620,582,300,42,'te2'),el(620,582,262,34,'tp')]
    for i in range(26): a=i/26*6.283; s.append(el(620+281*math.cos(a),582+38*math.sin(a),7,4,'am'))
    return s
def cavalete():
    s=[ln('M1000 90 L960 560','ameixa',13),ln('M1078 90 L1122 560','ameixa',13),ln('M1040 90 L1046 520','vinho',10),re(1012,112,56,22,'ameixa'),re(1012,112,56,6,'uva'),re(944,372,190,14,'ameixa'),re(944,372,190,5,'uva')]
    s+= [re(958,132,164,240,'cin2'),re(958,132,158,236,'cr2'),re(958,132,158,232,'cr'),re(958,356,164,16,'cr3')]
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
def bebe():
    x,y=514,246; s=[poly('M560 322 Q556 256 600 250 Q700 232 790 262 Q814 276 812 326Z','te'),poly('M640 322 Q700 280 812 292 L812 326Z','te2'),ln('M604 262 Q596 292 604 320','te2',5),ln('M700 254 Q690 270 694 282','te2',5)]
    s+= [poly('M560 268 Q578 246 606 252 Q596 280 604 324 L556 324 Q552 290 560 268Z','cr'),ln('M572 270 Q564 296 572 320','cr3',4)]
    s+= [el(x-2,y+6,55,51,'p1'),poly(f'M{x-56} {y+2} Q{x-54} {y+58} {x} {y+58} Q{x+18} {y+58} {x+30} {y+50} Q{x-30} {y+48} {x-34} {y-20}Z','p2'),el(x-54,y+14,8,11,'p2')]
    s+= [poly(f'M{x-54} {y-4} Q{x-46} {y-52} {x} {y-50} Q{x+40} {y-48} {x+48} {y-12} Q{x+20} {y-36} {x-6} {y-30} Q{x-40} {y-26} {x-54} {y-4}Z','ferr'),ln(f'M{x-4} {y-48} Q{x-16} {y-66} {x+2} {y-66}','ferr',6),poly(f'M{x-30} {y-30} Q{x-14} {y-48} {x+10} {y-46} Q{x-8} {y-38} {x-12} {y-30}Z','terra')]
    s+= [el(x-18,y+24,10,7,'ros'),el(x+38,y+22,9,7,'ros')]
    s+= [ln('M600 268 Q628 246 630 206','cr',22),ln('M604 272 Q634 252 638 212','cr2',7),el(631,190,14,15,'p1'),ln('M622 182 L620 172 M631 178 L632 168 M640 182 L644 174','p1',6),re(618,202,26,6,'cr3')]
    s.append(laco(x+30,y-50,.95,12)); return s
def frente():
    s=[]
    # grades e painel da frente
    s+= [poly('M398 316 L848 316 L820 548 L426 548Z','palha'),poly('M398 316 L440 316 L462 548 L426 548Z','papel2')]
    for i in range(1,8): x=398+i*56.2; X=426+i*49.2; s.append(ln(f'M{x:.0f} 340 L{X:.0f} 540','palha2',4.5))
    s+= [poly('M396 312 L850 312 L848 336 L398 336Z','palha2'),poly('M396 308 L850 308 L850 322 L396 322Z','papel2'),re(396,308,454,5,'luz'),poly('M424 532 L822 532 L818 556 L428 556Z','palha2'),poly('M424 528 L822 528 L822 538 L424 538Z','palha')]
    # cabeceira e pé
    s+= [poly('M372 560 L372 196 Q372 164 398 160 Q424 164 424 196 L430 560Z','palha2'),poly('M372 560 L372 196 Q372 164 398 160 Q408 162 410 196 L412 560Z','palha'),poly('M372 560 L372 196 Q374 170 388 163 L386 560Z','papel2'),el(398,148,17,17,'palha'),el(393,143,8,8,'luz')]
    s+= [poly('M818 560 L824 246 Q826 220 848 216 Q872 220 872 246 L874 560Z','palha2'),poly('M818 560 L824 246 Q826 220 848 216 Q856 220 856 246 L856 560Z','palha'),el(848,204,16,16,'palha'),el(843,199,7,7,'luz')]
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
def luzchao(): return [poly('M120 496 L330 484 L470 560 L300 560Z','terra'),poly('M196 496 L212 495 L336 560 L322 560Z','ferr')]
NO=[35,9,34,17]
C=[('quarto',quarto),('janela',janela),('luz no chão',luzchao),('tapete',tapete),('cavalete',cavalete),('pista: pintura começada',esboco),('móbile',mobile),('pista: enfeite do móbile',enfeite),('brinquedos',brinquedos),('berço por dentro',berco),('bebê com a fita',bebe),('berço',frente),('pista: coração entalhado',talha)]
L=raster([f() for _,f in C]); y,x=np.mgrid[0:162,0:288]
g=np.clip(1-np.hypot((x*4-190)*.62,y*4-230)/640,0,1)*2.7+.35; base=degrade(g,('lar','papel2','papel','am'))
L[0]=np.where(L[0]<0,base,L[0])
b=L[10]; cor=dict(a='ameixa',w='cr',v='vinho',p='p3')
carimbo(b,['.aaa','aawa','aaaa','.aa.'],124,60,cor); carimbo(b,['.aaa','aawa','aaaa','.aa.'],134,60,cor); carimbo(b,['p..','.p.'],131,66,cor); carimbo(b,['v...v','.vvv.'],129,70,cor); carimbo(b,['vv.'],124,57,cor); carimbo(b,['.vv'],135,57,cor)
exporta('berco',1918,[n for n,_ in C],L,('bebê com a fita','pista: pintura começada','pista: enfeite do móbile','pista: coração entalhado'),NO,.7,(50,25),4)
ver(['berco'])
