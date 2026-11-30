# Experimento: el modelo esta ligado (IBM) en pose T pero el juego anima desde un reposo con brazos
# abajo, y al cruzar el brazo por delante del pecho la deformacion respecto a la pose T pasa de 90 grados
# (el skinning lineal se pliega en la sisa). Este script hornea la malla en la pose de reposo
# (joint matrix = identidad en reposo) y cambia las IBM a la inversa del reposo. En reposo el aspecto
# no cambia; solo cambia respecto a que pose deforma el skinning.
# Uso: python3 rebind_reposo.py entrada.glb salida.glb
import json,struct,sys
import numpy as np
src,out=sys.argv[1:3]
d=bytearray(open(src,'rb').read()); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n]); bs=20+n+8
nodes=j['nodes']
def q2m(q):
    x,y,z,w=q
    return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def local(i):
    nd=nodes[i]
    if 'matrix' in nd: return np.array(nd['matrix']).reshape(4,4).T
    m=np.eye(4); m[:3,:3]=q2m(nd.get('rotation',[0,0,0,1]))*np.array(nd.get('scale',[1,1,1])); m[:3,3]=nd.get('translation',[0,0,0]); return m
par={}
for i,nd in enumerate(nodes):
    for c in nd.get('children',[]): par[c]=i
def world(i):
    m=local(i)
    while i in par: i=par[i]; m=local(i)@m
    return m
def view(k,dt,c):
    ac=j['accessors'][k]; bv=j['bufferViews'][ac['bufferView']]; o=bs+bv.get('byteOffset',0)+ac.get('byteOffset',0)
    return o,np.frombuffer(bytes(d[o:o+ac['count']*c*np.dtype(dt).itemsize]),dtype=dt).reshape(-1,c).copy()
sk=j['skins'][0]; joints=sk['joints']
oi,ibm=view(sk['inverseBindMatrices'],'<f4',16); ibm=ibm.reshape(-1,4,4)
IBM=[ibm[k].T.astype(float) for k in range(len(joints))]
G=[world(x) for x in joints]
done=0
for ni,nd in enumerate(nodes):
    if 'mesh' not in nd or nd.get('skin')!=0: continue
    MW=world(ni); MWi=np.linalg.inv(MW)
    JM=[MWi@G[k]@IBM[k] for k in range(len(joints))]
    for p in j['meshes'][nd['mesh']]['primitives']:
        A=p['attributes']
        op,pos=view(A['POSITION'],'<f4',3); on,nor=view(A['NORMAL'],'<f4',3); _,J=view(A['JOINTS_0'],'u1',4); _,W=view(A['WEIGHTS_0'],'<f4',4)
        pos=pos.astype(float); nor=nor.astype(float)
        P=np.zeros_like(pos); Nn=np.zeros_like(nor); h=np.c_[pos,np.ones(len(pos))]
        for k in range(4):
            for jj in np.unique(J[:,k]):
                sel=(J[:,k]==jj)&(W[:,k]>0); m=JM[jj]
                P[sel]+=W[sel,k,None]*(h[sel]@m.T)[:,:3]
                Nn[sel]+=W[sel,k,None]*(nor[sel]@m[:3,:3].T)
        Nn/=np.maximum(np.linalg.norm(Nn,axis=1,keepdims=True),1e-9)
        d[op:op+pos.size*4]=P.astype('<f4').tobytes(); d[on:on+nor.size*4]=Nn.astype('<f4').tobytes(); done+=1
        print('malla',nd['name'],'horneada, desplazamiento max',round(float(np.abs(P-pos).max()),3))
    NEW=[np.linalg.inv(MWi@G[k]) for k in range(len(joints))]
    ibm=np.stack([m.T for m in NEW]).astype('<f4')
    d[oi:oi+ibm.size*4]=ibm.tobytes()
open(out,'wb').write(d)
