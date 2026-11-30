# Anade un hueso auxiliar de axila/pecho (AxilaAux_L) hijo de Chest y reparte pesos
# entre brazo y torso para que la zona gire a medio camino (el codigo lo orienta cada frame).
# uso: blender -b -P hueso_axila.py -- entrada.glb salida.glb [factor] [copiar_camiseta=1]
import bpy, sys
from mathutils.bvhtree import BVHTree
a=sys.argv[sys.argv.index('--')+1:]; src,out=a[0],a[1]
F=float(a[2]) if len(a)>2 else 1.0; CP=(a[3]!='0') if len(a)>3 else True
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=src)
rig=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
rig.data.pose_position='REST'; bpy.context.view_layer.update()
body=bpy.data.objects['Human']; shirt=bpy.data.objects['Human.male_casualsuit06']
H='AxilaAux_L'
bpy.context.view_layer.objects.active=rig; bpy.ops.object.mode_set(mode='EDIT')
eb=rig.data.edit_bones; ua=eb['UpperArm_L']; ch=eb['Chest']
nb=eb.new(H); nb.head=ua.head.copy(); nb.tail=ua.head+(ua.tail-ua.head).normalized()*0.06
nb.roll=ch.roll; nb.parent=ch; nb.use_connect=False
bpy.ops.object.mode_set(mode='OBJECT')
TORSO=('Chest','Shoulder_L','Torso')
if CP:
    # pesos de camiseta desde la superficie del cuerpo (en T), sin depender del orden de vertices
    dg=bpy.context.evaluated_depsgraph_get(); bvh=BVHTree.FromObject(body,dg)
    bg={g.index:g.name for g in body.vertex_groups}
    bw=[{bg[g.group]:g.weight for g in v.groups} for v in body.data.vertices]
    sg={g.name:g for g in shirt.vertex_groups}
    for g in list(shirt.vertex_groups): shirt.vertex_groups.remove(g)
    for n in bg.values(): shirt.vertex_groups.new(name=n)
    for v in shirt.data.vertices:
        loc,nrm,fi,d=bvh.find_nearest(v.co)
        poly=body.data.polygons[fi]; ws={}
        tot=0
        for vi in poly.vertices:
            dist=max((body.data.vertices[vi].co-loc).length,1e-6); w=1.0/dist
            tot+=w
            for n,x in bw[vi].items(): ws[n]=ws.get(n,0)+x*w
        for n,x in ws.items():
            if x/tot>1e-4: shirt.vertex_groups[n].add([v.index],x/tot,'REPLACE')
for ob in (body,shirt):
    for n in (H,): 
        if n not in ob.vertex_groups: ob.vertex_groups.new(name=n)
    gi={g.name:g.index for g in ob.vertex_groups}; gh=ob.vertex_groups[H]
    cnt=0
    for v in ob.data.vertices:
        w={g.group:g.weight for g in v.groups}
        wa=w.get(gi['UpperArm_L'],0.0); wt=sum(w.get(gi[n],0.0) for n in TORSO)
        h=min(wa,wt)*2*F
        if h<=1e-4: continue
        cnt+=1
        ka=h/2/wa; kt=h/2/wt
        ob.vertex_groups['UpperArm_L'].add([v.index],wa-h/2,'REPLACE')
        for n in TORSO:
            if w.get(gi[n],0.0)>0: ob.vertex_groups[n].add([v.index],w[gi[n]]*(1-kt),'REPLACE')
        gh.add([v.index],h,'REPLACE')
    print('AXILA',ob.name,cnt)
rig.data.pose_position='POSE'
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',use_selection=False,export_apply=False,export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_image_format='JPEG',export_jpeg_quality=85)
