"""O Casamento, 1916: arte de 288x162 em camadas. Gera casamento.aseprite, *_verdadeira.png e *_falsa.png."""
import sys, math, random, subprocess, struct, zlib, json, numpy as np
sys.path.insert(0,'/tmp/arte')
from PIL import Image
import cenas2, cores
from cenas2 import P,W,H,el,re,ln,poly,rgb,BAY
from pathlib import Path
OUT=Path('/tmp/arte/final'); N=list(P)
def giro(x,y,rx,ry,c,g): return el(round(x,1),round(y,1),rx,ry,c,f'transform="rotate({g:.0f} {x:.1f} {y:.1f})"')
def rosto(cx,cy,v,homem):
    X=lambda a:cx+v*a; s=[re(cx-24,cy+44,48,56,'p3'),poly(f'M{cx-24} {cy+78} L{cx+24} {cy+66} L{cx+24} {cy+100} L{cx-24} {cy+100}Z','p2')]
    s.append(poly(f'M{X(-50)} {cy-40} Q{X(-54)} {cy+20} {X(-34)} {cy+50} Q{X(-6)} {cy+82} {X(16)} {cy+76} Q{X(44)} {cy+58} {X(50)} {cy+14} L{X(52)} {cy-40} Q{cx} {cy-90} {X(-50)} {cy-40}Z','p1'))
    s.append(poly(f'M{X(-52)} {cy-40} Q{X(-54)} {cy+20} {X(-34)} {cy+50} Q{X(-6)} {cy+82} {X(14)} {cy+76} Q{X(-16)} {cy+56} {X(-26)} {cy+16} L{X(-32)} {cy-40}Z','p2'))
    s+= [el(X(-52),cy+8,9,15,'p2'),el(X(-52),cy+9,4,8,'p3')]
    if not homem: s+= [el(X(-14),cy+29,11,7,'ros'),el(X(39),cy+28,8,7,'ros')]
    s.append(ln(f'M{X(13)} {cy-2} L{X(19)} {cy+22} L{X(10)} {cy+25}','p3',4.5))
    if homem: s+= [poly(f'M{X(-16)} {cy+42} Q{X(2)} {cy+26} {X(13)} {cy+33} Q{X(25)} {cy+26} {X(42)} {cy+41} Q{X(26)} {cy+46} {X(13)} {cy+42} Q{X(0)} {cy+49} {X(-16)} {cy+42}Z','ameixa'),ln(f'M{X(4)} {cy+54} L{X(23)} {cy+53}','p3',5)]
    else: s+= [poly(f'M{X(-3)} {cy+42} Q{X(8)} {cy+36} {X(14)} {cy+39} Q{X(20)} {cy+36} {X(29)} {cy+41} Q{X(16)} {cy+55} {X(-3)} {cy+42}Z','ferr'),ln(f'M{X(-4)} {cy+41} Q{X(13)} {cy+46} {X(30)} {cy+40}','vinho',3.6)]
    return s
def vela(x,y,h,k=1):
    """vela acesa: y é a base do pavio"""
    return [re(x-5*k,y,10*k,h,'cr2'),re(x-5*k,y,4*k,h,'cr3'),el(x,y-13*k,7*k,13*k,'lar'),el(x,y-11*k,5*k,10*k,'am'),el(x,y-8*k,2.6*k,5*k,'cr')]
def lanceta(x,d):
    """janela ogival cortada pela borda; d: lado de onde vem a sombra"""
    f=lambda m,c:poly(f'M{x-46+m} 372 L{x-46+m} 214 Q{x-44+m} {150+m} {x} {118+m*1.3:.0f} Q{x+44-m} {150+m} {x+46-m} 214 L{x+46-m} 372Z',c); s=[f(-10,'vinho'),f(-5,'terra'),f(4,'ferr'),f(9,'lar')]
    for j,y in enumerate(range(196,366,42)):
        for i in(-1,0,1):
            c=('am','te2','pes','luz')[(j*2+i)%4]; s.append(poly(f'M{x+i*25} {y-19} L{x+i*25+11} {y} L{x+i*25} {y+19} L{x+i*25-11} {y}Z',c)); s.append(poly(f'M{x+i*25} {y-19} L{x+i*25+11} {y} L{x+i*25} {y}Z',{'am':'luz','te2':'te','pes':'am','luz':'cr'}[c]))
        for i in(-.5,.5): s.append(el(x+i*25,y+21,4.5,4.5,'pes'))
    s+= [el(x,156,11,11,'am'),el(x,156,5,5,'cr'),ln(f'M{x-12.5} 190 L{x-12.5} 372 M{x+12.5} 190 L{x+12.5} 372','ferr',3.6),re(x-60,372,120,12,'lar'),re(x-60,372,120,4,'pes'),re(x-54,384,108,8,'vinho')]
    return s
