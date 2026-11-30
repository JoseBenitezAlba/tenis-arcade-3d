# Copia a la camiseta (malla 1) los pesos del vertice del cuerpo (malla 0) que le corresponde en la pose de reposo del juego.
# La correspondencia sale de tests/shirt_weight_map_restpose.gd (/tmp/map_shirt_body.json).
# Uso: python3 pesos_camiseta_desde_cuerpo_reposo.py in.glb out.glb map.json
import json,struct,sys
import numpy as np
src,out,mp=sys.argv[1:4]
M=json.load(open(mp))  # lista [sx,sy,sz,bx,by,bz] en posicion de enlace (orden independiente de la importacion de Godot)
d=bytearray(open(src,'rb').read()); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n]); bs=20+n+8
def view(k,dt,c):
    ac=j['accessors'][k]; bv=j['bufferViews'][ac['bufferView']]; o=bs+bv.get('byteOffset',0)+ac.get('byteOffset',0)
    return o,np.frombuffer(bytes(d[o:o+ac['count']*c*np.dtype(dt).itemsize]),dtype=dt).reshape(-1,c).copy()
A0=j['meshes'][0]['primitives'][0]['attributes']; A1=j['meshes'][1]['primitives'][0]['attributes']
_,P0=view(A0['POSITION'],'<f4',3); _,J0=view(A0['JOINTS_0'],'u1',4); _,W0=view(A0['WEIGHTS_0'],'<f4',4)
oj,J1=view(A1['JOINTS_0'],'u1',4); ow,W1=view(A1['WEIGHTS_0'],'<f4',4); _,P1=view(A1['POSITION'],'<f4',3)
Mm=np.array(M,dtype=float); SP=Mm[:,:3]; BP=Mm[:,3:]
P0d=P0.astype(float); c=0; miss=0
for i,p in enumerate(P1.astype(float)):
    dd=np.linalg.norm(SP-p,axis=1); k=int(dd.argmin())
    if dd[k]>0.02: miss+=1; continue
    b=int(np.linalg.norm(P0d-BP[k],axis=1).argmin())
    J1[i]=J0[b]; W1[i]=W0[b]; c+=1
print('vertices de camiseta con pesos nuevos',c,'de',len(P1),'sin vertice de cuerpo',miss)
d[oj:oj+J1.size]=J1.tobytes(); d[ow:ow+W1.size*4]=W1.tobytes()
open(out,'wb').write(d)
