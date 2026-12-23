"""9. O Colo, 1945: uma sala só em três telas vizinhas, de noite. A lua entra pela janela do meio; um abajur acende o canto da poltrona."""
from motor import *
import baile
from baile import g,folha,cara,ROSTOS,carimba,PELE
from escola import cabelo
T=3*W; PISO=492; JX=1728; PX,PY,K=2890,606,1.24; LX=3236           # janela, poltrona e abajur
def aro(x,y,r,c,w): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{P[c]}" stroke-width="{w}"/>'
# ---------- parede
def frisos():
    s=[re(0,0,T,26,'cr3'),re(0,8,T,5,'cr2'),re(0,26,T,6,'cin2'),re(0,PISO-34,T,34,'cin'),re(0,PISO-34,T,5,'cr3'),re(0,PISO-6,T,6,'ameixa')]+[re(x,15,12,5,'cin') for x in range(8,T,28)]
    return s
def marcas():
    """o papel ficou mais escuro onde já houve quadros; sobraram os pregos"""
    s=[]
    for x,y,w,h in((700,140,120,160),(868,196,150,110),(1210,130,96,132)): s+= [ln(f'M{x} {y} L{x+w} {y} L{x+w} {y+h} L{x} {y+h}Z','cin2',4),re(x+w/2-3,y-20,6,7,'cr2'),re(x+w/2-1,y-13,4,5,'preto')]
    s+= [ln(f'M{x} {y} l{a} {b} l{c} {d}','cin2',3.7) for x,y,a,b,c,d in((150,32,14,40,-10,26),(1090,32,-12,30,16,34),(2330,32,10,46,-14,20),(2476,470,-10,-40,12,-22))]      # rachaduras
    s+= [ln(f'M{T} {32+k*20} Q{T-34-k*8} {40+k*4} {T-40-k*22} 32','cr3',2.6) for k in range(1,4)]
    return s
def porta():
    x,w,t=430,216,128; l=x-w/2; s=[re(l-30,t-84,w+60,PISO-t+84,'cr3'),re(l-30,t-84,10,PISO-t+84,'cr2'),re(l-38,t-96,w+76,16,'cr2'),re(l-38,t-82,w+76,5,'cin2'),re(l-8,t-62,w+16,PISO-t+62,'cin2')]
    s+= [poly(f'M{l} {t-10} L{l} {t-54} L{l+w} {t-54} L{l+w} {t-10}Z','ceu1'),poly(f'M{l} {t-10} L{l} {t-30} L{l+w} {t-50} L{l+w} {t-10}Z','te2')]+[re(l+k*w/4-3,t-56,6,46,'cr3') for k in(1,2,3)]+[re(l-4,t-12,w+8,10,'cr3')]
    s+= [re(l,t,w,PISO-t,'terra'),re(l,t,8,PISO-t,'lar'),re(l+w-10,t,10,PISO-t,'ferr')]
    for y,h in((t+20,112),(t+148,70),(t+234,116)):
        for u in(l+22,l+w/2+8): v=w/2-30; s+= [re(u,y,v,h,'ferr'),re(u+5,y+5,v-5,h-5,'lar'),re(u+5,y+5,v-10,h-10,'terra'),re(u+16,y+16,v-32,h-32,'ferr'),re(u+20,y+20,v-36,h-36,'terra')]
    s+= [re(l-3,y,9,26,'palha2') for y in(t+34,t+170,t+300)]+[re(l,PISO-10,w,10,'ferr'),re(l+6,PISO-5,w-12,5,'luz')]                         # luz por baixo da porta
    return s
