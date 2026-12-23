"""4. O Batizado, 1922: uma cena só em duas telas vizinhas (0-1152 e 1152-2304)."""
from motor import *
def g(x,y,s,kx=1,ky=None): return f'<g transform="translate({x} {y}) scale({kx} {ky or abs(kx)})">'+''.join(s)+'</g>'
CHAO,K=612,1.02                                                     # linha dos pés e escala dos adultos
# ---------- igreja
def coluna(x):
    s=[re(x-30,96,60,404,'cr2'),re(x-30,96,12,404,'cr'),re(x+14,96,16,404,'cr3'),re(x-12,96,4,404,'cr3'),re(x+2,96,4,404,'cr3')]
    s+= [re(x-44,72,88,24,'cr2'),re(x-44,72,88,5,'cr'),re(x-44,90,88,6,'cr3'),re(x-36,96,72,8,'am'),re(x-36,104,72,4,'palha2')]
    for i in range(4): u=x-27+i*18; s+= [poly(f'M{u-9} 134 Q{u-11} 114 {u} 108 Q{u+11} 114 {u+9} 134Z',('cr','cr3')[i%2]),ln(f'M{u} 114 L{u} 132',('cr3','cin2')[i%2],3.7)]
    return s+[re(x-34,134,68,5,'am'),re(x-38,470,76,30,'cr2'),re(x-38,470,76,5,'cr'),re(x-44,488,88,16,'cr3'),re(x-44,488,88,4,'cr')]
def arcada():
    s=[]
    for a,b in((-272,300),(300,880),(880,1440),(1440,2020),(2020,2592)):      # arcos entre colunas
        m=(a+b)/2; r=(b-a)/2-20
        for rr,c in((r+16,'cr3'),(r+10,'cr2'),(r-8,'am'),(r-13,'palha2')): s.append(f'<path d="M{m-rr} 96 A{rr} {rr*.34:.0f} 0 0 1 {m+rr} 96" fill="none" stroke="{P[c]}" stroke-width="9"/>')
    for x in(300,880,1440,2020): s+=coluna(x)
    return s
def vitral(x,tema):
    """janela alta com vidros coloridos; tema no meio: pomba ou sol"""
    f=lambda m,c:poly(f'M{x-112+m} 330 L{x-112+m} 150 A{112-m} {112-m} 0 0 1 {x+112-m} 150 L{x+112-m} 330Z',c)
    s=[f(-18,'cr3'),f(-12,'cr'),f(-4,'ferr'),f(4,'am')]
    R=random.Random(x)
    for j in range(8):
        for i in range(5):
            u=x-104+i*42; v=46+j*36; c=R.choice(['luz','pes','te','am','ceu1','luz','lar']); s.append(poly(f'M{u} {v+18} L{u+21} {v} L{u+42} {v+18} L{u+21} {v+36}Z',c)); s.append(poly(f'M{u+8} {v+18} L{u+21} {v+7} L{u+34} {v+18}Z',{'luz':'cr','pes':'am','te':'ceu1','am':'luz','ceu1':'cr','lar':'pes'}[c]))
            s.append(ln(f'M{u} {v+18} L{u+21} {v} L{u+42} {v+18} L{u+21} {v+36} L{u} {v+18}','ferr',3.7))
    # tampa o que sobra fora do arco
    s=[f'<clipPath id="v{x}"><path d="M{x-108} 330 L{x-108} 150 A108 108 0 0 1 {x+108} 150 L{x+108} 330Z"/></clipPath>',*s[:4],f'<g clip-path="url(#v{x})">',*s[4:],'</g>']
    s+= [el(x,160,66,66,'ferr'),el(x,160,61,61,'am'),el(x,160,52,52,'te2' if tema=='pomba' else 'pes')]
    for k in range(12): a=k*math.pi/6; s.append(ln(f'M{x+30*math.cos(a):.0f} {160+30*math.sin(a):.0f} L{x+50*math.cos(a):.0f} {160+50*math.sin(a):.0f}','te' if tema=='pomba' else 'luz',5))
    if tema=='pomba': s+= [poly(f'M{x-6} 166 Q{x-40} 150 {x-44} 128 Q{x-14} 132 {x} 152 Q{x+14} 132 {x+44} 128 Q{x+40} 150 {x+6} 166Z','cr'),poly(f'M{x-12} 154 L{x+12} 154 L{x+7} 184 L{x+16} 200 L{x-16} 200 L{x-7} 184Z','cr'),el(x,150,8,10,'cr'),re(x-3,139,6,5,'lar')]
    else: s+= [el(x,160,28,28,'am'),el(x,160,19,19,'cr')]
    return s+[re(x-128,330,256,14,'cr2'),re(x-128,330,256,4,'cr'),re(x-128,340,256,5,'cin2')]
