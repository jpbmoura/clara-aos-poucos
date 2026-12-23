import sys; sys.path[:0]=['/tmp/arte','/tmp/arte/final']
import numpy as np, ase, json
from PIL import Image
from casamento import CAM,AZ,P,OUT
import tela
z=np.load(OUT/'c.npz'); L,v,f,pal,az=z['L'],z['v'],z['f'],z['pal'],z['az']; NO=(69,7,8,31)
usados=sorted(set(np.unique(v))|set(np.unique(L[L>=0]))); mapa=np.zeros(len(P)+1,np.uint8)
p=[('transparente',(0,0,0))]; 
for k in usados: mapa[k]=len(p); p.append((list(P)[k],tuple(int(c) for c in pal[k])))
b0=len(p); p+=[(f'azul {i+1}',c) for i,c in enumerate(AZ)]
nome=[c[0] for c in CAM]; M=lambda k:np.where(L[k]>=0,mapa[L[k]],0)
azul=(b0+az[f]).astype(np.uint8); no=np.zeros_like(azul); s=np.s_[NO[1]*3:(NO[1]+NO[3])*3,NO[0]*3:(NO[0]+NO[2])*3]; no[s]=azul[s]
cam=[('pintura verdadeira',1,None,0)]+[(nome[k],1,M(k),1) for k in range(len(CAM))]+[('azul do pai',0,None,0),('azul',0,azul,1),('nó (área do segredo)',0,no,1)]
ase.grava(OUT/'casamento.aseprite',288,162,p,cam)
w,h,q,cs,cel=ase.le(OUT/'casamento.aseprite'); r=np.zeros((h,w),np.uint8)
for i in range(1,9): r=np.where(cel[i]>0,cel[i],r)
V=np.array(Image.open(OUT/'casamento_verdadeira.png')); F=np.array(Image.open(OUT/'casamento_falsa.png'))
assert (q[r]==V).all() and (q[cel[10]]==F).all(); print('releitura igual; cores:',len(p)-1,[c[0] for c in cs])
# fora do nó, as duas versões só podem diferir na tinta do vestido
d=(v!=f)&(L[6]<0); d[s]=False; assert not d.any(),d.sum()
json.dump(dict(no=NO),open(OUT/'casamento.json','w'))
# simulação da tela
A,B=(np.array(Image.open(OUT/f'casamento_{n}.png').resize((1728,972),0)).astype(np.float32) for n in('verdadeira','falsa'))
E,D=tela.estado(); E=np.where(np.hypot((np.arange(96)[None]-44)*.7,np.arange(54)[:,None]-27)+tela.ruido*12<31,2,np.where(np.hypot((np.arange(96)[None]-44)*.7,np.arange(54)[:,None]-27)+tela.ruido*12<37,1,0))
E[NO[1]:NO[1]+NO[3],NO[0]:NO[0]+NO[2]]=1; o=tela.moldura(6); rs=np.random.RandomState(2)
for y in range(54):
    for x in range(96):
        X,Y=96+x*18,54+y*18
        if E[y,x]==0: o[Y:Y+18,X:X+18]=(8,8,10); o[Y+2:Y+16,X+2:X+16]=26+rs.randint(8); continue
        t=(A if E[y,x]==2 else B)[y*18:y*18+18,x*18:x*18+18].copy(); viz=E[max(0,y-1):y+2,max(0,x-1):x+2]
        if (viz!=E[y,x]).any() or (NO[0]<=x<NO[0]+NO[2] and NO[1]<=y<NO[1]+NO[3]): u=np.zeros_like(t)+8; u[1:17,1:17]=t[1:17,1:17]; t=u
        o[Y:Y+18,X:X+18]=t
Image.fromarray(o.astype(np.uint8)).save(OUT/'tela_no.png')
o=tela.moldura(6); o[54:1026,96:1824]=A; Image.fromarray(o.astype(np.uint8)).save(OUT/'tela_limpo.png')
