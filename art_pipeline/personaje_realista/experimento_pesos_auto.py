import bpy,sys
a=sys.argv[sys.argv.index("--")+1:]; src,out=a[:2]
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=src)
rig=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
meshes=[o for o in bpy.data.objects if o.type=='MESH']
print("MESHES",[(m.name,len(m.data.vertices),len(m.vertex_groups),m.parent.name if m.parent else None) for m in meshes])
tgt=[m for m in meshes if m.name in a[2:]]
for m in tgt:
    for mod in list(m.modifiers):
        if mod.type=='ARMATURE': m.modifiers.remove(mod)
    m.vertex_groups.clear()
    bpy.ops.object.select_all(action='DESELECT'); m.select_set(True); rig.select_set(True); bpy.context.view_layer.objects.active=rig
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    print("AUTO",m.name,len(m.vertex_groups))
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_skins=True,export_apply=False)
