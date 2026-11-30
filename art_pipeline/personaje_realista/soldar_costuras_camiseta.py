# Suelda las costuras abiertas de la camiseta (vertices a menos de DIST m) en Real_1.glb.
# Uso: blender --background --python soldar_costuras_camiseta.py -- in.glb out.glb [dist=0.003]
import bpy,sys,bmesh
a=sys.argv[sys.argv.index("--")+1:]; src,out=a[:2]; dist=float(a[2]) if len(a)>2 else 0.003
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
bpy.ops.import_scene.gltf(filepath=src)
sh=[o for o in bpy.data.objects if o.name=='Human.male_casualsuit06'][0]
bm=bmesh.new(); bm.from_mesh(sh.data)
dl=bm.verts.layers.deform.verify()
n0=len(bm.verts)
# pesos medios por grupo antes de soldar
import collections
def key(v): return (round(v.co.x/dist),round(v.co.y/dist),round(v.co.z/dist))
bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=dist)
print("SOLDADO",n0,"->",len(bm.verts))
# cierra los agujeros de axila (bucles abiertos a la altura del pecho, a los lados)
bm.edges.ensure_lookup_table()
be=[e for e in bm.edges if len(e.link_faces)==1]
seen=set(); filled=0
for e0 in be:
    if e0 in seen: continue
    comp=[]; st=[e0]; seen.add(e0)
    while st:
        e=st.pop(); comp.append(e)
        for v in e.verts:
            for e2 in v.link_edges:
                if len(e2.link_faces)==1 and e2 not in seen: seen.add(e2); st.append(e2)
    vs={v for e in comp for v in e.verts}
    c=sum((v.co for v in vs),type(comp[0].verts[0].co)())/len(vs)
    if 1.25<c.z<1.40 and 0.15<abs(c.x)<0.30 and len(vs)<60:
        r=bmesh.ops.holes_fill(bm,edges=comp,sides=len(comp)); filled+=1
        for f in r["faces"]:
            f.normal_update()
            cc=f.calc_center_median()
            if f.normal.dot(__import__("mathutils").Vector((cc.x,0,cc.z)))<0: f.normal_flip()
        print("AXILA cerrada n=%d x=%.2f z=%.2f"%(len(vs),c.x,c.z))
print("AXILAS",filled)
bm.to_mesh(sh.data); bm.free()
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_skins=True,export_apply=False)
