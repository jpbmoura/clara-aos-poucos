import subprocess, math, random, numpy as np
from PIL import Image
import cena
from cena import P,W,H,el,re,ln,poly,rgb,BAY
P.update(fita="#e5322d",fita2="#a81c2a",grama="#7fae6a",gr2="#5c8f5e",gr3="#3f7057",gr4="#2b5350",ceu1="#8fd0c0",ceu2="#cfe3b4",cin="#a89a94",cin2="#7c6a72")
def laco(x,y,k=1,rot=0):
    g=''.join([poly('M0 0 Q-10 -22 -34 -18 Q-40 0 -32 16 Q-12 16 0 0Z','fita'),poly('M0 0 Q10 -22 34 -18 Q40 0 32 16 Q12 16 0 0Z','fita'),poly('M0 0 Q-14 2 -32 16 Q-12 16 0 0Z','fita2'),poly('M0 0 Q14 2 32 16 Q12 16 0 0Z','fita2'),el(0,0,8,9,'fita2')])
    return f'<g transform="translate({x} {y}) rotate({rot}) scale({k})">{g}</g>'
def quintal():
    R=random.Random(7); s=[]
    # sol e colinas
    s+= [el(330,250,86,86,'luz'),el(330,250,66,66,'cr')]
    s.append(poly('M0 330 Q200 250 420 320 Q640 270 860 330 Q1010 290 1152 320 L1152 660 L0 660Z','gr2'))
    # casa ao longe
    s+= [re(520,236,190,120,'cr2'),re(520,236,40,120,'cr3'),poly('M500 240 L560 176 L700 176 L734 240Z','ferr'),poly('M500 240 L560 176 L580 176 L530 240Z','vinho'),re(650,150,24,40,'terra'),re(590,270,30,34,'am'),re(650,270,30,34,'am'),re(603,270,4,34,'ferr'),re(663,270,4,34,'ferr'),re(544,290,28,66,'uva')]
    # cerca
    for x in range(-10,1160,44): s+= [re(x,330,20,86,'cr2'),re(x,330,6,86,'cr3'),f'<polygon points="{x},330 {x+10},316 {x+20},330" fill="{P["cr2"]}"/>']
    s+= [re(0,350,1152,10,'cr3'),re(0,388,1152,10,'cr3')]
    # gramado
    s.append(poly('M0 420 Q300 392 620 412 Q900 396 1152 418 L1152 660 L0 660Z','grama'))
    s.append(poly('M560 660 Q600 560 900 560 Q1100 560 1152 520 L1152 660Z','gr2')); s.append(poly('M620 616 Q760 590 900 600 Q960 620 880 640 Q720 650 620 616Z','gr3'))
    for i in range(170):
        x,y=R.uniform(0,1152),R.uniform(425,645); h=R.uniform(8,16); s.append(ln(f'M{x:.0f} {y:.0f} L{x+R.uniform(-4,4):.0f} {y-h:.0f}',R.choice(['gr2','gr3','ceu2']) if x<700 else 'gr3',4))
    for i in range(22):
        x,y=R.uniform(10,560),R.uniform(440,640); c=R.choice(['cr','am','pes']); s+= [el(x-5,y,4.5,4.5,c),el(x+5,y,4.5,4.5,c),el(x,y-5,4.5,4.5,c),el(x,y+5,4.5,4.5,c)]
    # árvore
    s.append(poly('M1010 660 Q1050 520 1030 330 Q1020 200 1040 60 L1152 40 L1152 660Z','vinho')); s.append(poly('M1010 660 Q1050 520 1030 330 Q1020 200 1040 60 L1062 60 Q1046 220 1060 340 Q1070 520 1040 660Z','ferr'))
    s.append(poly('M1060 130 Q880 80 640 92 L640 112 Q880 112 1050 190Z','vinho')); s.append(poly('M1060 130 Q880 80 640 92 L640 98 Q880 92 1056 146Z','ferr'))
    for i in range(210):
        t=R.random(); x=560+t*620; y=R.gauss(40,34)+(16 if x>1000 else 0); s.append(el(x,y,R.uniform(20,34),R.uniform(12,20),R.choice(['gr4','gr4','gr3','gr2']) if y>26 else R.choice(['gr4','tpp','gr3']),f'transform="rotate({R.uniform(0,180):.0f} {x:.0f} {y:.0f})"'))
    for i in range(26):
        x=R.uniform(560,1000); y=R.uniform(62,92); s.append(el(x,y,14,8,'grama',f'transform="rotate({R.uniform(0,180):.0f} {x:.0f} {y:.0f})"'))
    # ---- Clara no balanço
    X=850
    s+= [ln(f'M{X-92} 100 L{X-86} 470','cr3',7),ln(f'M{X+92} 100 L{X+86} 470','cr3',7)]
    s+= [re(X-108,464,216,16,'terra'),re(X-108,474,216,8,'vinho')]
    # pernas
    for d in(-1,1):
        s+= [re(X+d*34-15,470,30,96,'p1'),re(X+d*34-15,470,10,96,'p2'),re(X+d*34-17,532,34,40,'cr'),re(X+d*34-17,532,10,40,'cr3'),el(X+d*36,582,24,14,'ameixa'),re(X+d*34-17,566,34,12,'ameixa')]
    # vestido
    s.append(poly(f'M{X-52} 330 Q{X-58} 400 {X-88} 500 Q{X} 526 {X+88} 500 Q{X+58} 400 {X+52} 330Z','te')); s.append(poly(f'M{X+52} 330 Q{X+58} 400 {X+88} 500 Q{X+56} 512 {X+30} 514 Q{X+36} 420 {X+28} 330Z','te2'))
    s.append(poly(f'M{X-30} 414 Q{X-40} 470 {X-44} 510 L{X-34} 512 Q{X-24} 460 {X-20} 414Z','te2')); s.append(poly(f'M{X-88} 492 Q{X} 518 {X+88} 492 L{X+90} 502 Q{X} 528 {X-90} 502Z','cr'))
    s.append(poly(f'M{X-54} 398 Q{X} 412 {X+54} 398 L{X+56} 412 Q{X} 426 {X-56} 412Z','cr'))
    # braços segurando a corda
    for d in(-1,1):
        s.append(poly(f'M{X+d*44} 326 Q{X+d*76} 330 {X+d*84} 366 L{X+d*58} 376Z','te' if d<0 else 'te2'))
        s.append(ln(f'M{X+d*70} 362 Q{X+d*98} 372 {X+d*92} 318','p1' if d<0 else 'p2',17)); s.append(el(X+d*91,308,14,16,'p1' if d<0 else 'p2')); s.append(ln(f'M{X+d*84} 304 L{X+d*98} 304 M{X+d*84} 312 L{X+d*98} 312','p3',3))
    s+= [poly(f'M{X-38} 318 Q{X} 350 {X+38} 318 L{X+30} 306 L{X-30} 306Z','cr'),re(X-15,284,30,32,'p3')]
    # cabeça erguida, cantando
    cy=228
    s.append(poly(f'M{X-72} {cy-6} Q{X-86} {cy+66} {X-66} {cy+92} L{X-40} {cy+78} L{X+40} {cy+78} L{X+66} {cy+92} Q{X+86} {cy+66} {X+72} {cy-6}Z','ferr'))
    s.append(poly(f'M{X-60} {cy-20} Q{X-64} {cy+36} {X-34} {cy+58} Q{X} {cy+76} {X+34} {cy+58} Q{X+64} {cy+36} {X+60} {cy-20} Q{X} {cy-70} {X-60} {cy-20}Z','p1'))
    s.append(poly(f'M{X+60} {cy-20} Q{X+64} {cy+36} {X+34} {cy+58} Q{X+16} {cy+68} {X+4} {cy+69} Q{X+44} {cy+40} {X+42} {cy-30}Z','p2'))
    s.append(poly(f'M{X-74} {cy+20} Q{X-86} {cy-70} {X} {cy-78} Q{X+86} {cy-70} {X+74} {cy+20} Q{X+62} {cy-6} {X+54} {cy-26} L{X-54} {cy-26} Q{X-62} {cy-6} {X-74} {cy+20}Z','ferr'))
    s.append(poly(f'M{X-60} {cy-26} Q{X-50} {cy-66} {X} {cy-70} Q{X-34} {cy-54} {X-38} {cy-26}Z','terra'))
    for d in(-1,1):
        s.append(ln(f'M{X+d*28-12} {cy-2} Q{X+d*28} {cy-14} {X+d*28+12} {cy-2}','ameixa',5)); s.append(ln(f'M{X+d*28-11} {cy-18} Q{X+d*28} {cy-24} {X+d*28+11} {cy-18}','vinho',4)); s.append(el(X+d*38,cy+18,10,7,'ros'))
    s.append(ln(f'M{X-3} {cy+12} L{X+4} {cy+12}','p3',5)); s.append(el(X,cy+36,12,13,'vinho')); s.append(el(X,cy+43,8,5,'ros')); s.append(re(X-7,cy+25,14,4,'cr'))
    s.append(laco(X+42,cy-68,1.0,14))
    # ---- Helena, 4 anos, de costas na grama
    x,y=330,430
    s.append(poly(f'M{x-120} 610 Q{x} 650 {x+120} 606 L{x+110} 630 Q{x} 664 {x-112} 632Z','gr3'))
    s.append(poly(f'M{x-44} {y+62} Q{x-60} {y+110} {x-108} {y+180} Q{x} {y+216} {x+104} {y+176} Q{x+62} {y+110} {x+44} {y+62}Z','lar')); s.append(poly(f'M{x-44} {y+62} Q{x-60} {y+110} {x-108} {y+180} Q{x-70} {y+196} {x-34} {y+200} Q{x-34} {y+120} {x-22} {y+62}Z','terra'))
    s+= [re(x-50,y+112,100,12,'cr'),ln(f'M{x} {y+124} L{x-20} {y+160} M{x} {y+124} L{x+22} {y+156}','cr',9),el(x-12,y+116,14,10,'cr'),el(x+12,y+116,14,10,'cr')]
    s.append(ln(f'M{x+46} {y+84} Q{x+76} {y+120} {x+88} {y+164}','p1',18)); s.append(ln(f'M{x-46} {y+84} Q{x-76} {y+120} {x-90} {y+168}','p2',18))
    s+= [el(x+118,y+190,24,13,'ameixa'),re(x-14,y+44,30,26,'p3')]
    s.append(el(x+40,y+14,30,34,'p1')); s.append(el(x+66,y+20,6,6,'p1')); s.append(el(x+48,y+26,9,6,'ros')); s.append(ln(f'M{x+56} {y+2} L{x+56} {y+10}','ameixa',5))
    s.append(poly(f'M{x-58} {y+42} Q{x-76} {y-58} {x+4} {y-60} Q{x+56} {y-58} {x+62} {y-10} Q{x+44} {y-14} {x+36} {y+2} Q{x+34} {y+30} {x+26} {y+48} Q{x-20} {y+62} {x-58} {y+42}Z','ameixa')); s.append(poly(f'M{x+4} {y-54} Q{x+40} {y-52} {x+54} {y-22} Q{x+30} {y-34} {x+4} {y-54}Z','uva'))
    s.append(poly(f'M{x-50} {y+36} Q{x-62} {y-30} {x-30} {y-48} Q{x-44} {y-10} {x-34} {y+44}Z','preto'))
    return s
