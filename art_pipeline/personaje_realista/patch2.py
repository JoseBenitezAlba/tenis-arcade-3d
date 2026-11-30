import json,struct,sys
import numpy as np
src,ref,out=sys.argv[1:4]
def load(p):
    d=open(p,'rb').read(); n=struct.unpack('<I',d[12:16])[0]; return json.loads(d[20:20+n]), d, n
def q2m(q):
    x,y,z,w=q
    return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def m2q(m):
    t=np.trace(m)
    if t>0:
        s=np.sqrt(t+1)*2; w=s/4; x=(m[2,1]-m[1,2])/s; y=(m[0,2]-m[2,0])/s; z=(m[1,0]-m[0,1])/s
    elif m[0,0]>m[1,1] and m[0,0]>m[2,2]:
        s=np.sqrt(1+m[0,0]-m[1,1]-m[2,2])*2; w=(m[2,1]-m[1,2])/s; x=s/4; y=(m[0,1]+m[1,0])/s; z=(m[0,2]+m[2,0])/s
    elif m[1,1]>m[2,2]:
        s=np.sqrt(1+m[1,1]-m[0,0]-m[2,2])*2; w=(m[0,2]-m[2,0])/s; x=(m[0,1]+m[1,0])/s; y=s/4; z=(m[1,2]+m[2,1])/s
    else:
        s=np.sqrt(1+m[2,2]-m[0,0]-m[1,1])*2; w=(m[1,0]-m[0,1])/s; x=(m[0,2]+m[2,0])/s; y=(m[1,2]+m[2,1])/s; z=s/4
    q=np.array([x,y,z,w]); return (q/np.linalg.norm(q)).tolist()
def info(j,d,n):
    nodes=j['nodes']; par={}
    for i,nd in enumerate(nodes):
        for c in nd.get('children',[]): par[c]=i
    def lrot(i): return q2m(nodes[i].get('rotation',[0,0,0,1]))
    def grot(i):
        m=np.eye(3); chain=[]
        while i is not None: chain.append(i); i=par.get(i)
        for k in reversed(chain): m=m@lrot(k)
        return m
    byname={nd['name']:i for i,nd in enumerate(nodes)}
    # bind global rot from IBM of first skin
    sk=j['skins'][0]; bind={}
    rest=d[20+n:]
    off=rest[0:8]
    # read buffer
    bin_start=20+n+8
    acc=j['accessors'][sk['inverseBindMatrices']]; bv=j['bufferViews'][acc['bufferView']]
    o=bin_start+bv.get('byteOffset',0)+acc.get('byteOffset',0)
    arr=np.frombuffer(d[o:o+acc['count']*64],dtype='<f4').reshape(-1,4,4)
    for k,jn in enumerate(sk['joints']):
        ibm=arr[k].T  # column-major
        bind[nodes[jn]['name']]=np.linalg.inv(ibm)[:3,:3]
    return nodes,par,byname,lrot,grot,bind
j,d,n=load(src); rj,rd,rn=load(ref)
nodes,par,byname,lrot,grot,bind=info(j,d,n)
rnodes,rpar,rby,rlrot,rgrot,rbind=info(rj,rd,rn)
c=0
for s in 'LR':
    nm='UpperArm_'+s
    def nrm(M):
        u,_,vt=np.linalg.svd(M[:3,:3]); return u@vt
    D=nrm(rgrot(rby[nm]))@nrm(rbind[nm]).T
    i=byname[nm]; Pg=grot(par[i])
    new=Pg.T@D@Pg@lrot(i)
    nodes[i]['rotation']=m2q(new); c+=1
print("patched2",c)
js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*((4-len(js)%4)%4)
rest=d[20+n:]
total=12+8+len(js)+len(rest)
open(out,'wb').write(d[:8]+struct.pack('<I',total)+struct.pack('<I',len(js))+d[16:20]+js+rest)
