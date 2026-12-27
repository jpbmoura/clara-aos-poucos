"""Manchas e nós em tinta viva. Uma folha por tipo, em manchas/<tipo>.png:
  linhas   cinco níveis de vida (cheia a quase vazia), clarão do golpe e contorno
  colunas  quatro fases do balanço para cada variante (na farpa, a variante é a direção: 16, começando na direita)
O tamanho da célula é a altura dividida por sete. Um pixel vale 4 pixels da tela em 1080p."""
import math, sys; sys.path[:0]=['/tmp/arte','/tmp/arte/final']
import numpy as np, ase
from pathlib import Path
from PIL import Image
OUT=Path(__file__).parent/'manchas'; OUT.mkdir(exist_ok=True)
FASES,VIDA=4,5; FORA=(5,6,12); BRANCO=(255,250,240)
BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.47
h=lambda s:tuple(int(s[i:i+2],16) for i in(1,3,5))
# vazio (a parte já perdida), corpo, brilho, borda
AZUL=("#0b1220","#24427a","#4a7cc0","#b4d6f6"); NOITE=("#060b16","#1a3468","#3767a8","#9ccbf6")
T=dict(comum=(5.6,3,AZUL),borrao=(9.8,2,AZUL),farpa=(6.4,16,("#24304a","#7f9fc8","#d6e8f8","#ffffff")),verniz=(7.4,2,("#0c140e","#23382a","#64786a","#b4ff5c")),gota=(4.4,1,("#0c3540","#1f9a98","#6fe8d8","#dcfff8")),
 mestre=(11.4,1,("#1b0d33","#512a8c","#9a70e0","#dfcaff")),gemea=(6.2,2,("#2a1030","#7d3a86","#c983cf","#f6d2f4")),ouro=(5.6,2,("#4a2c10","#c98a24","#ffd05c","#fff3c4")),pingo=(2.6,1,("#1c3a68","#6fa8ff","#cfe4ff","#eef6ff")),
 balanco=(7.4,3,("#0f2a1c","#2f7040","#7cc060","#dff5c4")),
 fila=(6.2,4,("#2b2a2e","#8d8672","#d9d1b4","#fffbe8")),
 roda=(7.4,5,("#3a1526","#a3466c","#e88fa8","#ffe0e8")),
 trem=(7.4,3,("#3a2010","#9a5a2c","#d9a066","#ffe2b8")),
 peca=(7.0,1,("#3a3118","#b59a55","#eadfae","#fffbe8")),poca=(17,2,("#0c3540","#17616b","#2f9a9c","#8fe6dc")),folha=(4.6,2,("#0f2a1c","#3f8a4c","#8fd070","#eaffd8")),
 borra=(7.0,2,("#3a4a78","#c9d8f2","#ffffff","#5f86d8")),laco=(3.4,1,("#5a2a20","#e08a62","#ffcfae","#fff1e4")),passageira=(5.4,2,("#3a2010","#b06a34","#e8b478","#ffe9cc")),
 no_1=(23,1,NOITE),no_2=(23,1,NOITE),no_3=(23,1,NOITE),no_4=(17.4,2,NOITE),no_5=(21.5,3,NOITE),no_6=(20.6,1,NOITE),no_7=(21.5,3,NOITE),no_8=(21,1,NOITE),
 abrigo=(9.8,1,("#3a1a1e","#a85a4c","#eda07c","#ffe6d2")),no_9=(21,2,NOITE),no_10=(22,1,NOITE))