def furo(): x,y=520,330; return [re(x-9,y-28,20,58,'ferr'),re(x-7,y-26,14,54,'palha'),re(x-7,y-26,4,54,'am'),el(x,y-8,6,7,'preto'),re(x-2,y+12,4,9,'preto'),re(x-2,y-23,4,4,'ameixa'),re(x-2,y+23,4,4,'ameixa')]                # pista: porta sem maçaneta
def caixote():
    x,y=930,560; s=[el(x+4,y+4,110,10,'ameixa'),re(x-94,y-88,188,90,'palha2')]+[re(x-94,y-86+k*30,188,24,'palha') for k in range(3)]+[re(x-94,y-86+k*30,188,4,'papel2') for k in range(3)]+[re(u,y-90,14,92,'palha2') for u in(x-94,x+80)]+[re(u+4,v,4,4,'ameixa') for u in(x-94,x+80) for v in(y-78,y-46,y-16)]
    s+= [poly(f'M{x-80} {y-88} Q{x-84} {y-116} {x-50} {y-118} L{x+54} {y-118} Q{x+82} {y-116} {x+76} {y-88}Z','cr3'),poly(f'M{x-80} {y-96} Q{x-84} {y-120} {x-50} {y-122} L{x+54} {y-122} Q{x+76} {y-120} {x+74} {y-108} L{x-60} {y-108}Z','cr2'),ln(f'M{x-76} {y-100} L{x+74} {y-100}','te2',5),poly(f'M{x+20} {y-108} L{x+58} {y-108} L{x+62} {y-52} L{x+16} {y-56}Z','cr2'),re(x+18,y-66,43,5,'te2')]+[ln(f'M{u} {y-54} L{u} {y-46}','cr2',3) for u in range(x+18,x+62,8)]     # manta dobrada
    x=120; s+= [el(x+6,586,54,9,'ameixa'),poly(f'M{x-30} 582 L{x-12} 300 L{x+34} 304 L{x+30} 586Z','uva'),poly(f'M{x+12} 584 L{x+18} 302 L{x+34} 304 L{x+30} 586Z','vinho'),el(x+11,302,23,9,'ros'),el(x+11,302,14,5,'vinho'),el(x+11,302,6,2.6,'ros'),ln(f'M{x-22} 380 L{x+32} 386 M{x-26} 500 L{x+31} 506','palha',6)]+[re(x-29+k*8,580,4,9,'am') for k in range(8)]                                                                            # tapete enrolado
    return s
# ---------- janela e lua
def janela():
    x,a,b,t=JX,JX-176,JX+176,112; s=[poly(f'M{a-30} {PISO-40} L{a-30} {t+110} Q{a-20} {t-40} {x} {t-48} Q{b+20} {t-40} {b+30} {t+110} L{b+30} {PISO-40}Z','cr3'),poly(f'M{a-30} {PISO-40} L{a-30} {t+110} Q{a-20} {t-40} {x} {t-48} Q{b+20} {t-40} {b+30} {t+110} L{b+20} {t+110} Q{b+8} {t-28} {x} {t-36} Q{a-8} {t-28} {a-20} {t+110} L{a-20} {PISO-40}Z','cr2'),
      poly(f'M{a} {PISO-52} L{a} {t+110} Q{a+6} {t-14} {x} {t-20} Q{b-6} {t-14} {b} {t+110} L{b} {PISO-52}Z','tp')]
    return s
def noite():
    """o que se vê lá fora; o céu é pontilhado em pinta()"""
    x=JX; R=random.Random(4); s=[]
    for i in range(46):
        u,v=x+R.uniform(-168,168),R.uniform(90,330)
        if math.hypot(u-x-52,v-178)>84 and v>86+((u-x)/176)**4*110: s.append(re(round(u/4)*4,round(v/4)*4,4,4,R.choice(['cr','luz','ceu1'])))
    s+= [el(x+52,178,50,50,'luz'),el(x+50,175,46,46,'cr'),el(x+36,162,9,7,'cr2'),el(x+66,184,13,10,'cr2'),el(x+44,200,7,5,'cr2'),el(x+70,158,5,4,'cr2')]
    s+= [re(x-170,232,96,5,'te2'),re(x-140,240,60,4,'te2'),re(x+70,250,96,5,'te2'),re(x-60,268,70,4,'te2')]
    s+= [poly(f'M{x-176} 440 L{x-176} 344 Q{x-90} 306 {x} 336 Q{x+80} 300 {x+176} 330 L{x+176} 440Z','tpp'),poly(f'M{x-176} 440 L{x-176} 384 Q{x-60} 350 {x+40} 380 Q{x+110} 364 {x+176} 376 L{x+176} 440Z','ameixa')]+[re(x+u,v,4,8,'am') for u,v in((-120,396),(-104,404),(-32,388),(60,396),(76,400),(132,388),(140,396))]
    return s