def nicho(x,cor,cor2):
    """santo de gesso num nicho"""
    s=[poly(f'M{x-62} 330 L{x-62} 176 A62 62 0 0 1 {x+62} 176 L{x+62} 330Z','cr'),poly(f'M{x-52} 330 L{x-52} 178 A52 52 0 0 1 {x+52} 178 L{x+52} 330Z','uva'),poly(f'M{x-52} 330 L{x-52} 178 A52 52 0 0 1 {x+8} 127 Q{x-26} 150 {x-28} 330Z','vinho')]
    s+= [el(x,178,26,26,'am'),el(x,178,20,20,'palha2'),poly(f'M{x-34} 318 Q{x-34} 220 {x-18} 196 L{x+18} 196 Q{x+34} 220 {x+34} 318Z',cor),poly(f'M{x-34} 318 Q{x-34} 220 {x-18} 196 L{x-6} 196 Q{x-18} 230 {x-16} 318Z',cor2),poly(f'M{x-10} 206 L{x+12} 206 L{x+16} 318 L{x-12} 318Z','cr2'),el(x,178,13,16,'p1'),poly(f'M{x-19} 200 Q{x-22} 158 {x} 156 Q{x+22} 158 {x+19} 200 L{x+11} 196 Q{x+14} 172 {x} 168 Q{x-14} 172 {x-11} 196Z',cor),poly(f'M{x-8} 232 L{x} 218 L{x+8} 232 L{x} 244Z','p1')]
    return s+[re(x-72,322,144,16,'cr2'),re(x-72,322,144,5,'cr'),re(x-60,338,120,8,'cr3')]
def lampada(x,y):
    s=[ln(f'M{x} 0 L{x} {y-46}','palha2',4),ln(f'M{x} {y-46} L{x-30} {y} M{x} {y-46} L{x+30} {y}','palha2',3.7),el(x,y+2,34,8,'am'),poly(f'M{x-30} {y+4} Q{x-22} {y+34} {x} {y+38} Q{x+22} {y+34} {x+30} {y+4}Z','palha'),poly(f'M{x+4} {y+4} L{x+30} {y+4} Q{x+22} {y+34} {x} {y+38}Z','palha2'),el(x,y+42,5,6,'am')]
    return s+[el(x,y-14,8,15,'lar'),el(x,y-11,5,10,'am'),el(x,y-8,3,5,'cr')]
def paredes():
    s=vitral(590,'pomba')+vitral(1730,'sol')+nicho(150,'te2','tp')+nicho(1160,'pes','lar')+nicho(2170,'ceu1','te2')+arcada()
    return s+lampada(800,150)+lampada(1300,130)
def azulejos():
    """barrado de azulejos, com flor de quatro pétalas montada de quatro em quatro"""
    s=[re(0,352,2304,148,'cr'),re(0,352,2304,12,'te2'),re(0,352,2304,4,'am'),re(0,484,2304,16,'te2'),re(0,496,2304,8,'tpp')]
    s+= [re(x,358,8,4,'cr') for x in range(6,2304,24)]+[re(x,488,8,4,'cr') for x in range(6,2304,24)]
    for x in range(-20,2304,60):
        for y in(394,454):
            s+= [el(x+30,y,17,5.5,'te2'),el(x+30,y,5.5,17,'te2'),el(x+30,y,6,6,'am')]+[el(x+30+a*13,y+b*13,5,5,'te') for a in(-1,1) for b in(-1,1)]
            s+= [poly(f'M{x-13} {y} L{x} {y-13} L{x+13} {y} L{x} {y+13}Z','ceu1'),poly(f'M{x-6} {y} L{x} {y-6} L{x+6} {y} L{x} {y+6}Z','tp')]
        s.append(poly(f'M{x+21} 424 L{x+30} 415 L{x+39} 424 L{x+30} 433Z','ceu1'))
    s+= [re(x,364,3.7,120,'cr3') for x in range(0,2304,60)]+[re(0,422,2304,3.7,'cr3')]
    for x in(300,880,1440,2020): s+= [re(x-30,352,60,152,'cr2'),re(x-30,352,12,152,'cr'),re(x+14,352,16,152,'cr3'),re(x-12,352,4,120,'cr3'),re(x+2,352,4,120,'cr3'),re(x-38,470,76,30,'cr2'),re(x-38,470,76,5,'cr'),re(x-44,488,88,18,'cr3'),re(x-44,488,88,4,'cr')]
    return s
def altar():
    """mesinha com toalha de renda, livro aberto e jarro"""
    s=[el(150,600,112,10,'vinho'),re(66,430,168,166,'cr2'),re(66,430,20,166,'cr'),re(196,430,38,166,'cr3')]
    s+= [ln(f'M{x} 440 L{x+d} 594','cr3',4.5) for x,d in((104,-4),(128,2),(154,-2),(178,3))]+[re(56,418,188,14,'cr'),re(56,428,188,5,'cr3')]
    for x in range(58,244,16): s+= [el(x+7,438,8,10,'cr'),re(x+5,438,4,4,'cr3')]
    s+= [re(143,490,14,60,'am'),re(126,506,48,14,'am'),re(143,490,4,60,'lar'),re(66,580,168,5,'am')]
    s+= [poly('M118 416 L150 408 L184 416 L184 398 L150 390 L118 398Z','ferr'),poly('M122 410 L150 403 L150 384 L122 391Z','cr'),poly('M150 403 L180 410 L180 391 L150 384Z','cr2')]+[ln(f'M128 {y} L144 {y-4} M156 {y-4} L174 {y}','cin2',3.7) for y in(396,403)]
    return s
def velas():                                                      # pista: duas velas acesas
    s=[]
    for x in(68,232):
        s+= [re(x-14,410,28,8,'am'),re(x-14,414,28,4,'palha2'),re(x-4,392,8,20,'am'),re(x-9,386,18,7,'am'),re(x-6,320,12,66,'cr'),re(x+2,320,4,66,'cr3'),el(x-7,336,3,7,'cr')]
        s+= [el(x,302,10,19,'lar'),el(x,305,7,14,'am'),el(x,309,4,8,'cr')]
    return s
