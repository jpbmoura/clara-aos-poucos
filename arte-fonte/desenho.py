"""O desenho secreto, para quem acha as 30 pistas: Clara, aos 8 anos, desenhou a família à mesa. Giz de cera sobre papel; vermelho, só na fita."""
from motor import *
R=random.Random(1926)
def giz(pts,c,w=9,fecha=0):
    """traço de criança: passa pelos pontos, tremido"""
    q=[(x+R.uniform(-3,3),y+R.uniform(-3,3)) for x,y in pts]; q+=[q[0]] if fecha else []; d=f'M{q[0][0]:.0f} {q[0][1]:.0f}'
    for (a,b),(e,f) in zip(q,q[1:]): d+=f' Q{(a+e)/2+R.uniform(-5,5):.0f} {(b+f)/2+R.uniform(-5,5):.0f} {e:.0f} {f:.0f}'
    return ln(d,c,w)
def bola(x,y,rx,ry,c,w=8): return giz([(x+rx*math.cos(a),y+ry*math.sin(a)) for a in [k*math.pi/5-1.4 for k in range(11)]],c,w)
def rabisco(x0,y0,x1,y1,c,passo=11,w=8,forma=None):
    """pinta por dentro num vaivém que falha e passa da linha"""
    p=[]; k=0; y=y0
    while y<y1:
        t=(y-y0)/(y1-y0); a,b=forma(t) if forma else(x0,x1); p.append(((a if k%2 else b)+R.uniform(-6,6),y)); y+=passo; k+=1
    return giz(p,c,w)
def casa():
    s=[rabisco(0,40,1152,40,'te2')] if 0 else []
    s+= [giz([(150,236),(566,34),(1004,240)],'ferr',11),giz([(150,238),(1006,240)],'ferr',11),giz([(196,240),(190,590)],'ferr',11),giz([(960,240),(968,590)],'ferr',11)]
    s+= [rabisco(0,70,0,232,'lar',17,9,lambda t:(560-390*t,574+400*t))]
    s+= [giz([(792,128),(792,52),(850,52),(850,162)],'ferr',9),giz([(822,40),(840,22),(818,10),(850,-4)],'cin',8)]
    return s
def fora():
    s=[bola(74,82,44,42,'am',9),rabisco(40,56,108,112,'am',12,10)]+[giz([(74+58*math.cos(a),82+56*math.sin(a)),(74+88*math.cos(a),82+84*math.sin(a))],'am',8) for a in [k*.7+.1 for k in range(9)]]
    s+= [giz([(56,76),(60,74)],'ameixa',7),giz([(88,76),(92,74)],'ameixa',7),giz([(56,96),(74,106),(94,94)],'ameixa',6)]
    for x,y in((286,74),(1010,60)): s+= [giz([(x-50,y+16),(x-46,y-10),(x-14,y-22),(x+18,y-14),(x+48,y-4),(x+50,y+18),(x-50,y+18)],'ceu1',8)]
    s+= [giz([(1066,590),(1062,430)],'terra',15),giz([(1082,590),(1080,430)],'terra',9),bola(1070,372,62,74,'gr3',9),rabisco(1020,316,1120,434,'gr2',15,10)]+[bola(1070+a,370+b,8,8,'lar',7) for a,b in((-30,-20),(22,-34),(6,26),(38,16))]
    s+= [giz([(x,612),(x+7,588),(x+13,614),(x+22,590),(x+28,612)],'gr2',7) for x in range(4,1150,46)]+[giz([(0,616),(300,612),(700,618),(1152,612)],'gr3',9)]
    for x,c in((58,'pes'),(112,'te'),(1010,'am'),(1130,'pes')): s+= [giz([(x,604),(x+2,556)],'gr3',7)]+[bola(x+2+12*math.cos(a),548+12*math.sin(a),7,7,c,6) for a in(0,1.6,3.1,4.7)]+[bola(x+2,548,3,3,'terra',6)]
    return s