def candelabro(x):
    s=[re(x-6,470,12,180,'vinho'),re(x-4,470,8,180,'am'),re(x-4,470,3.6,180,'lar'),el(x,520,10,8,'lar'),el(x,518,5,4,'am'),el(x,584,9,7,'lar'),el(x,582,4,3,'am')]
    s+= [ln(f'M{x-32} 452 Q{x-32} 488 {x} 490 Q{x+32} 488 {x+32} 452','vinho',13),ln(f'M{x-32} 452 Q{x-32} 484 {x} 486 Q{x+32} 486 {x+32} 452','am',5)]
    for d,y in((-32,446),(0,430),(32,446)): s+= [re(x+d-10,y+4,20,6,'am'),re(x+d-10,y+8,20,4,'ferr')]+vela(x+d,y-36,40)
    return s+[re(x-4,440,8,34,'am')]
def fundo():
    s=[]; cx,cy=576,190; s+=lanceta(14,1)+lanceta(1138,-1)
    s+= [el(cx,cy,284,284,'vinho'),el(cx,cy,278,278,'lar'),el(cx,cy,256,256,'vinho')]
    for k in range(0,360,12):                               # aduelas de pedra em volta da rosácea
        a=math.radians(k+3); s.append(ln(f'M{cx+258*math.cos(a):.1f} {cy+258*math.sin(a):.1f} L{cx+277*math.cos(a):.1f} {cy+277*math.sin(a):.1f}','ferr',4))
        if k%24==0: a0=math.radians(k+4); a1=math.radians(k+14); s.append(ln(f'M{cx+272*math.cos(a0):.1f} {cy+272*math.sin(a0):.1f} A272 272 0 0 1 {cx+272*math.cos(a1):.1f} {cy+272*math.sin(a1):.1f}','pes',4))
    s+= [el(cx,cy,250,250,'ferr'),el(cx,cy,244,244,'terra')]
    for k in range(12):
        a0,a1=math.radians(k*30+2.4),math.radians(k*30+27.6)
        for r0,r1,cs in((150,236,('am','pes','luz','te','pes','am')),(62,140,('luz','cr','luz','cr','luz','am'))):
            m=(a0+a1)/2; q=[(cx+r*math.cos(a),cy+r*math.sin(a)) for r,a in((r0,a0),(r1,a0),(r1+3,m),(r1,a1),(r0,a1))]
            s.append('<polygon points="%s" fill="%s"/>'%(' '.join(f'{x:.0f},{y:.0f}' for x,y in q),P[cs[k%6]]))
            if r0==150:                                     # cada vidro tem uma faixa de luz na ponta de dentro
                q=[(cx+r*math.cos(a),cy+r*math.sin(a)) for r,a in((r0,a0),(r0+20,a0),(r0+22,m),(r0+20,a1),(r0,a1))]
                c={'am':'luz','pes':'am','luz':'cr','te':'ceu1'}[cs[k%6]]
                s.append('<polygon points="%s" fill="%s"/>'%(' '.join(f'{x:.0f},{y:.0f}' for x,y in q),P[c]))
                x,y=cx+205*math.cos(m),cy+205*math.sin(m); c={'am':('lar','luz'),'pes':('te2','ceu1'),'luz':('pes','cr'),'te':('am','cr')}[cs[k%6]]
                s+= [el(round(x),round(y),25,25,'terra'),el(round(x),round(y),20,20,c[0]),el(round(x),round(y),9,9,c[1])]
            else:                                           # pétala dentro do vidro claro
                p=lambda r,a:f'{cx+r*math.cos(a):.0f} {cy+r*math.sin(a):.0f}'; s.append(poly(f'M{p(72,m)} Q{p(110,m-.2)} {p(134,m)} Q{p(110,m+.2)} {p(72,m)}Z',{'luz':'am','cr':'luz','am':'pes'}[cs[k%6]]))
    s+= [el(cx,cy,50,50,'luz'),el(cx,cy,40,40,'cr')]
    for k in range(8): a=k*math.pi/4; s.append(giro(cx+25*math.cos(a),cy+25*math.sin(a),13,6,'am',k*45))
    s+= [el(cx,cy,9,9,'lar')]
    for x in(56,984):
        d=1 if x<576 else -1                                # a luz vem do vitral
        s+= [re(x,0,112,648,'terra'),re(x+(88 if d>0 else 0),0,24,648,'lar'),re(x+(0 if d>0 else 84),0,28,648,'ferr'),re(x+(40 if d>0 else 60),0,8,648,'ferr'),re(x+(64 if d>0 else 36),0,8,648,'ferr'),re(x+(48 if d>0 else 56),0,4,648,'lar'),re(x+(72 if d>0 else 32),0,4,648,'lar')]
        s+= [re(x-14,58,140,28,'lar'),re(x-14,58,140,6,'pes'),re(x-14,86,140,6,'ferr')]
        for i in range(6): s+= [el(x+3+i*21,75,7,8,'terra'),el(x+3+i*21,73,4,5,'pes')]
        s+= [poly(f'M{x-8} 92 L{x+120} 92 L{x+110} 150 L{x+2} 150Z','terra')]
        for i in range(5):                                  # folhas do capitel
            u=x+8+i*24; s+= [poly(f'M{u-11} 146 Q{u-14} 112 {u} 98 Q{u+14} 112 {u+11} 146Z',('lar','ferr')[i%2]),ln(f'M{u} 108 L{u} 142',('pes','terra')[i%2],4)]
        s+= [re(x-2,148,116,8,'lar'),re(x-2,148,116,4,'pes'),re(x-2,156,116,7,'vinho')]
        u=x+56; s+= [poly(f'M{u-22} 300 L{u+22} 300 L{u+13} 316 L{u} 330 L{u-13} 316Z','ferr'),re(u-24,294,48,8,'am'),re(u-24,299,48,4,'terra')]+vela(u,252,42,1.2)
    return s+candelabro(258)+candelabro(926)