def caixilho():
    x,a,b,t=JX,JX-176,JX+176,112; s=[re(x-6,t-20,13,PISO-t-30,'cr2'),re(x+3,t-20,4,PISO-t-30,'cr3')]+[re(a,y,352,8,'cr2') for y in(t+110,t+216)]+[re(a,y+7,352,4,'cr3') for y in(t+110,t+216)]+[re(u,t+k,6,PISO-t-52-k,'cr2') for u,k in((x-92,2),(x+88,2))]
    return s+[re(a-44,PISO-56,440,18,'cr2'),re(a-44,PISO-56,440,5,'cr'),re(a-44,PISO-40,440,5,'cin2'),el(x-14,t+184,5,9,'am')]
def cortina():
    """voal comprido, que o vento da noite empurra para dentro"""
    x,s=JX,[]
    s+= [poly(f'M{x-246} 56 L{x-150} 56 Q{x-168} 230 {x-190} 330 Q{x-214} 460 {x-150} 560 Q{x-210} 580 {x-278} 566 Q{x-250} 300 {x-246} 56Z','cr2'),poly(f'M{x-246} 56 L{x-222} 56 Q{x-226} 300 {x-246} 568 Q{x-264} 570 {x-278} 566 Q{x-250} 300 {x-246} 56Z','cr3')]
    s+= [ln(f'M{x-200} 60 Q{x-206} 260 {x-224} 380 Q{x-232} 480 {x-214} 568','cr3',6),ln(f'M{x-176} 60 Q{x-186} 240 {x-206} 350 Q{x-222} 460 {x-180} 562','cr',6)]
    s+= [poly(f'M{x+150} 56 L{x+246} 56 Q{x+248} 220 {x+300} 360 Q{x+350} 480 {x+330} 556 Q{x+272} 590 {x+206} 560 Q{x+254} 470 {x+206} 350 Q{x+168} 240 {x+150} 56Z','cr2'),poly(f'M{x+222} 56 L{x+246} 56 Q{x+248} 220 {x+300} 360 Q{x+350} 480 {x+330} 556 Q{x+316} 566 {x+300} 570 Q{x+322} 470 {x+274} 360 Q{x+230} 240 {x+222} 56Z','cr3')]
    s+= [ln(f'M{x+176} 60 Q{x+190} 240 {x+232} 350 Q{x+280} 470 {x+238} 564','cr',6),ln(f'M{x+200} 60 Q{x+208} 230 {x+252} 354 Q{x+302} 476 {x+270} 570','cr3',5)]
    return s+[re(x-270,48,540,11,'palha2'),re(x-270,48,540,4,'am'),el(x-272,53,11,11,'palha'),el(x+272,53,11,11,'palha')]+[aro(x+d*u,56,7,'am',4) for d in(-1,1) for u in(160,184,208,232)]
def samambaia():
    x,y=1296,560; s=[el(x,y+6,46,8,'ameixa'),re(x-30,y-126,60,8,'palha2'),ln(f'M{x-22} {y-120} L{x-32} {y+4} M{x+22} {y-120} L{x+32} {y+4} M{x-28} {y-50} L{x+28} {y-50}','palha2',7),poly(f'M{x-30} {y-174} L{x+30} {y-174} L{x+20} {y-126} L{x-20} {y-126}Z','te2'),poly(f'M{x+8} {y-174} L{x+30} {y-174} L{x+20} {y-126} L{x+6} {y-126}Z','tp'),re(x-34,y-180,68,9,'te')]
    R=random.Random(2)
    for i in range(15):
        a=math.radians(-172+i*11.7); L=R.uniform(66,96); ex,ey=x+L*math.cos(a),y-182+L*.75*math.sin(a)+abs(math.cos(a))*42; c=('gr4','gr3','gr2')[i%3]; s.append(ln(f'M{x} {y-180} Q{x+L*.55*math.cos(a):.0f} {y-196+L*.95*math.sin(a):.0f} {ex:.0f} {ey:.0f}',c,6))
        for q in(.35,.55,.75,.92): u=x+(ex-x)*q; v=(y-180)*(1-q)**2+2*q*(1-q)*(y-196+L*.95*math.sin(a))+ey*q*q; s+= [folha(u-5,v+6,8,4,c,70),folha(u+5,v+6,8,4,c,110)]
    return s
