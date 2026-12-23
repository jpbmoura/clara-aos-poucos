import numpy as np, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import cena
F='/tmp/ondas/ondas-prototipo/fontes/Jersey15-Regular.ttf'
BX,BY,B=96,54,18
def amplia(n,f): return np.array(Image.open(n).resize((1728,972),0)).astype(np.float32)
rs=np.random.RandomState(3)
base=Image.fromarray((rs.rand(9,16)*255).astype(np.uint8)).resize((96,54),3); ruido=np.array(base)/255.-.5
yy,xx=np.mgrid[0:54,0:96]
def estado():
    d=np.hypot((xx-47)*.62,(yy-22))/1.0+ruido*13+rs.rand(54,96)*1.2
    return np.where(d<17,2,np.where(d<25,1,0)),d
def quadro(v,f,modo):
    """modo: 'jogo' ou 'limpo'"""
    V,Z=amplia(v,0),amplia(f,0)
    e,d=estado()
    if modo=='limpo': return V
    out=np.zeros((972,1728,3),np.float32)+(8,8,10)
    for y in range(54):
        for x in range(96):
            s=np.s_[y*B:y*B+B,x*B:x*B+B]
            lim=17 if e[y,x]==2 else 25
            if e[y,x]==0:
                out[y*B+2:y*B+B-2,x*B+2:x*B+B-2]=(26+rs.randint(0,8),)*2+(29,); continue
            fonte=V if e[y,x]==2 else Z
            m=2 if lim-d[y,x]<1.6 else (1 if lim-d[y,x]<3.4 else 0)       # bloco recém-limpo tem fresta; depois encaixa
            t=fonte[s].copy()*(1.0 if e[y,x]==2 else .92)
            if m: q=np.zeros_like(t)+(8,8,10); q[m:B-m,m:B-m]=t[m:B-m,m:B-m]; t=q
            out[s]=t
    return out
def moldura(px):
    """moldura em pixel art; px = tamanho do pixel na tela"""
    im=np.zeros((1080,1920,3),np.float32); w=1920//px;h=1080//px
    y,x=np.mgrid[0:h,0:w]; pw,ph=BX//px,BY//px
    X=np.minimum(x,w-1-x)/pw; Y=np.minimum(y,h-1-y)/ph
    k=np.minimum(X,Y)
    tons=[(0.0,(30,14,20)),(.10,(94,48,40)),(.24,(156,84,48)),(.36,(214,146,70)),(.46,(255,208,110)),(.54,(196,120,58)),(.68,(120,60,46)),(.84,(66,30,38)),(.93,(20,10,16))]
    c=np.zeros((h,w,3),np.float32)
    for a,t in tons: c[k>=a-1e-6]=t
    sombra=((h-1-y)/ph==k)|((w-1-x)/pw==k); c[sombra]*=.78
    return c.repeat(px,0).repeat(px,1)
def tela(v,f,px,modo):
    im=moldura(px); im[BY:BY+972,BX:BX+1728]=quadro(v,f,modo)
    if modo=='jogo':
        g=Image.new('RGB',(1920,1080)); d=ImageDraw.Draw(g); R=random.Random(8); cx,cy=1370,740
        for i in range(150):
            a=R.uniform(0,6.28); r=abs(R.gauss(0,190))+50; l=R.choice([6,6,12,12,18])
            x,y=(int((cx+r*math.cos(a))//6*6),int((cy+r*math.sin(a)*.8)//6*6)); d.rectangle((x,y,x+l-1,y+l-1),fill=R.choice(['#ffd05c','#ff9a5e','#fff1d6','#4fcdbf','#86b0d4','#c4683f']))
        gl=np.array(g.resize((480,270)).filter(ImageFilter.GaussianBlur(7)).resize((1920,1080),2)).astype(np.float32)
        p=np.array(g); m=p.any(-1); im=im+gl*1.3; im[m]=p[m]
        im=np.clip(im,0,255); I=Image.fromarray(im.astype(np.uint8)); d=ImageDraw.Draw(I)
        d.rectangle((cx-99,cy-99,cx+99,cy+99),outline='#ffffff',width=6)
        return I
    return Image.fromarray(np.clip(im,0,255).astype(np.uint8))
if __name__=='__main__':
    T={}
    for n,px in(('A',6),('B',6),('C',3)):
        for m in('jogo','limpo'):
            rs=np.random.RandomState(5); T[n,m]=tela(f'{n}_v.png',f'{n}_f.png',px,m); T[n,m].save(f'tela_{n}_{m}.png')
    ft=ImageFont.truetype(F,46); fs=ImageFont.truetype(F,34)
    fo=Image.new('RGB',(2560,1290),'#121116'); d=ImageDraw.Draw(fo)
    info=[('A. Como é hoje','1 bloco = 1 pixel (96×54)'),('B. Bloco com 3×3 pixels','pintura de 288×162'),('C. Bloco com 6×6 pixels','pintura de 576×324')]
    for i,n in enumerate('ABC'):
        x=20+i*846
        d.text((x,14),info[i][0],font=ft,fill='#ffd05c'); d.text((x,62),info[i][1],font=fs,fill='#cfc6c0')
        fo.paste(T[n,'jogo'].resize((828,466),1),(x,112)); fo.paste(T[n,'limpo'].crop((620,170,1448,838)),(x,596))
    fo.save('comparacao.png')