def rosto(x,y,r,olhar=1):
    return [el(x,y,r,r*1.02,'p1'),bola(x,y,r,r*1.02,'p3',6),giz([(x-r*.38,y-r*.18),(x-r*.36,y-r*.02)],'ameixa',8),giz([(x+r*.38,y-r*.18),(x+r*.36,y-r*.02)],'ameixa',8),giz([(x-r*.42,y+r*.34),(x,y+r*.58),(x+r*.44,y+r*.32)],'vinho',6),el(x-r*.62,y+r*.24,r*.16,r*.13,'ros'),el(x+r*.62,y+r*.24,r*.16,r*.13,'ros')]
def gente():
    s=[]
    # pai: grande, de bigode
    x=312; s+= [rabisco(0,356,0,476,'tp',11,10,lambda t:(x-40-14*t,x+40+14*t)),giz([(x-40,352),(x-56,474)],'tpp',7),giz([(x+40,352),(x+56,474)],'tpp',7),giz([(x-44,372),(x-92,430)],'tp',12),giz([(x+44,372),(x+78,436)],'tp',12)]+rosto(x,304,48)
    s+= [giz([(x-46,288),(x-34,258),(x-4,250),(x+30,256),(x+46,286)],'ameixa',13),giz([(x-30,266),(x,256),(x+30,268)],'ameixa',12),giz([(x-28,330),(x-12,322),(x,328),(x+12,322),(x+28,330)],'ameixa',9)]+[giz([(x,364+k*24),(x+3,366+k*24)],'am',8) for k in range(4)]
    # mãe: coque e vestido roxo
    x=486; s+= [rabisco(0,366,0,476,'uva',11,10,lambda t:(x-34-22*t,x+34+22*t)),giz([(x-34,362),(x-58,474)],'vinho',7),giz([(x+34,362),(x+58,474)],'vinho',7),giz([(x-40,382),(x-80,436)],'uva',11),giz([(x+38,382),(x+78,430)],'uva',11)]+rosto(x,318,44)
    s+= [bola(x+2,260,17,15,'lar',10),giz([(x-44,316),(x-42,284),(x-14,270),(x+18,270),(x+42,286),(x+46,318)],'terra',13),giz([(x-30,284),(x,276),(x+30,286)],'terra',12)]+[giz([(x-14,364),(x,374),(x+14,364)],'cr',8)]
    # Clara: do tamanho da mãe, no desenho dela mesma, com a fita
    x=664; s+= [rabisco(0,372,0,476,'te',11,10,lambda t:(x-30-26*t,x+30+26*t)),giz([(x-30,368),(x-58,474)],'te2',7),giz([(x+30,368),(x+58,474)],'te2',7),giz([(x-34,384),(x-76,430)],'te2',10),giz([(x+34,384),(x+84,424)],'te2',10)]
    s+= [giz([(x-46,312),(x-56,384)],'terra',14),giz([(x+46,312),(x+56,384)],'terra',14),giz([(x-38,330),(x-44,388)],'ferr',9)]+rosto(x,322,46)
    s+= [giz([(x-48,320),(x-44,286),(x-16,270),(x+18,270),(x+46,288),(x+48,322)],'terra',13),giz([(x-34,290),(x,278),(x+34,292)],'terra',13)]
    # Helena: pequena, de cabelo preto, na cadeira alta
    x=832; s+= [rabisco(0,424,0,476,'lar',11,10,lambda t:(x-24-14*t,x+24+14*t)),giz([(x-28,430),(x-58,410)],'lar',9),giz([(x+28,430),(x+56,404)],'lar',9),giz([(x+46,470),(x+50,380)],'palha2',8)]+rosto(x,386,36)
    return s+[giz([(x-38,404),(x-40,366),(x-14,344),(x+16,344),(x+38,364),(x+40,404)],'ameixa',13),giz([(x-28,362),(x,354),(x+28,364)],'ameixa',12)]
