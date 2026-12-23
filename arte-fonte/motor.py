"""Motor da arte final: camadas em vetor -> 288x162 indexado -> PNG verdadeira, PNG falsa (azul) e .aseprite."""
import os, sys, math, random, subprocess, json; sys.path[:0]=['/tmp/arte','/tmp/arte/final']
import numpy as np, ase, cenas2, cores
from pathlib import Path
from PIL import Image
from cenas2 import P,W,H,el,re,ln,poly,rgb,BAY,laco
from casamento import AZ,limpa
OUT=Path('/tmp/arte/final')
P.update(areia="#f0c98a",areia2="#dba468",areia3="#c08350",mar="#4fb8b8",mar2="#2f8f98",papel="#ffc24a",papel2="#f0a83c",palha="#c9904a",palha2="#9c6636")
def N(): return list(P)
def pal(ano):
    f=min(1,max(0,(ano-1916)/29)); cores.C=np.array([rgb(c) for c in P.values()],float)/255; cores.N=N()
    return cores.muda(1.05-.63*f,(.012+.004*f,.055-.029*f),.4*f,1-.05*f,.02*f)
def raster(camadas,dx=0):
    n=len(camadas); (OUT/f'c{os.getpid()}.html').write_text(f'<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H*n}" shape-rendering="crispEdges">'+''.join(f'<svg x="0" y="{i*H}" width="{W}" height="{H}"><g transform="translate({-dx} 0)">{"".join(c)}</g></svg>' for i,c in enumerate(camadas))+'</svg>')
    subprocess.run(['google-chrome','--headless','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1','--default-background-color=00000000',f'--window-size={W},{H*n+120}',f'--screenshot={OUT}/c{os.getpid()}.png',f'file://{OUT}/c{os.getpid()}.html'],check=True,capture_output=True)
    a=np.array(Image.open(OUT/f'c{os.getpid()}.png').convert('RGBA')); K=np.array([rgb(c) for c in P.values()]); L=[]
    for i in range(n):
        q=a[i*H:(i+1)*H]; d=((q[...,None,:3].astype(np.int32)-K)**2).sum(-1).argmin(-1); d[q[...,3]<128]=-1
        b=d.reshape(162,4,288,4).swapaxes(1,2).reshape(162,288,16); c=np.stack([(b==k).sum(-1) for k in range(len(P))],-1); r=c.argmax(-1); r[(b==-1).sum(-1)>8]=-1; L.append(limpa(r))
    return L
def degrade(g,rampa):
    y,x=np.mgrid[0:162,0:288]; return np.array([N().index(k) for k in rampa])[np.clip(np.floor(g+BAY[y%4,x%4]).astype(int),0,len(rampa)-1)]
def carimbo(L,linhas,x,y,cor,esp=False):
    for j,l in enumerate(linhas):
        for i,c in enumerate(l[::-1] if esp else l):
            if c!='.' and 0<=x+i<288: L[y+j,x+i]=N().index(cor[c])
def urso(x=84,y=560):
    """urso de pano sentado; está em O Berço e volta em O Quintal"""
    s=[el(x,y+46,56,9,'vinho'),el(x-20,y-62,12,12,'palha2'),el(x+20,y-62,12,12,'palha2'),el(x-20,y-61,6,6,'pes'),el(x+20,y-61,6,6,'pes'),el(x-30,y+4,11,22,'palha2'),el(x+30,y+4,11,22,'palha2'),el(x,y+12,31,34,'palha'),el(x,y+16,18,22,'papel2'),el(x-24,y+38,16,12,'palha'),el(x+24,y+38,16,12,'palha'),el(x-24,y+39,8,6,'pes'),el(x+24,y+39,8,6,'pes')]
    return s+[el(x,y-40,31,27,'palha'),el(x-8,y-48,16,10,'papel2'),el(x,y-30,14,10,'luz'),re(x-4,y-36,8,5,'ameixa'),re(x-2,y-31,4,6,'ameixa'),re(x-14,y-46,5,7,'ameixa'),re(x+10,y-46,5,7,'ameixa'),poly(f'M{x} {y-14} L{x-18} {y-22} L{x-18} {y-4}Z','te'),poly(f'M{x} {y-14} L{x+18} {y-22} L{x+18} {y-4}Z','te2'),re(x-3,y-17,6,8,'tp'),ln(f'M{x} {y-4} L{x} {y+34}','palha2',3.6)]
