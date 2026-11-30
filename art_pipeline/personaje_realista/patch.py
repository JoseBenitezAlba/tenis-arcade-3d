import json,struct,sys
src,ref,out=sys.argv[1:4]
def load(p):
    d=open(p,'rb').read(); n=struct.unpack('<I',d[12:16])[0]; return json.loads(d[20:20+n]), d, n
j,d,n=load(src); rj,_,_=load(ref)
rr={nd['name']:nd for nd in rj['nodes']}
bones=set()
for sk in j['skins']:
    for jn in sk['joints']: bones.add(jn)
c=0
for i,nd in enumerate(j['nodes']):
    if i in bones and nd['name'] in rr and 'rotation' in rr[nd['name']] and not any(k in nd['name'] for k in __import__('os').environ.get('SKIP','Leg,Foot').split(',')):
        nd['rotation']=rr[nd['name']]['rotation']; c+=1
print("patched",c)
js=json.dumps(j,separators=(',',':')).encode(); js+=b' '*((4-len(js)%4)%4)
rest=d[20+n:]
total=12+8+len(js)+len(rest)
open(out,'wb').write(d[:8]+struct.pack('<I',total)+struct.pack('<I',len(js))+d[16:20]+js+rest)