def flores(x,y=600):
    """jarro alto de copos-de-leite"""
    s=[el(x,y,34,7,'vinho')]
    for a,b in((-34,-150),(-14,-176),(12,-166),(34,-144),(-46,-118),(46,-112)): s+= [ln(f'M{x} {y-70} Q{x+a*.3:.0f} {y-110} {x+a} {y+b}','gr3',5)]
    for a,b in((-28,-108),(26,-104),(-8,-126),(12,-96)): s.append(el(x+a,y+b,15,7,'gr2'))
    for a,b in((-34,-150),(-14,-176),(12,-166),(34,-144),(-46,-118),(46,-112)): s+= [poly(f'M{x+a-13} {y+b-12} Q{x+a} {y+b-24} {x+a+13} {y+b-12} Q{x+a+8} {y+b+10} {x+a} {y+b+14} Q{x+a-8} {y+b+10} {x+a-13} {y+b-12}Z','cr'),poly(f'M{x+a+2} {y+b-16} L{x+a+13} {y+b-12} Q{x+a+8} {y+b+10} {x+a} {y+b+14}Z','cr3'),re(x+a-2,y+b-14,4,11,'am')]
    return s+[poly(f'M{x-14} {y-84} L{x+14} {y-84} L{x+10} {y-66} Q{x+34} {y-46} {x+22} {y} L{x-22} {y} Q{x-34} {y-46} {x-10} {y-66}Z','te2'),poly(f'M{x+4} {y-84} L{x+14} {y-84} L{x+10} {y-66} Q{x+34} {y-46} {x+22} {y} L{x+8} {y} Q{x+16} {y-46} {x+4} {y-66}Z','tp'),re(x-24,y-44,46,5,'am'),re(x-16,y-86,32,5,'cr2'),el(x-15,y-28,4,9,'te')]
def bancos():
    """bancos de madeira e duas tias, no fundo da segunda tela"""
    s=[]
    for x,c,c2,cab in((2126,'uva','vinho','vinho'),(2238,'ferr','vinho','cin2')):
        s+= [poly(f'M{x-50} 560 Q{x-52} 382 {x-18} 366 L{x+18} 366 Q{x+52} 382 {x+50} 560Z',c),poly(f'M{x+50} 560 Q{x+52} 382 {x+18} 366 L{x+4} 366 Q{x+30} 400 {x+24} 560Z',c2),re(x-9,346,18,24,'p3'),el(x,322,27,32,'p2'),poly(f'M{x-32} 330 Q{x-36} 276 {x} 276 Q{x+36} 276 {x+32} 330 Q{x+24} 304 {x} 302 Q{x-24} 304 {x-32} 330Z',cab)]
        s+= [re(x-13,318,5,8,'ameixa'),re(x+5,318,5,8,'ameixa'),re(x-7,340,11,4,'ferr'),poly(f'M{x-20} 366 L{x} 384 L{x+20} 366 L{x+24} 376 L{x} 398 L{x-24} 376Z','cr2')]
    s+= [poly('M2214 292 Q2238 262 2264 292 L2278 356 L2264 350 Q2262 304 2238 298 Q2216 304 2212 350 L2200 356Z','ameixa')]        # mantilha
    s+= [re(2084,470,220,16,'terra'),re(2084,470,220,5,'lar'),re(2084,486,220,110,'ferr')]+[re(x,494,40,88,'vinho') for x in range(2108,2304,60)]+[re(x+4,498,36,84,'terra') for x in range(2108,2304,60)]
    return s+[poly('M2070 600 L2070 456 Q2070 440 2086 440 Q2102 440 2102 456 L2102 600Z','terra'),re(2070,450,8,150,'lar'),re(2094,450,8,150,'ferr'),re(2062,594,242,12,'vinho'),el(2086,470,9,9,'cr'),el(2086,470,4,4,'am'),poly('M2086 476 L2076 516 L2086 508 L2096 516Z','cr2')]
# ---------- gente (coordenadas locais: pés em y=0, rosto em y=-450)
def cabeca(c1='p1',c2='p2'):
    """abre o grupo da cabeça (corpo de cinco cabeças); quem chama fecha com '</g>'"""
    return [re(-14,-424,28,40,'p2'),poly('M-14 -404 L14 -410 L14 -384 L4 -384 Q2 -398 -14 -398Z','p3'),'<g transform="translate(0 -403) scale(.76) translate(0 395)">',poly('M-44 -480 Q-48 -424 -26 -406 Q0 -388 26 -406 Q48 -424 44 -480 Q0 -546 -44 -480Z',c1),poly('M44 -480 Q48 -424 26 -406 Q12 -396 2 -395 Q28 -420 28 -486Z',c2),el(-46,-456,7,11,c1),el(46,-456,7,11,'p3')]