def convidados():
    s=[]
    for x,y,c,cab,h in((78,386,'vinho','preto',0),(184,408,'ameixa','vinho',1),(976,414,'ameixa','preto',0),(1084,388,'uva','vinho',1)):
        s+= [poly(f'M{x-54} 660 Q{x-56} {y+70} {x-16} {y+50} L{x+16} {y+50} Q{x+56} {y+70} {x+54} 660Z',c),re(x-10,y+26,20,30,'ferr'),el(x,y+6,27,34,'p3'),poly(f'M{x-31} {y+8} Q{x-36} {y-38} {x} {y-38} Q{x+36} {y-38} {x+31} {y+8} Q{x+22} {y-14} {x} {y-15} Q{x-22} {y-14} {x-31} {y+8}Z',cab)]
        s+= [re(x+k-2,y+2,4,8,'ameixa') for k in(-10,10)]+[re(x-6,y+24,12,4,'vinho')]
        if h: s+= [el(x,y-24,40,9,'ferr'),poly(f'M{x-24} {y-26} Q{x-22} {y-56} {x} {y-56} Q{x+22} {y-56} {x+24} {y-26}Z','ferr'),re(x-24,y-34,48,7,'vinho')]
    G=[(22,424,'tp','tpp','p2','p3','ameixa',''),(128,392,'uva','vinho','p1','p2','ameixa','chapeu'),(1034,398,'vinho','ameixa','p1','p2','preto','bigode'),(1132,430,'te2','tp','p1','p2','ameixa','flor')]
    for x,y,c,c2,pe,ps,cab,ex in G:
        v=1 if x<576 else -1; X=lambda a:x+v*a
        s.append(poly(f'M{x-72} 660 Q{x-74} {y+80} {x-24} {y+62} L{x+24} {y+62} Q{x+74} {y+80} {x+72} 660Z',c)); s.append(poly(f'M{X(-72)} 660 Q{X(-74)} {y+80} {X(-24)} {y+62} L{X(-8)} {y+62} Q{X(-44)} {y+92} {X(-36)} 660Z',c2))
        if ex in('chapeu','flor'): s.append(el(X(-4),y+6,42,46,cab))
        s+= [re(x-13,y+30,26,36,'p3'),poly(f'M{x-20} {y+60} L{x} {y+78} L{x+20} {y+60} L{x+24} {y+70} L{x} {y+90} L{x-24} {y+70}Z','cr2')]
        s.append(poly(f'M{X(-34)} {y-10} Q{X(-36)} {y+22} {X(-16)} {y+38} Q{X(2)} {y+50} {X(16)} {y+40} Q{X(34)} {y+26} {X(35)} {y-10} Q{x} {y-50} {X(-34)} {y-10}Z',pe)); s.append(poly(f'M{X(-34)} {y-10} Q{X(-36)} {y+22} {X(-16)} {y+38} Q{X(-6)} {y+44} {X(4)} {y+45} Q{X(-16)} {y+26} {X(-18)} {y-10}Z',ps))
        s.append(poly(f'M{X(-38)} {y+8} Q{X(-46)} {y-50} {x} {y-50} Q{X(46)} {y-50} {X(37)} {y-4} Q{X(28)} {y-22} {X(4)} {y-24} Q{X(-24)} {y-22} {X(-28)} {y+4}Z',cab))
        for a in(2,22): s+= [re(X(a)-3,y-4,6,9,'ameixa'),ln(f'M{X(a-6)} {y-13} L{X(a+6)} {y-13}',cab,4)]
        s+= [re(X(14)-2,y+8,4,8,'p3'),ln(f'M{X(6)} {y+26} L{X(20)} {y+25}','ferr',4)]
        if ex!='bigode': s.append(el(X(-6),y+16,6,4,'ros'))
        else: s.append(re(X(13)-10,y+17,20,5,'ameixa'))
        if ex=='chapeu': s+= [el(x,y-28,58,12,'cr2'),poly(f'M{x-34} {y-30} Q{x-34} {y-68} {x} {y-68} Q{x+34} {y-68} {x+34} {y-30}Z','cr2'),poly(f'M{X(-34)} {y-30} Q{X(-34)} {y-68} {x} {y-68} Q{X(-16)} {y-60} {X(-14)} {y-30}Z','cr3'),re(x-34,y-40,68,9,'uva'),el(x,y-20,54,5,'cr3')]
        if ex=='flor':
            for j in range(5): s.append(el(X(-20)+8*math.cos(j*1.257),y-38+8*math.sin(j*1.257),6,6,'pes'))
            s.append(el(X(-20),y-38,5,5,'cr'))
    for x,w in((0,196),(956,196)): s+= [re(x,590,w,8,'uva'),re(x,598,w,10,'vinho'),re(x,608,w,40,'ameixa')]; s+= [re(x+k,616,4,32,'preto') for k in range(28,w,48)]
    return s
