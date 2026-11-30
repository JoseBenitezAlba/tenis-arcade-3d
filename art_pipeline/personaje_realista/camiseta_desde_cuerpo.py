# Sustituye la camiseta por una capa derivada del propio cuerpo (mismos pesos, sin costuras).
# uso: blender -b -P camiseta_desde_cuerpo.py -- entrada.glb salida.glb [grosor_m] [cobertura_m]
import bpy, bmesh, sys
from mathutils.bvhtree import BVHTree
a=sys.argv[sys.argv.index('--')+1:]; src,out=a[0],a[1]
TH=float(a[2]) if len(a)>2 else 0.007; COV=float(a[3]) if len(a)>3 else 0.02
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=src)
for o in bpy.data.objects:
    if o.type=='ARMATURE': o.data.pose_position='REST'
bpy.context.view_layer.update()
body=bpy.data.objects['Human']; shirt=bpy.data.objects['Human.male_casualsuit06']
sh=shirt.evaluated_get(bpy.context.evaluated_depsgraph_get())
bvh=BVHTree.FromObject(shirt,bpy.context.evaluated_depsgraph_get())
# copia del cuerpo
new=body.copy(); new.data=body.data.copy(); new.name='Human.male_casualsuit06_new'
bpy.context.collection.objects.link(new)
bm=bmesh.new(); bm.from_mesh(new.data); bm.faces.ensure_lookup_table()
mw=body.matrix_world
drop=[]
for f in bm.faces:
    c=mw@f.calc_center_median()
    loc,n,i,d=bvh.find_nearest(c)
    if loc is None or d>COV: drop.append(f)
bmesh.ops.delete(bm,geom=drop,context='FACES')
# quitar islas pequenas
bm.verts.ensure_lookup_table()
seen=set(); isl=[]
for v in bm.verts:
    if v.index in seen: continue
    st=[v]; comp=[]; seen.add(v.index)
    while st:
        x=st.pop(); comp.append(x)
        for e in x.link_edges:
            o=e.other_vert(x)
            if o.index not in seen: seen.add(o.index); st.append(o)
    isl.append(comp)
isl.sort(key=len,reverse=True)
for comp in isl[1:]:
    if len(comp)<500: bmesh.ops.delete(bm,geom=[v for v in comp if v.is_valid],context='VERTS')
bm.normal_update()
for v in bm.verts: v.co=v.co+v.normal*TH
bm.to_mesh(new.data); bm.free()
print('CAPA',len(new.data.vertices),'islas',[len(c) for c in isl[:5]])
# UV y material desde la camiseta antigua
new.data.materials.clear(); new.data.materials.append(shirt.data.materials[0])
bpy.context.view_layer.objects.active=new
d=new.modifiers.new('dt','DATA_TRANSFER'); d.object=shirt; d.use_loop_data=True
d.data_types_loops={'UV'}; d.loop_mapping='POLYINTERP_NEAREST'
d.layers_uv_select_src='ALL'; d.layers_uv_select_dst='NAME'
# el modificador de armadura debe ir despues: aplicar solo la transferencia
bpy.ops.object.select_all(action='DESELECT'); new.select_set(True)
while new.modifiers[0].name!='dt': bpy.ops.object.modifier_move_up(modifier=new.modifiers[-1].name) if False else None; break
mods=[m.name for m in new.modifiers]
for m in mods:
    if m!='dt': new.modifiers[m].show_viewport=False
bpy.ops.object.modifier_apply(modifier='dt')
for m in new.modifiers: m.show_viewport=True
bpy.data.objects.remove(shirt)
new.name='Human.male_casualsuit06'
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',use_selection=False,export_apply=False,export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_image_format='JPEG',export_jpeg_quality=85)