def atelie():
    s=[]
    # assoalho
    s.append(re(0,500,1152,148,'ferr'))
    for y in(500,532,574): s.append(re(0,y,1152,5,'vinho'))
    for x,y,h in((90,505,27),(400,505,27),(980,505,27),(250,537,37),(760,537,37),(1080,537,37),(60,579,70),(560,579,70),(940,579,70)): s.append(re(x,y,5,h,'vinho'))
    s.append(re(0,476,1152,24,'uva')); s.append(re(0,494,1152,6,'vinho'))
    # janela
    s+= [re(46,60,220,316,'cr3'),re(60,74,192,288,'ceu1'),poly('M60 230 Q130 200 252 236 L252 362 L60 362Z','te2'),poly('M60 290 Q150 260 252 300 L252 362 L60 362Z','tp'),el(196,130,26,26,'cr'),re(150,74,12,288,'cr3'),re(60,206,192,12,'cr3'),re(34,372,244,18,'cr2'),re(34,384,244,8,'cin2')]
    s.append(poly('M20 40 L104 40 Q96 230 62 400 L20 400Z','uva')); s.append(poly('M208 40 L292 40 L292 400 L250 400 Q216 230 208 40Z','uva')); s.append(poly('M20 40 L48 40 Q46 230 34 400 L20 400Z','vinho')); s.append(poly('M268 40 L292 40 L292 400 L276 400 Q270 230 268 40Z','vinho')); s.append(re(10,34,292,12,'ameixa'))
    s.append(poly('M180 500 L470 500 L640 648 L250 648Z','terra'))
    # telas encostadas
    s+= [re(306,360,110,146,'cin2'),re(314,368,94,130,'cr3'),re(350,380,96,126,'ameixa'),re(357,387,82,112,'lar'),el(398,430,20,24,'am')]
    # cavalete e tela: Clara adulta com o bebê, em esboço
    s+= [ln('M590 60 L520 600','ameixa',14),ln('M760 60 L830 600','ameixa',14),re(500,428,350,16,'vinho'),re(500,428,350,6,'ferr')]
    s+= [re(516,66,316,364,'cin2'),re(526,76,296,344,'cr2'),re(526,76,296,10,'cr3')]
    s.append(poly('M566 410 L566 220 Q576 170 640 170 L730 170 Q786 176 790 224 L790 410Z','cr3')); s.append(poly('M584 410 L584 236 Q594 192 646 190 L720 190 Q768 194 772 236 L772 410Z','pes'))
    s.append(poly('M612 420 Q606 300 660 280 L704 280 Q756 300 750 420Z','ceu1')); s.append(poly('M704 280 Q756 300 750 420 L722 420 Q730 320 704 280Z','te2'))
    s+= [re(672,256,22,30,'p2'),el(682,226,38,42,'ferr'),el(682,234,29,33,'p1'),poly('M652 228 Q660 196 684 200 Q708 198 714 228 Q684 214 652 228Z','ferr')]
    s+= [ln('M668 234 Q673 239 678 234 M688 234 Q693 239 698 234','ameixa',4),ln('M678 252 L688 252','ferr',4),laco(706,196,.5,16)]
    s.append(poly('M628 350 Q690 320 734 344 Q742 376 716 388 Q660 396 630 380Z','cr')); s+= [el(722,344,20,19,'p1'),ln('M716 346 L720 346 M728 346 L732 346','ameixa',4),ln('M624 380 Q670 400 730 384','p1',14)]
    for d in('M600 410 L612 340','M760 410 L752 350','M640 176 L650 200','M700 414 L704 396'): s.append(ln(d,'cin2',4))
    # Inês, de costas, no banco
    X=520
    s+= [ln(f'M{X-60} 560 L{X-76} 648','ameixa',14),ln(f'M{X+60} 560 L{X+76} 648','ameixa',14)]
    s.append(poly(f'M{X-130} 648 Q{X-120} 540 {X-66} 490 L{X+66} 490 Q{X+120} 540 {X+130} 648Z','ameixa')); s.append(poly(f'M{X-130} 648 Q{X-120} 540 {X-66} 490 L{X-40} 490 Q{X-84} 550 {X-88} 648Z','uva'))
    s.append(poly(f'M{X-78} 350 Q{X-84} 330 {X-40} 318 L{X+40} 318 Q{X+84} 330 {X+80} 356 Q{X+64} 430 {X+66} 500 L{X-66} 500 Q{X-64} 430 {X-78} 350Z','uva')); s.append(poly(f'M{X+40} 318 Q{X+84} 330 {X+80} 356 Q{X+64} 430 {X+66} 500 L{X+20} 500 Q{X+36} 400 {X+40} 318Z','vinho'))
    s.append(re(X-66,476,132,16,'cr3')); s+= [el(X-14,484,17,12,'cr2'),el(X+14,484,17,12,'cr2'),ln(f'M{X} 490 L{X-14} 540 M{X} 490 L{X+16} 536','cr2',10)]
    # braço que pinta
    s.append(poly(f'M{X+58} 332 Q{X+110} 346 {X+126} 400 L{X+168} 352 L{X+184} 370 Q{X+140} 440 {X+116} 438 Q{X+80} 420 {X+56} 384Z','vinho')); s.append(el(X+180,354,14,14,'p2')); s.append(ln(f'M{X+170} 372 L{X+204} 312','ferr',7)); s.append(ln(f'M{X+202} 316 L{X+208} 304','te',10))
    s.append(poly(f'M{X-74} 344 Q{X-112} 400 {X-104} 452 Q{X-100} 474 {X-76} 470 L{X-62} 410Z','uva'))
    s+= [re(X-18,290,36,34,'p2'),el(X,240,50,56,'cin2'),poly(f'M{X-50} 240 Q{X-48} 184 {X} 184 Q{X-22} 210 {X-26} 284 Q{X-48} 274 {X-50} 240Z','cin'),el(X,196,30,25,'cin'),el(X+8,200,22,18,'cin2'),el(X+48,250,7,13,'p2')]
    s.append(ln(f'M{X-6} 226 Q{X-14} 250 {X-10} 286 M{X+18} 230 Q{X+22} 256 {X+14} 288','ameixa',3))
    # cadeirinha vazia com a fita
    x=970
    s.append(poly('M880 604 Q980 580 1090 604 Q1060 630 960 628 Q900 626 880 604Z','vinho'))
    for a in(x-58,x+48): s+= [re(a,350,14,250,'am' if a<x else 'lar'),el(a+7,346,11,11,'am')]
    for y in(372,408): s+= [re(x-50,y,104,16,'lar'),re(x-50,y,104,5,'am')]
    s+= [poly(f'M{x-66} 484 L{x+66} 484 L{x+78} 512 L{x-78} 512Z','am'),re(x-78,512,156,12,'terra'),re(x-74,520,14,92,'lar'),re(x+60,520,14,92,'terra'),re(x-62,562,124,9,'terra')]
    s.append(poly(f'M{x+40} 380 Q{x+34} 420 {x+46} 446 L{x+58} 440 Q{x+48} 416 {x+52} 380Z','fita')); s.append(poly(f'M{x+58} 378 Q{x+72} 410 {x+68} 456 L{x+82} 446 Q{x+82} 404 {x+68} 376Z','fita2')); s.append(laco(x+54,372,1.0,6))
    # retrato com tarja
    s+= [re(912,120,116,140,'am'),re(920,128,100,124,'terra'),re(926,134,88,112,'cr2'),el(970,186,28,30,'ferr'),el(970,192,20,23,'p1'),poly('M936 246 Q940 218 970 216 Q1000 218 1004 246Z','te'),ln('M961 192 L964 192 M976 192 L979 192','ameixa',4),laco(988,164,.4,14),poly('M986 134 L1014 134 L1014 162Z','preto'),poly('M1000 120 L1028 120 L1028 148Z','preto')]
    return s
