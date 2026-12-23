"""Estudo de resolução: O Casamento, 1916. Uma cena só, em 1152x648, reduzida por voto de maioria."""
import subprocess, math, random, numpy as np
from PIL import Image
W,H=1152,648
P=dict(preto="#1d0f22",ameixa="#34142f",vinho="#57213f",uva="#7a3a5c",ferr="#9c4a38",terra="#c4683f",lar="#e88550",pes="#ffab6e",am="#ffd05c",luz="#ffe9a8",cr="#fff6e0",
 cr2="#f3dcc0",cr3="#d9b3a0",cr4="#ac7f86",p1="#f6c49a",p2="#e39c70",p3="#b8684e",ros="#e0785c",te="#4fcdbf",te2="#2f9a98",tp="#1e6470",tpp="#153f50",verd="#7fae6a")
def poly(pts,c): return f'<path d="{pts}" fill="{P[c]}"/>'
def el(x,y,rx,ry,c,t=''): return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{P[c]}" {t}/>'
def re(x,y,w,h,c): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{P[c]}"/>'
def ln(d,c,w): return f'<path d="{d}" fill="none" stroke="{P[c]}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def rosto(cx,cy,vira,homem):
    """vira: +1 olha para a direita"""
    s=[]; v=vira; X=lambda a: cx+v*a
    # pescoço
    s.append(re(cx-24,cy+44,48,54,'p3'))
    # cabeça
    s.append(poly(f'M{X(-50)} {cy-40} Q{X(-54)} {cy+20} {X(-34)} {cy+50} Q{X(-6)} {cy+82} {X(16)} {cy+76} Q{X(44)} {cy+58} {X(50)} {cy+14} L{X(52)} {cy-40} Q{cx} {cy-90} {X(-50)} {cy-40}Z','p1'))
    # sombra do lado de fora
    s.append(poly(f'M{X(-52)} {cy-40} Q{X(-54)} {cy+20} {X(-34)} {cy+50} Q{X(-6)} {cy+82} {X(14)} {cy+76} Q{X(-16)} {cy+56} {X(-24)} {cy+16} L{X(-30)} {cy-40}Z','p2'))
    s.append(el(X(-52),cy+8,9,15,'p2')); s.append(el(X(-52),cy+9,4,8,'p3'))
    # bochechas
    s.append(el(X(-12),cy+28,11,7,'ros' if not homem else 'p2')); s.append(el(X(40),cy+27,7,7,'ros' if not homem else 'p2'))
    # olhos
    for a,w in((-10,10),(31,8)):
        s.append(el(X(a),cy+2,w,7,'cr')); s.append(el(X(a+3),cy+2,5.5,7.5,'ameixa')); s.append(re(X(a+4)-2,cy-3,4,4,'cr'))
        s.append(ln(f'M{X(a-w-1)} {cy-3} Q{X(a)} {cy-10} {X(a+w)} {cy-4}','ameixa',4.5))
        s.append(ln(f'M{X(a-w-1)} {cy-20} Q{X(a)} {cy-(26 if homem else 29)} {X(a+w)} {cy-20}','ameixa' if homem else 'vinho',7 if homem else 4.5))
    # nariz
    s.append(ln(f'M{X(14)} {cy-2} L{X(20)} {cy+22} L{X(11)} {cy+25}','p3',4.5))
    if homem:
        s.append(poly(f'M{X(-14)} {cy+44} Q{X(4)} {cy+26} {X(14)} {cy+33} Q{X(26)} {cy+26} {X(40)} {cy+43} Q{X(24)} {cy+44} {X(14)} {cy+41} Q{X(0)} {cy+48} {X(-14)} {cy+44}Z','ameixa'))
        s.append(ln(f'M{X(4)} {cy+52} L{X(24)} {cy+51}','p3',5))
    else:
        s.append(poly(f'M{X(-3)} {cy+43} Q{X(8)} {cy+37} {X(14)} {cy+40} Q{X(20)} {cy+37} {X(29)} {cy+42} Q{X(14)} {cy+56} {X(-3)} {cy+43}Z','ferr'))
        s.append(ln(f'M{X(-3)} {cy+43} L{X(29)} {cy+42}','vinho',3))
    return s
