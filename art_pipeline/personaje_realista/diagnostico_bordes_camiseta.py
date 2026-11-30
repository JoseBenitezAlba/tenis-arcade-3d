import bpy,sys,bmesh
a=sys.argv[sys.argv.index("--")+1:]
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=a[0])
sh=[o for o in bpy.data.objects if o.name=='Human.male_casualsuit06'][0]
bm=bmesh.new(); bm.from_mesh(sh.data)
bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=0.0005)
bm.edges.ensure_lookup_table()
be=[e for e in bm.edges if len(e.link_faces)==1]
print("MERGED verts",len(bm.verts),"boundary edges",len(be))
seen=set();loops=[]
vs={v for e in be for v in e.verts}
for v in vs:
    if v in seen: continue
    st=[v];seen.add(v);c=[]
    while st:
        x=st.pop();c.append(x)
        for e in x.link_edges:
            if len(e.link_faces)==1:
                y=e.other_vert(x)
                if y not in seen: seen.add(y);st.append(y)
    xs=[q.co.x for q in c];ys=[q.co.y for q in c];zs=[q.co.z for q in c]
    loops.append((len(c),round(min(xs),2),round(max(xs),2),round(min(ys),2),round(max(ys),2),round(min(zs),2),round(max(zs),2)))
for l in sorted(loops,reverse=True): print("LOOP n=%d x[%.2f,%.2f] y[%.2f,%.2f] z[%.2f,%.2f]"%l)
