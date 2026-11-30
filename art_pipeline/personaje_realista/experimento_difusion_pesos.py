# Difunde pesos en el entorno del hombro/sisa para cuerpo y camiseta (mallas 0 y 1), con contorno fijo.
# Uso: python3 diff.py in.glb out.glb [radio=0.14] [iter=40] [factor=0.5] [mallas=0,1]
import json,struct,sys
import numpy as np
from itertools import product
src,out=sys.argv[1:3]
R=float(sys.argv[3]) if len(sys.argv)>3 else 0.14
IT=int(sys.argv[4]) if len(sys.argv)>4 else 40
F=float(sys.argv[5]) if len(sys.argv)>5 else 0.5
MESHES=[int(x) for x in (sys.argv[6] if len(sys.argv)>6 else '0,1').split(',')]
d=bytearray(open(src,'rb').read()); n=struct.unpack('<I',d[12:16])[0]; j=json.loads(d[20:20+n]); bs=20+n+8
def view(k,dt,c):
    ac=j['accessors'][k]; bv=j['bufferViews'][ac['bufferView']]; o=bs+bv.get('byteOffset',0)+ac.get('byteOffset',0)
    return o,np.frombuffer(bytes(d[o:o+ac['count']*c*np.dtype(dt).itemsize]),dtype=dt).reshape(-1,c).copy()
sk=j['skins'][0]; names=[j['nodes'][x]['name'] for x in sk['joints']]; K=len(names)
_,ibm=view(sk['inverseBindMatrices'],'<f4',16); ibm=ibm.reshape(-1,4,4)
org={nm:np.linalg.inv(ibm[i].T)[:3,3] for i,nm in enumerate(names)}
for mi in MESHES:
    p=j['meshes'][mi]['primitives'][0]; A=p['attributes']
    _,pos=view(A['POSITION'],'<f4',3); oj,J=view(A['JOINTS_0'],'u1',4); ow,W=view(A['WEIGHTS_0'],'<f4',4); _,tri=view(p['indices'],'<u2',1); tri=tri.reshape(-1,3)
    N=len(pos); par=list(range(N))
    def f(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    TOL=0.004; cell={}
    for i,q in enumerate(pos): cell.setdefault(tuple((q/TOL).astype(int)),[]).append(i)
    for i,q in enumerate(pos):
        c=(q/TOL).astype(int)
        for o in product((-1,0,1),repeat=3):
            for k in cell.get((c[0]+o[0],c[1]+o[1],c[2]+o[2]),[]):
                if k>i and np.linalg.norm(pos[k]-q)<TOL and np.sign(q[0])==np.sign(pos[k][0]): par[f(k)]=f(i)
    gid=np.array([f(i) for i in range(N)]); ug=sorted(set(gid)); gi={g:k for k,g in enumerate(ug)}; G=len(ug); g_of=np.array([gi[g] for g in gid])
    M=np.zeros((N,K))
    for k in range(4): np.add.at(M,(np.arange(N),J[:,k]),W[:,k])
    GM=np.zeros((G,K)); GC=np.zeros(G); GP=np.zeros((G,3))
    for i in range(N): GM[g_of[i]]+=M[i]; GC[g_of[i]]+=1; GP[g_of[i]]+=pos[i]
    GM/=GC[:,None]; GP/=GC[:,None]
    adj=[set() for _ in range(G)]
    for t in tri:
        for x,y in ((0,1),(1,2),(2,0)):
            a,b=g_of[t[x]],g_of[t[y]]
            if a!=b: adj[a].add(b); adj[b].add(a)
    free=np.zeros(G,bool)
    for s in 'LR': free|=np.linalg.norm(GP-org['UpperArm_'+s],axis=1)<R
    fi=np.where(free)[0]
    for _ in range(IT):
        NM=GM.copy()
        for g in fi:
            if adj[g]: NM[g]=(1-F)*GM[g]+F*np.mean([GM[b] for b in adj[g]],axis=0)
        GM=NM
    ch=0
    for i in range(N):
        g=g_of[i]
        if free[g]:
            m=GM[g]; top=np.argsort(-m)[:4]; J[i]=top.astype('u1'); W[i]=(m[top]/m[top].sum()).astype('<f4'); ch+=1
    print('malla',mi,'libres',len(fi),'vertices modificados',ch)
    d[oj:oj+J.size]=J.tobytes(); d[ow:ow+W.size*4]=W.tobytes()
open(out,'wb').write(d)