def arco():
    R=random.Random(11); s=[]; f=[]
    for k in np.arange(0,180.1,1.6):
        a=math.radians(k); r=R.uniform(-15,15); f.append((576+(368+r)*math.cos(a),372-(334+r)*math.sin(a),r))
    for y in range(372,664,8):
        for x0 in(208,944): r=R.uniform(-15,15); f.append((x0+r,y,-r if x0<576 else r))
    f.sort(key=lambda t:-abs(t[2])) 
    for x,y,r in f:                                          # folhas: escuras por fora, claras do lado do vitral
        c='tpp' if r>6 else 'tp' if r>-7 else 'te2'; g=R.uniform(0,180); s.append(giro(x,y,R.uniform(15,22),R.uniform(8,12),c,g))
        if r<-7: s.append(ln(f'M{x-8*math.cos(math.radians(g)):.0f} {y-8*math.sin(math.radians(g)):.0f} L{x+8*math.cos(math.radians(g)):.0f} {y+8*math.sin(math.radians(g)):.0f}','te',3))
    fl=[(576+368*math.cos(math.radians(k)),372-334*math.sin(math.radians(k))) for k in range(6,180,14)]+[(206,440),(212,528),(206,616),(946,446),(940,534),(948,620)]
    for i,(x,y) in enumerate(fl):
        c,b,m=(('cr','cr3','am'),('pes','lar','cr'),('am','lar','terra'))[i%3]
        for j in range(5): a=j*1.257+i; s.append(el(x+11*math.cos(a)+1,y+11*math.sin(a)+2,8.5,8.5,b))
        for j in range(5): a=j*1.257+i; s.append(el(x+11*math.cos(a)-1,y+11*math.sin(a)-1,7.5,7.5,c))
        s.append(el(x,y,6,6,m))
    for i in range(16):                                      # botões miúdos
        a=math.radians(13+i*10.4); r=R.choice((-24,22)); s.append(el(576+(368+r)*math.cos(a),372-(334+r)*math.sin(a),5,5,('cr','pes')[i%2]))
    return s
