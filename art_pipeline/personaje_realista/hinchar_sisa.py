# Experimento: separa la camiseta del cuerpo en la zona del hombro/sisa (desplaza vertices a lo largo
# de la normal) para que la piel no asome al cruzar el brazo. Solo geometria de la camiseta, nada de pesos.
# Uso: python3 hinchar_sisa.py entrada.glb salida.glb [mm=8] [radio=0.16]
import json,struct,sys
import numpy as np
src,out=sys.argv[1:3]; MM=float(sys.argv[3]) if len(sys.argv)>3 else 8.0; R=float(sys.argv[4]) if len(sys.argv)>4 else 0.16
d=bytearray(open(src,'rb').read()); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n]); bs=20+n+8
def view(k,dt,c):
    ac=j['accessors'][k]; bv=j['bufferViews'][ac['bufferView']]; o=bs+bv.get('byteOffset',0)+ac.get('byteOffset',0)
    return o,np.frombuffer(bytes(d[o:o+ac['count']*c*np.dtype(dt).itemsize]),dtype=dt).reshape(-1,c).copy()
sk=j['skins'][0]; names=[j['nodes'][x]['name'] for x in sk['joints']]
_,ibm=view(sk['inverseBindMatrices'],'<f4',16); ibm=ibm.reshape(-1,4,4)
org={nm:np.linalg.inv(ibm[i].T)[:3,3] for i,nm in enumerate(names)}
A=j['meshes'][1]['primitives'][0]['attributes']
op,pos=view(A['POSITION'],'<f4',3); _,nor=view(A['NORMAL'],'<f4',3)
w=np.zeros(len(pos))
for s in 'LR':
    dd=np.linalg.norm(pos-org['UpperArm_'+s],axis=1); w=np.maximum(w,np.clip(1-dd/R,0,1))
pos=pos+nor*(MM/1000.0)*w[:,None]
d[op:op+pos.size*4]=pos.astype('<f4').tobytes(); open(out,'wb').write(d)
print('vertices desplazados',int((w>0).sum()))
