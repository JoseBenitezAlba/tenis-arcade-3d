import bpy,sys,bmesh,mathutils
a=sys.argv[sys.argv.index("--")+1:]; src,out=a[:2]; cuts=int(a[2]); INF=float(a[3]); dist=0.003
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=src)
body=[o for o in bpy.data.objects if o.name=='Human'][0]
sh=[o for o in bpy.data.objects if o.name=='Human.male_casualsuit06'][0]
bm=bmesh.new(); bm.from_mesh(sh.data)
bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=dist)
if cuts>0: bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=cuts,use_grid_fill=True)
bm.normal_update()
for v in bm.verts: v.co=v.co+v.normal*INF
bm.to_mesh(sh.data); bm.free()
print("VERTS",len(sh.data.vertices))
sh.vertex_groups.clear()
for g in body.vertex_groups: sh.vertex_groups.new(name=g.name)
kd=mathutils.kdtree.KDTree(len(body.data.vertices))
for v in body.data.vertices: kd.insert(body.matrix_world@v.co,v.index)
kd.balance()
for v in sh.data.vertices:
    _,bi,_=kd.find(sh.matrix_world@v.co)
    for g in body.data.vertices[bi].groups: sh.vertex_groups[g.group].add([v.index],g.weight,'REPLACE')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_skins=True,export_apply=False)