def veu():
    return [poly('M628 210 Q700 130 778 214 Q828 330 838 470 Q846 580 884 660 L560 660 Q600 470 606 380 Q606 270 628 210Z','cr3'),
      poly('M720 170 Q766 176 782 226 Q824 330 832 470 Q840 580 874 660 L806 660 Q790 420 760 300Z','cr2'),
      poly('M790 300 Q812 420 818 520 Q826 600 846 660 L858 660 Q832 570 826 470 Q818 360 790 270Z','cr')]
def noivo():
    s=[poly('M298 660 Q296 432 330 398 Q370 376 414 366 L494 366 Q548 378 574 404 Q600 440 600 660Z','ameixa'),poly('M298 660 Q296 432 330 398 L350 390 Q338 470 346 660Z','preto'),poly('M540 384 Q590 408 598 500 L590 500 Q578 424 532 392Z','uva')]
    s+= [ln('M352 470 Q344 540 352 640','preto',4),poly('M414 366 L494 366 L470 560 L452 580Z','cr'),poly('M414 366 L436 366 L456 560 L452 580Z','cr3')]
    s+= [poly('M420 516 L452 466 L486 516 L482 660 L424 660Z','uva'),poly('M420 516 L452 466 L456 660 L424 660Z','vinho')]+[el(462,y,4.6,4.6,'am') for y in(534,568)]
    s+= [poly('M412 362 L390 384 L384 440 L402 448 L390 462 L446 566 L428 440Z','vinho'),poly('M496 362 L520 384 L526 440 L508 448 L520 462 L464 566 L482 440Z','vinho'),ln('M390 386 L386 440 L402 448','uva',4),ln('M518 386 L524 440 L508 448','uva',4)]
    s+= [poly('M456 388 L426 371 L426 406Z','ameixa'),poly('M456 388 L486 371 L486 406Z','ameixa'),re(450,381,12,14,'uva'),ln('M434 380 L444 386','uva',4)]
    s+=rosto(452,274,1,True)
    s+= [poly('M400 276 Q394 226 408 214 L500 214 Q508 230 505 256 Q498 238 488 232 L426 232 Q416 246 412 284Z','ameixa'),re(402,250,8,26,'uva')]
    s+= [poly('M396 214 L402 104 Q452 90 504 104 L510 214Z','ameixa'),poly('M396 214 L402 104 L424 99 L422 214Z','preto'),poly('M484 99 L496 102 L501 186 L487 186Z','uva'),ln('M406 104 Q452 94 500 104','uva',4)]
    s+= [re(398,184,112,22,'tp'),re(484,184,18,22,'te2'),re(398,184,24,22,'tpp'),el(453,216,84,11,'ameixa'),el(452,221,80,6,'preto'),ln('M476 211 Q508 212 530 215','uva',4.5)]
    # braço dobrado, onde ela se apoia
    s+= [poly('M604 470 Q612 604 566 616 L446 624 L442 574 L536 560 Q556 540 560 470Z','preto'),poly('M600 470 Q606 588 560 600 L446 608 L442 574 L536 560 Q556 540 560 470Z','vinho'),ln('M560 500 Q560 540 540 558','ameixa',4),ln('M596 520 Q594 580 560 592','uva',4)]
    s+= [re(430,572,16,50,'cr'),re(430,606,16,16,'cr3'),el(410,598,24,22,'p2'),poly('M424 580 Q394 574 387 594 Q388 608 402 606 L426 602Z','p1'),ln('M390 600 L410 602 M394 611 L412 612','p3',3.6)]
    return s