def mesinha():
    x,y=2150,570; s=[el(x,y+4,62,9,'ameixa'),re(x-6,y-120,13,112,'terra'),re(x+3,y-120,4,112,'ferr'),ln(f'M{x} {y-24} Q{x-30} {y-20} {x-42} {y} M{x} {y-24} Q{x+30} {y-20} {x+42} {y}','terra',9)]
    s+= [poly(f'M{x-68} {y-134} L{x+68} {y-134} L{x+58} {y-92} L{x+40} {y-100} L{x+22} {y-84} L{x} {y-98} L{x-22} {y-84} L{x-40} {y-100} L{x-58} {y-92}Z','cr2'),el(x,y-134,68,13,'cr'),el(x+4,y-133,54,8,'cr2')]+[re(u,v,4,4,'cin') for u,v in((x-46,y-112),(x-22,y-98),(x+22,y-98),(x+46,y-112),(x,y-112))]
    s+= [el(x+40,y-134,17,6,'palha2'),re(x+34,y-164,12,30,'cr'),re(x+42,y-164,4,30,'cr3'),re(x+38,y-170,4,7,'preto'),ln(f'M{x+54} {y-136} q12 -6 6 -14','palha2',4)]                      # vela apagada
    return s
def moldurinha(): x,y=2128,438; return [poly(f'M{x+26} {y} L{x+40} {y+2} L{x+20} {y-40}Z','ferr'),re(x-32,y-86,64,86,'palha2'),re(x-28,y-82,56,78,'am'),re(x-20,y-74,40,62,'palha2'),re(x-17,y-71,34,56,'cin2'),re(x-17,y-71,34,5,'ameixa'),re(x-28,y-82,56,4,'luz'),el(x,y-88,9,6,'am')]                               # pista: porta-retratos vazio
def gato():
    x,y=1610,592; return [el(x+4,y,46,8,'ameixa'),poly(f'M{x-22} {y} Q{x-34} {y-50} {x-8} {y-74} L{x+14} {y-74} Q{x+40} {y-40} {x+32} {y}Z','cin2'),poly(f'M{x+8} {y-74} L{x+14} {y-74} Q{x+40} {y-40} {x+32} {y} L{x+14} {y} Q{x+22} {y-40} {x+8} {y-74}Z','ameixa'),el(x+2,y-86,22,19,'cin2'),poly(f'M{x-18} {y-92} L{x-16} {y-114} L{x-2} {y-102}Z','cin2'),poly(f'M{x+6} {y-102} L{x+20} {y-114} L{x+22} {y-92}Z','ameixa'),ln(f'M{x+30} {y-6} Q{x+66} {y-2} {x+62} {y-30} Q{x+58} {y-42} {x+70} {y-48}','cin2',9),ln(f'M{x-14} {y-68} Q{x+2} {y-60} {x+18} {y-68}','te',5),ln(f'M{x-10} {y-40} L{x-12} {y-4}','ameixa',3.7),ln(f'M{x-22} {y-20} Q{x-34} {y-50} {x-12} {y-72}','cin',4)]
# ---------- canto da poltrona
def tapete():
    x,y=PX+10,592; s=[ln(f'M{x+330*math.cos(a):.0f} {y+44*math.sin(a):.0f} L{x+350*math.cos(a):.0f} {y+2+51*math.sin(a):.0f}','cr3',4) for a in [k/60*6.283 for k in range(60)]]
    s+= [el(x,y+2,334,46,'ameixa'),el(x,y,332,45,'te2'),el(x,y,314,41,'am'),el(x,y,306,39,'tp'),el(x,y,230,28,'am'),el(x,y,223,26,'te2')]
    return s+[el(x+268*math.cos(a),y+33*math.sin(a),7,4,('pes','cr')[k%2]) for k in range(34) for a in [k/34*6.283]]