VEIO=dict(no_1="#e3ad3c",no_2="#e6dcc4",no_3="#3fc4b8",no_4="#e2958f",no_5="#8fc46a",no_6="#dba45a",no_7="#d0608a",no_8="#b4bcd4",no_9="#e58f3f",no_10="#fff6e0",trem="#3a2010",abrigo="#f6c6a4",roda="#ffe0e8",mestre="#c4a4ff",borrao="#4a7cc0")      # nos nós, a cor da tinta do quadro
PALETA=("#e3ad3c","#e6dcc4","#3aa99f","#d68a86","#6d9a4e","#b9803a","#94365a","#8791a8","#e58f3f")      # as tintas dos nove quadros anteriores, no nó de O Ateliê
PENDE=('balanco','no_5'); GIRA=dict(roda=3,no_7=3)      # variantes: girando para um lado, parada, para o outro; na roda, mais duas para quem perdeu o par
def corpo(tipo,r,var,fase,yy,xx):
    """devolve máscara, distância ao centro (1 na borda) e o rascunho usado para os veios"""
    if tipo in PENDE: xx=xx+(var-1)*.42*yy; semente=0                            # variantes: indo para a esquerda, parada, indo para a direita
    else: semente=var
    rs=np.random.RandomState(sum(map(ord,tipo))*7+semente*13); t=fase/FASES*2*math.pi; a=np.arctan2(yy,xx); f=rs.uniform(0,6.28,8)
    w=1+.12*np.sin(3*a+f[0]+.35*math.sin(t))+.08*np.sin(5*a+f[1]+.5*math.cos(t))+.045*np.sin(8*a+f[2]+.6*math.sin(t+1))
    if tipo=='farpa':
        an=var/16*2*math.pi; u,v=xx*math.cos(an)+yy*math.sin(an),-xx*math.sin(an)+yy*math.cos(an); k=1+.08*math.sin(t)
        d=np.where(u>0,np.hypot(u*.55/k,v*(1.1+np.maximum(u,0)*.12)),np.hypot(u*k,v*1.25))/r*1.1; m=d<=1
        b=np.hypot(u+r*(1.55+.12*math.sin(t)),v-1.5*math.cos(t))<1.1; return m|b,np.where(b,.9,d),f
    if tipo=='peca': d=np.hypot(xx,yy)/(r*(1.02+.30*np.cos(5*(a+math.pi/2)+.3*math.sin(t)))); return d<=1,d,f      # estrela do móbile
    if tipo=='folha': an=.7 if var==0 else -.7; an+=.18*math.sin(t); u,v=xx*math.cos(an)+yy*math.sin(an),-xx*math.sin(an)+yy*math.cos(an); d=np.hypot(u/(r*1.35),v/(r*.72*(1-np.clip(abs(u)/(r*2.2),0,.7)))); return d<=1,d,f
    if tipo=='laco': d=np.hypot(xx,yy)/(r*(1+.10*math.sin(t))); d=np.where(d<.42,1.2,d); return d<=1,d,f      # anel: o que vai e volta
    if tipo=='poca': d=np.hypot(xx,yy*1.12)/(r*(w*.35+.68)); return d<=1,d,f
    if tipo=='passageira': b=np.hypot(xx,yy+r*.75)/(r*.62); d=np.minimum(b,np.maximum(abs(xx)/(r*(.55+.12*(yy/r+1))),abs(yy-r*.35)/(r*(.95+.05*math.sin(t))))); return d<=1,d,f      # vulto de pé, com chapéu
    if tipo=='gota': k=1+.07*math.sin(t); d=np.where(yy<0,np.hypot(xx*(1.1-yy*.28),yy*.62/k),np.hypot(xx,yy))/r; return d<=1,d,f
    if tipo=='pingo': d=np.hypot(xx,yy)/(r*(1+.12*math.sin(t))); return d<=1,d,f
    if tipo=='no_1': w*=1+.16*np.cos(2*a)-.04                                    # dois lóbulos, como duas alianças
    if tipo=='no_2': w*=np.where(yy<0,1.0,.9)
    if tipo=='no_3': w*=1+.10*np.sin(9*a+2*math.sin(t))                          # beira ondulada
    lado=-1 if var==0 else 1
    if tipo=='no_4': w*=np.where(xx*lado<0,1.0,1.0)
    d=np.hypot(xx,yy)/(r*w)
    if tipo=='no_4':                                                             # metades: o lado de dentro é um rasgo
        corte=r*.42+1.6*np.sin(yy*.9+f[4]); d=np.maximum(d,1+(-lado*xx-corte)/r*2.2)
    if tipo=='fila':                                                             # papel: líder em estrela, meio redonda, última dentro de um anel, solta espichada
        if var==0: d=np.hypot(xx,yy)/(r*(1.12+.40*np.cos(5*(a+math.pi/2)+.25*math.sin(t))))
        if var==1: d=np.hypot(xx,yy)/(r*.86*(1+.05*math.sin(t)))
        if var==2: q=np.hypot(xx,yy)/r; k=1.36+.05*math.sin(t); d=np.where(q<.80,q/.80,1+np.maximum(abs(q-k)-.19,-.15))
        if var==3: d=np.hypot(xx*(.80+.1*math.sin(t)),yy*(1.35-.1*math.sin(t)))/(r*w)
    if tipo=='abrigo':                                                           # manta enrolada, que respira, com a franja embaixo
        ar=1+.03*math.sin(t); d=np.hypot(xx*.94/ar,yy*1.16*ar)/r; b=(np.abs(xx)<r*.74)&(yy>r*.4)&(yy<r*1.02-np.abs(xx)*.22)&(np.round(xx-.5)%4<2); d=np.where(b&(d>1),.92,d)
    if tipo=='no_10': d=np.hypot(xx,yy*1.06)/(r*(1+.05*np.sin(3*a+f[0]+.35*math.sin(t))+.035*np.sin(5*a+f[1]+.5*math.cos(t))))
    if tipo=='no_9':                                                             # encolhido, ou aberto em pétalas
        if var==0: d=np.hypot(xx,yy)/(r*.80*(1+.05*np.sin(3*a+f[0]+.3*math.sin(t))))
        else: d=np.hypot(xx,yy)/(r*(1.0+.13*np.cos(5*(a-math.pi/2+.12*math.sin(t)))))
    if tipo in GIRA and var<GIRA[tipo]:                                          # redemoinho: braços curvos para trás do giro; parada, retos
        n=5 if tipo=='roda' else 7; am=.21 if tipo=='roda' else .13; gira=(1-var)*t/n          # as quatro fases fecham um braço de volta
        d=np.hypot(xx,yy)/(r*(1+am*np.cos(n*(a-gira-(var-1)*1.25*np.hypot(xx,yy)/r)+(.4*math.sin(t) if var==1 else 0))))
    if tipo=='trem':                                                             # 0 locomotiva para a esquerda, 1 para a direita, 2 vagão
        t2=.4*math.sin(t); u=xx if var!=1 else -xx; caixa=np.maximum(abs(u)/(r*1.22),abs(yy+t2*.5)/(r*.74))
        if var==2: d=np.maximum(caixa,(abs(u)/(r*1.22)+abs(yy)/(r*.74))/1.72)
        else: d=np.minimum(np.where(u<0,np.hypot(u/(r*1.42),(yy+r*.1)/(r*.72)),np.maximum(u/(r*1.1),abs(yy+r*.12)/(r*.98))),np.minimum(np.maximum(abs(u+r*.62)/1.9,np.where(yy<0,-yy/(r*1.3+t2),9)),np.maximum(abs(u+r*.95-yy*.12)/(r*.62),abs(yy-r*.52)/(r*.26))))
        for q in(-.62,.62): d=np.minimum(d,np.hypot(u-q*r,yy-r*.78+t2*(1 if q<0 else -1)*.6)/(r*.36))      # rodas de tinta
    if tipo=='roda' and var>2: d=np.where((xx<0)==(var==3),np.hypot(xx,yy)/r,np.hypot(xx,yy)/r*1.55+.12*np.sin(yy*1.7+f[3]))      # sem par: metade comida
    m=d<=1
    if tipo=='fila' and var==2: m=(q<=.80)|(abs(q-k)<=.19); d=np.where(q<=.80,d,.9)
    n=dict(no_1=3,no_2=6,no_3=3,no_4=3,no_5=4,no_6=5,balanco=2,fila=(0,1,0,3)[min(var,3)],roda=0 if var<3 else 2,no_7=0,no_8=5,trem=0,abrigo=0,no_9=3,no_10=4).get(tipo,max(1,int(r//5)))
    for i in range(n):                                                           # escorridos
        px=(-.72+1.44*(i+.5)/n)*r*.95+rs.uniform(-1,1) if n>2 else (0 if tipo=='fila' else rs.uniform(-.6,.6)*r)
        if tipo=='no_4' and -lado*px>r*.3: continue
        L=r*rs.uniform(*((1.15,1.5) if tipo=='no_2' else (.80,1.0) if tipo=='no_9' and var==0 else (.95,1.3)))+max(1,r*.07)*math.sin(t+i*1.7); lw=.8+r/17
        e=((abs(xx-px)<lw)&(yy>0)&(yy<L))|(np.hypot(xx-px,yy-L)<lw+.75); d=np.where(e&~m,.9,d); m|=e
    for i in range(0 if tipo in('trem','abrigo') or tipo=='no_9' and var==0 or tipo in('fila','roda') and var<3 else max(2,int(r//5))):                                            # respingos soltos
        b=rs.uniform(0,6.28); q=r*(rs.uniform(1.3,1.45)+.06*math.sin(t+i*2)); s=rs.uniform(.75,1.05+r/18)
        if tipo=='no_4' and -lado*math.cos(b)>.3: continue
        e=np.hypot(xx-q*math.cos(b),yy-q*math.sin(b))<s; d=np.where(e&~m,.9,d); m|=e
    return m,d,f
def veios(tipo,r,xx,yy,d,fase,var=0):
    t=fase/FASES*2*math.pi
    if tipo=='no_1': return (abs(np.hypot(xx+r*.27,yy)-r*.40)<.95)|(abs(np.hypot(xx-r*.27,yy)-r*.40)<.95)
    if tipo=='no_2': return ((np.round(xx)%8==0)&(yy>-r*.35)&(d<.8))|((abs(yy+r*.38)<.9)&(d<.8))
    if tipo=='no_3': return (np.abs((yy+2.2*np.sin(xx*.42+t))%9-4.5)<.7)&(d<.82)
    if tipo=='no_4': return (np.abs(np.hypot(xx,yy+r*.1)%6.2-3)<.6)&(d<.8)
    if tipo=='no_5': u=xx+(var-1)*.42*yy; return ((abs(abs(u)-r*.44)<.6)&(yy<r*.34)&(d<.84))|((abs(yy-r*.34)<1.2)&(abs(u)<r*.6))      # cordas e tábua
    if tipo=='trem': return (abs(yy+r*.12)<1.6)&(abs(abs(xx)-r*.55)<1.6) if var==2 else (abs(yy+r*.35)<1.6)&(abs((xx if var==0 else -xx)-r*.55)<1.6)      # janelas
    if tipo=='no_8': return (d<.9)&(np.maximum(abs(xx)/(r*.52),abs(yy)/(r*.60))<=1)&((np.maximum(abs(xx)/(r*.52),abs(yy)/(r*.60))>.86)|(abs(xx)<.9)|(abs(yy+r*.12)<.9))      # uma janela
    if tipo=='no_7': h=np.hypot(xx,yy); return (np.cos(3*(np.arctan2(yy,xx)-(var-1)*1.9*h/r)+t*.35)>.86)&(h>r*.2)&(d<.84)      # três voltas de vestido
    if tipo=='roda' and var<3: h=np.hypot(xx,yy); return (abs(h-r*.5)<.6)&(np.sin(np.arctan2(yy,xx)*2-(1-var)*t)>-.3)
    if tipo=='abrigo': h=np.hypot(xx,yy); return (d<.86)&(np.abs(((h/r*2.3-np.arctan2(yy,xx)/(2*math.pi)+.1*math.sin(t))%1)-.5)<.13)      # volta da manta
    if tipo=='no_9':
        h=np.hypot(xx,yy); w=np.arctan2(yy,xx)
        if var==0: return (d<.88)&(np.abs(((h/r*3.1-w/(2*math.pi)+.1*math.sin(t))%1)-.5)<.11)                                           # enrolado em si mesmo
        return (abs(h-r*.30)<.8)|(h<r*.13)|((np.cos(5*(w-math.pi/2+.12*math.sin(t)))>.95)&(h>r*.42)&(d<.84))                                       # aberto: a luz no meio e um veio por pétala
    if tipo=='no_10': return borroes(r,xx,yy,t)>=0
    if tipo=='no_6': return ((abs(np.hypot(xx,yy)%6.4-3.2)<.75)&(d<.82))&(np.sin(np.arctan2(yy,xx)*6+t*.5)>-.6)                      # roda de giz
    if tipo in VEIO and tipo not in('roda','trem'): return (np.sin((xx*.55+yy*1.1)*9/r+1)>.92)&(d<.78)
    return np.zeros_like(d,bool)
def borroes(r,xx,yy,t):
    """as tintas dos nove quadros, em roda, como numa paleta; devolve qual delas está em cada pixel"""
    q=np.full(xx.shape,-1)
    for i in range(9):
        b=-math.pi/2+i*2*math.pi/9; ex=np.hypot(xx-r*.60*math.cos(b),yy-r*.60*math.sin(b)); q[ex<2.5+.35*math.sin(t+i*2.1)]=i
    return q
def folha(tipo):
    r,nv,c=T[tipo]; K=[FORA,BRANCO]+[h(x) for x in c]+[h(VEIO.get(tipo,c[2]))]+[h(k) for k in PALETA if tipo=='no_10']; lado=int(math.ceil(r*(3.5 if r>4 and tipo not in('gota',) else 2.9)/2)*2)+4
    F=np.zeros((lado*(VIDA+2),lado*nv*FASES),np.uint8); y,x=np.mgrid[0:lado,0:lado]; yy,xx=y-lado/2+.5,x-lado/2+.5
    if tipo not in('farpa','pingo'): yy=yy+r*.12
    for v in range(nv):
        for fase in range(FASES):
            m,d,f=corpo(tipo,r,v,fase,yy,xx); e=np.pad(m,1); viz=lambda op:op(op(e[:-2,1:-1],e[2:,1:-1]),op(e[1:-1,:-2],e[1:-1,2:])); dentro=viz(np.logical_and); fora=viz(np.logical_or)&~m
            assert not(m[0].any() or m[-1].any() or m[:,0].any() or m[:,-1].any()),(tipo,'não cabe na célula')
            ve=veios(tipo,r,xx,yy,d,fase,v); g=np.hypot(xx+r*.34,yy+r*.36)/(r*.36)+(9 if tipo=='poca' else 0)      # a poça é rasa: sem o brilho de gota
            for k in range(VIDA+2):
                q=np.zeros((lado,lado),np.uint8)
                if k<VIDA:
                    vida=1-k/VIDA; furo=(np.hypot(xx-r*.1,yy-r*.14)/r)+BAY[y%4,x%4]*.16<.92*math.sqrt(1-vida)+.02
                    q[fora]=1; q[m]=4; q[m&(d<.62)&(yy<r*.1)&(xx<r*.25)&(BAY[y%4,x%4]>.0)]=5 if r>5 else 4
                    q[ve&m]=7; q=np.where(ve&m,8+borroes(r,xx,yy,fase/FASES*2*math.pi),q).astype(np.uint8) if tipo=='no_10' else q; tinta=q.copy(); q[furo&m]=3; q[(g<1)&(d<.86)]=5; q[(g<.5)&(d<.86)]=6; q[m&~dentro]=6; q=np.where((tinta>=8)&~furo,tinta,q).astype(np.uint8)
                    if k==VIDA-1: q[(g<1)&(d<.86)]=4
                elif k==VIDA: q[m]=2
                else: q[m&~dentro]=6
                F[k*lado:(k+1)*lado,(v*FASES+fase)*lado:(v*FASES+fase+1)*lado]=q
    pal=np.array([(0,0,0,0)]+[(*k,255) for k in K],np.uint8); Image.fromarray(pal[F]).save(OUT/f'{tipo}.png')
    nomes=['transparente','fora','clarão','vazio','corpo','brilho','borda','veio']+[f'tinta {i+1}' for i in range(9) if tipo=='no_10']; lin=[f'vida {5-i} de 5' for i in range(5)]+['clarão','contorno']; faixa=np.arange(F.shape[0])[:,None]//lado
    ase.grava(OUT/f'{tipo}.aseprite',F.shape[1],F.shape[0],list(zip(nomes,[(0,0,0)]+K)),[(lin[k],1,np.where(faixa==k,F,0),0) for k in range(7)])
    return lado
if __name__=='__main__':
    if sys.argv[1:]: print([(t,folha(t)) for t in sys.argv[1:]]); sys.exit()      # só as folhas pedidas
    ims=[]
    for t in T: print(t,folha(t)); ims.append(Image.open(OUT/f'{t}.png'))
    c=Image.new('RGB',(1500,1060),(58,66,78)); X=Y=10; alt=0
    for t,im in zip(T,ims):
        l=im.height//7; a=im.crop((0,0,l*(1 if t!='farpa' else 1),im.height)); z=3
        q=Image.new('RGBA',(l*7,l)); [q.paste(im.crop(((k%4)*l,k*l,(k%4+1)*l,k*l+l)),(k*l,0)) for k in range(7)]; q=q.resize((q.width*z,q.height*z),0)
        if X+q.width>1490: X=10; Y+=alt+6; alt=0
        c.paste(q,(X,Y),q); X+=q.width+10; alt=max(alt,q.height)
    c.save('/tmp/arte/ver.png')