def cena(falsa=False):
    R=random.Random(4); s=[]
    # vitral
    cx,cy=576,190
    s.append(el(cx,cy,262,262,'ferr')); s.append(el(cx,cy,246,246,'terra'))
    for k in range(12):
        a0,a1=math.radians(k*30+2.4),math.radians(k*30+27.6)
        for r0,r1,cs in((150,236,('am','pes','luz','te','pes','am')),(62,140,('luz','cr','luz','cr','luz','am'))):
            q=[(cx+r*math.cos(a),cy+r*math.sin(a)) for r,a in((r0,a0),(r1,a0),(r1,(a0+a1)/2),(r1,a1),(r0,a1))]
            s.append('<polygon points="%s" fill="%s"/>'%(' '.join(f'{x:.0f},{y:.0f}' for x,y in q),P[cs[k%6]]))
    s.append(el(cx,cy,50,50,'cr'))
    # colunas
    for x in(60,980):
        s+= [re(x,0,112,648,'terra'),re(x+8,0,22,648,'lar'),re(x+84,0,28,648,'ferr'),re(x+52,0,8,648,'ferr'),re(x-14,70,140,20,'lar'),re(x-14,90,140,10,'ferr')]
    # convidados
    conv=[(-10,410,'tp','tpp','p3','ameixa',0),(118,384,'uva','vinho','p2','ferr',1),(226,424,'ferr','vinho','p2','ameixa',0),(930,420,'te2','tp','p3','vinho',1),(1040,386,'vinho','ameixa','p2','ameixa',0),(1150,416,'tp','tpp','p2','ferr',1)]
    for x,y,c,c2,pe,cab,ch in conv:
        s.append(poly(f'M{x-76} 660 Q{x-76} {y+72} {x-22} {y+58} L{x+22} {y+58} Q{x+76} {y+72} {x+76} 660Z',c))
        s.append(poly(f'M{x-76} 660 Q{x-76} {y+72} {x-22} {y+58} L{x-6} {y+58} Q{x-44} {y+90} {x-36} 660Z' if x<576 else f'M{x+76} 660 Q{x+76} {y+72} {x+22} {y+58} L{x+6} {y+58} Q{x+44} {y+90} {x+36} 660Z',c2))
        s+= [re(x-13,y+30,26,34,'p3'),el(x,y,33,42,pe)]
        s.append(poly(f'M{x-37} {y+4} Q{x-44} {y-52} {x} {y-52} Q{x+44} {y-52} {x+37} {y+4} Q{x+26} {y-20} {x} {y-22} Q{x-26} {y-20} {x-37} {y+4}Z',cab))
        v=1 if x<576 else -1
        s+= [re(x+v*6-3,y-3,6,8,'ameixa'),re(x+v*22-3,y-3,6,8,'ameixa'),re(x+v*13-7,y+20,14,4,'ferr')]
        if ch: s+= [el(x,y-28,56,12,'cr2' if x<576 else 'am'),el(x,y-42,34,20,'cr2' if x<576 else 'am'),re(x-34,y-40,68,8,'uva')]
    s+= [re(0,590,330,16,'vinho'),re(0,606,330,42,'ameixa'),re(880,590,272,16,'vinho'),re(880,606,272,42,'ameixa')]
    # arco de flores
    for k in range(0,181,2):
        a=math.radians(k); r=330+R.uniform(-16,16); x=576+r*1.12*math.cos(a); y=372-r*1.02*math.sin(a)
        s.append(el(x,y,R.uniform(15,26),R.uniform(10,16),R.choice(['tpp','tp','tp','te2']),f'transform="rotate({R.uniform(0,180):.0f} {x:.0f} {y:.0f})"'))
    for y in range(372,660,9):
        for x0 in(208,944):
            x=x0+R.uniform(-15,15); s.append(el(x,y,R.uniform(14,24),R.uniform(9,14),R.choice(['tpp','tp','tp','te2']),f'transform="rotate({R.uniform(0,180):.0f} {x:.0f} {y})"'))
    fl=[(576+370*math.cos(math.radians(k)),372-337*math.sin(math.radians(k))) for k in range(6,180,14)]+[(206,440),(212,530),(946,450),(940,540),(206,610),(948,622)]
    for i,(x,y) in enumerate(fl):
        c,m=(('cr','am'),('pes','cr'),('am','terra'))[i%3]
        for j in range(5):
            a=j*1.257+i; s.append(el(x+11*math.cos(a),y+11*math.sin(a),8.5,8.5,c))
        s.append(el(x,y,6,6,m))
    # véu atrás da noiva
    s.append(poly('M628 210 Q700 130 778 214 Q828 330 838 470 Q846 580 880 660 L560 660 Q600 470 606 380 Q606 270 628 210Z','cr3'))
    s.append(poly('M720 170 Q766 176 782 226 Q824 330 832 470 Q840 580 872 660 L800 660 Q790 420 760 300Z','cr2'))
    # ---- noivo
    s.append(poly('M298 660 Q296 432 330 398 Q370 376 414 366 L494 366 Q548 378 574 404 Q600 440 600 660Z','ameixa'))
    s.append(poly('M298 660 Q296 432 330 398 L350 390 Q338 470 346 660Z','preto'))
    s.append(poly('M560 398 Q600 430 600 660 L586 660 Q584 460 560 398Z','uva'))       # luz do vitral
    s.append(poly('M414 366 L494 366 L470 560 L452 580Z','cr')); s.append(poly('M414 366 L436 366 L456 560 L452 580Z','cr3'))
    s.append(poly('M420 520 L452 470 L486 520 L480 660 L426 660Z','uva')); s.append(poly('M420 520 L452 470 L456 660 L426 660Z','vinho'))
    s+= [el(456,540,4.5,4.5,'am'),el(456,576,4.5,4.5,'am'),el(456,612,4.5,4.5,'am')]
    s.append(poly('M412 362 L392 382 L388 470 L446 560 L428 440Z','vinho')); s.append(poly('M496 362 L518 382 L520 470 L464 560 L482 440Z','vinho'))
    s.append(poly('M456 388 L428 372 L428 404Z','ameixa')); s.append(poly('M456 388 L484 372 L484 404Z','ameixa')); s.append(re(450,381,12,14,'vinho'))
    for dx,dy in((0,-9),(9,0),(0,9),(-9,0)): s.append(el(398+dx,436+dy,7,7,'cr'))
    s+= [el(398,436,5,5,'am'),ln('M398 448 L404 470','te2',5)]
    s+=rosto(452,274,1,True)
    s.append(poly('M400 268 Q396 226 408 214 L500 214 Q508 230 504 256 Q496 236 486 232 L424 232 Q414 246 410 280Z','ameixa'))
    s.append(poly('M396 214 L402 104 Q452 90 504 104 L510 214Z','ameixa')); s.append(poly('M396 214 L402 104 L424 99 L422 214Z','preto')); s.append(poly('M490 101 L504 104 L510 214 L496 214Z','uva'))
    s.append(re(398,186,112,20,'tp')); s.append(re(492,186,18,20,'te2')); s.append(el(453,216,84,11,'ameixa')); s.append(ln('M470 212 L530 214','uva',5))
    # ---- noiva
    s.append(poly('M572 660 Q600 560 634 500 Q606 440 622 404 Q640 384 680 374 L728 374 Q768 384 786 408 Q798 450 772 500 Q806 570 826 660Z','cr'))
    s.append(poly('M572 660 Q600 560 634 500 Q606 440 622 404 L640 392 Q640 450 664 500 Q630 580 626 660Z','cr2'))
    s.append(poly('M700 660 Q712 580 706 512 L716 512 Q738 590 740 660Z','cr2')); s.append(poly('M770 660 Q758 570 740 512 L752 512 Q790 580 800 660Z','cr3')); s.append(poly('M650 660 Q664 580 680 512 L688 512 Q678 590 672 660Z','cr3'))
    # gola e renda
    s.append(poly('M676 340 L732 340 L744 384 Q704 402 664 384Z','cr')); s.append(re(676,346,56,6,'cr3'))
    for x in range(650,762,16): s.append(el(x,408+6*math.sin((x-650)/112*3.14),6,6,'cr3'))
    s.append(poly('M636 494 Q704 514 772 494 L774 512 Q704 532 634 512Z','am')); s.append(poly('M636 494 Q660 502 676 504 L676 522 Q650 520 634 512Z','lar'))
    s.append(el(704,364,8,9,'te')); s.append(re(701,360,4,4,'cr'))
    # cabelo de trás e rosto
    s.append(el(706,254,70,68,'ferr'))
    s+=rosto(704,270,-1,False)
    s.append(poly('M648 270 Q640 194 704 188 Q772 190 768 290 Q764 318 752 322 Q760 270 744 246 Q716 240 690 218 Q672 240 656 246Z','ferr'))
    s.append(poly('M656 236 Q664 200 704 194 Q690 206 686 216 Q672 234 656 240Z','terra')); s.append(ln('M724 202 Q752 214 758 258','terra',5))
    # véu e coroa de flores
    s.append(poly('M700 176 Q776 176 790 262 Q806 360 812 420 Q790 330 768 290 Q768 210 700 192Z','cr'))
    for i in range(8):
        a=math.radians(200+i*20); x=704+66*math.cos(a); y=250+66*math.sin(a)
        s+= [el(x,y,11,9,('cr','cr2')[i%2]),el(x,y,4.5,4.5,('am','lar')[i%2])]
    # braço esquerdo (dela para ele): mãos dadas
    s.append(poly('M600 480 Q606 600 566 612 L446 622 L442 574 L540 556 Q560 540 562 470Z','preto')); s.append(poly('M600 480 Q602 580 560 592 L446 604 L442 574 L540 556 Q560 540 562 470Z','vinho'))
    s+= [re(430,572,16,50,'cr'),el(412,598,24,22,'p2'),poly('M424 580 Q396 574 388 594 Q388 606 402 606 L426 600Z','p1'),ln('M394 612 L414 612','p3',4)]
    s.append(poly('M622 408 Q596 440 594 500 Q590 536 560 548 L566 572 Q622 566 636 508Z','cr2')); s.append(poly('M622 408 Q606 440 606 500 Q602 540 566 556 L566 572 Q622 566 636 508Z','cr'))
    s.append(re(552,544,14,30,'am'))
    s.append(el(532,556,24,17,'p2')); s.append(poly('M556 548 Q530 540 514 556 Q510 572 530 574 L556 572Z','p1')); s.append(ln('M520 560 L540 560 M522 567 L540 567','p3',3)); s.append(el(530,552,4,4,'am'))
    # braço direito
    if falsa:
        s.append(poly('M786 408 Q826 450 822 520 Q818 560 790 580 L770 560 Q788 530 780 486Z','cr')); s.append(poly('M810 440 Q826 470 822 520 Q818 560 790 580 L782 572 Q808 540 810 440Z','cr3'))
        s.append(el(776,578,17,20,'p1')); s.append(ln('M768 580 L768 594 M776 582 L776 597','p3',3))
    else:
        s.append(poly('M784 406 Q836 436 852 494 Q884 466 878 408 L848 402 Q846 430 836 440 Q820 416 790 400Z','cr'))
        s.append(poly('M768 440 Q806 520 850 508 Q884 480 882 420 L866 406 Q864 470 838 484 Q808 476 782 420Z','cr3'))
        s.append(re(844,392,38,16,'am'))
        # pincel
        s.append(ln('M861 424 L866 236','ameixa',14)); s.append(ln('M864 420 L869 240','uva',4))
        s.append(poly('M852 240 L882 240 L884 204 L850 204Z','cr3')); s.append(poly('M870 240 L882 240 L884 204 L870 204Z','cr'))
        s.append(poly('M848 206 L886 206 Q898 164 868 118 Q838 164 848 206Z','te')); s.append(poly('M848 206 L862 206 Q856 160 868 118 Q838 164 848 206Z','te2')); s.append(re(876,164,6,14,'cr'))
        s.append(poly('M846 394 Q838 366 852 354 L880 352 Q894 362 884 394Z','p1')); s.append(poly('M846 394 Q838 366 852 354 L860 353 Q852 372 858 394Z','p2')); s.append(ln('M862 362 L886 362 M862 372 L887 372 M862 382 L885 382','p3',3))
        for x,y,a,b in((690,586,9,7),(706,602,5,4),(742,560,6,5),(664,556,4.5,4.5),(752,452,5,4)): s.append(el(x,y,a,b,'te'))
        s.append(re(688,590,5,20,'te'))
    return s