def abajur():
    x=LX; s=[el(x,582,46,9,'ameixa'),el(x,576,38,8,'palha2'),el(x,573,30,5,'am'),re(x-5,190,10,384,'palha2'),re(x-5,190,4,384,'am'),el(x,380,10,8,'am'),el(x,480,10,8,'am'),poly(f'M{x-36} 102 L{x+36} 102 L{x+74} 206 Q{x} 222 {x-74} 206Z','papel2'),poly(f'M{x-26} 104 L{x+14} 104 L{x+26} 212 Q{x-20} 216 {x-52} 210Z','luz'),re(x-38,98,76,7,'am'),ln(f'M{x-74} 206 Q{x} 222 {x+74} 206','lar',6)]
    return s+[ln(f'M{x+k} {214+(74-abs(k))//10} L{x+k} {226+(74-abs(k))//10}','am',4) for k in range(-68,72,10)]+[ln(f'M{x+22} 216 L{x+22} 254','palha2',3),el(x+22,257,4,5,'am')]
def cesto():
    x,y=2560,588; s=[el(x,y+2,66,9,'ameixa'),poly(f'M{x-58} {y-52} L{x+58} {y-52} L{x+46} {y} L{x-46} {y}Z','palha'),poly(f'M{x+22} {y-52} L{x+58} {y-52} L{x+46} {y} L{x+20} {y}Z','palha2')]
    for j in range(4): s+= [re(x-54+j*3+k*18+(j%2)*9,y-46+j*12,10,5,('papel2','palha2')[(k+j)%2]) for k in range(6-(j>2))]
    return s+[re(x-62,y-58,124,10,'papel2'),re(x-62,y-50,124,4,'palha2')]
def dentro_do_cesto():                                            # pista: cesto de costura sem linha: carretéis nus, tesoura e bastidor vazio
    x,y=2560,530; s=[aro(x-30,y-22,25,'luz',8),aro(x-30,y-22,22,'palha',4)]
    for u,h in((14,0),(43,6)): s+= [re(x+u-13,y-42+h,26,8,'luz'),re(x+u-6,y-34+h,12,26,'terra'),re(x+u-6,y-34+h,4,26,'pes'),re(x+u-13,y-10+h,26,8,'luz')]
    return s+[re(x-62,y,124,10,'papel2'),re(x-62,y+8,124,4,'palha2')]
def poltrona():
    s=[el(6,4,190,14,'ameixa'),*[poly(f'M{a} -30 L{a+18} -30 L{a+13} 0 L{a+4} 0Z','ferr') for a in(-140,120)]]
    s+= [poly('M-112 -170 Q-128 -330 -106 -400 Q-84 -446 0 -448 Q84 -446 106 -400 Q128 -330 112 -170Z','uva'),poly('M-94 -170 Q-108 -330 -88 -390 Q-70 -430 0 -432 Q70 -430 88 -390 Q108 -330 94 -170Z','ros'),poly('M50 -424 Q78 -416 88 -390 Q108 -330 94 -170 L70 -170 Q84 -330 50 -424Z','uva')]
    s+= [el(a,b,5,5,'vinho') for b in(-372,-250) for a in(-66,66)]
    s+= [poly('M-112 -392 Q-146 -376 -140 -300 L-126 -230 L-104 -236 Q-112 -330 -98 -392Z','ros'),poly('M112 -392 Q146 -376 140 -300 L126 -230 L104 -236 Q112 -330 98 -392Z','uva')]
    s+= [poly('M-116 -196 L116 -196 L122 -132 Q0 -116 -122 -132Z','pes'),poly('M-122 -138 Q0 -122 122 -138 L122 -112 Q0 -98 -122 -112Z','ros'),poly('M-124 -112 Q0 -98 124 -112 L128 -28 L-128 -28Z','uva'),re(-128,-34,256,8,'vinho')]+[re(a,-28,4,9,'am') for a in range(-124,126,8)]
    for d,c,c2 in((-1,'ros','pes'),(1,'uva','ros')): s+= [poly(f'M{d*104} -238 Q{d*106} -264 {d*134} -264 Q{d*164} -262 {d*162} -236 L{d*156} -28 L{d*110} -28Z',c),el(d*134,-240,29,25,c),el(d*134,-240,20,17,c2),el(d*134,-240,8,7,c)]
    return [g(PX,PY,s,K)]