def noiva():
    s=[poly('M572 660 Q600 560 634 500 Q606 440 622 404 Q640 384 680 374 L728 374 Q768 384 786 408 Q798 450 772 500 Q806 570 826 660Z','cr'),poly('M572 660 Q600 560 634 500 Q606 440 622 404 L640 392 Q640 450 664 500 Q630 580 626 660Z','cr2')]
    s+= [poly('M572 660 Q594 580 620 524 L630 524 Q606 590 594 660Z','cr3'),poly('M700 660 Q712 580 706 514 L716 514 Q738 590 740 660Z','cr2'),poly('M722 660 Q726 600 716 540 Q738 600 740 660Z','cr3'),poly('M772 660 Q760 570 742 514 L754 512 Q792 580 802 660Z','cr3'),poly('M650 660 Q664 580 680 514 L688 514 Q678 590 672 660Z','cr3')]
    s+= [poly('M656 430 Q704 462 754 430 L748 442 Q704 474 662 442Z','cr2'),ln('M704 470 L704 492','cr2',4)]
    s+= [poly('M676 340 L732 340 L744 384 Q704 402 664 384Z','cr'),re(676,346,56,5,'cr3'),re(676,360,56,4,'cr2')]
    for j,x in enumerate(range(650,766,14)): y=404+10*math.sin((x-650)/112*3.14); s+= [el(x,y,7,6,'cr3'),el(x,y-1,3,3,'cr')]
    s+= [poly('M636 494 Q704 514 772 494 L774 512 Q704 532 634 512Z','am'),poly('M636 494 Q660 502 676 504 L676 522 Q650 520 634 512Z','lar'),ln('M690 508 Q730 508 764 500','luz',4),el(704,386,8,9,'te'),re(702,380,4,4,'cr')]
    s.append(el(706,254,70,68,'ferr')); s+=rosto(704,270,-1,False)
    s+= [poly('M648 270 Q640 194 704 188 Q772 190 768 290 Q764 318 752 322 Q760 270 744 246 Q716 240 690 218 Q672 240 656 246Z','ferr'),poly('M656 236 Q664 200 704 194 Q690 206 686 216 Q672 234 656 240Z','terra'),ln('M724 204 Q752 216 758 258','terra',5),ln('M708 208 Q736 226 748 236','vinho',3.6)]
    s.append(poly('M700 176 Q776 176 790 262 Q806 360 812 420 Q790 330 768 290 Q768 210 700 192Z','cr'))
    for i in range(8):
        a=math.radians(200+i*20); x=704+66*math.cos(a); y=250+66*math.sin(a)
        s+= [el(x,y+3,11,8,'te2'),el(x,y,10,8,('cr','luz')[i%2]),el(x,y,4.4,4.4,('am','lar')[i%2])]
    # braço dobrado: a mão fica na frente do peito, onde uma noiva seguraria o buquê
    s+= [poly('M640 566 Q720 560 812 584 Q850 570 852 548 L760 512Z','cr3') if 0 else poly('M752 512 L812 562 Q836 572 852 552 L846 578 Q820 586 800 574Z','cr3')]
    s+= [poly('M764 398 Q808 390 830 440 Q850 492 854 536 Q848 566 818 562 Q790 540 774 488Z','cr2'),poly('M774 400 Q804 396 820 436 Q832 470 834 506 Q812 510 794 484 Q780 450 774 400Z','cr'),ln('M776 448 Q784 476 800 494','cr3',4.5),ln('M822 440 Q838 484 842 520','cr3',4)]
    s+= [poly('M852 540 Q846 568 816 562 L752 514 L770 476 L822 508Z','cr'),poly('M852 544 Q846 568 816 562 L752 514 L757 503 L818 546 Q836 556 852 544Z','cr3'),ln('M770 474 L820 506','cr3',4)]
    s+= [poly('M750 516 L772 472 L783 479 L761 525Z','am'),poly('M750 516 L756 504 L767 512 L761 525Z','lar')]
    s+=dedos()
    return s
def dedos():
    return [poly('M766 480 L754 512 Q734 520 720 508 Q710 496 716 480 Q724 464 744 464 Q758 466 766 480Z','p1'),poly('M754 512 Q734 520 720 508 Q712 500 713 490 Q726 504 757 503Z','p2'),ln('M718 482 L736 485 M716 493 L734 496 M722 504 L736 507','p3',3.6),ln('M746 468 L734 474','p2',5)]
def lapela():
    """pista: respingos do mesmo azul que cobre os quadros"""
    s=[el(396,428,12,11,'anil'),el(405,436,7,6,'anil'),el(388,446,5,5,'anil'),el(412,452,5,5,'anil'),el(380,418,4,4,'anil'),el(410,412,4,4,'anil'),el(398,480,4,5,'anil'),ln('M395 430 L395 466','anil',7),el(395,467,5,6,'anil'),ln('M406 436 L406 456','anil',4.5)]
    return s+[el(393,424,5,4,'anil2'),re(392,440,4,12,'anil2')]
