import bpy,sys,collections
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index("--")+1])
for o in bpy.data.objects:
    if o.type=='MESH':
        names={g.index:g.name for g in o.vertex_groups}
        c=collections.Counter()
        for v in o.data.vertices:
            for g in v.groups: c[names[g.group]]+=g.weight
        print("VG",o.name,[(k,round(x)) for k,x in c.most_common(40)])