def clara():
    """sentada, olha para o bebê no colo"""
    s=[el(-26,-8,21,10,'cr2'),el(24,-6,21,10,'cr3'),ln('M-24 -50 L-26 -18','p2',14),ln('M22 -50 L24 -16','p3',14)]
    s+= [poly('M-46 -196 L50 -196 Q74 -158 74 -120 Q78 -76 86 -36 Q10 -18 -76 -36 Q-68 -76 -66 -120 Q-66 -158 -46 -196Z','te'),poly('M26 -190 L50 -196 Q74 -158 74 -120 Q78 -76 86 -36 Q60 -29 34 -27 Q36 -120 26 -190Z','te2')]
    s+= [ln('M-40 -120 Q-46 -80 -50 -34 M-6 -112 Q-6 -70 -10 -28 M52 -116 Q56 -80 62 -34','te2',4.4),ln('M-76 -38 Q10 -20 86 -38','cr',7)]
    s+= [poly('M-22 -312 Q-42 -306 -40 -276 L-36 -190 L42 -190 L46 -276 Q46 -306 24 -312Z','te'),poly('M12 -312 L24 -312 Q46 -306 46 -276 L42 -190 L20 -190Z','te2'),re(-9,-336,20,28,'p3'),poly('M-24 -314 L0 -290 L26 -314 L17 -324 L-16 -324Z','cr')]+[el(0,b,4,4,'cr') for b in(-278,-260)]
    s+= [cara('Clara na poltrona',PX-6*K,PY-374*K,('coque','ferr'),'a',-1,'fecha',K*1.16)]
    t=s.pop(); return [g(PX,PY,s,K),t]
def bebe():
    """a manta tapa as mãos; o braço de Clara passa por baixo"""
    s=[ln('M38 -288 Q64 -246 48 -214 L10 -206','te2',20),poly('M-84 -236 Q-88 -270 -58 -276 Q-20 -276 30 -244 Q58 -226 50 -206 Q20 -190 -30 -196 Q-74 -202 -84 -236Z','cr'),poly('M-80 -222 Q-40 -204 52 -216 Q50 -206 50 -206 Q20 -190 -30 -196 Q-70 -202 -80 -222Z','cr3'),poly('M-40 -272 Q-20 -262 -24 -236 Q-28 -216 -44 -204 L-28 -200 Q-6 -214 -6 -240 Q-6 -258 -18 -268Z','cr2'),ln('M4 -254 Q14 -232 0 -208 M28 -240 Q34 -226 24 -210','cr2',5)]
    s+= [ln('M-34 -290 Q-78 -262 -86 -222','te',19),ln('M-90 -222 L-64 -200','p1',13),el(-56,-199,13,9,'p1'),re(-96,-226,15,6,'cr'),ln('M12 -206 L-10 -202','p1',12)]
    s+= [el(-56,-248,25,23,'cr2'),el(-55,-247,20,18,'p1'),poly('M-74 -254 Q-68 -272 -48 -268 Q-38 -264 -36 -252 Q-52 -262 -74 -254Z','terra'),el(-31,-229,7,6,'p1')]
    return [g(PX,PY,s,K)]
def fita(): return [laco(PX+20*K,PY-424*K,.78,14)]
def tacos(): return [re(0,PISO,T,170,'ferr')]
C=[('parede',lambda:[]),('marcas dos quadros',marcas),('frisos',frisos),('porta',porta),('pista: porta sem maçaneta',furo),('caixote e tapete enrolado',caixote),('vão da janela',janela),('noite e lua',noite),('caixilho',caixilho),('assoalho',tacos),('tapete',tapete),('cortinas',cortina),('samambaia',samambaia),('mesinha',mesinha),('pista: porta-retratos vazio',moldurinha),('gato',gato),
 ('abajur',abajur),('cesto de costura',cesto),('pista: cesto sem linha',dentro_do_cesto),('poltrona',poltrona),('Clara na poltrona',clara),('bebê',bebe),('fita de Clara',fita)]