def dedos_sujos(): return [re(520,552,4,4,'te')]                  # pista: carimbada pixel a pixel, da cor da tinta do vestido
SUJO=['...tt....','..ttt....','.tt...t..','ttt..tt..','..ttt....','tt.......','.ttT..t..','..T......']
def mao():
    s=[]
    s+= [poly('M622 408 Q592 440 590 500 Q584 536 558 546 L566 574 Q624 566 640 508Z','cr2'),poly('M618 416 Q606 440 606 500 Q600 540 562 556 L566 574 Q624 566 640 508Z','cr'),ln('M600 470 Q600 510 588 532','cr3',4),re(550,544,14,30,'am'),re(550,544,4,30,'lar')]
    s+= [poly('M554 546 Q528 536 510 554 Q504 566 512 572 Q530 580 554 574Z','p1'),poly('M510 562 Q506 572 514 574 Q532 580 554 575 L554 568 Q530 572 510 562Z','p2'),ln('M512 562 L532 562','p3',3.6),el(528,552,4.4,4.4,'am')]
    return s
def braco_azul():
    return [poly('M622 408 Q596 440 600 500 Q606 560 612 600 L636 596 Q636 540 646 500Z','cr2'),poly('M618 416 Q604 450 608 500 Q612 550 616 590 L628 590 Q624 540 636 480Z','cr'),re(610,592,28,10,'am'),poly('M612 602 Q606 628 620 636 Q634 634 636 602Z','p1')]
def pincel():
    """O segredo do quadro: só isto fica sob o nó. Pincel de artista, na diagonal, sobre o branco do vestido e do véu."""
    A,B=(712,553),(791,340); L_=math.hypot(B[0]-A[0],B[1]-A[1]); g=math.degrees(math.atan2(B[1]-A[1],B[0]-A[0]))
    s=[poly('M0 -2 L70 -4 Q120 -8 172 -5 L172 5 Q120 8 70 4 L0 2Z','ameixa'),ln('M84 -2.4 L160 -2.4','uva',3.6),re(170,-7.5,28,15,'cin2'),re(170,-7.5,28,6,'cr3'),re(180,-7.5,4,15,'ameixa'),
       poly('M196 -8 Q214 -17 232 -11 Q248 -5 258 0 Q248 6 232 11 Q214 17 196 8Z','te2'),poly('M196 -8 Q206 -13 214 -13 L212 13 Q204 12 196 8Z','ferr'),poly('M196 -8 Q206 -13 214 -13 L213 -2 L196 -1Z','terra'),poly('M216 -13 Q236 -12 252 -2 Q236 3 214 3Z','te'),ln('M224 -7 L236 -5','ceu1',4)]
    return [f'<g transform="translate({A[0]} {A[1]}) rotate({g:.1f})">{"".join(s)}</g>']+dedos()
def tinta():
    s=[]
    for x,y,a,b in((688,582,11,8),(698,588,8,6),(712,606,5,4),(738,556,8,5),(664,558,5,5),(724,628,6,4),(680,628,6,4)): s.append(el(x,y,a,b,'te'))
    return s+[ln('M686 588 L686 612','te',4.5),el(686,612,4,5,'te'),ln('M680 580 L688 578','ceu1',4),ln('M740 560 L740 568','te',4)]
CAM=[('vitral e colunas',fundo),('convidados',convidados),('arco de flores',arco),('véu',veu),('noivo',noivo),('noiva',noiva),('pista: azul na lapela dele',lapela),('mão de Inês',mao),('pista: dedos sujos de tinta',dedos_sujos),('pista: tinta no vestido',tinta),('pincel',pincel)]
def camadas():
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H*len(CAM)}" shape-rendering="crispEdges">'+''.join(f'<svg x="0" y="{i*H}" width="{W}" height="{H}">{"".join(f())}</svg>' for i,(_,f) in enumerate(CAM))+'</svg>'
    (OUT/'c.html').write_text('<body style="margin:0;background:transparent">'+svg)
    subprocess.run(['google-chrome','--headless','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1','--default-background-color=00000000',f'--window-size={W},{H*len(CAM)}',f'--screenshot={OUT}/c.png',f'file://{OUT}/c.html'],check=True,capture_output=True)
    a=np.array(Image.open(OUT/'c.png').convert('RGBA')); K=np.array([rgb(c) for c in P.values()]); L=[]
    for i in range(len(CAM)):
        q=a[i*H:(i+1)*H]; d=((q[...,None,:3].astype(np.int32)-K)**2).sum(-1).argmin(-1); d[q[...,3]<128]=-1
        b=d.reshape(162,4,288,4).swapaxes(1,2).reshape(162,288,16); cont=np.stack([(b==k).sum(-1) for k in range(len(P))],-1)
        r=cont.argmax(-1); r[(b==-1).sum(-1)>8]=-1; L.append(limpa(r))
    y,x=np.mgrid[0:162,0:288]; X=(x+.5)*4;Y=(y+.5)*4                          # parede com a luz do vitral, em pontilhado
    g=np.clip(1-np.hypot((X-576)*.8,Y-190)/620,0,1)*3.1+.1
    fi=y//11; dx=x+(fi%2)*12; bl=dx//24; tom=np.random.RandomState(5).uniform(-.45,.4,(40,40))[fi,bl]; g=g*.55+np.floor(g*2)/2*.45+tom   # blocos, cada um com seu tom
    g=np.where((y%11==0)|(dx%24==0),g-1.1,np.where((y%11==1)|(dx%24==1),g+.45,g)); g=np.where((x>90)&(x<200)&(y>150),g,g)
    for vx,vy in((226,398),(258,382),(290,398),(894,398),(926,382),(958,398),(112,236),(1040,236)): g=g+np.clip(1-np.hypot(X-vx,Y-vy)/92,0,1)*.9   # halo das velas
    g=g+(.5-BAY[y%4,x%4])*.55                              # pontilhado só na passagem entre tons
    q=np.clip(np.floor(g+BAY[y%4,x%4]).astype(int),0,4)
    L[0]=np.where(L[0]<0,np.array([N.index(k) for k in('vinho','ferr','terra','lar','pes')])[q],L[0]); return L
