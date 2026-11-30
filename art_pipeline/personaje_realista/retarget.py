import bpy, sys, math, mathutils as M
argv=sys.argv[sys.argv.index("--")+1:]; newglb,cas,out=argv[:3]; ang=float(argv[3]); 
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=newglb)
rig=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
print("BONES",[b.name for b in rig.pose.bones if 'arm' in b.name or 'clav' in b.name or 'shoulder' in b.name])
for o in list(bpy.data.objects):
    if o.name.startswith('Icosphere'): bpy.data.objects.remove(o)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='POSE')
CURLR=float(argv[4]) if len(argv)>4 else 1.2
CURLL=float(argv[5]) if len(argv)>5 else 0.45
for sd,cv in (('r',CURLR),('l',CURLL)):
    for f in ('index','middle','ring','pinky'):
        for j in (1,2,3):
            pb=rig.pose.bones['%s_0%d_%s'%(f,j,sd)]; pb.rotation_mode='XYZ'; pb.rotation_euler[0]=cv
    for j in (1,2,3):
        pb=rig.pose.bones['thumb_0%d_%s'%(j,sd)]; pb.rotation_mode='XYZ'; pb.rotation_euler[0]=cv*0.5
bpy.context.view_layer.update()
for side,sg in (('l',1),('r',-1)):
    pb=rig.pose.bones['upperarm_'+side]
    head=pb.head.copy()
    R=M.Matrix.Translation(head)@M.Matrix.Rotation(math.radians(ang)*sg,4,'Y')@M.Matrix.Translation(-head)
    pb.matrix=R@pb.matrix
    bpy.context.view_layer.update()
bpy.ops.object.mode_set(mode='OBJECT')
POS={pb.name:(rig.matrix_world@pb.head, rig.matrix_world@pb.tail) for pb in rig.pose.bones}
meshes=[o for o in bpy.data.objects if o.type=='MESH']
NW={}
dg=bpy.context.evaluated_depsgraph_get()
for m in meshes:
    ev=m.evaluated_get(dg); nm=bpy.data.meshes.new_from_object(ev)
    gn={g.index:g.name for g in m.vertex_groups}
    NW[m.name]=[{gn[g.group]:g.weight for g in v.groups} for v in nm.vertices]
    m.modifiers.clear(); m.vertex_groups.clear(); m.data=nm; m.parent=None
bpy.data.objects.remove(rig)
import mathutils
if __import__('os').environ.get('SKINW','1')=='1':
    body=[o for o in meshes if o.name=='Human'][0]
    kd=mathutils.kdtree.KDTree(len(body.data.vertices))
    for v in body.data.vertices: kd.insert(body.matrix_world@v.co,v.index)
    kd.balance()
    for m in meshes:
        if 'casualsuit' in m.name:
            NW[m.name]=[dict(NW[body.name][kd.find(m.matrix_world@v.co)[1]]) for v in m.data.vertices]
# casual
before=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=cas)
new=[o for o in bpy.data.objects if o not in before]
for o in list(new):
    if o.name.startswith('Icosphere'): bpy.data.objects.remove(o); new.remove(o)
carm=[o for o in new if o.type=='ARMATURE'][0]; cm=[o for o in new if o.type=='MESH']
def zb(objs):
    zs=[(o.matrix_world@v.co).z for o in objs for v in o.data.vertices]; return min(zs),max(zs)
print("ZB casual",zb(cm),"human",zb(meshes))
bpy.ops.object.select_all(action='DESELECT')
for o in cm: o.select_set(True)
bpy.context.view_layer.objects.active=cm[0]; bpy.ops.object.join(); src=bpy.context.active_object
print("SRC groups",len(src.vertex_groups))
lo,hi=zb([src]); hlo,hhi=zb(meshes)
s=carm.data.bones['Head'].head_local.z/POS['head'][0].z*float(__import__('os').environ.get('SCALEK','1.0'))
print("scale",s)
for m in meshes:
    m.scale=(s,s,s); m.location=(0,0,0)
bpy.ops.object.select_all(action='DESELECT')
for m in meshes: m.select_set(True)
bpy.context.view_layer.objects.active=meshes[0]; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
zl,zh=zb(meshes)
shiftz=lo-zl
for m in meshes:
    for v in m.data.vertices: v.co.z+=shiftz
