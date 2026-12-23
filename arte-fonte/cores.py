import numpy as np
from PIL import Image, ImageDraw, ImageFont
from cenas2 import P,rgb
F='/tmp/ondas/ondas-prototipo/fontes/Jersey15-Regular.ttf'
C=np.array([rgb(c) for c in P.values()],float)/255; N=list(P)
M1=np.array([[.4122214708,.5363325363,.0514459929],[.2119034982,.6806995451,.1073969566],[.0883024619,.2817188376,.6299787005]])
M2=np.array([[.2104542553,.7936177850,-.0040720468],[1.9779984951,-2.4285922050,.4505937099],[.0259040371,.7827717662,-.8086757660]])
def lab(c): l=np.where(c>.04045,((c+.055)/1.055)**2.4,c/12.92); return np.cbrt(l@M1.T)@M2.T
def srgb(L): l=((L@np.linalg.inv(M2).T)**3)@np.linalg.inv(M1).T; l=np.clip(l,0,1); return np.where(l>.0031308,1.055*l**(1/2.4)-.055,l*12.92)
def muda(croma=1,tom=None,forca=0,Lk=1,L0=0):
    """tom = (a,b) para onde as cores são puxadas"""
    L=lab(C); o=L.copy(); o[:,1:]*=croma
    if tom: 
        peso=np.sin(np.clip(L[:,0],0,1)*np.pi)[:,None]          # luzes e sombras extremas pegam menos
        o[:,1:]=o[:,1:]*(1-forca)+np.array(tom)*forca*peso
    o[:,0]=o[:,0]*Lk+L0
    r=srgb(o)
    for k in('fita','fita2'): r[N.index(k)]=C[N.index(k)]
    return (r*255).round().astype(np.uint8)
Q=['casamento','quintal','atelie']; I={q:np.load(q+'.npy') for q in Q}
OP=[('1. Quentes do começo ao fim','a mesma paleta nos dez quadros',[muda()]*3),
 ('2. Desbotam com o tempo','da festa à lembrança; só a fita continua viva',[muda(1.05),muda(.68,(.012,.055),.28,.97,.015),muda(.42,(.016,.026),.4,.95,.02)]),
 ('3. Uma cor para cada quadro','ouro, verde, violeta; cada quadro tem seu clima',[muda(.75,(.05,.13),.5),muda(.7,(-.075,.06),.55),muda(.6,(.045,-.095),.55)])]
if __name__=='__main__':
    ft=ImageFont.truetype(F,50); fs=ImageFont.truetype(F,36); fm=ImageFont.truetype(F,32)
    w,h=576,324; esq=560
    fo=Image.new('RGB',(esq+3*(w+16)+10,70+3*(h+22)),'#121116'); d=ImageDraw.Draw(fo)
    for j,t in enumerate(('1º quadro: O Casamento, 1916','5º: O Quintal, 1926','10º: O Ateliê, 1945')): d.text((esq+j*(w+16),20),t,font=fm,fill='#cfc6c0')
    def quebra(t,f,x,y,larg,cor,alt):
        l=''
        for p in t.split():
            if d.textlength(l+' '+p,font=f)>larg: d.text((x,y),l,font=f,fill=cor); y+=alt; l=p
            else: l=(l+' '+p).strip()
        d.text((x,y),l,font=f,fill=cor); return y+alt
    for i,(a,b,pal) in enumerate(OP):
        y=70+i*(h+22); yy=quebra(a,ft,24,y+70,500,'#ffd05c',52); quebra(b,fs,24,yy+10,500,'#cfc6c0',40)
        for j,q in enumerate(Q):
            im=Image.fromarray(pal[j][I[q]]); fo.paste(im.resize((w,h),0),(esq+j*(w+16),y))
            if i==1: im.resize((1728,972),0).save(f'desbota_{q}.png')
    fo.save('cores.png'); print(fo.size)
