"""Imagens da loja e da biblioteca da Steam. A cena é a mesma dos quadros, em vetor, redesenhada no tamanho de cada peça,
com sujeira, azul e cor por cima como no jogo. Ver ferramentas/loja/LEIAME.md.
Uso: python3 loja.py <pasta> [idioma ...]"""
import os, sys
os.chdir(os.path.dirname(os.path.abspath(__file__))); os.makedirs("/tmp/arte/final",exist_ok=True)      # os módulos leem os .npy daqui e rascunham lá
from motor import *
from PIL import ImageDraw, ImageFont, ImageFilter
RAIZ=Path(__file__).resolve().parent.parent; AQUI=RAIZ/'arte-fonte'
CREME,OURO,FITA,FITA2=(255,241,214),(255,208,92),(229,50,45),(168,28,42)
LACO=["01100000110","11110001111","11111011111","11111111111","01110101110","00011011000","00110001100"]     # o mesmo do menu
NOMES=dict(pt=("Clara,","aos Poucos"),en=("Clara,","Little by Little"))                                     # es e zh: com a conversa da localização

# ---------- o nome do jogo
def linha(t,cor,fonte=None,tam=27):
    f=ImageFont.truetype(str(fonte or RAIZ/'fontes/Jersey15-Regular.ttf'),tam); b=f.getbbox(t)
    im=Image.new('L',(b[2]+2,tam+8)); ImageDraw.Draw(im).text((0,0),t,font=f,fill=255)
    m=np.array(im)>127; return np.dstack([np.full(m.shape,c,np.uint8) for c in cor]+[m.astype(np.uint8)*255])
def apara(a):
    y,x=np.nonzero(a[...,3]); return a[y.min():y.max()+1,x.min():x.max()+1]
def amplia(a,k): return a.repeat(k,0).repeat(k,1)
def cola(fundo,a,x,y):
    h,w=a.shape[:2]; s=fundo[y:y+h,x:x+w]; m=a[...,3:]>0; s[:]=np.where(m,a[:h,:w],s)
def logo(idioma,k1,k2,vao=6,contorno=True,fita=True):
    """k1 e k2: tamanho do pixel da primeira e da segunda linha"""
    a,b=NOMES[idioma]; A=amplia(apara(linha(a,CREME)),k1); B=amplia(apara(linha(b,OURO)),k2)
    kf=max(2,round(k1*.72)); L=np.zeros((7,11,4),np.uint8)
    for j,l in enumerate(LACO):
        for i,c in enumerate(l):
            if c=='1': L[j,i]=(*(FITA2 if i==5 or j==4 else FITA),255)
    L=amplia(L,kf); m=max(k1,k2)*2+4; topo=kf*4 if fita else 0; esq=kf*2 if fita else 0
    w=max(A.shape[1]+esq,B.shape[1]+esq)+2*m; h=topo+A.shape[0]+vao*k2+B.shape[0]+2*m; r=np.zeros((h,w,4),np.uint8)
    base=max(np.nonzero(A[:,:10*k1,3].any(1))[0])+1                                # pé do C: a vírgula desce mais
    cola(r,A,m+esq,m+topo); cola(r,B,m+esq,m+topo+base+vao*k2)
    if fita: cola(r,L,m,m)
    if contorno:
        o=Image.fromarray(r[...,3]); e=max(3,k2*2+1)|1; o=o.filter(ImageFilter.MaxFilter(e)); s=np.array(o)>0; r=np.where((r[...,3:]==0)&s[...,None],np.array((14,10,18,255),np.uint8),r)
    return apara(r)

# ---------- as cenas
def le(nome,corte):
    ns={'__name__':nome}; exec(compile((AQUI/f'{nome}.py').read_text().split(corte)[0],nome,'exec'),ns); return ns