def homem(c,c2,hi,cab,cabh,grav,bot='am'):
    s=[el(6,4,80,11,'vinho'),poly('M-48 -230 L-46 -14 L-6 -14 L-1 -172 L6 -172 L14 -14 L54 -14 L48 -230Z',c),poly('M10 -172 L14 -14 L54 -14 L48 -230 L30 -230 L36 -40Z',c2),ln('M-26 -180 L-28 -20',hi,4),el(-32,-6,30,11,'preto'),el(38,-6,30,11,'preto'),ln('M-50 -9 L-34 -12 M20 -9 L36 -12','uva',4)]
    s+= [poly('M-64 -368 Q-30 -392 0 -390 Q30 -392 64 -368 L58 -198 Q0 -186 -58 -198Z',c),poly('M22 -388 Q50 -384 64 -368 L58 -198 L26 -192 Q34 -280 22 -388Z',c2),ln('M0 -300 L2 -170',c2,4),ln('M-52 -350 Q-56 -270 -52 -206',hi,4)]
    s+= [poly('M-20 -392 L20 -392 L2 -292Z','cr'),poly('M4 -392 L20 -392 L2 -292Z','cr3'),poly('M-5 -380 L6 -380 L8 -314 L1 -302 L-6 -314Z',grav),poly('M-22 -394 L-38 -372 L-34 -344 L-24 -340 L0 -286 L-10 -340Z',hi),poly('M22 -394 L38 -372 L34 -344 L24 -340 L2 -286 L12 -340Z',hi),re(26,-330,18,5,'cr'),re(30,-338,8,8,'cr')]
    s+= [el(3,y,4.4,4.4,bot) for y in(-272,-248,-224)]
    return s+cabeca()+[poly('M-47 -462 Q-54 -526 -14 -532 Q40 -540 50 -500 Q52 -480 46 -462 Q40 -484 34 -494 L-22 -496 Q-40 -490 -47 -462Z',cab),poly('M-34 -506 Q-24 -526 14 -526 Q-8 -516 -24 -500Z',cabh),'</g>']
def braco(c,c2,d,mao=(-70,-200)):
    """braço caído do lado d (-1 esquerda, 1 direita)"""
    X=lambda a:-d*a; return [ln(f'M{X(-54)} -352 Q{X(-82)} -290 {X(-74)} -226',c if d<0 else c2,29),ln(f'M{X(-64)} -346 Q{X(-90)} -290 {X(-84)} -230','uva' if c=='ameixa' else c,4) if d<0 else '',re(X(-73)-14,-220,28,6,'cr3'),ln(f'M{X(-73)} -206 L{X(-70)} -196','p2',18),el(X(-70),-190,12,14,'p1' if d<0 else 'p2')]
