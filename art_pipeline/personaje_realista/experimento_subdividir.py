import bpy,sys,bmesh,mathutils
a=sys.argv[sys.argv.index("--")+1:]; src,out=a[:2]; cuts=int(a[2]) if len(a)>2 else 1
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=src)
body=[o for o in bpy.data.objects if o.name=='Human'][0]
shirt=[o for o in bpy.data.objects if o.name=='Human.male_casualsuit06'][0]
bm=bmesh.new(); bm.from_mesh(shirt.data)
bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=cuts,use_grid_fill=True)
bm.to_mesh(shirt.data); bm.free()
print("SHIRT verts",len(shirt.data.vertices))
INF=float(a[3]) if len(a)>3 else 0.0
if INF>0:
    shirt.data.update()
    for v in shirt.data.vertices: v.co=v.co+v.normal*INF
# weights from body nearest vertex
shirt.vertex_groups.clear()
for g in body.vertex_groups: shirt.vertex_groups.new(name=g.name)
kd=mathutils.kdtree.KDTree(len(body.data.vertices))
for v in body.data.vertices: kd.insert(body.matrix_world@v.co,v.index)
kd.balance()
for v in shirt.data.vertices:
    _,bi,_=kd.find(shirt.matrix_world@v.co)
    for g in body.data.vertices[bi].groups:
        shirt.vertex_groups[g.group].add([v.index],g.weight,'REPLACE')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_skins=True,export_apply=False)