def olho_feliz(x,y,c='ameixa',w=4.5,k=1): return ln(f'M{x-9*k} {y+3*k} Q{x} {y-11*k} {x+9*k} {y+3*k}',c,w)
def boca_cantando(x,y,k=1): return [el(x,y,9*k,11*k,'vinho'),el(x,y+5*k,6*k,5*k,'ros'),re(x-6*k,y-9*k,12*k,5*k,'cr')]
def olho(x,y,k=1): return [el(x,y,6*k,9*k,'ameixa'),re(x-1,y-6*k,4*k,5*k,'cr')]
def rosto_clara(x0,y0,esc):
    return f'<g transform="translate({x0} {y0}) scale({esc})">'+''.join([olho_feliz(-20,-2),olho_feliz(20,-2),ln('M-28 -17 Q-20 -22 -12 -18 M12 -18 Q20 -22 28 -17','ferr',3.4),ln('M-2 5 L3 5','p3',3.4)]+boca_cantando(0,22))+'</g>'
def rosto_augusto(x0,y0,e):
    return f'<g transform="translate({x0} {y0}) scale({e})">'+''.join(olho(-20,-466)+olho(18,-466)+[ln('M-30 -482 Q-20 -488 -10 -483 M8 -483 Q18 -488 28 -482','ameixa',5),ln('M0 -466 L4 -450 L-3 -448','p3',4),poly('M-22 -430 Q-14 -446 0 -439 Q14 -446 22 -430 Q8 -432 0 -434 Q-8 -432 -22 -430Z','ameixa'),ln('M-8 -423 Q0 -418 8 -423','p3',4)])+'</g>'
def rosto_ines(x0,y0,e):
    return f'<g transform="translate({x0} {y0}) scale({-e} {e})">'+''.join(olho(-18,-466)+olho(20,-466)+[ln('M-29 -480 Q-18 -487 -8 -481 M10 -481 Q20 -487 30 -480','vinho',3.6),ln('M0 -464 L-4 -450 L2 -448','p3',3.6),poly('M-12 -433 Q0 -436 12 -433 Q0 -420 -12 -433Z','ferr'),ln('M-14 -434 Q0 -426 14 -434','vinho',3.4)])+'</g>'
class Praia:
    ano=1921; caras=((1532,185,75),(1924,185,75),(1728,372,75))          # x, y e raio dos rostos, onde não cai fagulha
    def __init__(s):
        n=s.n=le('praia','for i,dx in enumerate((0,W)):'); fora=('pista: três pares de sapatos','pista: letra no baldinho','pista: pegadas pequenas'); s.cam=[(a,''.join(f())) for a,f in n['C'] if a not in fora]
        i=[a for a,_ in s.cam].index('Clara com a fita'); s.cam[i:i]=[('rostos',rosto_augusto(1532,592,.86)+rosto_ines(1924,592,.86))]; s.cam.insert(i+2,('rosto de Clara',rosto_clara(1728,592-218*1.06,1.06)))
        s.clara=('Clara com a fita','rosto de Clara'); s.cam+=[(a,'<g transform="translate(2304 0)">'+c+'</g>') for a,c in s.cam if a not in ('Augusto','Inês','rostos','sol',*s.clara)]      # a praia recomeça à direita, para o fundo largo da biblioteca
    def fundo(s,X,Y,b):
        return .35*0+np.clip(1-np.hypot((X-1728)*.55,(Y-190)*1.1)/760,0,1)*4.4-.3,('ceu1','ceu1','ceu2','luz','am')
    def acerta(s,v,X,Y,b):
        som=np.clip((Y-380)/190,0,1)*1.15; y=Y/4; o=np.sin(y*1.05+np.sin(X*.0105)*2.6+np.sin(X*.027+y*.12)*1.3); som=som+(o>.72)*.55-(o<-.8)*.35+(.5-b)*.62
        v=np.where(Y>652,N().index('mar2'),v)                      # abaixo do desenho é só mar
        return np.where(v==N().index('areia'),deg(som,('areia','areia2','areia3'),b),v)