def rgb(h): return tuple(int(h[i:i+2],16) for i in(1,3,5))
def render(falsa):
    n='f' if falsa else 'v'
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" shape-rendering="crispEdges">'+''.join(cena(falsa))+'</svg>'
    open(f'{n}.html','w').write('<body style="margin:0;background:transparent">'+svg)
    subprocess.run(['google-chrome','--headless','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1','--default-background-color=00000000',f'--window-size={W},{H}',f'--screenshot={n}.png',f'file:///tmp/arte/{n}.html'],check=True,capture_output=True)
    im=np.array(Image.open(f'{n}.png').convert('RGBA'))[:H,:W]
    cols=np.array([rgb(c) for c in P.values()]); 
    d=((im[...,None,:3].astype(np.int32)-cols)**2).sum(-1).argmin(-1); d[im[...,3]<128]=-1
    return d
NOM=list(P); BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
def reduzir(idx,f):
    h,w=H//f,W//f
    b=idx.reshape(h,f,w,f).swapaxes(1,2).reshape(h,w,f*f)
    cont=np.stack([(b==k).sum(-1) for k in range(-1,len(P))],-1); r=cont.argmax(-1)-1
    y,x=np.mgrid[0:h,0:w]; X=(x+.5)*f; Y=(y+.5)*f
    g=np.clip(1-np.hypot((X-576)*.8,Y-190)/620,0,1)*3.2+.2     # brilho do vitral na parede, em pontilhado
    ramp=[NOM.index(k) for k in('vinho','ferr','terra','lar','pes')]
    t=BAY[y%4,x%4] if f<12 else .5
    q=np.clip(np.floor(g+t).astype(int),0,4)
    return np.where(r<0,np.array(ramp)[q],r)
COR=np.array([rgb(c) for c in P.values()],np.uint8)
AZ=np.array([rgb(c) for c in("#0a1524","#12263b","#1c3a58","#2f5a82","#4d80ad","#86b0d4","#b9d6ec","#e6f2fb")],np.uint8)
lum=COR@np.array([.3,.59,.11]); AZI=AZ[np.searchsorted([32,58,92,125,160,195,228],lum)]
if __name__=='__main__':
    v,f=render(0),render(1)
    for nome,k in(('A',12),('B',4),('C',2)):
        for q,i in(('v',v),('f',f)):
            r=reduzir(i,k); Image.fromarray((COR if q=='v' else AZI)[r]).save(f'{nome}_{q}.png')
    Image.open('C_v.png').resize((1152,648),0).save('ver_C.png')
    Image.open('B_v.png').resize((1152,648),0).save('ver_B.png')