def fita():
    x,y=684,262; f=lambda p,c,w:giz(p,c,w); return [poly(f'M{x} {y} L{x-34} {y-24} L{x-36} {y+18}Z','fita'),poly(f'M{x} {y} L{x+36} {y-22} L{x+34} {y+20}Z','fita'),f([(x,y),(x-36,y-24),(x-36,y+18),(x,y)],'fita',7),f([(x,y),(x+36,y-22),(x+36,y+20),(x,y)],'fita2',7),el(x,y,8,9,'fita2')]
def mesa():
    s=[re(222,474,712,20,'cr2'),giz([(218,476),(560,470),(940,476)],'terra',12),giz([(220,496),(560,492),(938,496)],'terra',9),rabisco(230,478,930,492,'palha',7,6),giz([(256,498),(248,596)],'terra',14),giz([(900,498),(910,598)],'terra',14)]
    s+= [giz([(222+k*51,500),(247+k*51,524),(272+k*51,500)],'ceu1',7) for k in range(14)]
    for x in(312,486,664,832): s+= [el(x,464,40,11,'cr'),bola(x,464,40,11,'te2',6),giz([(x-14,456),(x-4,448),(x+8,450),(x+16,457)],'gr2',9),giz([(x-2,454),(x+8,456)],'lar',8),giz([(x+50,470),(x+54,446)],'cin2',6)]
    x=574; s+= [giz([(x-12,470),(x-15,438),(x+15,438),(x+12,470)],'tp',8)]+[giz([(x+a*.4,438),(x+a,b+10)],'gr3',6) for a,b in((-20,404),(2,392),(24,402))]+[bola(x+a,b,9,9,c,8) for a,b,c in((-20,402,'pes'),(2,390,'am'),(24,400,'pes'))]
    # lâmpada e, na parede, um quadro pequeno
    return s+[giz([(574,240),(574,262)],'cin2',5)]
C=[('papel',lambda:[re(0,0,W,H,'cr')]),('fora',fora),('casa',casa),('gente',gente),('fita de Clara',fita),('mesa',mesa)]
def pinta(L):
    y,x=np.mgrid[0:162,0:288]; r=np.random.RandomState(5); I=N().index
    # o giz pega só no alto do papel: falhas na trama
    gr=(r.rand(162,288)*.55+(BAY[y%4,x%4])*.45); alto=np.repeat(np.repeat(r.rand(81,144),2,0),2,1)*.35+gr*.65
    for k in range(1,len(L)):
        pele=np.isin(L[k],[I('p1'),I('ros'),I('cr'),I('cr2')]); fino=.80 if C[k][0]!='fita de Clara' else .97; L[k]=np.where((L[k]>=0)&~pele&(alto>fino*.78),-1,L[k])
    b=np.minimum(np.minimum(x,287-x),np.minimum(y,161-y)); p=np.full((162,288),I('cr')); p[(r.rand(162,288)>.975)]=I('cr2'); p[b+r.rand(162,288)*5<5]=I('cr2'); p[b+r.rand(162,288)*3<2]=I('cr3')
    for v in(143,144): p[:,v]=np.where(r.rand(162)>.35,I('cr2' if v==144 else 'cr3'),p[:,v])                                   # vincos de folha dobrada
    p[80]=np.where(r.rand(288)>.4,I('cr3'),p[80]); p[81]=np.where(r.rand(288)>.5,I('cr2'),p[81]); L[0]=p
if __name__=='__main__':
    L=raster([f() for _,f in C]); pinta(L); v=L[0].copy()
    for c in L[1:]: v=np.where(c>=0,c,v)
    p=pal(1926); Image.fromarray(p[v]).save(OUT/'desenho_clara.png'); us=np.unique(v); us=sorted(set(us)|set(np.unique(np.array(L)[np.array(L)>=0]))); mp=np.zeros(len(P)+1,np.uint8); cs=[('transparente',(0,0,0))]
    for k in us: mp[k]=len(cs); cs.append((N()[k],tuple(int(c) for c in p[k])))
    ase.grava(OUT/'desenho_clara.aseprite',288,162,cs,[(n,1,np.where(c>=0,mp[c],0),0) for (n,_),c in zip(C,L)]); print('ok',len(cs)-1)