def indices(nome,s):
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" shape-rendering="crispEdges">'+''.join(s)+'</svg>'
    open(f'{nome}.html','w').write('<body style="margin:0;background:transparent">'+svg)
    subprocess.run(['google-chrome','--headless','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1','--default-background-color=00000000',f'--window-size={W},{H}',f'--screenshot={nome}.png',f'file:///tmp/arte/{nome}.html'],check=True,capture_output=True)
    im=np.array(Image.open(f'{nome}.png').convert('RGBA'))[:H,:W]; cols=np.array([rgb(c) for c in P.values()])
    d=((im[...,None,:3].astype(np.int32)-cols)**2).sum(-1).argmin(-1); d[im[...,3]<128]=-1
    b=d.reshape(162,4,288,4).swapaxes(1,2).reshape(162,288,16)
    r=np.stack([(b==k).sum(-1) for k in range(-1,len(P))],-1).argmax(-1)-1
    y,x=np.mgrid[0:162,0:288]; X=(x+.5)*4;Y=(y+.5)*4; N=list(P)
    if nome=='casamento': g=np.clip(1-np.hypot((X-576)*.8,Y-190)/620,0,1)*3.2+.2; ramp=['vinho','ferr','terra','lar','pes']
    elif nome=='quintal': g=np.clip(1-np.hypot((X-330)*.7,(Y-250)*1.1)/640,0,1)*4.6-.4; ramp=['ceu1','ceu1','ceu2','luz','am']
    else: g=np.clip(1-np.hypot((X-160)*.7,Y-220)/760,0,1)*3.4+.1; ramp=['ameixa','vinho','uva','ros','pes']
    q=np.clip(np.floor(g+BAY[y%4,x%4]).astype(int),0,4)
    return np.where(r<0,np.array([N.index(k) for k in ramp])[q],r)
if __name__=='__main__':
    C=np.array([rgb(c) for c in P.values()],np.uint8)
    for n,s in(('casamento',cena.cena()),('quintal',quintal()),('atelie',atelie())):
        i=indices(n,s); np.save(n,i); Image.fromarray(C[i]).resize((1152,648),0).save(f'p_{n}.png')