body=[m for m in meshes if m.name=='Human'][0]
def xfer(m,srcobj):
    for g in src.vertex_groups:
        if g.name not in m.vertex_groups: m.vertex_groups.new(name=g.name)
    bpy.context.view_layer.objects.active=m
    d=m.modifiers.new("dt",'DATA_TRANSFER'); d.object=srcobj; d.use_vert_data=True
    d.data_types_verts={'VGROUP_WEIGHTS'}; d.vert_mapping='POLYINTERP_NEAREST'
    d.layers_vgroup_select_src='ALL'; d.layers_vgroup_select_dst='NAME'
    bpy.ops.object.modifier_apply(modifier="dt")
CMAP={'pelvis':'Hips','spine_01':'Abdomen','spine_02':'Torso','spine_03':'Chest','neck_01':'Neck','head':'Head'}
for sd in 'lr':
    S=sd.upper()
    CMAP.update({'clavicle_'+sd:'Shoulder_'+S,'upperarm_'+sd:'UpperArm_'+S,'lowerarm_'+sd:'LowerArm_'+S,'hand_'+sd:'Wrist_'+S,'thigh_'+sd:'UpperLeg_'+S,'calf_'+sd:'LowerLeg_'+S,'foot_'+sd:'Foot_'+S,'ball_'+sd:'Foot_'+S})
    for f,F in (('index','Index'),('middle','Middle'),('ring','Ring'),('pinky','Pinky'),('thumb','Thumb')):
        for k in (1,2,3): CMAP['%s_0%d_%s'%(f,k,sd)]=('%s%d_%s'%(F,k,S))
miss=set()
for m in meshes:
    for g in src.vertex_groups: m.vertex_groups.new(name=g.name)
    for vi,w in enumerate(NW[m.name]):
        acc={}
        for n,wt in w.items():
            c=CMAP.get(n)
            if c is None: miss.add(n); continue
            acc[c]=acc.get(c,0)+wt
        for c,wt in acc.items(): m.vertex_groups[c].add([vi],wt,'REPLACE')
print("MISSING",miss)
import bmesh
for m in meshes:
    if 'casualsuit' in m.name and __import__('os').environ.get('CUTC','1')=='1':
        gn=m.vertex_groups['Neck'].index
        bm=bmesh.new(); bm.from_mesh(m.data); bm.verts.ensure_lookup_table()
        dl=bm.verts.layers.deform.verify()
        kill=[v for v in bm.verts if v[dl].get(gn,0)>0.25]
        print("CUT",len(kill))
        bmesh.ops.delete(bm,geom=kill,context='VERTS'); bm.to_mesh(m.data); bm.free()
SF=float(__import__('os').environ.get('SHF','0.85'))
for m in meshes:
    if 'casualsuit' in m.name or m.name=='Human':
        gc=m.vertex_groups['Chest']
        for sd in 'LR':
            gs=m.vertex_groups['Shoulder_'+sd]
            for v in m.data.vertices:
                w=0
                for g in v.groups:
                    if g.group==gs.index: w=g.weight
                if w>0:
                    gs.add([v.index],w*(1-SF),'REPLACE'); gc.add([v.index],w*SF,'ADD')
def comps(bm):
    seen=set();out=[]
    for v in bm.verts:
        if v.index in seen: continue
        st=[v];seen.add(v.index);c=[]
        while st:
            a=st.pop();c.append(a)
            for e in a.link_edges:
                b=e.other_vert(a)
                if b.index not in seen: seen.add(b.index);st.append(b)
        out.append(c)
    return out