ORDEM=('caixote e tapete enrolado','assoalho')
C.insert([n for n,_ in C].index('tapete'),C.pop([n for n,_ in C].index('caixote e tapete enrolado')))
nomes=[n for n,_ in C]; baile.nomes=nomes
NO=[34,4,27,48]; SO=('pista: porta sem maçaneta','pista: porta-retratos vazio','pista: cesto sem linha','Clara na poltrona','bebê','fita de Clara')
def mistura(frio,quente,b): return np.where(quente[1]+(b-.5)*.5>frio[1],quente[0],frio[0])
def pinta(L,i):
    dx=i*W; y,x=np.mgrid[0:162,0:288]; X=x*4+dx; Y=y*4; b=BAY[y%4,x%4]; e=lambda x0,y0,a,c,f=1:np.clip(1-np.hypot((X-x0)/a,(Y-y0)/c),0,1)*f
    lua=e(JX,300,900,620,3.0)+e(430,60,330,260,.9)+.45; lamp=e(LX-60,210,640,470,4.2)
    listra=((X//4)%14<1)*-.45+(((X//4)%14==7)&((Y//4)%10<2))*.7                                                              # papel de parede: filete e florzinha
    L[0]=mistura((degrade(.35+lua+listra+(.5-b)*.35,('ameixa','tpp','tp','te2','ceu1')),lua*.55+.2),(degrade(.6+lamp+listra+(.5-b)*.35,('vinho','uva','ros','lar','pes','luz')),lamp),b)
    k=nomes.index('vão da janela'); ceu=degrade(.5+e(JX+52,178,190,190,2.9)+Y/520+(.5-b)*.3,('ameixa','tpp','tp','te2','ceu1')); L[k]=np.where(L[k]==N().index('tp'),ceu,L[k])
    # tábuas do assoalho; a lua desenha a janela no chão, o abajur esquenta o canto
    m=np.array([0,12,28,48,74,106,160]); fy=Y-PISO; t=np.clip(np.searchsorted(m,fy,'right')-1,0,5); lg=150+t*40; u=X+t*131; r=np.random.RandomState(6).uniform(-.35,.35,(6,60))[t,(u//lg).astype(int)%60]; junta=((fy-m[t]<4)&(fy>3))|((u%lg<4)&(fy>11))
    q=X-(JX-(fy-10)*1.15); vao=(fy>14)&(fy<148)&(np.abs(q)<166+fy*.5); cruz=(np.abs(q)<8)|(np.abs(np.abs(q)-(88+fy*.25))<5)|(np.abs(fy-62)<5)
    fr=.95+r+e(JX,560,760,170,.9)+np.where(vao&~cruz,2.0,0)-junta*.8; qt=e(LX-200,585,620,150,3.6)
    ch=mistura((degrade(fr+(.5-b)*.4,('ameixa','tpp','tp','te2','ceu1','cr2')),fr*.5+.15),(degrade(.7+qt+r-junta*.8+(.5-b)*.4,('vinho','ferr','terra','lar','pes')),qt),b); k=nomes.index('assoalho'); L[k]=np.where(L[k]>=0,ch,L[k])
def rosto_clara(c,x,y):
    """olhos baixos e sorriso; tira o corado da cabeça comum, que em rosto grande encosta no nariz"""
    q=c[y+1:y+9,x-11:x+5]; q[q==N().index('ros')]=N().index('p1')
    for m,u,v in((['vv'],-7,-3),(['vv'],0,-3),(['.a.','a.a'],-8,0),(['.aa.','a..a'],-1,0),(['p'],-3,2),(['rr'],-8,3),(['rr'],1,3),(['v..v','.vv.'],-5,5)): carimbo(c,m,x+u,y+v,cor)
def rosto_bebe(L,dx):
    c=L[nomes.index('bebê')]; x,y=int(PX-57*K-dx)//4,int(PY-245*K)//4
    if 9<x<279: carimbo(c,['aa.aa'],x-3,y,cor); carimbo(c,['v'],x-1,y+3,cor); carimbo(c,['r...r'],x-3,y+2,cor)
cor=baile.cor
if __name__=='__main__':
    for i in range(3):
        dx=i*W; ROSTOS.clear(); L=raster([f() for _,f in C],dx); pinta(L,i)
        for cam,x,y,*_ in ROSTOS:
            if 11<(x-dx)//4<277: rosto_clara(L[nomes.index(cam)],int(x-dx)//4,int(y)//4)
        rosto_bebe(L,dx); exporta(f'colo{i+1}',1945,nomes,L,SO,NO if i==2 else None)
