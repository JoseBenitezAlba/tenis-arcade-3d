import bpy,sys,bmesh
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index("--")+1])
for o in bpy.data.objects:
    if o.type=='MESH' and 'casual' in o.name:
        bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table()
        seen=set();comps=[]
        for v in bm.verts:
            if v.index in seen: continue
            st=[v];seen.add(v.index);c=[]
            while st:
                a=st.pop();c.append(a)
                for e in a.link_edges:
                    b=e.other_vert(a)
                    if b.index not in seen: seen.add(b.index);st.append(b)
            zs=[x.co.z for x in c]
            comps.append((len(c),min(zs),max(zs)))
        print("PARTS",o.name,len(bm.verts),comps, o.dimensions)