def limpa(r):
    """tira pixels soltos: um pixel sem vizinho igual, cercado por uma cor só"""
    o=r.copy()
    for y in range(1,161):
        for x in range(1,287):
            v=[r[y-1,x],r[y+1,x],r[y,x-1],r[y,x+1]]
            if r[y,x] not in v and max(v.count(k) for k in v)==4 and r[y,x]!=N.index('cr'): o[y,x]=v[0]
    return o
AZ=[cenas2.rgb(c) for c in("#0a1524","#12263b","#1c3a58","#2f5a82","#4d80ad","#86b0d4","#b9d6ec","#e6f2fb")]
OLHO={'a':'ameixa','w':'cr','v':'vinho','p':'p3','r':'ros','d':'p2'}
SP=dict(perto=['.aaaaa.','aawwaha','..wwaaa','...waa.'],longe=['aaaaa','wwaha','wwaaa','.waa.'],
 pertof=['.aaaaa.','aawwaha','a.wwaaa','...waa.'],longef=['aaaaaa','wwahaa','wwaaa.','.waa..'],
 sobh=['.aaaaa.','aaaaaaa'],sobh2=['aaaaa.','aaaaaa'],sobf=['.vvvv.','v....v'],sobf2=['.vvv.','v...v'])
def carimba(L,nome,x,y,esp=False):
    for j,l in enumerate(SP[nome]):
        for i,c in enumerate(l[::-1] if esp else l):
            if c!='.': L[y+j,x+i]=N.index('cr' if c=='h' else OLHO[c])
def rostos(L):
    n=L[[c[0] for c in CAM].index('noivo')]; f=L[[c[0] for c in CAM].index('noiva')]
    carimba(n,'sobh',106,62); carimba(n,'sobh2',118,62); carimba(n,'perto',106,67); carimba(n,'longe',118,67)
    carimba(f,'sobf',177,60,1); carimba(f,'sobf2',166,60,1); carimba(f,'pertof',176,66,1); carimba(f,'longef',165,66,1)
def junta(L,sem=()):
    r=L[0].copy()
    for (n,_),c in list(zip(CAM,L))[1:]:
        if n not in sem: r=np.where(c>=0,c,r)
    return r
NO=[57,25,12,21]
if __name__=="__main__":
    import motor
    P.update(anil='#4d80ad',anil2='#86b0d4')                 # o azul do pai, no tom em que cobre os quadros
    CAM.append(('só no azul: braço solto',braco_azul)); L=camadas(); rostos(L); d,m=[L[[c[0] for c in CAM].index(k)] for k in('pista: dedos sujos de tinta','mão de Inês')]; d[:]=-1; motor.carimbo(d,SUJO,126,136,dict(t='te',T='te2')); d[m<0]=-1; extra=L.pop(); CAM.pop(); n=[c[0] for c in CAM]; i=n.index('mão de Inês')
    motor.exporta('casamento',1916,n,L,('pincel','pista: azul na lapela dele','pista: dedos sujos de tinta','pista: tinta no vestido'),NO,.5,(50,27),3,trocas={n[i]:extra})