class Quintal:
    ano=1926; caras=((2822,244,70),)
    def __init__(s):
        n=s.n=le('quintal',"if __name__=='__main__':"); s.cam=[(a,''.join(f())) for a,f in n['C'] if 'pista' not in a]; s.clara=('Clara no balanço','Clara com a fita','rosto de Clara'); i=[a for a,_ in s.cam].index('Clara com a fita')
        s.cam.insert(i+1,('rosto de Clara',f'<g transform="translate({n["FX"]} {n["FY"]}) rotate(-5) scale(.86)">'+''.join([olho_feliz(-19,-1),olho_feliz(19,-1),ln('M-27 -15 Q-19 -20 -11 -16 M11 -16 Q19 -20 27 -15','ferr',3.4),ln('M-2 8 L3 8','p3',3.4)]+boca_cantando(0,23,.92))+'</g>'))
    def fundo(s,X,Y,b): return .35+s.n['luz'](X,Y)+Y/420+(.5-b)*.25,('te','ceu1','ceu2','luz','luz')
    def acerta(s,v,X,Y,b):
        n=s.n; so=np.clip(1-np.hypot((X-2990)/560,(Y-600)/150),0,1)*3.2
        g=2.75+np.clip(1-np.abs(X-n['SOL'])/900,0,1)*.7-(Y-420)/230-so+(.5-b)*.5+np.sin(Y/9+np.sin(X/90)*2)*.3
        return np.where((v==N().index('grama'))&(Y>396),deg(g,('gr4','gr3','gr2','grama','ceu2'),b),v)