def padre():
    s=[el(4,4,100,12,'vinho'),poly('M-58 -376 Q0 -404 58 -376 Q84 -200 92 -6 Q0 14 -92 -6 Q-84 -200 -58 -376Z','cr'),poly('M30 -390 L58 -376 Q84 -200 92 -6 Q64 4 40 6 Q50 -200 30 -390Z','cr3'),poly('M-58 -376 Q-84 -200 -92 -6 L-72 0 Q-62 -200 -46 -380Z','cr2')]
    s+= [ln(f'M{a} -170 Q{b} -80 {b} -8','cr3',4) for a,b in((-44,-56),(-20,-24),(20,26))]
    for y in range(-60,-20,14): s+= [el(x,y,5,4,'cr3') for x in range(-76+(y//14%2)*7,84,14)]                      # renda da barra
    s+= [poly('M-34 -392 L-14 -392 L-6 -64 L-34 -60Z','te2'),poly('M34 -392 L14 -392 L8 -64 L36 -60Z','tp')]
    for x in(-24,20): s+= [re(x-2,-150,6,30,'am'),re(x-9,-142,20,6,'am'),re(x-14,-76,28,5,'am'),re(x-14,-66,28,4,'am')]+[re(x+k-14,-60,4,10,'am') for k in(0,9,18,24)]
    s+= [re(-26,-360,8,8,'am'),re(18,-360,8,8,'am'),poly('M-20 -396 L20 -396 L12 -378 L-12 -378Z','ameixa'),re(-6,-396,12,8,'cr')]
    s+= [ln('M-54 -350 Q-88 -290 -62 -244 L-20 -250','cr2',32),ln('M-66 -340 Q-96 -290 -68 -236','cr3',4),re(-34,-268,14,34,'am'),el(-12,-252,15,14,'p1')]                       # mão no peito
    s+=cabeca()+[poly('M-48 -452 Q-56 -500 -36 -508 Q-42 -484 -38 -452Z','cin'),poly('M48 -452 Q56 -500 36 -508 Q42 -484 38 -452Z','cin2'),poly('M-38 -500 Q-30 -530 0 -531 Q30 -530 38 -500 Q0 -518 -38 -500Z','p1'),ln('M-22 -516 Q-10 -524 4 -523','cr',4),'</g>']
    return s
def braco_padre():
    """derrama a água da concha sobre a pia"""
    return [ln('M46 -352 Q92 -336 132 -308','cr2',32),ln('M50 -338 Q92 -320 126 -294','cr3',5),poly('M118 -322 L136 -330 L148 -300 L132 -288Z','am'),el(150,-302,16,12,'p1'),poly('M154 -304 Q160 -324 186 -318 Q194 -300 176 -290 Q162 -290 154 -304Z','cr'),poly('M176 -290 Q192 -300 186 -318 L178 -316 Q180 -300 170 -292Z','cr3'),ln('M164 -310 L176 -294 M172 -314 L180 -300','cin',3.7),ln('M186 -296 L188 -232','ceu1',5),ln('M192 -290 L193 -240','te',4)]
def pia():
    s=[el(0,4,96,12,'vinho'),poly('M-70 0 L-62 -22 L62 -22 L70 0Z','cr2'),poly('M22 0 L20 -22 L62 -22 L70 0Z','cr3'),re(-70,-6,140,8,'cr3')]
    s+= [poly('M-30 -22 L-20 -112 L20 -112 L30 -22Z','cr2'),poly('M-30 -22 L-20 -112 L-8 -112 L-12 -22Z','cr'),poly('M12 -22 L8 -112 L20 -112 L30 -22Z','cr3'),re(-30,-76,60,10,'am'),re(-30,-69,60,4,'palha2')]
    s+= [poly('M-104 -186 L104 -186 Q96 -128 40 -108 L-40 -108 Q-96 -128 -104 -186Z','cr2'),poly('M30 -186 L104 -186 Q96 -128 40 -108 L16 -108 Q40 -140 30 -186Z','cr3'),poly('M-104 -186 L-70 -186 Q-66 -140 -30 -108 L-40 -108 Q-96 -128 -104 -186Z','cr')]
    for i in range(7): a=-78+i*26; s+= [poly(f'M{a-10} -166 Q{a} -150 {a+10} -166 L{a+7*(1-abs(a)/120)} -134 L{a-7*(1-abs(a)/120)} -134Z','cr3' if i<4 else 'cin'),re(a-2,-160,4,16,'cr' if i<4 else 'cr2')]
    return s+[el(0,-190,112,17,'cr3'),el(0,-194,112,17,'cr'),el(0,-194,96,12,'tp'),el(4,-192,88,10,'te2'),ln('M-60 -192 Q-40 -198 -20 -192 M10 -190 Q34 -196 60 -190','te',4),ln('M-20 -188 L8 -188','cr',4)]
def madrinha():
    c,c2,h='te2','tp','te'; s=[el(4,4,78,11,'vinho'),ln('M-16 -60 L-18 -14','cr3',15),ln('M20 -60 L22 -14','cr4' if 'cr4' in P else 'cr3',15),el(-22,-6,24,10,'ameixa'),el(26,-6,24,10,'preto')]
    s+= [poly('M-50 -372 Q0 -396 50 -372 L52 -210 Q70 -120 76 -58 Q0 -38 -76 -58 Q-68 -120 -52 -210Z',c),poly('M22 -388 Q40 -382 50 -372 L52 -210 Q70 -120 76 -58 Q54 -50 34 -48 Q40 -200 22 -388Z',c2),ln('M-40 -350 Q-44 -260 -40 -216',h,4)]
    s+= [ln(f'M{a} -196 L{b} -56',c2,4) for a,b in((-36,-54),(-12,-20),(12,16))]+[re(-54,-222,108,14,'cr2'),re(-54,-212,108,4,'cr3'),poly('M30 -216 L48 -216 L56 -150 L42 -158 L34 -146Z','cr2'),ln('M-72 -72 Q0 -50 74 -72',h,4)]
    s+= [poly('M-26 -390 L0 -340 L26 -390 L34 -376 L0 -318 L-34 -376Z','cr'),el(0,-330,6,6,'am')]+[el(a,b,4,4,'cr') for a,b in((-14,-366),(-7,-356),(7,-356),(14,-366))]
    s+=cabeca()+[el(-26,-440,9,6,'ros'),el(24,-440,9,6,'ros'),poly('M-50 -432 Q-54 -470 -42 -486 L42 -486 Q54 -470 50 -432 Q40 -440 40 -470 L-38 -470 Q-40 -440 -50 -432Z','preto')]
    s+= [poly('M-54 -472 Q-58 -540 0 -542 Q58 -540 54 -472 Q0 -492 -54 -472Z','vinho'),poly('M16 -541 Q58 -536 54 -472 Q44 -478 32 -480 Q40 -516 16 -541Z','ameixa'),ln('M-53 -486 Q0 -504 53 -486','am',7),el(-34,-498,13,13,'pes'),el(-34,-498,6,6,'cr'),el(-46,-484,8,5,'gr2'),'</g>']
    # segura um xale branco dobrado, para o bebê
    s+= [ln('M-46 -350 Q-74 -290 -44 -254 L-14 -252',c,26),ln('M46 -350 Q74 -290 44 -254 L16 -252',c2,26),poly('M-40 -276 L42 -276 L46 -232 L-44 -232Z','cr'),poly('M-44 -240 L46 -240 L46 -230 L-44 -230Z','cr3'),ln('M-40 -258 L42 -258','cr3',4)]+[re(k,-230,4,10,'cr') for k in range(-42,46,10)]
    return s+[el(-30,-262,12,12,'p1'),el(32,-262,12,12,'p2')]
def bebe():
    """Helena de camisola comprida de batizado, deitada no braço da mãe"""
    s=[poly('M-52 -318 Q-20 -336 40 -300 Q66 -276 58 -210 L50 -92 Q22 -78 -8 -92 L-16 -220 Q-50 -250 -52 -318Z','cr'),poly('M28 -306 Q66 -276 58 -210 L50 -92 Q36 -86 26 -84 Q40 -220 28 -306Z','cr3'),ln('M-4 -238 L4 -96 M14 -250 L22 -92','cr2',4.5)]
    s+= [el(x,y,6,5,'cr3') for x,y in((0,-116),(12,-112),(24,-110),(36,-112),(46,-116))]+[re(-2,-140,54,5,'ceu1')]+[re(x,-138,4,4,'cr') for x in range(2,50,10)]
    x,y=-30,-322; s+= ['<g transform="translate(-32 -290) scale(.82) translate(30 292)">',el(x,y,43,41,'cr3'),el(x-2,y-2,41,39,'cr'),el(x-3,y+4,32,31,'p1'),poly(f'M{x+20} {y-16} Q{x+34} {y+6} {x+20} {y+26} Q{x+6} {y+38} {x-10} {y+35} Q{x+20} {y+20} {x+20} {y-16}Z','p2')]
    s+= [el(x-23,y+14,7,5,'ros'),el(x+16,y+14,7,5,'ros'),poly(f'M{x-12} {y-26} Q{x-2} {y-32} {x+8} {y-26} Q{x+2} {y-16} {x-3} {y-20}Z','ameixa')]         # um cachinho escuro, do pai
    s+= [el(x-3+38*math.cos(a),y+37*math.sin(a),6,6,'cr2') for a in [3.5+k*.36 for k in range(8)]]                       # babado da touca
    return s+[poly(f'M{x-2} {y+36} L{x-20} {y+30} L{x-18} {y+46}Z','ceu1'),poly(f'M{x-2} {y+36} L{x+16} {y+30} L{x+14} {y+46}Z','ceu1'),re(x-5,y+33,7,7,'te2'),'</g>']
def bracinho(): return [ln('M-58 -284 Q-76 -276 -86 -268','cr2',14),re(-90,-275,5,13,'cr3'),el(-97,-263,10,9,'p1')]
def mae():
    c,c2,h='uva','vinho','lar'; s=[el(4,4,84,11,'vinho'),ln('M-18 -50 L-20 -14','cr3',15),ln('M20 -50 L24 -14','cr3',15),el(-24,-6,25,10,'ameixa'),el(28,-6,25,10,'preto')]
    s+= [poly('M-52 -370 Q0 -396 52 -370 L48 -216 Q74 -130 84 -48 Q0 -26 -84 -48 Q-74 -130 -48 -216Z',c),poly('M20 -388 Q42 -382 52 -370 L48 -216 Q74 -130 84 -48 Q60 -40 38 -38 Q42 -200 20 -388Z',c2)]+[ln(f'M{a} -200 L{b} -46',c2,4.5) for a,b in((-38,-60),(-18,-26),(8,8))]
    s+= [ln('M-80 -66 Q0 -42 82 -66','cr3',5),re(-50,-228,100,14,'ferr'),re(-50,-228,100,4,'terra')]+[el(x,-86+abs(x)*-.12,4,4,'pes') for x in range(-66,72,22)]
    s+= [poly('M-28 -390 L0 -352 L28 -390 L36 -374 L0 -330 L-36 -374Z','cr'),el(0,-346,6,6,'te')]
    s+=cabeca()+[poly('M-54 -444 Q-64 -528 0 -532 Q64 -528 54 -444 Q50 -472 42 -484 Q14 -490 -4 -514 Q-20 -488 -42 -484 Q-50 -472 -54 -444Z','ferr'),poly('M-46 -488 Q-38 -524 -4 -526 Q-20 -510 -24 -498Z','terra'),el(6,-542,29,20,'ferr'),el(-3,-548,15,9,'terra'),ln('M10 -520 Q36 -512 46 -488','vinho',4),el(-27,-440,9,6,'ros'),el(25,-440,9,6,'ros'),'</g>']
    return s
def ombros_mae(): return [poly('M-50 -350 L-76 -254 L-20 -226 L20 -226 L20 -322 L-10 -322Z','uva'),poly('M20 -322 L50 -350 L70 -250 L20 -226Z','vinho'),ln('M50 -350 Q88 -300 66 -250','vinho',29),ln('M-48 -352 Q-88 -310 -74 -254','uva',28),ln('M-58 -346 Q-94 -306 -84 -256','uva',5)]
def bracos_mae():
    s=[ln('M66 -252 Q44 -226 -14 -236','vinho',27),ln('M-76 -258 Q-56 -224 0 -230 L36 -238','uva',26),ln('M-70 -238 Q-50 -214 0 -218 L30 -224','vinho',4)]
    return s+[poly('M30 -254 L44 -256 L48 -224 L34 -222Z','cr'),el(58,-240,17,13,'p1'),ln('M54 -236 L70 -234 M54 -244 L71 -243','p3',3.7)]
def tinta():                                                      # pista: tinta na manga da mãe
    return [el(-30,-236,10,7,'te'),el(-14,-228,6,5,'te'),el(-48,-242,5,5,'te'),re(-34,-240,8,4,'ceu1'),ln('M-28 -232 L-27 -216','te',4.5)]
def clara():
    """4 anos, de vestido de festa, com a mão levantada para a mão do bebê"""
    s=[el(0,4,60,9,'vinho'),ln('M-14 -60 L-17 -14','cr',17),ln('M14 -60 L18 -14','cr3',17),el(-20,-6,20,9,'ameixa'),el(22,-6,20,9,'preto'),re(-27,-22,19,5,'cr3')]
    s+= [ln('M-27 -146 Q-52 -120 -52 -92','te2',18),el(-52,-78,9,10,'p2'),ln('M24 -152 Q50 -150 58 -178','te',17),ln('M58 -178 L66 -198','p1',12)]
    s+= [poly('M-30 -160 Q-46 -90 -62 -50 Q0 -32 62 -50 Q46 -90 30 -160Z','te'),poly('M-30 -160 Q-46 -90 -62 -50 L-40 -44 Q-28 -100 -18 -160Z','te2'),ln('M-6 -118 L-12 -44 M16 -118 L26 -46','te2',5),poly('M-62 -58 Q0 -40 62 -58 L64 -47 Q0 -28 -64 -47Z','cr'),re(-34,-122,68,11,'cr'),re(-34,-115,68,4,'cr3'),poly('M-28 -164 Q0 -138 28 -164 L20 -172 L-20 -172Z','cr'),re(-9,-182,18,14,'p3')]+[el(x,y,4,4,'cr') for x,y in((-30,-76),(2,-88),(36,-78),(14,-62),(-14,-60))]
    return s
def cabeca_clara():
    return [el(0,2,48,38,'p1'),poly('M-54 -8 Q-64 40 -48 52 Q-38 60 -22 54 L22 54 Q38 60 48 52 Q64 40 54 -8Z','ferr'),poly('M-47 -20 Q-48 28 -24 42 Q0 54 24 42 Q48 28 47 -20 Q0 -46 -47 -20Z','p1'),poly('M-42 -14 Q-46 28 -24 42 Q-14 48 -4 48 Q-30 26 -30 -24Z','p2'),poly('M-53 8 Q-60 -54 0 -58 Q60 -54 53 8 Q44 -14 38 -24 Q0 -32 -38 -24 Q-44 -14 -53 8Z','ferr'),poly('M-42 -24 Q-34 -50 0 -54 Q-22 -40 -24 -26Z','terra'),el(-24,16,9,6,'ros'),el(30,15,9,6,'ros'),laco(26,-50,.98,12)]
def mao_clara(): return [el(68,-205,11,9,'p1'),ln('M62 -202 L74 -200','p3',3.4)]
def desenho():                                                    # pista: folha com o desenho de uma criança: sol, casa e gente de risquinho
    x,y=846,600; q=lambda u,v:f'{x+u-v*.35:.0f} {y+v:.0f}'
    s=[poly(f'M{q(4,46)} L{q(116,46)} L{q(112,40)} L{q(0,40)}Z','vinho'),poly(f'M{q(4,0)} L{q(108,0)} L{q(116,42)} L{q(2,42)}Z','cr'),poly(f'M{q(96,0)} L{q(108,0)} L{q(116,42)} L{q(104,42)}Z','cr2')]
    return s
RISCOS=['yy......o.........','yy.pp..ooo...hh...','...pp.ooooo..pp...','..uuuu.o.o..tttt..','...uu..ooo...tt...','..uuuu.o.o..tttt..','..p..p.o.o..p..p..','gggggggggggggggggg']
KC,YC=(1.0,1.27),252                                            # Clara: escala do corpo e altura do rosto
X=dict(padre=404,pia=606,madrinha=792,padrinho=1010,clara=1514,mae=1690,pai=1914)
F=lambda n,s,k=K,ky=None:(lambda:[g(X[n],CHAO,s(),k,ky)])
C=[('parede',lambda:[]),('arcos, vitrais e santos',paredes),('azulejos',azulejos),('piso',lambda:[re(0,504,2304,144,'ferr')]),('bancos e tias',bancos),('mesa do altar',altar),('pista: duas velas acesas',velas),('copos-de-leite',lambda:flores(1170)+flores(1360)+flores(268)),
 ('padre',F('padre',padre)),('pia batismal',F('pia',pia,1)),('braço do padre',F('padre',braco_padre)),('madrinha',F('madrinha',madrinha)),('padrinho',F('padrinho',lambda:braco('ferr','vinho',1)+homem('ferr','vinho','terra','cin2','cin','te2')+braco('ferr','vinho',-1),.94,K)),('pista: desenho de criança',desenho),
 ('Augusto',F('pai',lambda:braco('ameixa','preto',1)+homem('ameixa','preto','uva','ameixa','uva','te2')+braco('ameixa','preto',-1),.94,K)),('Inês',F('mae',mae)),('Clara com a fita',lambda:[g(X['clara'],CHAO,clara(),*KC),g(X['clara'],CHAO-YC,cabeca_clara(),.7)]),('ombros de Inês',F('mae',ombros_mae)),('Helena bebê',F('mae',bebe)),('braços de Inês',F('mae',bracos_mae)),('bracinho de Helena',F('mae',bracinho)),('pista: tinta na manga',F('mae',tinta)),('mão de Clara',lambda:[g(X['clara'],CHAO,mao_clara(),*KC)])]
nomes=[n for n,_ in C]; cor=dict(a='ameixa',w='cr',v='vinho',p='p3',r='ros',c='cin2',f='ferr')
NO=[22,21,17,32]
def face(L,x,tipo,dx=0):
    """olhos, sobrancelhas e boca, pixel a pixel; tipo: homem, mulher, padre"""
    cx=(x-dx)//4; cy=(CHAO-int(443*K))//4; h=tipo!='mulher'; e=['wa','aa','aa']; d=['wa','aa','aa']
    if tipo=='mulher': e=['aaa','.wa','.aa']; d=['aaa','.wa','.aa']
    if not -20<cx<300: return
    carimbo(L,e,cx-5-(not h),cy-3,cor); carimbo(L,d,cx+3-(not h),cy-3,cor)
    if tipo=='homem': carimbo(L,['aaaa'],cx-6,cy-5,cor); carimbo(L,['aaaa'],cx+3,cy-5,cor); carimbo(L,['..aa.aa..','aaaaaaaaa','a.......a'],cx-5,cy+4,cor)
    elif tipo=='grisalho': carimbo(L,['cccc'],cx-6,cy-5,cor); carimbo(L,['cccc'],cx+3,cy-5,cor); carimbo(L,['.cc.cc.','ccccccc'],cx-4,cy+4,cor); carimbo(L,['vvv'],cx-2,cy+7,cor)
    elif tipo=='padre': carimbo(L,['ccc'],cx-6,cy-5,cor); carimbo(L,['ccc'],cx+3,cy-5,cor); carimbo(L,['f....f','.ffff.'],cx-3,cy+6,cor)
    else: carimbo(L,['vvv'],cx-6,cy-5,cor); carimbo(L,['vvv'],cx+2,cy-5,cor); carimbo(L,['v...v','.vvv.'],cx-3,cy+6,cor)
    carimbo(L,['p.','pp'],cx-1,cy,cor)
def luz(X,Y):
    """luz que desce dos dois vitrais"""
    z=0
    for x in(590,1730): z=z+np.clip(1-np.hypot((X-x)*.8,(Y-170))/430,0,1)*1.25+np.clip(1-np.abs((X-x)-(Y-300)*.35)/(120+(Y-300)*.1),0,1)*(Y>300)*.5
    return z
if __name__=='__main__':
    for i,dx in enumerate((0,W)):
        L=raster([f() for _,f in C],dx); y,x=np.mgrid[0:162,0:288]; X_=x*4+dx; Y_=y*4; lz=luz(X_,Y_); q=lambda *a:[nomes.index(n) for n in a]
        # reboco: manchas largas de tom, fios de rachadura e luz dos vitrais
        r=np.random.RandomState(21); m=np.kron(r.uniform(-.5,.5,(12,64)),np.ones((14,9)))[:162]; m=np.repeat(m,1,1)[:,(i*288):(i*288)+288]; m=(m+np.roll(m,5,1)+np.roll(m,4,0))/3
        gr=.75+lz*1.7+m-np.clip((60-Y_)/60,0,1)*.6; L[0]=degrade(gr+(.5-BAY[y%4,x%4])*.35,('te2','ceu1','ceu2','luz','luz'))
        for _ in range(9):                                       # pedaços de reboco gasto
            a,b=r.randint(4,280),r.randint(30,84); w=r.randint(4,11); L[0][b:b+2,a:min(288,a+w)]=N().index('ceu1' if gr[b,min(a,287)]>1.6 else 'te2')
        # piso em xadrez, em perspectiva
        d=1/np.maximum(Y_+4-400.,60); u=(X_-1152)*d*2.6+.5; v=d*1500; xad=(np.floor(u)+np.floor(v)).astype(int)%2; tz=np.random.RandomState(3).uniform(-.3,.3,(400,40))[np.floor(u).astype(int)%400,np.floor(v).astype(int)%40]
        gp=np.where(xad==1,2.25,.85)+lz*.8+tz+(.5-BAY[y%4,x%4])*.55; ch=degrade(gp,('vinho','ferr','terra','lar','pes')); L[3]=np.where(L[3]>=0,ch,L[3])
        for n,t in(('padre','padre'),('madrinha','mulher'),('padrinho','grisalho')): face(L[nomes.index(n)],X[n],t,dx)
        face(L[nomes.index('Inês')],X['mae'],'mulher',dx); face(L[nomes.index('Augusto')],X['pai'],'homem',dx)
        if not i: carimbo(L[nomes.index('pista: desenho de criança')],RISCOS,213,150,dict(y='am',o='terra',t='te2',u='uva',g='gr2',p='p2',h='ameixa'))
        if i:
            c=L[nomes.index('Clara com a fita')]; cx=(X['clara']-dx)//4; cy=(CHAO-YC)//4
            carimbo(c,['wa','aa','aa'],cx-4,cy,cor); carimbo(c,['wa','aa','aa'],cx+4,cy,cor); carimbo(c,['vv'],cx-4,cy-2,cor); carimbo(c,['vv'],cx+4,cy-2,cor); carimbo(c,['p'],cx+1,cy+3,cor); carimbo(c,['v..v','.vv.'],cx-1,cy+5,cor)
            b=L[nomes.index('Helena bebê')]; bx=(X['mae']-dx-int(36*K))//4; by=(CHAO-int(312*K))//4; carimbo(b,['wa','aa'],bx-4,by-1,cor); carimbo(b,['wa','aa'],bx+3,by-1,cor); carimbo(b,['v..v','.vv.'],bx-1,by+2,cor)
        so=('pista: duas velas acesas','pista: desenho de criança','pista: tinta na manga','Clara com a fita','mão de Clara')
        exporta(f'batizado{i+1}',1922,nomes,L,so,NO if i else None)