def cobertura(parte,cx,cy,semente,no):
    """blocos com tinta azul: os mais perto do centro, com borda irregular"""
    if parte>=1: return np.ones((54,96),bool)
    r=random.Random(semente); f=[r.uniform(0,6.28) for _ in range(3)]; y,x=np.mgrid[0:54,0:96]; a=np.arctan2((y-cy)*1.25,x-cx)
    d=np.hypot((x-cx)*.8,(y-cy)*1.15)/(1+.10*np.sin(3*a+f[0])+.07*np.sin(5*a+f[1])+.04*np.sin(9*a+f[2])); m=d<np.sort(d.ravel())[int(parte*5184)]
    if no: m[no[1]:no[1]+no[3],no[0]:no[0]+no[2]]=True
    return m
def exporta(id,ano,nomes,L,so_verdade,no,parte=1,centro=(48,27),semente=3,trocas={}):
    """so_verdade: camadas que o azul não mostra; trocas: camada que no azul é outra matriz"""
    j=lambda az:__import__('functools').reduce(lambda r,t:np.where(t[1]>=0,t[1],r),[(n,trocas.get(n,c) if az else c) for n,c in zip(nomes,L) if not(az and n in so_verdade)][1:],L[0])
    v,f=j(0),j(1); p=pal(ano); lum=np.array([rgb(c) for c in P.values()])@np.array([.3,.59,.11]); az=np.searchsorted([32,58,92,125,160,195,228],lum)
    m=cobertura(parte,*centro,semente,no); M=m.repeat(3,0).repeat(3,1); A=np.array(AZ,np.uint8)
    Image.fromarray(p[v]).save(OUT/f'{id}_verdadeira.png'); Image.fromarray(np.dstack([A[az[f]],np.where(M,255,0).astype(np.uint8)])).save(OUT/f'{id}_falsa.png')
    us=sorted(set(np.unique(v))|set(np.unique(np.array(L)[np.array(L)>=0]))); mp=np.zeros(len(P)+1,np.uint8); cs=[('transparente',(0,0,0))]
    for k in us: mp[k]=len(cs); cs.append((N()[k],tuple(int(c) for c in p[k])))
    b0=len(cs); cs+=[(f'azul {i+1}',c) for i,c in enumerate(AZ)]; azul=(b0+az[f]).astype(np.uint8); cam=[('pintura verdadeira',1,None,0)]+[(n,1,np.where(c>=0,mp[c],0),1) for n,c in zip(nomes,L) if (c>=0).any()]+[('azul do pai',0,None,0),('azul',1,np.where(M,azul,0),1)]
    if no: q=np.zeros_like(azul); s=np.s_[no[1]*3:(no[1]+no[3])*3,no[0]*3:(no[0]+no[2])*3]; q[s]=azul[s]; cam.append(('nó (área do segredo)',0,q,1))
    ase.grava(OUT/f'{id}.aseprite',288,162,cs,cam); w,h,q,c2,ce=ase.le(OUT/f'{id}.aseprite'); r=np.zeros((h,w),np.uint8)
    for i,(n,_,t) in enumerate(c2):
        if n=='azul do pai': break
        if i in ce: r=np.where(ce[i]>0,ce[i],r)
    assert (q[r]==p[v]).all()
    D=(v!=f)
    for n,c in zip(nomes,L):
        if n in so_verdade and 'pista' in n: D&=~(c>=0)
    fora=D.copy(); 
    if no: fora[s]=False
    print(id,'cores',len(cs)-1,'azul',round(m.mean(),2),'diferença fora do nó e das pistas:',int(fora.sum()))
    json.dump(dict(id=id,no=no),open(OUT/f'{id}.json','w')); return v,f
def ver(ids):
    c=Image.new('RGB',(1730,490*len(ids)))
    for i,d in enumerate(ids):
        c.paste(Image.open(OUT/f'{d}_verdadeira.png').resize((1152,648),0).resize((864,486)),(0,i*490)); q=Image.open(OUT/f'{d}_falsa.png').resize((864,486),0); c.paste(q,(866,i*490),q)
    c.save('/tmp/arte/ver.png')