SHZ=float(__import__('os').environ.get('SHZ','0.68'))
for m in list(meshes):
    if 'casualsuit' in m.name and __import__('os').environ.get('SHORTS','1')=='1':
        sh=m.copy(); sh.data=m.data.copy(); sh.name='Human.shorts'
        bpy.context.collection.objects.link(sh)
        sh.data.materials.clear(); mat=m.data.materials[0].copy(); mat.name='Human.shorts'; sh.data.materials.append(mat)
        for obj,keep_legs in ((m,False),(sh,True)):
            bm=bmesh.new(); bm.from_mesh(obj.data); bm.verts.ensure_lookup_table()
            kill=[]
            for c in comps(bm):
                leg=min(x.co.z for x in c)<0.5
                if leg!=keep_legs: kill+=c
                elif keep_legs: kill+=[x for x in c if x.co.z<SHZ]
            bmesh.ops.delete(bm,geom=list(set(kill)),context='VERTS'); bm.to_mesh(obj.data); bm.free()
        meshes.append(sh)
INF=float(__import__('os').environ.get('INFL','0.006'))
for m in meshes:
    if 'casualsuit' in m.name or m.name.endswith('shorts'):
        for v in m.data.vertices: v.co+=v.normal*INF
NF=float(__import__('os').environ.get('NECKF','0.8'))
for m in meshes:
    if 'casualsuit' in m.name:
        gn=m.vertex_groups['Neck']; gc=m.vertex_groups['Chest']
        for v in m.data.vertices:
            w=0
            for g in v.groups:
                if g.group==gn.index: w=g.weight
            if w>0:
                gn.add([v.index],w*(1-NF),'REPLACE'); gc.add([v.index],w*NF,'ADD')
for m in meshes:
    bpy.context.view_layer.objects.active=m
    bpy.ops.object.mode_set(mode='WEIGHT_PAINT') if False else None
    sm=m.modifiers.new("sm",'SMOOTH_CORRECTIVE') if False else None
    a=m.modifiers.new("arm",'ARMATURE'); a.object=carm; m.parent=carm
bpy.data.objects.remove(src)
MAP={'Hips':'pelvis','Abdomen':'spine_01','Torso':'spine_02','Chest':'spine_03','Neck':'neck_01','Head':'head'}
for sd in 'LR':
    l=sd.lower()
    MAP.update({'Shoulder_'+sd:'clavicle_'+l,'UpperArm_'+sd:'upperarm_'+l,'LowerArm_'+sd:'lowerarm_'+l,'Wrist_'+sd:'hand_'+l,'UpperLeg_'+sd:'thigh_'+l,'LowerLeg_'+sd:'calf_'+l})
for sd in 'LR':
    l=sd.lower()
    for f,F in (('index','Index'),('middle','Middle'),('ring','Ring'),('pinky','Pinky'),('thumb','Thumb')):
        for k in (1,2,3): MAP['%s%d_%s'%(F,k,sd)]='%s_0%d_%s'%(f,k,l)

def tf(v):
    v=v*s; v.z+=shiftz; return v
bpy.context.view_layer.objects.active=carm
bpy.ops.object.mode_set(mode='EDIT')
eb=carm.data.edit_bones
old={b.name:(b.head.copy(),b.tail.copy()) for b in eb}
newp={}
def order(b,out):
    out.append(b)
    for c in b.children: order(c,out)
lst=[]
for b in eb:
    if b.parent is None: order(b,lst)
for b in lst:
    oh,ot=old[b.name]
    if b.name in MAP and MAP[b.name] in POS:
        h,t=POS[MAP[b.name]]; h=tf(h); t=tf(t)
        d=(ot-oh); L=(t-h).length
        b.head=h; b.tail=h+d.normalized()*L
    elif b.parent is not None and b.parent.name in old and b.parent.name in newp:
        pd=newp[b.parent.name][1]-old[b.parent.name][1]
        b.head=oh+pd; b.tail=ot+pd
    newp[b.name]=(b.head.copy(),b.tail.copy())
bpy.ops.object.mode_set(mode='OBJECT')
if carm.parent is not None:
    mw=carm.matrix_world.copy(); par=carm.parent; carm.parent=None; carm.matrix_world=mw
    for o in list(bpy.data.objects):
        if o.type=='EMPTY': bpy.data.objects.remove(o)
for im in bpy.data.images:
    if im.size[0]>512 and im.type=='IMAGE':
        k=1024 if 'young' in im.name else 512
        if im.size[0]>k: im.scale(k,k)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',use_selection=False,export_apply=False,export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_image_format='JPEG',export_jpeg_quality=85)