def deg(g,rampa,b): return np.array([N().index(k) for k in rampa])[np.clip(np.floor(g+b).astype(int),0,len(rampa)-1)]
CACHE={}
def desenha(cena,cx,cy,u,gw,gh,sem=()):
    """a cena vista de (cx, cy), com u unidades do desenho por pixel de arte; devolve índices da paleta, gh x gw"""
    ch=(type(cena).__name__,cx,cy,u,gw,gh,sem)
    if ch in CACHE: return CACHE[ch]
    S=4; w,h=gw*S,gh*S; x0,y0=cx-gw*u/2,cy-gh*u/2; f=OUT/f'loja{os.getpid()}'
    f.with_suffix('.html').write_text(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{x0} {y0} {gw*u} {gh*u}" shape-rendering="crispEdges">'+''.join(c for n,c in cena.cam if n not in sem)+'</svg>')
    subprocess.run(['google-chrome','--headless','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1','--default-background-color=00000000',f'--window-size={w},{h+120}',f'--screenshot={f}.png',f'file://{f}.html'],check=True,capture_output=True)
    q=np.array(Image.open(f'{f}.png').convert('RGBA'))[:h,:w]; K=np.array([rgb(c) for c in P.values()],np.int32); chave=q[...,0].astype(np.int32)<<16|q[...,1].astype(np.int32)<<8|q[...,2]
    un,inv=np.unique(chave,return_inverse=True); cor=np.stack([un>>16,un>>8&255,un&255],-1); mp=((cor[:,None]-K)**2).sum(-1).argmin(-1); d=mp[inv.reshape(chave.shape)]; d[q[...,3]<128]=-1
    b=d.reshape(gh,S,gw,S).swapaxes(1,2).reshape(gh,gw,S*S); conta=np.stack([(b==k).sum(-1) for k in range(-1,len(P))],-1); v=conta.argmax(-1)-1
    gy,gx=np.mgrid[0:gh,0:gw]; X=x0+(gx+.5)*u; Y=y0+(gy+.5)*u; B=BAY[gy%4,gx%4]
    v=np.where(v<0,deg(*cena.fundo(X,Y,B),B),v); v=cena.acerta(v,X,Y,B); CACHE[ch]=(v,X,Y); return CACHE[ch]
def cores_de(cena,cx,cy,u,gw,gh):
    v,X,Y=desenha(cena,cx,cy,u,gw,gh); a,_,_=desenha(cena,cx,cy,u,gw,gh,cena.clara); p=pal(cena.ano); lum=np.array([rgb(c) for c in P.values()])@np.array([.3,.59,.11])
    return p[v],np.array(AZ,np.uint8)[np.searchsorted([32,58,92,125,160,195,228],lum)[a]],X,Y

# ---------- a restauração por cima
def nuvem(h,w,passo,s):
    r=np.random.RandomState(s); a=Image.fromarray((r.rand(max(2,h//passo+2),max(2,w//passo+2))*255).astype(np.uint8)).resize((w,h),3); return np.array(a)/255.-.5
def restaura(cor,azul,k,bl,cor_em,azul_em,quad,semente=3,fresta=True,vao=(9,9)):
    """k: pixels da tela por pixel de arte; bl: pixels de arte por bloco; cor_em e azul_em: listas de (x, y, raio x, raio y), em fração da peça; vao: faixa que fica suja;
    quad: (x, y, meio lado em blocos) do quadrado de luz, ou None"""
    gh,gw=cor.shape[:2]; bh,bw=-(-gh//bl),-(-gw//bl); y,x=np.mgrid[0:bh,0:bw]; fx,fy=(x+.5)*bl/gw,(y+.5)*bl/gh; r=np.random.RandomState(semente)
    ru=nuvem(bh,bw,6,semente)*.42+nuvem(bh,bw,3,semente+1)*.12+(r.rand(bh,bw)-.5)*.05
    dist=lambda L:np.min([np.hypot((fx-a)/c,(fy-b)/d) for a,b,c,d in L],0)+ru if L else np.full((bh,bw),9.)
    dc,da=dist(cor_em),dist(azul_em); e=np.where(dc<1,2,np.where(da<1,1,0)); e[(fx>vao[0]+ru*.09)&(fx<vao[1]+ru*.09)]=0; B=bl*k; Hh,Ww=gh*k,gw*k; up=lambda a:a.repeat(B,0).repeat(B,1)[:Hh,:Ww]
    E=up(e); V=amplia(cor,k).astype(np.float32)*.99; A=amplia(azul,k).astype(np.float32)*np.array((.70,.80,.92),np.float32); ac=up(r.rand(bh,bw))
    suj=A*.13+np.dstack([20+ac*11,17+ac*10,25+ac*11]).astype(np.float32); im=np.where((E==2)[...,None],V,np.where((E==1)[...,None],A,suj))
    if fresta:                                                    # bloco recém-limpo tem vão em volta; o limpo há tempo encaixa
        yy,xx=np.mgrid[0:Hh,0:Ww]; by,bx=yy%B,xx%B; borda=np.minimum(np.minimum(bx,B-1-bx),np.minimum(by,B-1-by)); f0=max(1,round(B/14))
        larg=np.where(e==0,f0,np.where(e==1,np.where(1-da<.09,f0,0),np.where(1-dc<.07,f0*2,np.where(1-dc<.15,f0,0)))); im[borda<up(larg)]=(9,8,12)
    if quad:
        qx,qy,m=quad; cx,cy=round(qx*bw),round(qy*bh); X0,Y0,X1,Y1=[int(v*B) for v in(cx-m,cy-m,cx+m,cy+m)]; yy,xx=np.mgrid[0:Hh,0:Ww]
        lz=np.exp(-(((xx-cx*B)**2+(yy-cy*B)**2)/(2*(m*B*1.25)**2)))[...,None]; im=im*(1+.10*lz)+lz*np.where((E==0)[...,None],np.array((40,33,22)),np.array((9,6,0)))
        g=np.zeros((Hh,Ww),np.float32); t=max(2,round(k*1.0)); 
        for s_,v in((np.s_[max(0,Y0-t):Y0,max(0,X0-t):X1+t],1),(np.s_[Y1:Y1+t,max(0,X0-t):X1+t],1),(np.s_[max(0,Y0-t):Y1+t,max(0,X0-t):X0],1),(np.s_[max(0,Y0-t):Y1+t,X1:X1+t],1)): g[s_]=v
        q=max(1,B//3); halo=np.array(Image.fromarray((g*255).astype(np.uint8)).resize((max(1,Ww//4),max(1,Hh//4)),4).filter(ImageFilter.GaussianBlur(max(2,B/5))).resize((Ww,Hh),2)).astype(np.float32)/255
        im+=halo[...,None]*np.array((255,226,170))*.55; im[g>0]=(255,255,255)
    return np.clip(im,0,255).astype(np.uint8),e
def respingos(im,k,centro,raio,n,semente=4,evita=()):
    """fagulhas quadradas, como as do jogo"""
    R=random.Random(semente); h,w=im.shape[:2]; cam=Image.new('RGB',(w,h)); d=ImageDraw.Draw(cam); C_=['#ffd05c','#ffab6e','#fff1d6','#4fcdbf','#86b0d4','#ffd05c']
    for _ in range(n):
        a=R.uniform(0,6.28); r=raio*(1+abs(R.gauss(0,.55))); x,y=centro[0]+r*math.cos(a),centro[1]+r*.85*math.sin(a); l=R.choice([1,1,2,2,3])*k; x,y=int(x//k*k),int(y//k*k)
        if any(np.hypot(x-a,y-b)<c for a,b,c in evita): continue
        d.rectangle((x,y,x+l-1,y+l-1),fill=R.choice(C_))
    gl=np.array(cam.resize((max(1,w//4),max(1,h//4)),4).filter(ImageFilter.GaussianBlur(3*k/4+1)).resize((w,h),2)).astype(np.float32); p=np.array(cam); m=p.any(-1,keepdims=True)
    return np.clip(np.where(m,p,im+gl*1.2),0,255).astype(np.uint8)
def poe(im,a,x,y):
    """logotipo com o canto em (x, y); valores negativos contam da direita ou de baixo"""
    h,w=a.shape[:2]; x=im.shape[1]-w+x if x<0 else x; y=im.shape[0]-h+y if y<0 else y; assert x+w<=im.shape[1] and y+h<=im.shape[0],(w,h,x,y,im.shape); s=im[y:y+h,x:x+w]; s[:]=np.where(a[...,3:]>0,a[...,:3],s)
def peca(cena,w,h,k,u,centro,bl=3,**r):
    gw,gh=-(-w//k),-(-h//k); c,a,X,Y=cores_de(cena,*centro,u,gw,gh); im,e=restaura(c,a,k,bl,**r); return im[:h,:w].copy()

def logo_ate(idioma,k1,k2,larg):
    """o nome no maior tamanho que cabe: as línguas de segunda linha comprida diminuem primeiro essa linha"""
    while (l:=logo(idioma,k1,k2)).shape[1]>larg: k1,k2=(k1,k2-1) if k2>k1*.42 else (k1-1,k2)
    return l
# ---------- as peças. Cada direção diz de onde se olha a cena; os números são frações da peça.
def familia(cena,w,h,k,u,centro,cx,cy,lg,idioma,bl=4,m=8,abre=1.,fagulhas=70,esq=True,raio=(.165,.40),semente=3,azul_em=None,**r):
    """a menina no meio dos pais azuis; lg: (k1, k2, x, y) do logotipo"""
    a,b=raio; az=azul_em or ([(cx+.045,.5,.36,.95)] if esq else [(cx,cy+.02,.62*abre,.52*abre)])
    im=peca(cena,w,h,k,u,centro,bl=bl,cor_em=[(cx,cy+.05,a,b)],azul_em=az,quad=(cx,cy,m) if m else None,semente=semente,**r)
    caras=[((x-centro[0])/u*k+w/2,(y-centro[1])/u*k+h/2,c/u*k) for x,y,c in cena.caras]; im=respingos(im,k,(cx*w,cy*h),m*bl*k*1.5 if m else w*.2,fagulhas,evita=caras)
    if lg:
        l=logo_ate(idioma,lg[0],lg[1],w-60 if lg[2] is None else w*(.6 if w<500 else .56)); x=(w-l.shape[1])//2 if lg[2] is None else lg[2]; y=(h-l.shape[0])//2 if lg[3] is None else lg[3]; poe(im,l,x,y)
    return im
def logotipo(idioma):
    l=logo_ate(idioma,18,10,1280); assert l.shape[1]<=1280; r=np.zeros((l.shape[0],1280,4),np.uint8); r[:,(1280-l.shape[1])//2:][:,:l.shape[1]]=l; return r
def fundo_da_pagina(cena):
    im=peca(cena,1438,810,4,3.6,(1400,330),bl=4,cor_em=[],azul_em=[(.5,.42,.62,.75)],quad=None); y,x=np.mgrid[0:810,0:1438]; q=.34+.20*np.abs(x/719-1)**2
    return (im*q[...,None]*np.array((1.05,.9,1.0))).clip(0,255).astype(np.uint8)
def icone(cena,lado,k,u):
    n=lado//k; c,a,_,_=cores_de(cena,1731,366,u,n,n); im,_=restaura(c,a,k,4,[(.5,.5,2.,2.)],[(.5,.5,3.,3.)],None,fresta=False); f=amplia(np.zeros((n,n),np.uint8),k); b=k*max(1,round(n/22)); f[:b]=f[-b:]=1; f[:,:b]=f[:,-b:]=1; im[f>0]=(255,248,232); return im
def pecas(idioma,direcao='familia'):
    """nome do arquivo: imagem"""
    p,q=Praia(),Quintal(); i=idioma
    rosto=lambda w,h,k,u,c,cx,cy,lg,m,**r: familia(p,w,h,k,u,c,cx,cy,lg,i,m=m,raio=(.24,.62),**r)
    r={}
    if direcao=='familia':
        r['capsula_principal_1232x706']=familia(p,1232,706,4,3.45,(1522,332),.695,.56,(9,5,36,None),i)
        r['capsula_cabecalho_920x430']=familia(p,920,430,3,3.75,(1505,352),.695,.555,(7,4,24,None),i,m=7)
        r['capsula_pequena_462x174']=rosto(462,174,2,1.75,(1622,360),.765,.50,(4,3,8,None),0,fagulhas=0)
        r['capsula_vertical_748x896']=familia(p,748,896,4,3.2,(1728,196),.5,.715,(10,5,None,30),i,m=8,esq=False,raio=(.27,.26),fagulhas=80)
        r['biblioteca_capsula_600x900']=familia(p,600,900,3,2.8,(1728,226),.5,.665,(9,5,None,40),i,m=10,esq=False,raio=(.29,.24),fagulhas=80)
        r['biblioteca_cabecalho_920x430']=r['capsula_cabecalho_920x430']
    elif direcao=='rosto':
        r['capsula_principal_1232x706']=rosto(1232,706,4,1.45,(1632,398),.713,.47,(9,5,36,None),10)
        r['capsula_cabecalho_920x430']=rosto(920,430,3,1.7,(1625,388),.713,.47,(7,4,24,None),9)
    else:
        r['capsula_principal_1232x706']=familia(q,1232,706,4,2.5,(2666,292),.70,.42,(9,5,36,None),i,m=7,raio=(.19,.60))
        r['capsula_cabecalho_920x430']=familia(q,920,430,3,2.9,(2650,310),.70,.42,(7,4,24,None),i,m=6,raio=(.19,.60))
    return r
def sem_texto():
    p=Praia(); return {'biblioteca_fundo_3840x1240':familia(p,3840,1240,6,3.4,(1728,352),.5,.51,None,None,bl=4,m=10,azul_em=[(.42,.52,.42,.50),(.92,.60,.14,.42)],raio=(.10,.38),fagulhas=130,vao=(.735,.80)),'fundo_da_pagina_1438x810':fundo_da_pagina(p),'icone_atalho_512x512':icone(p,512,8,2.35),'icone_app_184x184':icone(p,184,4,3.2)}
if __name__=='__main__':
    dest=Path(sys.argv[1])
    for i in sys.argv[2:] or ['pt','en']:
        (dest/i).mkdir(parents=True,exist_ok=True)
        if i=='sem-texto': continue
        for n,im in pecas(i).items(): Image.fromarray(im).save(dest/i/f'{n}.png')
        Image.fromarray(logotipo(i)).save(dest/i/'biblioteca_logotipo_1280.png')
    if len(sys.argv)>2 and 'sem-texto' not in sys.argv: sys.exit()
    (dest/'sem-texto').mkdir(parents=True,exist_ok=True)
    for n,im in sem_texto().items(): Image.fromarray(im).save(dest/'sem-texto'/(n+('.jpg' if 'app' in n else '.png')),**({'quality':96,'subsampling':0} if 'app' in n else {}))
