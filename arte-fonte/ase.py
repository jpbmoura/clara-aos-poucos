"""Grava e relê .aseprite (indexado, 1 quadro). Formato: docs/ase-file-specs.md do Aseprite."""
import struct, zlib, numpy as np
def txt(s): b=s.encode(); return struct.pack('<H',len(b))+b
def bloco(t,d): return struct.pack('<IH',len(d)+6,t)+d
def grava(arq,w,h,pal,camadas):
    """pal: lista (nome,(r,g,b)), o índice 0 é o transparente; camadas: (nome,visivel,matriz de índices ou None se grupo,nivel)"""
    ch=[bloco(0x2019,struct.pack('<III8x',len(pal),0,len(pal)-1)+b''.join(struct.pack('<H4B',1,*c,0 if i==0 else 255)+txt(n) for i,(n,c) in enumerate(pal)))]
    for n,v,m,niv in camadas: ch.append(bloco(0x2004,struct.pack('<HHHHHHB3x',(1 if v else 0)|2,1 if m is None else 0,niv,0,0,0,255)+txt(n)))
    for i,(n,v,m,niv) in enumerate(camadas):
        if m is None: continue
        ys,xs=np.nonzero(m); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; q=m[y0:y1,x0:x1].astype(np.uint8)
        ch.append(bloco(0x2005,struct.pack('<HhhBHh5xHH',i,x0,y0,255,2,0,x1-x0,y1-y0)+zlib.compress(q.tobytes())))
    corpo=b''.join(ch); fr=struct.pack('<IHHH2xI',len(corpo)+16,0xF1FA,len(ch),100,len(ch))+corpo
    cab=struct.pack('<IHHHHHIH8xB3xHBBhhHH',128+len(fr),0xA5E0,1,w,h,8,1,100,0,len(pal),1,1,0,0,3,3); cab+=b'\0'*(128-len(cab))
    open(arq,'wb').write(cab+fr)
def le(arq):
    b=open(arq,'rb').read(); tam,mag,nf,w,h,prof=struct.unpack_from('<IHHHHH',b); assert tam==len(b) and mag==0xA5E0 and prof==8
    fb,fm,_,_,n=struct.unpack_from('<IHHH2xI',b,128); assert fm==0xF1FA and fb+128==len(b); p=144; pal=[]; cam=[]; cels={}
    for _ in range(n):
        t,k=struct.unpack_from('<IH',b,p); d=b[p+6:p+t]; p+=t
        if k==0x2019:
            q=20
            for i in range(struct.unpack_from('<I',d)[0]): fl,r,g,bl,a=struct.unpack_from('<H4B',d,q); q+=6; L=struct.unpack_from('<H',d,q)[0]; q+=2+L; pal.append((r,g,bl))
        if k==0x2004: fl,tp=struct.unpack_from('<HH',d); L=struct.unpack_from('<H',d,16)[0]; cam.append((d[18:18+L].decode(),fl&1,tp))
        if k==0x2005: i,x,y,o,tp=struct.unpack_from('<HhhBH',d); cw,cH=struct.unpack_from('<HH',d,16); m=np.zeros((h,w),np.uint8); m[y:y+cH,x:x+cw]=np.frombuffer(zlib.decompress(d[20:]),np.uint8).reshape(cH,cw); cels[i]=m
    assert p==len(b); return w,h,np.array(pal,np.uint8),cam,cels
